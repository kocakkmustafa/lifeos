/// L2-043 — the expense of a story (contract `requests/L2-062.md` sections
/// 11 P1, 12 point 1, 13 and 14 point 1): ONE journaled Drift movement per
/// chosen expense, and the reads that `settle` needs to derive the Today
/// strip row and the brain cell from it.
///
/// The movement id is fixed by the idempotency key and carries its day
/// (`stx-<yyyy-mm-dd>:<key>`), so a retry after a cut finds the same record,
/// and an undone movement (whose row is gone) still names the day whose
/// derived rows must be removed.
library;

import 'package:drift/drift.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/mappers/finance/finance_mappers.dart';
import 'package:lifeos/data/write_families/families_043.dart';
import 'package:lifeos/domain/models/finance/finance_transaction.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// Id prefix of story expense movements.
const financeStoryIdPrefix = 'stx-';

/// Movement id of the story expense with idempotency [key] on [day]
/// (`yyyy-mm-dd`).
String financeStoryTxId(String day, String key) =>
    '$financeStoryIdPrefix$day:$key';

/// The day of a story movement id, or null for another id.
String? financeStoryDayOf(String id) {
  if (!id.startsWith(financeStoryIdPrefix)) return null;
  final rest = id.substring(financeStoryIdPrefix.length);
  if (rest.length < 11 || rest[10] != ':') return null;
  final day = rest.substring(0, 10);
  return RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(day) ? day : null;
}

/// L2-080: the story key of the expense record id [recordId]
/// (`expense:<key>`), or null for another record id.
String? storyKeyOfRecord(String recordId) {
  const prefix = 'expense:';
  if (!recordId.startsWith(prefix) || recordId.length == prefix.length) {
    return null;
  }
  return recordId.substring(prefix.length);
}

/// The movement already exists under another owner or with other values:
/// nothing was written.
final class FinanceStoryConflict implements Exception {
  const FinanceStoryConflict();
  @override
  String toString() => 'Story expense conflicts with a stored row';
}

final class FinanceStoryExpenseStore {
  FinanceStoryExpenseStore(this._db);
  final AppDatabase _db;

  /// Writes [tx] (its id from [financeStoryTxId]) for [ownerRef] as ONE
  /// journaled write of kind `finance_tx` through [gate], keyed by [key].
  /// The same key again is `duplicate` with the same journal id.
  Future<WriteResult> write(
    JournaledWriter gate, {
    required String ownerRef,
    required String key,
    required FinanceTransaction tx,
    WriteSource source = WriteSource.ui,
    WriteOrigin origin = WriteOrigin.confirmed,
    required int occurredAt,
  }) {
    if (financeStoryDayOf(tx.id) != tx.date || !tx.amount.isFinite) {
      throw ArgumentError.value(tx.id, 'tx', 'not a story movement');
    }
    return gate.run(
      TxWrite(
        kind: FinanceKinds.transaction,
        op: WriteOp.create,
        recordId: tx.id,
        ownerRef: ownerRef,
        source: source,
        origin: origin,
        occurredAt: occurredAt,
        idempotencyKey: key,
      ),
      () async {
        final existing = await (_db.select(
          _db.financeTransactions,
        )..where((t) => t.id.equals(tx.id))).getSingleOrNull();
        if (existing != null) throw const FinanceStoryConflict();
        await _db
            .into(_db.financeTransactions)
            .insert(tx.toCompanion().copyWith(ownerRef: Value(ownerRef)));
      },
    );
  }

  /// L2-080 — corrects the amount and the note of the standing story
  /// movement [txId] of [ownerRef] in place, as ONE journaled write
  /// ([WriteOp.update]) through [gate] keyed by [key]. The id and the day
  /// stay; a movement of another owner, a deleted or a missing one is
  /// refused inside the gate's transaction and nothing is written.
  Future<WriteResult> change(
    JournaledWriter gate, {
    required String ownerRef,
    required String key,
    required String txId,
    required double amount,
    required String note,
    WriteSource source = WriteSource.ui,
    required int occurredAt,
  }) {
    if (financeStoryDayOf(txId) == null || !amount.isFinite || amount <= 0) {
      throw ArgumentError.value(txId, 'txId', 'not a story movement');
    }
    return gate.run(
      TxWrite(
        kind: FinanceKinds.transaction,
        op: WriteOp.update,
        recordId: txId,
        ownerRef: ownerRef,
        source: source,
        origin: WriteOrigin.confirmed,
        occurredAt: occurredAt,
        idempotencyKey: key,
      ),
      () async {
        final n = await _standing(ownerRef, txId).write(
          FinanceTransactionsCompanion(
            amount: Value(amount),
            note: Value(note),
            updatedAt: Value(DateTime.now()),
          ),
        );
        if (n != 1) throw const FinanceStoryConflict();
      },
    );
  }

  /// L2-080 — deletes the standing story movement [txId] of [ownerRef] as
  /// ONE journaled write ([WriteOp.delete]) keyed by [key]: the row is
  /// marked deleted (kept for the undo and for sync), never erased here.
  Future<WriteResult> remove(
    JournaledWriter gate, {
    required String ownerRef,
    required String key,
    required String txId,
    WriteSource source = WriteSource.ui,
    required int occurredAt,
  }) {
    if (financeStoryDayOf(txId) == null) {
      throw ArgumentError.value(txId, 'txId', 'not a story movement');
    }
    return gate.run(
      TxWrite(
        kind: FinanceKinds.transaction,
        op: WriteOp.delete,
        recordId: txId,
        ownerRef: ownerRef,
        source: source,
        origin: WriteOrigin.confirmed,
        occurredAt: occurredAt,
        idempotencyKey: key,
      ),
      () async {
        final now = DateTime.now();
        final n = await _standing(ownerRef, txId).write(
          FinanceTransactionsCompanion(
            // The words leave the row with the delete; an undo brings
            // them back from the sealed journal.
            note: const Value(''),
            deletedAt: Value(now),
            updatedAt: Value(now),
          ),
        );
        if (n != 1) throw const FinanceStoryConflict();
      },
    );
  }

