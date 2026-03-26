import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

String _generateUuid() => const Uuid().v4();

@DataClassName('PortfolioAsset')
class PortfolioAssets extends Table {
  TextColumn get id => text().clientDefault(() => _generateUuid())();
  TextColumn get assetType =>
      text()(); // stock, etf, crypto, commodity, cash, fund, real_estate
  TextColumn get ticker => text()();
  RealColumn get quantity => real()();
  RealColumn get avgBuyPrice => real()();
  RealColumn get currentPrice => real()();
  RealColumn get volatility => real().nullable()();
  RealColumn get beta => real().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PortfolioTransaction')
@TableIndex(name: 'idx_transaction_asset_id', columns: {#assetId})
@TableIndex(name: 'idx_transaction_date', columns: {#date})
class PortfolioTransactions extends Table {
  TextColumn get id => text().clientDefault(() => _generateUuid())();
  TextColumn get assetId => text().references(PortfolioAssets, #id)();
  TextColumn get transactionType => text()(); // buy/sell
  RealColumn get quantity => real()();
  RealColumn get price => real()();
  RealColumn get fee => real()();
  DateTimeColumn get date => dateTime()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('BudgetEntry')
class BudgetEntries extends Table {
  TextColumn get id => text().clientDefault(() => _generateUuid())();
  TextColumn get type => text()(); // income/expense
  TextColumn get category => text()();
  RealColumn get amount => real()();
  BoolColumn get recurring => boolean().withDefault(const Constant(false))();
  DateTimeColumn get date => dateTime()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Debt')
class Debts extends Table {
  TextColumn get id => text().clientDefault(() => _generateUuid())();
  TextColumn get debtType => text()();
  RealColumn get principal => real()();
  RealColumn get interestRate => real()();
  RealColumn get remainingBalance => real()();
  RealColumn get minimumPayment => real()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('AssetGoal')
class AssetGoals extends Table {
  TextColumn get id => text().clientDefault(() => _generateUuid())();
  TextColumn get targetAsset => text()();
  RealColumn get monthlyTarget => real()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
