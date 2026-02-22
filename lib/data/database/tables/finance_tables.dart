import 'package:drift/drift.dart';
import 'core_tables.dart';

@DataClassName('FinanceProfile')
class FinanceProfiles extends Table {
  TextColumn get userId => text().references(UserProfiles, #id)();
  RealColumn get monthlyIncome => real()();
  RealColumn get monthlyFixedExpense => real()();
  TextColumn get riskProfile => text()();
  TextColumn get incomeType => text().withDefault(const Constant('salary'))();
  TextColumn get payFrequency => text().withDefault(const Constant('monthly'))();
  TextColumn get currency => text().withDefault(const Constant('USD'))();
  TextColumn get investmentHorizon => text().withDefault(const Constant('medium'))();
  RealColumn get targetSavingsRatePercent => real().withDefault(const Constant(20.0))();
  IntColumn get emergencyFundMonths => integer().withDefault(const Constant(3))();

  @override
  Set<Column> get primaryKey => {userId};
}

@DataClassName('Asset')
class Assets extends Table {
  TextColumn get id => text()();
  TextColumn get assetName => text()();
  TextColumn get assetType => text()();
  RealColumn get quantity => real().withDefault(const Constant(0.0))();
  RealColumn get avgPrice => real().withDefault(const Constant(0.0))();
  RealColumn get currentValueOverride => real().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('FinanceTransaction')
class FinanceTransactions extends Table {
  TextColumn get id => text()();
  TextColumn get date => text()();
  TextColumn get type => text()(); // income / expense / invest / withdraw / saving
  RealColumn get amount => real()();
  TextColumn get category => text()();
  TextColumn get note => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PortfolioSnapshot')
class PortfolioSnapshots extends Table {
  TextColumn get date => text()();
  RealColumn get totalValue => real()();
  RealColumn get dailyChange => real()();

  @override
  Set<Column> get primaryKey => {date};
}
