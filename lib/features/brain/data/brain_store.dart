import 'package:lifeos/features/brain/domain/brain_review_batch.dart';
import 'dart:async';
import 'package:lifeos/core/storage/backup_lifecycle.dart';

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

final class BrainSession {
  BrainSession._(this._store, this._generation)
    : _accountRevision = BackupLifecycle.revision {
    repository = _SessionRepository(this);
    index = _SessionIndex(this);
  }

  final BrainStore _store;
  final int _generation;
  final int _accountRevision;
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
    implements BrainRepository, BrainReviewRepository {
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

  @override
  Future<void> upsertCell(Cell cell) =>
      session._run(() => _repo.upsertCell(cell));
  @override
  Future<void> upsertEdge(Edge edge) =>
      session._run(() => _repo.upsertEdge(edge));
  @override
  Future<Cell?> cellById(String id) => session._run(() => _repo.cellById(id));
  @override
  Future<int> cellCount() => session._run(_repo.cellCount);
  @override
  Future<void> removeCell(String id) =>
      session._run(() => _repo.removeCell(id));
  @override
  Future<List<Cell>> queryCells({
    LifeDomain? domain,
    CellFamily? family,
    String? kind,
    DateTime? since,
    DateTime? until,
  }) => session._run(
    () => _repo.queryCells(
      domain: domain,
      family: family,
      kind: kind,
      since: since,
      until: until,
    ),
  );
  @override
  Future<List<Edge>> edgesOf(String cellId, {EdgeType? type}) =>
      session._run(() => _repo.edgesOf(cellId, type: type));
  @override
  Future<List<Cell>> neighbors(String cellId, {int hops = 1, EdgeType? type}) =>
      session._run(() => _repo.neighbors(cellId, hops: hops, type: type));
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
  @override
  Future<List<ScoredId>> nearest(List<double> query, {int k = 8}) =>
      session._run(() => _index.nearest(query, k: k));
}
