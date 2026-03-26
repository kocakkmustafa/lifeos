import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

String _generateUuid() => const Uuid().v4();

@DataClassName('WeeklySummary')
class WeeklySummaries extends Table {
  TextColumn get id => text().clientDefault(() => _generateUuid())();
  IntColumn get year => integer()();
  IntColumn get weekNumber => integer()();
  RealColumn get totalIncome => real()();
  RealColumn get totalExpense => real()();
  RealColumn get savingsRate => real()();
  RealColumn get debtRatio => real()();
  RealColumn get liquidityMonths => real()();
  RealColumn get portfolioReturn => real()();
  RealColumn get riskScore => real()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('MonthlySummary')
class MonthlySummaries extends Table {
  TextColumn get id => text().clientDefault(() => _generateUuid())();
  IntColumn get year => integer()();
  IntColumn get month => integer()();
  RealColumn get totalIncome => real()();
  RealColumn get totalExpense => real()();
  RealColumn get savingsRate => real()();
  RealColumn get debtRatio => real()();
  RealColumn get liquidityMonths => real()();
  RealColumn get portfolioReturn => real()();
  RealColumn get volatility => real().nullable()();
  RealColumn get sharpeRatio => real().nullable()();
  RealColumn get riskScore => real()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
