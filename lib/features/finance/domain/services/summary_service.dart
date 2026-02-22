import '../../data/db/app_database.dart';
import '../compute/finance_compute_service.dart';
import 'package:drift/drift.dart';

class SummaryService {
  final AppDatabase db;
  final FinanceComputeService compute;

  SummaryService(this.db, this.compute);

  Future<void> generateWeeklySummary(DateTime weekStart) async {
    final year = weekStart.year;
    // Basic week number calculation
    final int dayOfYear = int.parse(weekStart.difference(DateTime(year, 1, 1)).inDays.toString());
    final int weekNumber = ((dayOfYear - weekStart.weekday + 10) / 7).floor();

    // Check if exists and bypass if needed according to rules to not rebuild unless forced
    final existing = await (db.select(db.weeklySummaries)
          ..where((t) => t.year.equals(year) & t.weekNumber.equals(weekNumber)))
        .getSingleOrNull();

    if (existing != null) return; 

    // Compute raw dummy aggregates here since direct access to transactions requires DAO/queries
    double totalIncome = 0;
    double totalExpense = 0;
    
    // Example insertions after querying real data:
    final newSummary = WeeklySummariesCompanion.insert(
      year: year,
      weekNumber: weekNumber,
      totalIncome: totalIncome,
      totalExpense: totalExpense,
      savingsRate: compute.calculateSavingsRate(totalIncome, totalExpense),
      liquidityMonths: 0.0, // Would pull from asset data
      debtRatio: 0.0,
      portfolioReturn: 0.0,
      riskScore: 0.0,
    );

    // Store summary row
    await db.into(db.weeklySummaries).insert(newSummary, mode: InsertMode.insertOrIgnore);
  }

  Future<void> generateMonthlySummary(int year, int month) async {
    // Prevent recalculating old existing months
    final existing = await (db.select(db.monthlySummaries)
          ..where((t) => t.year.equals(year) & t.month.equals(month)))
        .getSingleOrNull();

    if (existing != null) return;

    double totalIncome = 0;
    double totalExpense = 0;

    final newSummary = MonthlySummariesCompanion.insert(
      year: year,
      month: month,
      totalIncome: totalIncome,
      totalExpense: totalExpense,
      savingsRate: compute.calculateSavingsRate(totalIncome, totalExpense),
      liquidityMonths: 0.0,
      debtRatio: 0.0,
      portfolioReturn: 0.0,
      volatility: const Value(0.0),
      sharpeRatio: const Value(0.0),
      riskScore: 0.0,
    );

    await db.into(db.monthlySummaries).insert(newSummary, mode: InsertMode.insertOrIgnore);
  }
}
