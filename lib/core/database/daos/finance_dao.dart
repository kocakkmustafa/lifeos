import 'package:drift/drift.dart';
import '../app_database.dart';

class FinanceDao {
  final AppDatabase db;
  FinanceDao(this.db);

  Future<List<PortfolioAsset>> getAllAssets() => db.select(db.portfolioAssets).get();
  Future<int> insertAsset(PortfolioAssetsCompanion asset) => db.into(db.portfolioAssets).insert(asset);

  Future<List<PortfolioTransaction>> getTransactionsForAsset(String assetId) => 
      (db.select(db.portfolioTransactions)..where((tbl) => tbl.assetId.equals(assetId))).get();
  Future<int> insertTransaction(PortfolioTransactionsCompanion txn) => db.into(db.portfolioTransactions).insert(txn);

  Future<List<BudgetEntry>> getBudgetEntriesForMonth(int year, int month) => db.select(db.budgetEntries).get();

  Future<List<Debt>> getAllDebts() => db.select(db.debts).get();
}
