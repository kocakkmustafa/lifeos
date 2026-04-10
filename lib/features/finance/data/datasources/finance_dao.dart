import 'package:drift/drift.dart';

import '../../../../shared/database/app_database.dart';
import '../../../../shared/database/tables.dart';

part 'finance_dao.g.dart';

@DriftAccessor(tables: [FinanceEntries, Budgets])
class FinanceDao extends DatabaseAccessor<AppDatabase>
    with _$FinanceDaoMixin {
  FinanceDao(super.db);

  Future<int> insertEntry(FinanceEntriesCompanion entry) =>
      into(financeEntries).insert(entry);

  Future<List<FinanceEntry>> getEntries(
      int userId, DateTime start, DateTime end) =>
      (select(financeEntries)
            ..where((t) =>
                t.userId.equals(userId) &
                t.occurredAt.isBiggerOrEqualValue(start) &
                t.occurredAt.isSmallerOrEqualValue(end))
            ..orderBy([(t) => OrderingTerm.desc(t.occurredAt)]))
          .get();

  Future<int> setBudget(BudgetsCompanion budget) =>
      into(budgets).insertOnConflictUpdate(budget);

  Future<Budget?> getBudget(int userId, int year, int month) =>
      (select(budgets)
            ..where((t) =>
                t.userId.equals(userId) &
                t.year.equals(year) &
                t.month.equals(month)))
          .getSingleOrNull();
}
