import 'package:lifeos/features/brain/domain/brain_review_batch.dart';
import 'dart:async';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/features/finance/domain/finance_owner_guard.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';

import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/semantic_index.dart';

/// A reset revokes handles, not just provider caches. Slow AI work must never
/// gain a fresh handle implicitly after its private input has been erased.
final class BrainOperationCancelled implements Exception {
  const BrainOperationCancelled();

  @override
  String toString() => 'Brain operation is no longer current';
}

final class BrainStore {
  factory BrainStore({
    required BrainRepository repository,
    required SemanticIndex index,
    required Future<void> Function() erase,
  }) => BrainStore._(repository, index, erase);

  BrainStore._(this._repository, this._index, this._erase);

  factory BrainStore.memory({
    InMemoryBrainRepository? repository,
    InMemorySemanticIndex? index,
  }) {
    final repo = repository ?? InMemoryBrainRepository();
    final vectors = index ?? InMemorySemanticIndex();
    return BrainStore(
      repository: repo,
      index: vectors,
      erase: () async {
        // No await between these synchronous clears: one event-loop turn.
        repo.clear();
        vectors.clear();
      },
    );
  }

  final BrainRepository _repository;
  final SemanticIndex _index;
  final Future<void> Function() _erase;
  final _active = <Completer<void>>{};
  int _generation = 0;
  bool _resetting = false;
  bool _disposed = false;
  Future<void>? _erasing;

  BrainSession get session => BrainSession._(this, _generation);

  Future<T> _run<T>(BrainSession session, Future<T> Function() action) async {
    session.checkCurrent();
    final finished = Completer<void>();
    _active.add(finished);
    try {
      final result = await action();
      session.checkCurrent();
      return result;
    } finally {
      _active.remove(finished);
      finished.complete();
    }
  }

  Future<void> erase() {
    if (_disposed) throw const BrainOperationCancelled();
    if (_erasing case final pending?) return pending;
    _resetting = true;
    _generation++;
    final draining = _active.map((op) => op.future).toList();
    return _erasing = () async {
      try {
        // Only short storage calls hold leases; AI/model download never does.
        await Future.wait(draining);
        await _erase();
      } finally {
        _generation++;
        _resetting = false;
        _erasing = null;
      }
    }();
  }

  /// lifeos-02 account-only purge: removes every finance-store cell stamped
  /// for [ownerRef], with its edges and vector. Not session-bound, so it can
  /// run inside the lifecycle wipe barrier; it is a registered operation an
  /// erase drains. Other owners, the unclaimed archive and every non-finance
  /// cell are untouched. Returns the number of cells removed.
  Future<int> purgeFinanceOwner(String ownerRef) async {
    if (_disposed) throw const BrainOperationCancelled();
    if (ownerRef.isEmpty) throw ArgumentError.value(ownerRef, 'ownerRef');
    final finished = Completer<void>();
    _active.add(finished);
    try {
      var removed = 0;
      for (final cell in await _repository.queryCells()) {
        if (BrainFinanceOwnership.isFinanceCell(cell) &&
            cell.data[BrainFinanceOwnership.financeOwnerKey] == ownerRef) {
          await _repository.removeCell(cell.id);
          await _index.remove(cell.id);
          removed++;
        }
      }
      return removed;
    } finally {
      _active.remove(finished);
      finished.complete();
    }
  }

  void dispose() {
    _disposed = true;
    _generation++;
  }

  /// Disposal revokes synchronously; a database owner also awaits real IO before
  /// closing/unlinking. It must not wait for an unrelated AI response.
  Future<void> close() async {
    dispose();
    await Future.wait(_active.map((op) => op.future).toList());
    if (_erasing case final pending?) await pending;
  }
}

/// A/1 finance isolation inside the device-global brain graph. Cells derived
/// from finance stores (the `spending` series, or any cell stamped with
/// [financeOwnerKey]) belong to one finance owner. A session only sees, links,
/// overwrites or removes its own owner's finance cells; legacy unstamped
/// finance cells are the unclaimed archive and stay hidden. Other domains
/// are unchanged by this filter.
abstract final class BrainFinanceOwnership {
  static const financeOwnerKey = 'financeOwnerRef';
  static const _financeKinds = {'spending'};