  UpdateStatement<$FinanceTransactionsTable, FinanceTransactionData> _standing(
    String ownerRef,
    String txId,
  ) => _db.update(_db.financeTransactions)
    ..where(
      (t) =>
          t.id.equals(txId) &
          t.ownerRef.equals(ownerRef) &
          t.deletedAt.isNull(),
    );

  /// L2-080 — the standing story movement of [ownerRef] saved under the
  /// story key [key] (id `stx-<day>:<key>`), or null (gone, deleted, another
  /// owner's).
  Future<FinanceTransaction?> byKey(String ownerRef, String key) async {
    final rows =
        await (_db.select(_db.financeTransactions)
              ..where((t) => t.ownerRef.equals(ownerRef))
              ..where((t) => t.deletedAt.isNull())
              ..where((t) => t.id.like('$financeStoryIdPrefix%'))
              // 'stx-' + 'yyyy-mm-dd' + ':' = 15 characters before the key.
              ..where((t) => t.id.substr(16).equals(key)))
            .get();
    for (final r in rows) {
      final day = financeStoryDayOf(r.id);
      if (day != null && r.id == financeStoryTxId(day, key)) {
        return FinanceTransactionMapper.fromData(r);
      }
    }
    return null;
  }

  /// Story movements of [ownerRef] on [day] marked deleted (L2-080).
  Future<Set<String>> deletedOn(String ownerRef, String day) async {
    final rows =
        await (_db.select(_db.financeTransactions)
              ..where((t) => t.ownerRef.equals(ownerRef))
              ..where((t) => t.deletedAt.isNotNull())
              ..where((t) => t.id.like('$financeStoryIdPrefix$day:%')))
            .get();
    return {
      for (final r in rows)
        if (financeStoryDayOf(r.id) == day) r.id,
    };
  }

  /// Story movements of [ownerRef] on [day] that stand (not deleted).
  Future<List<FinanceTransaction>> storedOn(String ownerRef, String day) async {
    final rows =
        await (_db.select(_db.financeTransactions)
              ..where((t) => t.ownerRef.equals(ownerRef))
              ..where((t) => t.deletedAt.isNull())
              ..where((t) => t.date.equals(day))
              ..where((t) => t.id.like('$financeStoryIdPrefix$day:%')))
            .get();
    return [
      for (final r in rows)
        if (financeStoryDayOf(r.id) == day)
          FinanceTransactionMapper.fromData(r),
    ];
  }

  /// Story movements of [ownerRef] on [day] whose write was taken back by
  /// an undo (journal row with an undo row) and whose row is gone now.
  Future<Set<String>> takenBackOn(String ownerRef, String day) async {
    final rows = await _db
        .customSelect(
          'SELECT DISTINCT j.record_id AS id FROM write_journals j '
          'JOIN write_journals u ON u.undo_of = j.journal_id '
          'WHERE j.owner_ref = ?1 AND j.kind = ?2 AND j.record_id LIKE ?3 '
          'AND NOT EXISTS (SELECT 1 FROM finance_transactions t '
          'WHERE t.id = j.record_id AND t.owner_ref = ?1 '
          'AND t.deleted_at IS NULL)',
          variables: [
            Variable.withString(ownerRef),
            Variable.withString(FinanceKinds.transaction),
            Variable.withString('$financeStoryIdPrefix$day:%'),
          ],
          readsFrom: {_db.writeJournals, _db.financeTransactions},
        )
        .get();
    return {
      for (final r in rows)
        if (financeStoryDayOf(r.read<String>('id')) == day)
          r.read<String>('id'),
    };
  }

  /// Days with a story journal row (write or its undo) of [ownerRef] newer
  /// than [mark], and the newest time among them (null when none).
  Future<({Set<String> days, int? newest})> journalSince(
    String ownerRef,
    int mark,
  ) async {
    final rows = await _db
        .customSelect(
          'SELECT j.record_id AS id, MAX(j.ts, COALESCE(u.ts, 0)) AS ts '
          'FROM write_journals j '
          'LEFT JOIN write_journals u ON u.undo_of = j.journal_id '
          'WHERE j.owner_ref = ?1 AND j.kind = ?2 AND j.record_id LIKE ?3 '
          'AND MAX(j.ts, COALESCE(u.ts, 0)) > ?4',
          variables: [
            Variable.withString(ownerRef),
            Variable.withString(FinanceKinds.transaction),
            Variable.withString('$financeStoryIdPrefix%'),
            Variable.withInt(mark),
          ],
          readsFrom: {_db.writeJournals},
        )
        .get();
    final days = <String>{};
    int? newest;
    for (final r in rows) {
      final day = financeStoryDayOf(r.read<String>('id'));
      if (day == null) continue;
      days.add(day);
      final ts = r.read<int>('ts');
      if (newest == null || ts > newest) newest = ts;
    }
    return (days: days, newest: newest);
  }
}
