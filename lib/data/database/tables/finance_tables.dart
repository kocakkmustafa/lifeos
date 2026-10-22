import 'package:drift/drift.dart';
import 'package:lifeos/data/database/tables/core_tables.dart';

@DataClassName('FinanceProfileData')
class FinanceProfiles extends Table {
  /// v22 owner (A/1). '' = legacy unclaimed device archive: preserved, never
  /// read, summed or attributed to any account or the guest area.
  TextColumn get ownerRef => text().withDefault(const Constant(''))();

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

  /// One active profile per known owner; legacy rows keep their own userId.
  @override
  Set<Column> get primaryKey => {ownerRef, userId};
}

@DataClassName('AssetData')
class Assets extends Table {
  /// v22 owner (A/1). '' = legacy unclaimed device archive: preserved, never
  /// read, summed or attributed to any account or the guest area.
  TextColumn get ownerRef => text().withDefault(const Constant(''))();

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
  /// v22 owner (A/1). '' = legacy unclaimed device archive: preserved, never
  /// read, summed or attributed to any account or the guest area.
  TextColumn get ownerRef => text().withDefault(const Constant(''))();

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
  /// v22 owner (A/1). '' = legacy unclaimed device archive: preserved, never
  /// read, summed or attributed to any account or the guest area.
  TextColumn get ownerRef => text().withDefault(const Constant(''))();

  TextColumn get id => text()();
  TextColumn get date => text()();
  RealColumn get totalValue => real()();
  RealColumn get dailyChange => real()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  /// One snapshot per owner and day (was global UNIQUE(date) before v22).
  @override
  List<Set<Column>> get uniqueKeys => [
    {ownerRef, date},
  ];
}

/// Per-category monthly budget LIMIT (the planned amount). Actual spend is
/// computed by grouping [FinanceTransactions] by category for the month — only
/// the limit needs storage.
@DataClassName('FinanceBudgetData')
class FinanceBudgets extends Table {
  /// v22 owner (A/1). '' = legacy unclaimed device archive: preserved, never
  /// read, summed or attributed to any account or the guest area.
  TextColumn get ownerRef => text().withDefault(const Constant(''))();

  TextColumn get id => text()();
  TextColumn get category => text()();
  RealColumn get monthlyLimit => real()();
  TextColumn get currency => text().withDefault(const Constant('USD'))();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A recurring money flow: subscription, bill, rent OR salary (v2 L4.1
/// generalization — one concept, no twin "recurring rules" table). Monthly
/// equivalent is computed on read.
@DataClassName('SubscriptionData')
class Subscriptions extends Table {
  /// v22 owner (A/1). '' = legacy unclaimed device archive: preserved, never
  /// read, summed or attributed to any account or the guest area.
  TextColumn get ownerRef => text().withDefault(const Constant(''))();

  TextColumn get id => text()();
  TextColumn get title => text()();
  RealColumn get amount => real()();
  TextColumn get period => text().withDefault(
    const Constant('monthly'),
  )(); // daily|weekly|biweekly|monthly|quarterly|yearly
  TextColumn get category => text().withDefault(const Constant('diğer'))();
  TextColumn get nextChargeDate => text().nullable()(); // ISO yyyy-MM-dd
  TextColumn get currency => text().withDefault(const Constant('USD'))();

  /// v2 L4.1: subscription | bill | rent | salary — envanter ayrımı.
  TextColumn get kind => text().withDefault(const Constant('subscription'))();

  /// v2 L4.1: expense | income (maaş gibi gelir akışları için).
  TextColumn get txType => text().withDefault(const Constant('expense'))();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A user-defined savings goal (target amount + optional date). Projection is
/// computed on read from the current/target/contribution values.
@DataClassName('FinanceGoalData')
class FinanceGoals extends Table {
  /// v22 owner (A/1). '' = legacy unclaimed device archive: preserved, never
  /// read, summed or attributed to any account or the guest area.
  TextColumn get ownerRef => text().withDefault(const Constant(''))();

  TextColumn get id => text()();
  TextColumn get name => text()();
  RealColumn get targetAmount => real()();
  RealColumn get currentAmount => real().withDefault(const Constant(0.0))();
  RealColumn get monthlyContribution =>
      real().withDefault(const Constant(0.0))();
  TextColumn get targetDate => text().nullable()(); // ISO yyyy-MM-dd
  TextColumn get currency => text().withDefault(const Constant('USD'))();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
