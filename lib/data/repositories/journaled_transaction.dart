/// L2-039 — the gate of the main database: one SQLite transaction holds the
/// writer's change, its journal row and its outbox entry (contract
/// `requests/L2-038.md` sections 2, 4 and 5).
///
/// A cut anywhere inside leaves all of it or none of it: SQLite rolls the
/// transaction back, so neither the change nor the journal row exists. The
/// prior value and the value written are sealed in `inverse_enc` in the same
/// format as the Hive gate (one step, store `drift`), so the 30-day purge and
/// permanent erasure empty it the same way.
library;

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart'
    show noteErasureRow;
import 'package:lifeos/domain/write_gate/confirmed_entry_hook.dart';
import 'package:lifeos/domain/write_gate/inverse_cipher.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';
import 'package:lifeos/domain/write_gate/write_commit.dart';
import 'package:lifeos/domain/write_gate/write_gate.dart'
    show kJournalSchemaVersion;
import 'package:lifeos/domain/write_gate/write_lock.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// Points inside the transaction where a test can cut (throw).
enum TxStep {
  /// After the prior state was read under the lock.
  afterRead,

  /// After the writer's own change.
  afterApply,

  /// After the journal row.
  afterJournal,

  /// After the outbox entry (only with [TxWrite.enqueueSync]).
  afterOutbox,
}

/// Journal id of a gate write.
String txJournalId(String idempotencyKey) => 'j-$idempotencyKey';

/// Journal id of the undo of [journalId].
String undoJournalId(String journalId) => txJournalId('undo-$journalId');

class DriftJournaledWriter implements JournaledWriter {
  DriftJournaledWriter(
    this._db, {
    required Map<String, TxFamily> families,
    this.cipher,
    this.planned,
    DateTime Function()? clock,
    @visibleForTesting this.cutAt,
  }) : _families = Map.unmodifiable(families),
       _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final Map<String, TxFamily> _families;
  final DateTime Function() _clock;

  /// Seals the prior and the written state. Null: kept plain (tests).
  final InverseCipher? cipher;

  /// Executor of the journaled plans (Hive, brain): their rows undo through
  /// [undoPlanned]. Null: such a row answers `unknown`.
  final StoreExecutor? planned;

  /// Test hook: called at every [TxStep]; a throw cuts the transaction.
  final void Function(TxStep step)? cutAt;

  Set<TxFamily> get families => _families.values.toSet();

  Future<T> _locked<T>(Set<String> keys, Future<T> Function() body) {
    Future<T> locked() => writeGateLock.synchronized(keys, body);
    final hold = WriteGateBarrier.hold;
    return hold == null ? locked() : hold<T>(locked);
  }

  Future<WriteJournalRow?> _row(String journalId) => (_db.select(
    _db.writeJournals,
  )..where((t) => t.journalId.equals(journalId))).getSingleOrNull();

  @override
  Future<WriteResult> run(TxWrite w, Future<void> Function() apply) async {
    final result = await _run(w, apply);
    // After the transaction and its locks (L2-220a).
    ConfirmedEntryHook.afterDatabaseWrite(w, result);
    return result;
  }

  Future<WriteResult> _run(TxWrite w, Future<void> Function() apply) {
    final id = txJournalId(w.idempotencyKey);
    WriteResult rejected(String why) =>
        WriteResult(status: WriteStatus.rejected, journalId: id, error: why);
    if (w.ownerRef.isEmpty) return Future.value(rejected('sahip yok'));
    if (w.recordId.isEmpty) return Future.value(rejected('kimlik yok'));
    final family = _families[w.kind];
    if (family == null) return Future.value(rejected('tür kayıtlı değil'));
    return _locked(
      {
        recordEraseLockKey(w.recordId),
        'journal:$id',
        'rec:${StoreKind.drift.name}/${w.recordId}',
      },
      () async {
        final existing = await _row(id);
        if (existing != null) {
          if (existing.ownerRef != w.ownerRef) {
            return rejected('anahtar başka sahipte');
          }
          // An erased record's key is no duplicate: the record is gone.
          if (existing.recordId.isEmpty) {
            return rejected('anahtar silinmiş izde');
          }
          return existing.recordId == w.recordId
              ? WriteResult(
                  status: WriteStatus.applied,
                  journalId: id,
                  duplicate: true,
                )
              : rejected('anahtar başka kayıtta');
        }
        try {
          await _db.transaction(() async {
            final prior = await _read(family, w.ownerRef, w.recordId);
            if (_foreign(prior, w.ownerRef)) throw const _ForeignOwner();
            cutAt?.call(TxStep.afterRead);
            await apply();
            cutAt?.call(TxStep.afterApply);
            final written = await _read(family, w.ownerRef, w.recordId);
            // The change may not give the record to another owner, nor take
            // a named owner away.
            if (_foreign(written, w.ownerRef) ||
                (txOwnerOf(prior)?.isNotEmpty == true &&
                    written != null &&
                    txOwnerOf(written)?.isNotEmpty != true)) {
              throw const _ForeignOwner();
            }
            await _insertRow(
              journalId: id,
              w: w,
              prior: prior,
              written: written,
            );
            cutAt?.call(TxStep.afterJournal);
            if (w.enqueueSync) {
              await _enqueue(w.recordId, w.ownerRef, id);
              cutAt?.call(TxStep.afterOutbox);
            }
          });
        } on InverseKeyUnavailableException {
          return rejected('anahtar yok');
        } on _ForeignOwner {
          // Rolled back: the change of another owner's record left nothing.
          return rejected('kayıt başka sahipte');
        } catch (e) {
          // Rolled back: nothing of it exists. Only the type, never a value.
          return WriteResult(
            status: WriteStatus.failed,
            journalId: id,
            error: e.runtimeType.toString(),
          );
        }
        return WriteResult(status: WriteStatus.applied, journalId: id);
      },
    );
  }

