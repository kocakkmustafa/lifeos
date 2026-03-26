import 'package:drift/drift.dart';
import 'package:lifeos/data/db/app_database.dart';
import 'package:lifeos/data/tables/debts.dart';

part 'debt_dao.g.dart';

@DriftAccessor(tables: [Debts])
class DebtDao extends DatabaseAccessor<AppDatabase> with _$DebtDaoMixin {
  DebtDao(super.db);

  Future<int> upsertDebt(DebtsCompanion debt) =>
      into(debts).insertOnConflictUpdate(debt);

  Future<double> getTotalDebt() async {
    final allDebts = await select(debts).get();
    double total = 0.0;
    for (final d in allDebts) {
      total += d.remainingBalance;
    }
    return total;
  }

  Future<int> updateRemainingBalance(String id, double paymentAmount) async {
    final debtMatch =
        await (select(debts)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (debtMatch == null) return 0;

    final newBalance = debtMatch.remainingBalance - paymentAmount;
    return (update(debts)..where((t) => t.id.equals(id)))
        .write(DebtsCompanion(remainingBalance: Value(newBalance)));
  }
}
