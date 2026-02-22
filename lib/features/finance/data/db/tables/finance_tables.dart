import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

@DataClassName('PortfolioAsset')
@TableIndex(name: 'idx_portfolio_asset_type', columns: {#assetType})
class PortfolioAssets extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get assetType => text()();
  TextColumn get ticker => text()();
  RealColumn get quantity => real()();
  RealColumn get avgBuyPrice => real()();
  RealColumn get currentPrice => real()();
  RealColumn get volatility => real().nullable()();
  RealColumn get beta => real().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PortfolioTransaction')
@TableIndex(name: 'idx_transaction_asset_id', columns: {#assetId})
@TableIndex(name: 'idx_transaction_type', columns: {#type})
@TableIndex(name: 'idx_transaction_date', columns: {#date})
class PortfolioTransactions extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get assetId => text().references(PortfolioAssets, #id)();
  TextColumn get type => text()(); // buy/sell
  RealColumn get quantity => real()();
  RealColumn get price => real()();
  RealColumn get fee => real()();
  DateTimeColumn get date => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('BudgetEntry')
@TableIndex(name: 'idx_budget_type', columns: {#type})
@TableIndex(name: 'idx_budget_date', columns: {#date})
class BudgetEntries extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get type => text()(); // income/expense
  TextColumn get category => text()();
  RealColumn get amount => real()();
  BoolColumn get recurring => boolean().withDefault(const Constant(false))();
  DateTimeColumn get date => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Debt')
class Debts extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get debtType => text()();
  RealColumn get principal => real()();
  RealColumn get interestRate => real()();
  RealColumn get remainingBalance => real()();
  RealColumn get minimumPayment => real()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('AssetGoal')
class AssetGoals extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get targetAsset => text()();
  RealColumn get monthlyTarget => real()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('WeeklySummary')
class WeeklySummaries extends Table {
  IntColumn get year => integer()();
  IntColumn get weekNumber => integer()();
  RealColumn get totalIncome => real()();
  RealColumn get totalExpense => real()();
  RealColumn get savingsRate => real()();
  RealColumn get liquidityMonths => real()();
  RealColumn get debtRatio => real()();
  RealColumn get portfolioReturn => real()();
  RealColumn get riskScore => real()();

  @override
  Set<Column> get primaryKey => {year, weekNumber};
}

@DataClassName('MonthlySummary')
class MonthlySummaries extends Table {
  IntColumn get year => integer()();
  IntColumn get month => integer()();
  RealColumn get totalIncome => real()();
  RealColumn get totalExpense => real()();
  RealColumn get savingsRate => real()();
  RealColumn get liquidityMonths => real()();
  RealColumn get debtRatio => real()();
  RealColumn get portfolioReturn => real()();
  RealColumn get volatility => real().nullable()();
  RealColumn get sharpeRatio => real().nullable()();
  RealColumn get riskScore => real()();

  @override
  Set<Column> get primaryKey => {year, month};
}
