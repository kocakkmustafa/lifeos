// L2-062 — the finance family of the story slice until L2-043's method is
// in (requests/L2-062.md section 12 point 12): a TxFamily of kind
// `finance_tx` over the Drift movement table, and an ExpenseMovementPort
// that writes ONE journaled movement and reads the spend sums through the
// finance screens' own repository. Settle is counted, not real: derived rows
// are L2-043's.
import 'package:drift/drift.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/core/services/owner_refs.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';

class FakeFinanceFamily implements TxFamily {
  FakeFinanceFamily(this.db);
  final AppDatabase db;

  @override
  String get kind => 'finance_tx';

  @override
  Future<Map<String, Object?>?> read(String recordId) async {
    final r = await (db.select(
      db.financeTransactions,
    )..where((t) => t.id.equals(recordId))).getSingleOrNull();
    return r?.toJson();
  }

  @override
  Future<void> restore(String recordId, Map<String, Object?>? state) async {
    if (state == null) {
      await (db.delete(
        db.financeTransactions,
      )..where((t) => t.id.equals(recordId))).go();
      return;
    }
    await db
        .into(db.financeTransactions)
        .insertOnConflictUpdate(FinanceTransactionData.fromJson(state));
  }
}

/// The owner key of the active scope, as the gate and finance see it.
String activeOwnerRef() =>
    FinanceOwnerRefs.forScope(ScopeService.currentScope());

class FakeExpensePort implements ExpenseMovementPort {
  FakeExpensePort(this.db);
  final AppDatabase db;
  final settled = <String>[];

  /// Derived day rows (the strip row a screen total reads): written only by
  /// [settle], so a cut between `applied` and `settle` leaves them stale
  /// until the next settle repairs them.
  final derived = <String, int>{};

  /// Cut the next settle once (between the journaled write and settle).
  bool cutNextSettle = false;

  @override
  Future<WriteResult> writeMovement(
    KindWriteContext c, {
    required Money amount,
    required String day,
    required bool income,
    required String note,
  }) async {
    if (activeOwnerRef() != c.ownerRef) {
      return const WriteResult(status: WriteStatus.rejected, error: 'scope');
    }
    final at = DateTime.utc(2026, 1, 1);
    return c.gate.run(
      TxWrite(
        kind: 'finance_tx',
        op: c.op,
        recordId: c.recordId,
        ownerRef: c.ownerRef,
        source: c.source,
        occurredAt: c.occurredAt.millisecondsSinceEpoch,
        idempotencyKey: c.key,
      ),
      () => db
          .into(db.financeTransactions)
          .insert(
            mode: c.op == WriteOp.update
                ? InsertMode.insertOrReplace
                : InsertMode.insert,
            FinanceTransactionsCompanion.insert(
              id: c.recordId,
              ownerRef: Value(c.ownerRef),
              date: day,
              type: income ? 'income' : 'expense',
              amount: fromMinor(amount.minor, amount.currency),
              category: 'story',
              note: Value(note),
              createdAt: at,
              updatedAt: at,
            ),
          ),
    );
  }

  @override
  Future<void> settle(String ownerRef, String day) async {
    if (activeOwnerRef() != ownerRef) throw StateError('scope');
    if (cutNextSettle) {
      cutNextSettle = false;
      throw StateError('cut before settle');
    }
    final sum = await FinancePlanningRepository(
      db,
    ).expenseTotalsBetween(day, day);
    derived['$ownerRef $day'] =
        (sum.values.fold<double>(0, (s, v) => s + v) * 100).round();
    settled.add('$ownerRef $day');
  }

  /// The derived row of a day as a screen reads it (0 when none).
  int derivedDay(String ownerRef, String day) => derived['$ownerRef $day'] ?? 0;

  /// The finance screens' own sums (hub month, weekly card day range), in
  /// minor units of the profile currency the store keeps.
  @override
  Future<Map<String, num>> spend(
    String ownerRef,
    String day,
    TotalPeriod p,
  ) async {
    if (activeOwnerRef() != ownerRef) return const {};
    final repo = FinancePlanningRepository(db);
    final byCat = p == TotalPeriod.day
        ? await repo.expenseTotalsBetween(day, day)
        : await repo.monthlyCategoryActuals(day.substring(0, 7));
    final sum = byCat.values.fold<double>(0, (s, v) => s + v);
    return sum == 0 ? const {} : {'TRY': (sum * 100).round()};
  }

  @override
  Future<List<ExistingRecord>> movementsOn(String ownerRef, String day) async =>
      const [];
}
