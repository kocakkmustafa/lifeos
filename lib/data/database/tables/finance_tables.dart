import 'package:drift/drift.dart';
import 'package:lifeos/data/database/tables/core_tables.dart';

@DataClassName('FinanceProfileData')
class FinanceProfiles extends Table {
  TextColumn get userId => text().references(UserProfiles, #id)();
  RealColumn get monthlyIncome => real()();
  RealColumn get monthlyFixedExpense => real()();
  TextColumn get riskProfile => text()();
  TextColumn get incomeType => text().withDefault(const Constant('salary'))();
  TextColumn get payFrequency =>
      text().withDefault(const Constant('monthly'))();
  TextColumn get currency => text().withDefault(const Constant('USD'))();
  TextColumn get investmentHorizon =>
      text().withDefault(const Constant('medium'))();
  RealColumn get targetSavingsRatePercent =>
      real().withDefault(const Constant(20.0))();
  IntColumn get emergencyFundMonths =>
      integer().withDefault(const Constant(3))();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {userId};
}

@DataClassName('AssetData')
class Assets extends Table {
  TextColumn get id => text()();
  TextColumn get assetName => text()();
  TextColumn get assetType => text()();
  RealColumn get quantity => real().withDefault(const Constant(0.0))();
  RealColumn get avgPrice => real().withDefault(const Constant(0.0))();
  RealColumn get currentValueOverride => real().nullable()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('FinanceTransactionData')
class FinanceTransactions extends Table {
  TextColumn get id => text()();
  TextColumn get date => text()();
  TextColumn get type =>
      text()(); // income / expense / invest / withdraw / saving
  RealColumn get amount => real()();
  TextColumn get category => text()();
  TextColumn get note => text().withDefault(const Constant(''))();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PortfolioSnapshotData')
class PortfolioSnapshots extends Table {
  TextColumn get id => text()();
  TextColumn get date => text().unique()();
  RealColumn get totalValue => real()();
  RealColumn get dailyChange => real()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