  static bool isFinanceCell(Cell cell) =>
      _financeKinds.contains(cell.kind) ||
      cell.data.containsKey(financeOwnerKey);

  static bool visibleTo(Cell cell, String ownerRef) =>
      !isFinanceCell(cell) || cell.data[financeOwnerKey] == ownerRef;
}

final class BrainSession {
  BrainSession._(this._store, this._generation)
    : _accountRevision = BackupLifecycle.revision,
      _financeOwnerRef = FinanceOwnerRefs.forScope(
        ScopeService.currentScope(),
      ) {
    repository = _SessionRepository(this);
    index = _SessionIndex(this);
  }

  final BrainStore _store;
  final int _generation;
  final int _accountRevision;
  final String _financeOwnerRef;
  late final BrainRepository repository;
  late final SemanticIndex index;

  bool get isCurrent =>
      !_store._disposed &&
      !_store._resetting &&
      _generation == _store._generation &&
      !BackupLifecycle.isWiping &&
      _accountRevision == BackupLifecycle.revision;

  void checkCurrent() {
    if (!isCurrent) throw const BrainOperationCancelled();
  }

  Future<T> _run<T>(Future<T> Function() action) => _store._run(this, action);
}

final class _SessionRepository
    implements BrainRepository, BrainReviewRepository, BrainLockedRemoval {
  _SessionRepository(this.session);
  final BrainSession session;
  BrainRepository get _repo => session._store._repository;

  BrainReviewRepository get _reviews => _repo is BrainReviewRepository
      ? _repo as BrainReviewRepository
      : throw UnsupportedError('Atomic review storage unavailable');
  @override
  bool get storesReviewVectors => _reviews.storesReviewVectors;
  @override
  Future<void> insertReview(
    BrainReviewBatch batch, {
    void Function()? checkCurrent,
  }) => session._run(
    () => _reviews.insertReview(
      batch,
      checkCurrent: () {
        session.checkCurrent();
        checkCurrent?.call();
      },
    ),
  );
  @override
  Future<void> undoReview(
    BrainReviewBatch batch, {
    void Function()? checkCurrent,
  }) => session._run(
    () => _reviews.undoReview(
      batch,
      checkCurrent: () {
        session.checkCurrent();
        checkCurrent?.call();
      },
    ),
  );

  String get _owner => session._financeOwnerRef;

  bool _visible(Cell? cell) =>
      cell != null && BrainFinanceOwnership.visibleTo(cell, _owner);

  @override
  Future<void> upsertCell(Cell cell) => session._run(() async {
    if (!BrainFinanceOwnership.isFinanceCell(cell)) {
      return _repo.upsertCell(cell);
    }
    final stamped = cell.data[BrainFinanceOwnership.financeOwnerKey];
    if (stamped != null && stamped != _owner) {
      throw const FinanceOwnerMutationDenied();
    }
    // Never overwrite another owner's or an unclaimed cell with the same ID.
    final existing = await _repo.cellById(cell.id);
    session.checkCurrent();
    if (existing != null && !_visible(existing)) {
      throw const FinanceOwnerMutationDenied();
    }
    return _repo.upsertCell(
      cell.copyWith(
        data: {...cell.data, BrainFinanceOwnership.financeOwnerKey: _owner},
      ),
    );
  });
  @override
  Future<void> upsertEdge(Edge edge) => session._run(() async {
    // An edge may only touch cells this session can see.
    final from = await _repo.cellById(edge.fromCellId);
    final to = await _repo.cellById(edge.toCellId);
    session.checkCurrent();
    if ((from != null && !_visible(from)) || (to != null && !_visible(to))) {
      throw const FinanceOwnerMutationDenied();
    }
    return _repo.upsertEdge(edge);
  });
  @override
  Future<Cell?> cellById(String id) => session._run(() async {
    final cell = await _repo.cellById(id);
    return _visible(cell) ? cell : null;
  });
  @override
  Future<int> cellCount() => session._run(_repo.cellCount);
  @override
  Future<void> removeCell(String id) =>
      // LIFE-099c2b5: guard is OUTSIDE the session lease (a lock holder that
      // resets the brain drains leases: waiting inside would deadlock). A
      // caller that ALREADY holds the erase lock for this id (the capture
      // eraser's mood branch) must use [removeCellLocked]: the lock is not
      // re-entrant, so re-asking for the same key here would wait forever.
      RecordErasureHook.guard<void>([id], () => _removeUnguarded(id));

  @override
  Future<void> removeCellLocked(String id) => _removeUnguarded(id);

  Future<void> _removeUnguarded(String id) async {
    var removed = false;
    try {
      await session._run(() async {
        final cell = await _repo.cellById(id);
        session.checkCurrent();
        // Missing, unclaimed and foreign finance cells: the same no-op.
        if (!_visible(cell)) return;
        await _repo.removeCell(id);
        removed = true;
        // Same lease as the delete: the vector is derived from this
        // cell, so it goes even if the lease is cancelled right after
        // (raw store index: no session check, id-scoped, idempotent).
        try {
          await session._store._index.remove(id);
        } catch (_) {}
      });
    } finally {
      // Removal happened: erased runs in every case (a lease cancelled
      // after the delete must not leave the inverse for Recovery).
      if (removed) await RecordErasureHook.erased(id);
    }
  }

  @override
  Future<List<Cell>> queryCells({
    LifeDomain? domain,
    CellFamily? family,
    String? kind,
    DateTime? since,
    DateTime? until,
  }) => session._run(() async {
    final cells = await _repo.queryCells(
      domain: domain,
      family: family,
      kind: kind,
      since: since,
      until: until,
    );
    return cells.where(_visible).toList();
  });
  @override
  Future<List<Edge>> edgesOf(String cellId, {EdgeType? type}) =>
      session._run(() async {
        if (!_visible(await _repo.cellById(cellId))) return const <Edge>[];
        final edges = await _repo.edgesOf(cellId, type: type);
        final visible = <Edge>[];
        for (final edge in edges) {
          final other = edge.fromCellId == cellId
              ? edge.toCellId
              : edge.fromCellId;
          final cell = await _repo.cellById(other);
          if (cell == null || _visible(cell)) visible.add(edge);
        }
        return visible;
      });
  @override
  Future<List<Cell>> neighbors(String cellId, {int hops = 1, EdgeType? type}) =>
      session._run(() async {
        if (!_visible(await _repo.cellById(cellId))) return const <Cell>[];
        final cells = await _repo.neighbors(cellId, hops: hops, type: type);
        return cells.where(_visible).toList();
      });
}

final class _SessionIndex implements SemanticIndex {
  _SessionIndex(this.session);
  final BrainSession session;
  SemanticIndex get _index => session._store._index;

  @override
  Future<void> put(String cellId, List<double> vector) =>
      session._run(() => _index.put(cellId, vector));
  @override
  Future<void> remove(String cellId) =>
      session._run(() => _index.remove(cellId));
  @override
  Future<int> size() => session._run(_index.size);

  /// Hidden finance cells are removed from candidates; the index is asked
  /// for extra candidates so they do not consume the requested [k].
  @override
  Future<List<ScoredId>> nearest(List<double> query, {int k = 8}) =>
      session._run(() async {
        final repo = session._store._repository;
        final owner = session._financeOwnerRef;
        final candidates = await _index.nearest(query, k: k * 3 + 8);
        final visible = <ScoredId>[];
        for (final candidate in candidates) {
          final cell = await repo.cellById(candidate.id);
          if (cell != null && !BrainFinanceOwnership.visibleTo(cell, owner)) {
            continue;
          }
          visible.add(candidate);
          if (visible.length == k) break;
        }
        return visible;
      });
}
