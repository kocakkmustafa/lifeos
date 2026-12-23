/// L2-043 — the import run keyed by the content of its file
/// (`requests/L2-151.md` section 10 point 6 and section 11; names agreed
/// with L2-151): [FinanceImportRunWriter] over the main database.
///
/// One gate write per run (kind [FinanceImportRuns.kind], record
/// [FinanceImportRuns.runId], key [FinanceImportRuns.runKey]): every row the
/// owner does not hold yet is inserted for that owner in one transaction with
/// one journal row, or nothing is. The same file again is `duplicate`; a
/// newer file writes only its new rows; a run whose rows are all held leaves
/// no journal row.
library;

import 'package:drift/drift.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/mappers/finance/finance_mappers.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart'
    show txJournalId;
import 'package:lifeos/data/repositories/write/finance_gate_write.dart';
import 'package:lifeos/domain/repositories/write/finance_write_repository.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// The active finance owner, taken once: its key and a check that throws
/// when the account changed since (the finance owner scope of the app).
typedef FinanceOwnerCapture = ({String ref, void Function() check}) Function();

final class FinanceImportRunStore implements FinanceImportRunWriter {
  FinanceImportRunStore(this._db, this._capture);
  final AppDatabase _db;
  final FinanceOwnerCapture _capture;

  @override
  Future<ImportRunResult> recordImportRun(
    String ownerRef, {
    required String batchId,
    required List<ImportRunRow> rows,
  }) async {
    final owner = _ownerOf(ownerRef);
    if (!FinanceImportRuns.validKey(batchId)) {
      throw ArgumentError.value(batchId, 'batchId');
    }
    final seen = <String>{};
    for (final r in rows) {
      if (!FinanceImportRuns.validKey(r.rowId) || !seen.add(r.rowId)) {
        throw ArgumentError.value(r.rowId, 'rowId');
      }
      final t = r.transaction;
      if (!t.amount.isFinite || t.deletedAt != null) {
        throw const FinanceTransactionConflict();
      }
    }
    // Rows of this file the owner holds now, and this run's earlier writes.
    final heldBefore = await _held(owner.ref, seen);
    owner.check();
    final prior = await _priorWrites(owner.ref, batchId);
    owner.check();
    if (heldBefore.length == seen.length) {
      // Nothing of the file is missing: the same file again, or a file whose
      // rows earlier runs hold. Nothing is written, no journal row.
      return ImportRunResult(
        journalId: prior.lastApplied,
        duplicate: prior.count > 0,
        writtenRowIds: const [],
        heldRowIds: [for (final r in rows) r.rowId],
      );
    }
    // Rows are missing although this file was recorded before (its run, or
    // the earlier run that held some of its rows, was taken back): a new
    // generation of the run writes them. A retry after a cut finds no new
    // journal row, so it takes the same key and stays idempotent.
    final base = FinanceImportRuns.runKey(owner.ref, batchId);
    final key = prior.count == 0 ? base : '$base#${prior.count}';
    final gate = JournaledWriters.current;
    List<String> held = const [];
    List<String>? written;
    try {
      written = await financeGateWrite<List<String>?>(
        kind: FinanceImportRuns.kind,
        op: WriteOp.create,
        recordId: FinanceImportRuns.runId(owner.ref, batchId),
        ownerRef: owner.ref,
        source: WriteSource.import,
        idempotencyKey: key,
        body: () => _db.transaction(() async {
          owner.check();
          final have = await _held(owner.ref, seen);
          held = [
            for (final r in rows)
              if (have.contains(r.rowId)) r.rowId,
          ];
          final out = <String>[];
          for (final r in rows) {
            if (have.contains(r.rowId)) continue;
            final id = FinanceImportRuns.txId(batchId, r.rowId);
            final existing = await (_db.select(
              _db.financeTransactions,
            )..where((t) => t.id.equals(id))).getSingleOrNull();
            // Held rows of this owner were skipped above; any other row
            // under this id is another owner's: nothing of the run is kept.
            if (existing != null) throw const FinanceTransactionConflict();
            await _db
                .into(_db.financeTransactions)
                .insert(
                  r.transaction.toCompanion().copyWith(
                    id: Value(id),
                    ownerRef: Value(owner.ref),
                  ),
                );
            out.add(r.rowId);
          }
          owner.check();
          if (out.isEmpty) throw const _NothingNew();
          return out;
        }),
      );
    } on _NothingNew {
      owner.check();
      return ImportRunResult(
        journalId: null,
        duplicate: false,
        writtenRowIds: const [],
        heldRowIds: held,
      );
    }
    owner.check();
    // A duplicate key ran nothing now: the first run stored this file.
    if (written == null) {
      return ImportRunResult(
        journalId: txJournalId(key),
        duplicate: true,
        writtenRowIds: const [],
        heldRowIds: const [],
      );
    }
    return ImportRunResult(
      journalId: gate == null ? null : txJournalId(key),
      duplicate: false,
      writtenRowIds: written,
      heldRowIds: held,
    );
  }

  /// How many journal rows (not undo rows) the run [batchId] of [ownerRef]
  /// has, and the journal id of its newest applied one.
  Future<({int count, String? lastApplied})> _priorWrites(
    String ownerRef,
    String batchId,
  ) async {
    final rows = await _db
        .customSelect(
          'SELECT j.journal_id, j.status, EXISTS (SELECT 1 FROM '
          'write_journals u WHERE u.undo_of = j.journal_id) AS undone '
          'FROM write_journals j '
          'WHERE j.record_id = ?1 AND j.owner_ref = ?2 AND j.kind = ?3 '
          'AND j.undo_of IS NULL ORDER BY j.rowid',
          variables: [
            Variable.withString(FinanceImportRuns.runId(ownerRef, batchId)),
            Variable.withString(ownerRef),
            Variable.withString(FinanceImportRuns.kind),
          ],
          readsFrom: {_db.writeJournals},
        )
        .get();
    String? last;
    for (final r in rows) {
      if (r.read<String>('status') == 'applied' && r.read<int>('undone') == 0) {
        last = r.read<String>('journal_id');
      }
    }
    return (count: rows.length, lastApplied: last);
  }

  @override
  Future<Set<String>> heldRowIds(String ownerRef, Set<String> rowIds) async {
    final owner = _ownerOf(ownerRef);
    if (rowIds.isEmpty) return const {};
    final out = await _held(owner.ref, rowIds);
    owner.check();
    return out;
  }

  /// Which of [rowIds] stand (also deleted by the person) in a keyed run of
  /// [ownerRef].
  Future<Set<String>> _held(String ownerRef, Set<String> rowIds) async {
    final ids =
        await (_db.selectOnly(_db.financeTransactions)
              ..addColumns([_db.financeTransactions.id])
              ..where(_db.financeTransactions.ownerRef.equals(ownerRef))
              ..where(
                _db.financeTransactions.id.like(
                  '${FinanceImportRuns.idPrefix}%',
                ),
              ))
            .get();
    final out = <String>{};
    for (final r in ids) {
      final parsed = FinanceImportRuns.parseTxId(
        r.read(_db.financeTransactions.id)!,
      );
      if (parsed != null && rowIds.contains(parsed.$2)) out.add(parsed.$2);
    }
    return out;
  }

  ({String ref, void Function() check}) _ownerOf(String ownerRef) {
    final owner = _capture();
    if (owner.ref != ownerRef) {
      throw StateError('Active finance owner is not the import owner');
    }
    return owner;
  }
}

/// Every row of the run is held already: rolls the gate's transaction back
/// so that no journal row is left.
final class _NothingNew implements Exception {
  const _NothingNew();
}
