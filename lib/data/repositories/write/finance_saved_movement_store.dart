/// L2-080 — one saved income or expense movement corrected or deleted by its
/// own id, each as ONE journaled write of kind `finance_tx`. A movement of
/// another owner, a deleted or a missing one is refused inside the gate's
/// transaction and nothing is written.
///
/// A story movement (`stx-`) is one too: its derived rows follow the movement
/// whoever changed it. An imported row can be deleted alone, never corrected:
/// its amount is what the file says. The deleted row stays as a mark, so the
/// same file read again does not bring it back.
library;

import 'package:drift/drift.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/mappers/finance/finance_mappers.dart';
import 'package:lifeos/data/repositories/write/finance_story_expense_store.dart'
    show FinanceStoryConflict;
import 'package:lifeos/data/write_families/families_043.dart';
import 'package:lifeos/domain/models/finance/finance_transaction.dart';
import 'package:lifeos/domain/repositories/write/finance_write_repository.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

final class FinanceSavedMovementStore {
  const FinanceSavedMovementStore(this._db);
  final AppDatabase _db;

  /// True for a movement whose amount may be corrected.
  static bool covers(String id, String type) =>
      deletes(type) && !isFinanceImportTxId(id);

  /// True for a movement that may be deleted, also one of a file.
  static bool deletes(String type) => type == 'income' || type == 'expense';

  /// The standing movement [id] of [ownerRef]; null when it is gone, deleted
  /// or another owner's.
  Future<FinanceTransaction?> standing(String ownerRef, String id) async {
    final row =
        await (_db.select(_db.financeTransactions)
              ..where((t) => t.id.equals(id))
              ..where((t) => t.ownerRef.equals(ownerRef))
              ..where((t) => t.deletedAt.isNull()))
            .getSingleOrNull();
    return row == null ? null : FinanceTransactionMapper.fromData(row);
  }

  /// The standing expenses of the import run [batchId] of [ownerRef].
  Future<List<FinanceTransaction>> expensesOfImport(
    String ownerRef,
    String batchId,
  ) async {
    final rows =
        await (_db.select(_db.financeTransactions)
              ..where((t) => t.ownerRef.equals(ownerRef))
              ..where((t) => t.deletedAt.isNull())
              ..where((t) => t.type.equals('expense'))
              // Every id that goes on after the run's name: '.' follows '-'.
              ..where(
                (t) =>
                    t.id.isBiggerThanValue('$financeImportIdPrefix$batchId-') &
                    t.id.isSmallerThanValue('$financeImportIdPrefix$batchId.'),
              ))
            .get();
    return [
      for (final r in rows)
        if (financeImportBatchOf(r.id) == batchId)
          FinanceTransactionMapper.fromData(r),
    ];
  }

  /// The amount of [id] of [ownerRef], also of a deleted one; null when the
  /// row is gone or another owner's.
  Future<double?> amountOf(String ownerRef, String id) async =>
      (await (_db.select(_db.financeTransactions)
                ..where((t) => t.id.equals(id))
                ..where((t) => t.ownerRef.equals(ownerRef)))
              .getSingleOrNull())
          ?.amount;

  Future<WriteResult> correct(
    JournaledWriter gate, {
    required String ownerRef,
    required String key,
    required String id,
    required double amount,
  }) {
    if (!amount.isFinite || amount <= 0) {
      throw ArgumentError.value(amount, 'amount');
    }
    final now = DateTime.now();
    return _write(
      gate,
      WriteOp.update,
      ownerRef,
      key,
      id,
      now,
      FinanceTransactionsCompanion(
        amount: Value(amount),
        updatedAt: Value(now),
      ),
    );
  }

  /// The row is marked deleted, kept for the undo.
  Future<WriteResult> remove(
    JournaledWriter gate, {
    required String ownerRef,
    required String key,
    required String id,
  }) {
    final now = DateTime.now();
    return _write(
      gate,
      WriteOp.delete,
      ownerRef,
      key,
      id,
      now,
      FinanceTransactionsCompanion(
        // The words leave the row with the delete; an undo brings
        // them back from the sealed journal.
        note: const Value(''),
        deletedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }

  Future<WriteResult> _write(
    JournaledWriter gate,
    WriteOp op,
    String ownerRef,
    String key,
    String id,
    DateTime now,
    FinanceTransactionsCompanion row,
  ) => gate.run(
    TxWrite(
      kind: FinanceKinds.transaction,
      op: op,
      recordId: id,
      ownerRef: ownerRef,
      source: WriteSource.ui,
      occurredAt: now.toUtc().millisecondsSinceEpoch,
      idempotencyKey: key,
    ),
    () async {
      final n =
          await (_db.update(_db.financeTransactions)..where(
                (t) =>
                    t.id.equals(id) &
                    t.ownerRef.equals(ownerRef) &
                    t.deletedAt.isNull(),
              ))
              .write(row);
      if (n != 1) throw const FinanceStoryConflict();
    },
  );
}
