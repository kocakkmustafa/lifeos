import 'package:drift/drift.dart';
import 'package:lifeos/data/db/app_database.dart';
import 'package:lifeos/data/tables/budget_entries.dart';

part 'budget_dao.g.dart';

@DriftAccessor(tables: [BudgetEntries])
class BudgetDao extends DatabaseAccessor<AppDatabase> with _$BudgetDaoMixin {
  BudgetDao(super.db);

  Future<int> addBudgetEntry(BudgetEntriesCompanion entry) =>
      into(budgetEntries).insert(entry);

  Future<List<BudgetEntry>> getBudgetEntriesForRange(int startMs, int endMs) =>
      (select(budgetEntries)
            ..where((t) => t.date.isBetweenValues(startMs, endMs))
            ..orderBy([(t) => OrderingTerm.asc(t.date)]))
          .get();

  Future<Map<String, double>> getIncomeExpenseTotalsForRange(
      int startMs, int endMs) async {
    final entries = await getBudgetEntriesForRange(startMs, endMs);
    double income = 0;
    double expense = 0;

    for (final e in entries) {
      if (e.type.toLowerCase() == 'income') {
        income += e.amount;
      } else if (e.type.toLowerCase() == 'expense') {
        expense += e.amount;
      }
    }

    return {
      'income': income,
      'expense': expense,
    };
  }

  Future<Map<String, double>> getIncomeExpenseTotalsForMonth(DateTime date) {
    final startMs = DateTime(date.year, date.month, 1).millisecondsSinceEpoch;
    final endMs = DateTime(date.year, date.month + 1, 1)
        .subtract(const Duration(milliseconds: 1))
        .millisecondsSinceEpoch;
    return getIncomeExpenseTotalsForRange(startMs, endMs);
  }
}