  static Future<Map<String, Object?>?> _read(
    TxFamily family,
    String ownerRef,
    String recordId,
  ) => family is OwnedTxFamily
      ? family.readOf(ownerRef, recordId)
      : family.read(recordId);

  Future<void> _insertRow({
    required String journalId,
    required TxWrite w,
    required Map<String, Object?>? prior,
    required Map<String, Object?>? written,
    String? undoOf,
  }) async {
    var inverse = encodeInverse([
      {
        'stepNo': 1,
        'store': StoreKind.drift.name,
        'target': w.recordId,
        'prior': prior,
        'written': written,
      },
    ]);
    final c = cipher;
    if (c != null) {
      inverse = await c.seal(
        inverse,
        journalId: journalId,
        schemaVersion: kJournalSchemaVersion,
      );
    }
    final ts = _clock().toUtc().millisecondsSinceEpoch;
    await _db
        .into(_db.writeJournals)
        .insert(
          WriteJournalsCompanion.insert(
            journalId: journalId,
            ts: ts,
            source: w.source.name,
            origin: w.origin.name,
            kind: w.kind,
            op: w.op.name,
            recordId: w.recordId,
            occurredAt: w.occurredAt,
            status: JournalStatus.applied.name,
            stepCount: 1,
            schemaVersion: kJournalSchemaVersion,
            inverseEnc: inverse,
            ownerRef: Value(w.ownerRef),
            undoOf: Value(undoOf),
          ),
        );
    await noteErasureRow(_db, w.recordId, w.ownerRef, ts);
  }

  Future<void> _enqueue(String recordId, String ownerRef, String journalId) =>
      _db.customInsert(
        'INSERT INTO record_outbox '
        '(id, record_id, owner_ref, revision, journal_id, enqueued_at) '
        "SELECT ?2 || '|' || ?1 || '#' || r, ?1, ?2, r, ?3, ?4 FROM "
        '(SELECT COALESCE(MAX(revision), 0) + 1 AS r FROM record_outbox '
        'WHERE record_id = ?1 AND owner_ref = ?2)',
        variables: [
          Variable.withString(recordId),
          Variable.withString(ownerRef),
          Variable.withString(journalId),
          Variable.withInt(_clock().toUtc().millisecondsSinceEpoch),
        ],
        updates: {_db.recordOutbox},
      );

