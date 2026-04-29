import 'package:drift/drift.dart';

@DataClassName('WeeklySummary')
class WeeklySummaries extends Table {
  TextColumn get id => text()();
  IntColumn get year => integer()();
  IntColumn get isoWeek => integer()();
  IntColumn get periodStart => integer()();
  IntColumn get periodEnd => integer()();
  RealColumn get totalIncome => real()();
  RealColumn get totalExpense => real()();
  RealColumn get savingsRate => real()();
  RealColumn get liquidityMonths => real()();
  RealColumn get debtRatio => real()();
  RealColumn get portfolioReturn => real()();
  RealColumn get volatility => real()();
  RealColumn get sharpe => real()();
  RealColumn get riskScore => real()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {year, isoWeek},
      ];
}
