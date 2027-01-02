import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/features/brain/domain/brain_review_batch.dart';

import 'dart:async';
import 'dart:convert';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/domain/capture/surface_key.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/finance/domain/finance_owner_guard.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';

import 'package:lifeos/features/brain/data/brain_id_scope.dart';
import 'package:lifeos/features/brain/data/brain_owner_move.dart';
import 'package:lifeos/features/brain/data/brain_owner_view.dart';
import 'package:lifeos/features/brain/data/brain_session_writes.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/data/repositories/write/brain_rows.dart';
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
    String? Function(String sessionOwnerRef)? legacyClaimant,
    bool Function(String ownerRef)? deletesUnclaimed,
  }) {
    // L2-044: the gate's brain executor writes this database from now on.
    if (repository is DriftBrainRepository) {
      BrainRows.bind(repository.database);
    }
    final store = BrainStore._(
      repository,
      index,
      erase,
      legacyClaimant,
      deletesUnclaimed,
    );
    // L2-156: the store a source write of a mood reaches (its own session).
    if (repository is DriftBrainRepository) bound = store;
    return store;
  }

  /// The open store of the brain database; null when none is open.
  static BrainStore? bound;

  /// Opens the store of the brain database when none is open yet (bound at
  /// start); it does nothing while the data is being erased.
  static void Function()? opener;

  /// [bound], opened first when nothing has read it since the start.
  static BrainStore? get current {
    if (bound == null) opener?.call();
    return bound;
  }

  BrainStore._(
    this._repository,
    this._index,
    this._erase,
    this._legacyClaimant,
    this._deletesUnclaimed,
  );

  factory BrainStore.memory({
    InMemoryBrainRepository? repository,
    InMemorySemanticIndex? index,
    String? Function(String sessionOwnerRef)? legacyClaimant,
    bool Function(String ownerRef)? deletesUnclaimed,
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
      // An in-memory store holds no pre-stamping data, so there is nothing
      // to hide: by default the asking session owns its unstamped cells. The
      // persistent constructor above stays fail-closed (null: all hidden).
      legacyClaimant: legacyClaimant ?? (owner) => owner,
      deletesUnclaimed: deletesUnclaimed,
    );
  }

  static BrainPhysicalLookup lookupOf(BrainRepository repository) =>
      repository is BrainPhysicalLookup
      ? repository as BrainPhysicalLookup
      : throw UnsupportedError('Owner-scoped brain ids unavailable');

  final BrainRepository _repository;
  final SemanticIndex _index;
  final Future<void> Function() _erase;

  /// Owner ref that may see cells written before per-account stamping
  /// (null: they stay hidden from every session). See [BrainCellOwnership].
  final String? Function(String sessionOwnerRef)? _legacyClaimant;

  /// True when erasing this owner must also erase the unclaimed old cells.
  final bool Function(String ownerRef)? _deletesUnclaimed;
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

  Future<void>? _writeTail;

  /// Owner check and write are one step: two sessions may not both find an id
  /// free and then write it. [action] must not call back into a session.
  Future<T> _serial<T>(Future<T> Function() action) async {
    final before = _writeTail;
    final done = Completer<void>();
    final mine = _writeTail = done.future;
    try {
      if (before != null) await before;
      return await action();
    } finally {
      if (identical(_writeTail, mine)) _writeTail = null;
      done.complete();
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
  Future<int> purgeFinanceOwner(String ownerRef) => _purge(
    ownerRef,
    (cell) =>
        BrainFinanceOwnership.isFinanceCell(cell) &&
        cell.data[BrainFinanceOwnership.financeOwnerKey] == ownerRef,
  );

  /// YENI-78 account erasure: removes EVERY cell of [ownerRef] (finance and
  /// the rest, plus legacy unstamped cells this owner claimed), with edges
  /// and vectors. Other owners' cells are untouched.
  ///
  /// With the store's `deletesUnclaimed` rule: the device's first owner is leaving while the legacy
  /// decision was "nobody": the unclaimed old cells go too (nobody else can
  /// ever see them). Rows are matched by stamp, whatever form their id has.
  ///
  /// The guest's erase leaves a cell whose owner cannot be told ([namesOnly]):
  /// it may be an account's, and the next erase has to find it again.
  Future<int> purgeOwner(String ownerRef) async {
    final guest = ownerRef == FinanceOwnerRefs.guest;
    final unread = guest ? await _unreadCells() : const <String>{};
    final claimant = _legacyClaimant?.call(ownerRef);
    final includeUnclaimed = _deletesUnclaimed?.call(ownerRef) ?? false;
    return _purge(
      ownerRef,
      (cell) =>
          (!guest || !unread.contains(cell.id) && _names(cell, ownerRef)) &&
          (BrainCellOwnership.stampOf(cell) == ownerRef ||
              (BrainCellOwnership.isLegacyClaimable(cell) &&
                  (claimant == ownerRef || includeUnclaimed))),
      // Edges of this owner that never got their cells.
      after: () => lookupOf(
        _repository,
      ).removeEdgesWithPrefix(BrainIdScope.prefixOf(ownerRef)),
    );
  }

  /// Removes the finance cells no owner was ever stamped on, with their edges
  /// and vectors. For the erase of [ownerRef] when nobody else ever used the
  /// phone; a cell whose id or data names an owner stays.
  Future<int> purgeUnownedFinance(String ownerRef) => _purge(
    ownerRef,
    (cell) =>
        BrainFinanceOwnership.isFinanceCell(cell) &&
        !cell.data.containsKey(BrainFinanceOwnership.financeOwnerKey) &&
        !cell.data.containsKey(BrainCellOwnership.ownerKey) &&
        !BrainIdScope.looksScoped(cell.id),
  );

  /// Is any stored cell stamped with an owner other than [ownerRef]?
  /// Unstamped legacy cells have no owner and do not count.
  Future<bool> hasOtherOwners(String ownerRef) async =>
      (await _repository.queryCells()).any((cell) {
        final stamp = BrainCellOwnership.stampOf(cell);
        return stamp != null && stamp != ownerRef;
      });

  /// Is every stored cell one of [ownerRef] or one no owner was ever noted
  /// on? A note in an unknown form, or data that does not read, is neither.
  Future<bool> namesOnly(String ownerRef) async =>
      (await _unreadCells()).isEmpty &&
      (await _repository.queryCells()).every((c) => _names(c, ownerRef));

  Future<Set<String>> _unreadCells() async => switch (_repository) {
    final DriftBrainRepository stored => await stored.unreadCells(),
    _ => const {},
  };

  static bool _names(Cell cell, String ownerRef) =>
      [
        for (final key in const [
          BrainFinanceOwnership.financeOwnerKey,
          BrainCellOwnership.ownerKey,
        ])
          if (cell.data.containsKey(key)) cell.data[key],
      ].every((note) => note == ownerRef) &&
      (!BrainIdScope.looksScoped(cell.id) ||
          BrainIdScope.isScopedFor(ownerRef, cell.id));

  /// The capture keys the cells of [ownerRef] carry (a mood, also one it
  /// replaced; caffeine, workout, steps): which told sentences became a
  /// record of that owner. Not bound to a session, like the erase that asks.
  Future<Set<String>> captureKeysOf(String ownerRef) async => {
    for (final cell in await _repository.queryCells())
      if (BrainCellOwnership.stampOf(cell) == ownerRef)
        ...surfaceKeysIn(jsonEncode(cell.data)),
  };

  /// Those of [logicalIds] that are a cell or a relation of [ownerRef] now.
  Future<Set<String>> heldBy(String ownerRef, Set<String> logicalIds) async {
    final claimant = _legacyClaimant?.call(ownerRef);
    final lookup = lookupOf(_repository);
    Future<bool> holds(String id) async {
      final cell = await _repository.cellById(id);
      return cell != null &&
          BrainCellOwnership.visibleTo(cell, ownerRef, claimant);
    }

    Future<bool> endsAtOwn(String id) async =>
        BrainIdScope.isScopedFor(ownerRef, id) || await holds(id);
    final held = <String>{};
    for (final id in logicalIds) {
      final scoped = BrainIdScope.scoped(ownerRef, id);
      final plain = await lookup.edgeById(id);
      if (await holds(scoped) ||
          await holds(id) ||
          await lookup.edgeById(scoped) != null ||
          plain != null &&
              await endsAtOwn(plain.fromCellId) &&
              await endsAtOwn(plain.toCellId)) {
        held.add(id);
      }
    }
    return held;
  }

  /// Moves every non-finance cell of [from] with its relations and vectors to
  /// [to], in one storage step ([planBrainOwnerMove] holds the rules). Like a
  /// purge it is not bound to a session, and an erase drains it. Repeating it
  /// finds nothing left to move.
  ///
  /// [pendingErase]: cells an unfinished erase of [from] still removes; they
  /// are deleted here instead of moved. [eligible]: false leaves a cell alone.
  Future<BrainOwnerMovePlan> moveOwner({
    required String from,
    required String to,
    BrainPendingErase? pendingErase,
    bool Function(Cell cell)? eligible,
  }) => _exclusive(from, to, () async {
    if (_repository case final BrainOwnerMoveStorage storage) {
      final planner = _planner(from, to, pendingErase, eligible);
      if (pendingErase != null) {
        final plan = planner(await _repository.queryCells(), const []);
        // One joined with the day of [to] goes on there and keeps its copy.
        final goOn = {for (final c in plan.cells.values) c.id};
        await RecordErasureHook.erasing([
          for (final id in plan.erasedCells.values)
            if (!goOn.contains(BrainIdScope.scoped(to, id))) id,
        ], ownerRef: from);
      }
      final done = await storage.applyOwnerMove(
        planner,
        onApplied: (plan) {
          if (_index case final InMemorySemanticIndex index) {
            index.applyOwnerMove({
              for (final e in plan.cells.entries) e.key: e.value.id,
            }, plan.erasedCells.keys);
          }
        },
      );
      for (final logicalId in done.erasedCells.values) {
        // L2-039: the erased cells were the moved-from owner's (`from` is
        // an owner key).
        // One joined with the day of [to] was not erased: it went on there.
        final target = BrainIdScope.scoped(to, logicalId);
        await RecordErasureHook.erased(
          logicalId,
          ownerRef: from,
          keepCopy: done.cells.values.any((c) => c.id == target),
        );
      }
      return done;
    }
    throw UnsupportedError('Atomic owner move unavailable');
  });

  /// The cells [moveOwner] would move now; changes nothing.
  Future<BrainOwnerMovePlan> previewOwnerMove({
    required String from,
    required String to,
    BrainPendingErase? pendingErase,
  }) => _exclusive(
    from,
    to,
    // Edges do not decide which cells move.
    () async => _planner(from, to, pendingErase, null)(
      await _repository.queryCells(),
      const [],
    ),
  );

  /// Is there a non-finance cell no owner was ever stamped on?
  Future<bool> hasUnstampedCells() async => (await _repository.queryCells())
      .any(BrainCellOwnership.isLegacyClaimable);

  BrainOwnerMovePlan Function(List<Cell>, List<Edge>) _planner(
    String from,
    String to,
    BrainPendingErase? pendingErase,
    bool Function(Cell cell)? eligible,
  ) {
    final claimant = _legacyClaimant?.call(from);
    return (cells, edges) => planBrainOwnerMove(
      cells: cells,
      edges: edges,
      from: from,
      to: to,
      legacyClaimant: claimant,
      pendingErase: pendingErase,
      eligible: eligible,
    );
  }

  Future<T> _exclusive<T>(
    String from,
    String to,
    Future<T> Function() action,
  ) async {
    if (_disposed || _resetting) throw const BrainOperationCancelled();
    if (from.isEmpty || to.isEmpty || from == to) {
      throw ArgumentError('Two different owners are needed');
    }
    final finished = Completer<void>();
    _active.add(finished);
    try {
      return await _serial(action);
    } finally {
      _active.remove(finished);
      finished.complete();
    }
  }

  Future<int> _purge(
    String ownerRef,
    bool Function(Cell) owned, {
    Future<void> Function()? after,
  }) async {
    if (_disposed) throw const BrainOperationCancelled();
    if (ownerRef.isEmpty) throw ArgumentError.value(ownerRef, 'ownerRef');
    final finished = Completer<void>();
    _active.add(finished);
    try {
      return await _serial(() async {
        var removed = 0;
        for (final cell in await _repository.queryCells()) {
          if (owned(cell)) {
            await _repository.removeCell(cell.id);
            await _index.remove(cell.id);
            removed++;
          }
        }
        await after?.call();
        await _purgeOrphanVectors();
        return removed;
      });
    } finally {
      _active.remove(finished);
      finished.complete();
    }
  }

  /// Vectors whose cell row no longer exists belong to nobody and can be shown
  /// to nobody; every account erasure sweeps them. A vector whose cell exists
  /// (any owner, or the unclaimed archive) is never touched here.
  Future<void> _purgeOrphanVectors() async {
    if (_index case final EnumerableSemanticIndex index) {
      await _sweepOrphans(index);
    }
  }

  Future<void> _sweepOrphans(EnumerableSemanticIndex index) async {
    for (final id in await index.vectorIds()) {
      if (await _repository.cellById(id) == null) await _index.remove(id);
    }
  }

  void dispose() {
    _disposed = true;
    _generation++;
    // A disposed store refuses every session: the next asker opens a new one.
    if (identical(bound, this)) bound = null;
  }

  /// Disposal revokes synchronously; a database owner also awaits real IO before
  /// closing/unlinking. It must not wait for an unrelated AI response.
  Future<void> close() async {
    dispose();
    if (_repository case final DriftBrainRepository r) {
      BrainRows.unbind(r.database);
    }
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

/// YENI-78 generalisation of the finance rule to every cell. A cell written
/// through a session carries its owner ref in its payload (`ownerRef`;
/// finance cells keep `financeOwnerRef`). A session sees only cells stamped
/// with its own ref. A non-finance cell with no stamp predates this change:
/// it is visible only to the single owner the device-level legacy claim names
/// (see `BrainLegacyClaim`); unstamped finance cells stay hidden as before.
abstract final class BrainCellOwnership {
  static const ownerKey = 'ownerRef';

  /// The owner stamped on [cell], or null when it carries none.
  static String? stampOf(Cell cell) {
    final value =
        cell.data[BrainFinanceOwnership.financeOwnerKey] ?? cell.data[ownerKey];
    return value is String ? value : null;
  }

  static bool isLegacyClaimable(Cell cell) =>
      stampOf(cell) == null && !BrainFinanceOwnership.isFinanceCell(cell);

  static bool visibleTo(Cell cell, String ownerRef, String? legacyClaimant) {
    if (BrainFinanceOwnership.isFinanceCell(cell)) {
      return BrainFinanceOwnership.visibleTo(cell, ownerRef);
    }
    final stamp = stampOf(cell);
    return stamp == null ? legacyClaimant == ownerRef : stamp == ownerRef;
  }
}

/// [BrainSession.upsertCellKeyed] wrote nothing: its builder refused.
const kCellKeyedRefused = 'refused';

final class BrainSession {
  BrainSession._(this._store, this._generation)
    : _accountRevision = BackupLifecycle.revision,
      _scope = ScopeService.currentScope(),
      _financeOwnerRef = FinanceOwnerRefs.forScope(
        ScopeService.currentScope(),
      ) {
    repository = _SessionRepository(this);
    index = _SessionIndex(this);
  }

  final BrainStore _store;
  final int _generation;
  final int _accountRevision;
  final String _scope;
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

  /// The owner every write of this session is stamped with.
  String get ownerRef => _financeOwnerRef;

  /// L2-173: a health cell brings a value the person gave (a goal is none).
  void _checkHealth(Iterable<Cell> cells) {
    if (cells.any(
      (c) => c.domain == LifeDomain.health && c.family != CellFamily.goal,
    )) {
      HealthValueConsent.check(_scope);
    }
  }

  /// L2-156 — the cell [logicalId] as ONE journaled write under
  /// [idempotencyKey]: a repeated key answers duplicate, never a second
  /// write. [build] gets the cell stored now (null: none) inside the store's
  /// one-write-at-a-time step and gives the cell to write, or null to write
  /// nothing (answered `rejected` with [kCellKeyedRefused]). Null when the
  /// gate is not bound to this store's database.
  ///
  /// The record's lock is taken BEFORE the turn to write, as every other
  /// writer of a day's cell does (the mood screen, the eraser): the other way
  /// round two writers of one record could wait for each other for ever.
  Future<WriteResult?> upsertCellKeyed(
    String logicalId,
    Cell? Function(Cell? current) build, {
    required String idempotencyKey,
    WriteSource source = WriteSource.ui,
  }) => _writeHolding(logicalId, () async {
    final view = _view();
    final now = await view.current(logicalId);
    final cell = build(now == null ? null : view.toLogical(now));
    if (cell == null) {
      return const WriteResult(
        status: WriteStatus.rejected,
        error: kCellKeyedRefused,
      );
    }
    _checkHealth([cell]);
    return _putKeyed(view, logicalId, cell, idempotencyKey, source);
  });

  /// [cell] as the record [logicalId]; the caller holds the turn to write.
  Future<WriteResult?> _putKeyed(
    BrainOwnerView view,
    String logicalId,
    Cell cell,
    String idempotencyKey,
    WriteSource source,
  ) async {
    final slot = await view.cellSlot(logicalId);
    await _dropStaleVector(view, slot);
    return BrainSessionWrites.cellKeyed(
      _store._repository,
      logicalId: logicalId,
      ownerRef: _financeOwnerRef,
      stored: cell
          .withId(slot)
          .copyWith(
            data: {...cell.data, BrainCellOwnership.ownerKey: _financeOwnerRef},
          ),
      idempotencyKey: idempotencyKey,
      source: source,
    );
  }

  /// L2-156 — takes the cell [logicalId] out as ONE journaled write under
  /// [idempotencyKey], which an undo puts back whole. [decide] sees the cell
  /// stored now and answers whether it may go (`rejected` with
  /// [kCellKeyedRefused] otherwise) and which cell stands in its place (null:
  /// none, the cell is deleted). Null when the gate is not bound.
  Future<WriteResult?> removeCellKeyed(
    String logicalId,
    ({bool allowed, Cell? before}) Function(Cell current) decide, {
    required String idempotencyKey,
    WriteSource source = WriteSource.ui,
  }) => _writeHolding(logicalId, () async {
    final view = _view();
    final now = await view.current(logicalId);
    if (now != null) {
      final (:allowed, :before) = decide(view.toLogical(now));
      if (!allowed) {
        return const WriteResult(
          status: WriteStatus.rejected,
          error: kCellKeyedRefused,
        );
      }
      if (before != null) {
        return _putKeyed(view, logicalId, before, idempotencyKey, source);
      }
    }
    return BrainSessionWrites.deleteCellKeyed(
      _store._repository,
      logicalId: logicalId,
      ownerRef: _financeOwnerRef,
      ids: [for (final c in await view.forms(logicalId)) c.id],
      idempotencyKey: idempotencyKey,
      source: source,
    );
  });

  BrainOwnerView _view() => BrainOwnerView(
    _store._repository,
    _financeOwnerRef,
    _store._legacyClaimant?.call(_financeOwnerRef),
    checkCurrent,
  );

  /// A slot without a cell row may still hold a vector whose own removal
  /// failed: it is nobody's and must not become the new cell's vector.
  Future<void> _dropStaleVector(BrainOwnerView view, String slot) async {
    if (await view.row(slot) != null) return;
    try {
      await _store._index.remove(slot);
    } catch (_) {}
    checkCurrent();
  }

  /// [_write] inside the lock of the record [logicalId]; the gate's commit
  /// takes the same lock again without waiting (its own call chain).
  Future<T> _writeHolding<T>(String logicalId, Future<T> Function() action) =>
      RecordErasureHook.guard<T>([logicalId], () => _write(action));

  /// Like [_run], one write at a time across all sessions of the store.
  Future<T> _write<T>(Future<T> Function() action) => _run(
    () => _store._serial(() {
      checkCurrent();
      return action();
    }),
  );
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
  }) => session._write(() async {
    session._checkHealth(batch.cells);
    final view = session._view();
    final stored = await view.toPhysical(_stamped(batch));
    for (final slot in stored.ids) {
      await session._dropStaleVector(view, slot);
    }
    await _reviews.insertReview(
      stored,
      checkCurrent: () {
        session.checkCurrent();
        checkCurrent?.call();
      },
    );
  });
  @override
  Future<void> undoReview(
    BrainReviewBatch batch, {
    void Function()? checkCurrent,
  }) => session._write(() async {
    final stored = await session._view().toPhysical(_stamped(batch));
    await _reviews.undoReview(
      stored,
      checkCurrent: () {
        session.checkCurrent();
        checkCurrent?.call();
      },
    );
  });

  String get _owner => session._financeOwnerRef;

  /// Reviewed batches hold new cells: they are stamped like any other write,
  /// on insert and on undo alike so the undo snapshot still matches storage.
  BrainReviewBatch _stamped(BrainReviewBatch batch) => BrainReviewBatch(
    cells: [
      for (final c in batch.cells)
        c.copyWith(
          data: {
            ...c.data,
            BrainFinanceOwnership.isFinanceCell(c)
                    ? BrainFinanceOwnership.financeOwnerKey
                    : BrainCellOwnership.ownerKey:
                _owner,
          },
        ),
    ],
    edges: batch.edges,
    vectors: batch.vectors,
  );

  @override
  Future<void> upsertCell(Cell cell) => session._write(() async {
    session._checkHealth([cell]);
    final finance = BrainFinanceOwnership.isFinanceCell(cell);
    final key = finance
        ? BrainFinanceOwnership.financeOwnerKey
        : BrainCellOwnership.ownerKey;
    final stamp = cell.data[key];
    if (stamp != null && stamp != _owner) {
      throw const FinanceOwnerMutationDenied();
    }
    // Ids are device-wide primary keys: the slot is never one whose row this
    // session cannot see (another owner's, or an unclaimed old one).
    final view = session._view();
    final slot = await view.cellSlot(cell.id, denyForeign: finance);
    await session._dropStaleVector(view, slot);
    return BrainSessionWrites.cell(
      _repo,
      logicalId: cell.id,
      ownerRef: _owner,
      stored: cell.withId(slot).copyWith(data: {...cell.data, key: _owner}),
    );
  });
  @override
  Future<void> upsertEdge(Edge edge) => session._write(() async {
    final view = session._view();
    // An edge may only touch cells this session can see: an id that names
    // only a hidden cell is refused.
    for (final id in [edge.fromCellId, edge.toCellId]) {
      if (await view.current(id) == null && await view.row(id) != null) {
        throw const FinanceOwnerMutationDenied();
      }
    }
    return BrainSessionWrites.edge(
      _repo,
      logicalId: edge.id,
      ownerRef: _owner,
      stored: edge.withIds(
        id: await view.edgeSlot(edge.id),
        fromCellId: await view.endpoint(edge.fromCellId),
        toCellId: await view.endpoint(edge.toCellId),
      ),
    );
  });
  @override
  Future<Cell?> cellById(String id) => session._run(() async {
    final view = session._view();
    final cell = await view.current(id);
    return cell == null ? null : view.toLogical(cell);
  });
  @override
  Future<int> cellCount() => session._run(() async {
    final cells = await _repo.queryCells();
    return (await session._view().visible(cells)).length;
  });
  @override
  Future<void> removeCell(String id) =>
      // LIFE-099c2b5: guard is OUTSIDE the session lease (a lock holder that
      // resets the brain drains leases: waiting inside would deadlock). A
      // caller that ALREADY holds the erase lock for this id (the capture
      // eraser's mood branch) may use [removeCellLocked]; the lock is
      // re-entrant for its own call chain, so this one would not wait either.
      RecordErasureHook.guard<void>([id], () => _removeUnguarded(id));

  @override
  Future<void> removeCellLocked(String id) => _removeUnguarded(id);

  Future<void> _removeUnguarded(String id) async {
    var removed = false;
    final edges = <String>{};
    try {
      await session._write(() async {
        // Missing, unclaimed and foreign cells: the same no-op. An old row
        // shadowed by the current one goes too, or it would reappear.
        for (final cell in await session._view().forms(id)) {
          // Its relations go with it: their journal rows are emptied too.
          for (final e in await _repo.edgesOf(cell.id)) {
            edges.add(BrainIdScope.logical(_owner, e.id));
          }
          await RecordErasureHook.erasing([id, ...edges], ownerRef: _owner);
          await _repo.removeCell(cell.id);
          removed = true;
          // Same lease as the delete: the vector is derived from this
          // cell, so it goes even if the lease is cancelled right after
          // (raw store index: no session check, id-scoped, idempotent).
          try {
            await session._store._index.remove(cell.id);
          } catch (_) {}
        }
      });
    } finally {
      // Removal happened: erased runs in every case (a lease cancelled
      // after the delete must not leave the inverse for Recovery). Hook and
      // record lock both use the logical id: it is the one callers lock.
      // The owner is the session's (L2-039 g'): never the scope active now.
      if (removed) {
        await RecordErasureHook.erased(id, ownerRef: _owner);
        for (final e in edges) {
          await RecordErasureHook.erased(e, ownerRef: _owner);
        }
      }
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
    final view = session._view();
    return (await view.visible(cells)).map(view.toLogical).toList();
  });
  @override
  Future<List<Edge>> edgesOf(String cellId, {EdgeType? type}) =>
      session._run(() => session._view().edgesOf(cellId, type: type));
  @override
  Future<List<Cell>> neighbors(String cellId, {int hops = 1, EdgeType? type}) =>
      session._run(
        () => session._view().neighbors(cellId, hops: hops, type: type),
      );
}

/// A [SemanticIndex] that can list the cell ids it holds vectors for
/// (needed for owner-scoped counting and orphan cleanup).
abstract interface class EnumerableSemanticIndex {
  Future<List<String>> vectorIds();
}

final class _SessionIndex implements SemanticIndex {
  _SessionIndex(this.session);
  final BrainSession session;
  SemanticIndex get _index => session._store._index;

  /// Only a cell this session sees may get a vector; the cell row is always
  /// written before its vector, so the owner's own flow is unchanged.
  @override
  Future<void> put(String cellId, List<double> vector) =>
      session._write(() async {
        final cell = await session._view().current(cellId);
        if (cell == null) return;
        await BrainSessionWrites.vector(
          _index,
          logicalId: cellId,
          ownerRef: session._financeOwnerRef,
          physicalId: cell.id,
          vector: vector,
        );
      });

  /// A vector of a cell another account owns is left alone. A vector with no
  /// cell row is an orphan (nobody's) and may be dropped.
  @override
  Future<void> remove(String cellId) => session._write(() async {
    final view = session._view();
    for (final slot in {
      view.scoped(cellId),
      if (!BrainIdScope.looksScoped(cellId)) cellId,
    }) {
      final cell = await view.row(slot);
      if (cell == null || view.sees(cell)) await _index.remove(slot);
    }
  });

  @override
  Future<int> size() => session._run(() async {
    if (_index case final EnumerableSemanticIndex ids) return _countSeen(ids);
    return 0;
  });

  Future<int> _countSeen(EnumerableSemanticIndex index) async {
    final view = session._view();
    final rows = <Cell>[];
    for (final id in await index.vectorIds()) {
      if (await view.row(id) case final cell?) rows.add(cell);
    }
    return (await view.visible(rows)).length;
  }

  /// Hidden finance cells are removed from candidates; the index is asked
  /// for extra candidates so they do not consume the requested [k].
  @override
  Future<List<ScoredId>> nearest(List<double> query, {int k = 8}) =>
      session._run(() async {
        final view = session._view();
        // The raw index knows no owner, so its top candidates may all belong
        // to other accounts (or be orphans). Widen the request until [k]
        // visible results are found or the index has no more candidates:
        // another account's vectors must neither hide this session's results
        // nor show through the number of results returned.
        var want = k * 3 + 8;
        while (true) {
          final candidates = await _index.nearest(query, k: want);
          final rows = <Cell>[];
          for (final candidate in candidates) {
            if (await view.row(candidate.id) case final cell?) rows.add(cell);
          }
          final seen = {for (final cell in await view.visible(rows)) cell.id};
          final visible = [
            for (final candidate in candidates)
              if (seen.contains(candidate.id))
                ScoredId(
                  BrainIdScope.logical(view.owner, candidate.id),
                  candidate.score,
                ),
          ].take(k).toList();
          if (visible.length == k || candidates.length < want) return visible;
          want *= 2;
        }
      });
}