  @override
  Future<UndoResult> undo(String journalId, {required String ownerRef}) async {
    final first = await _row(journalId);
    if (first == null) return const UndoResult(UndoStatus.unknown);
    if (!_families.containsKey(first.kind)) {
      // Not a family of the main database: a Hive or brain plan.
      final ex = planned;
      return ex == null
          ? const UndoResult(UndoStatus.unknown)
          : undoPlanned(
              ex,
              journalId,
              ownerRef: ownerRef,
              nowMs: _clock().toUtc().millisecondsSinceEpoch,
            );
    }
    return _locked(
      {
        recordEraseLockKey(first.recordId),
        'journal:$journalId',
        'rec:${StoreKind.drift.name}/${first.recordId}',
      },
      () async {
        // Read again under the lock: an erasure may have emptied it.
        final row = await _row(journalId);
        if (row == null) return const UndoResult(UndoStatus.unknown);
        if (row.ownerRef.isEmpty || row.ownerRef != ownerRef) {
          return const UndoResult(UndoStatus.foreignOwner);
        }
        final undoId = undoJournalId(journalId);
        if (await _row(undoId) != null) {
          return UndoResult(UndoStatus.duplicate, journalId: undoId);
        }
        if (row.status != JournalStatus.applied.name) {
          return const UndoResult(UndoStatus.unknown);
        }
        if (row.inverseEnc.isEmpty || row.recordId.isEmpty) {
          return const UndoResult(UndoStatus.expired);
        }
        final family = _families[row.kind];
        if (family == null) return const UndoResult(UndoStatus.unknown);
        final Map<String, Object?>? prior;
        final Map<String, Object?>? written;
        try {
          var bytes = row.inverseEnc;
          final c = cipher;
          if (c != null) {
            bytes = await c.open(
              bytes,
              journalId: journalId,
              schemaVersion: row.schemaVersion,
            );
          }
          final step = decodeInverse(bytes).single;
          if (step['store'] != StoreKind.drift.name) {
            return const UndoResult(UndoStatus.unknown);
          }
          prior = _map(step['prior']);
          written = _map(step['written']);
        } on Object {
          return const UndoResult(UndoStatus.failed);
        }
        // Only the queue entry of this owner's write (owner checked above).
        final hadOutbox = await _db
            .customSelect(
              'SELECT 1 FROM record_outbox WHERE journal_id = ? '
              'AND owner_ref = ? LIMIT 1',
              variables: [
                Variable.withString(journalId),
                Variable.withString(row.ownerRef),
              ],
              readsFrom: {_db.recordOutbox},
            )
            .get();
        var status = UndoStatus.undone;
        try {
          await _db.transaction(() async {
            final now = await _read(family, row.ownerRef, row.recordId);
            if (_foreign(now, row.ownerRef) || _foreign(prior, row.ownerRef)) {
              status = UndoStatus.foreignOwner;
              return;
            }
            if (!_same(now, written)) {
              if (!_same(now, prior)) {
                status = UndoStatus.interfered;
                return;
              }
            } else {
              await (family is OwnedTxFamily
                  ? family.restoreOf(row.ownerRef, row.recordId, prior)
                  : family.restore(row.recordId, prior));
            }
            final op = WriteOp.values.byName(row.op);
            await _insertRow(
              journalId: undoId,
              w: TxWrite(
                kind: row.kind,
                op: op == WriteOp.create
                    ? WriteOp.delete
                    : op == WriteOp.delete
                    ? WriteOp.create
                    : WriteOp.update,
                recordId: row.recordId,
                ownerRef: row.ownerRef,
                source: WriteSource.values.byName(row.source),
                origin: WriteOrigin.values.byName(row.origin),
                occurredAt: _clock().toUtc().millisecondsSinceEpoch,
                idempotencyKey: 'undo-$journalId',
              ),
              prior: written,
              written: prior,
              undoOf: journalId,
            );
            if (hadOutbox.isNotEmpty) {
              await _enqueue(row.recordId, row.ownerRef, undoId);
            }
          });
        } on Object {
          return const UndoResult(UndoStatus.failed);
        }
        return status == UndoStatus.undone
            ? UndoResult(UndoStatus.undone, journalId: undoId)
            : UndoResult(status);
      },
    );
  }

  /// [state] names an owner that is not [ownerRef] (`''` is the family's
  /// rule, see [TxFamily.read]).
  static bool _foreign(Map<String, Object?>? state, String ownerRef) {
    final o = txOwnerOf(state);
    return o != null && o.isNotEmpty && o != ownerRef;
  }

  /// Same JSON value (maps by key, lists by order).
  static bool _same(Object? a, Object? b) {
    if (a is Map && b is Map) {
      return a.length == b.length &&
          a.keys.every((k) => b.containsKey(k) && _same(a[k], b[k]));
    }
    if (a is List && b is List) {
      if (a.length != b.length) return false;
      for (var i = 0; i < a.length; i++) {
        if (!_same(a[i], b[i])) return false;
      }
      return true;
    }
    if (a is num && b is num) return a == b;
    return a == b;
  }

  static Map<String, Object?>? _map(Object? v) =>
      v == null ? null : Map<String, Object?>.from(v as Map);
}

/// Thrown inside the transaction when a record names another owner.
class _ForeignOwner implements Exception {
  const _ForeignOwner();
}
