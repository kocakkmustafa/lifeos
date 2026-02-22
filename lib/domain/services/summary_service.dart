import 'package:drift/drift.dart';
import '../../data/db/app_database.dart';
import '../../data/dao/budget_dao.dart';
import '../../data/dao/portfolio_dao.dart';
import '../../data/dao/summary_dao.dart';
import 'package:uuid/uuid.dart';

import '../compute/finance_compute_service.dart';
import '../compute/risk_normalization.dart';

class SummaryService {
  final SummaryDao summaryDao;
  final BudgetDao budgetDao;
  final PortfolioDao portfolioDao;
  final FinanceComputeService compute;
  
  SummaryService({
    required this.summaryDao,
    required this.budgetDao,
    required this.portfolioDao,
    required this.compute,
  });

  /// Weekly ID is defined by $year-$isoWeek
  Future<void> generateWeeklySummary(DateTime date, {bool force = false}) async {
    final year = date.year;
    // Calculate 1-52 ISO week roughly
    final int dayOfYear = int.parse(date.difference(DateTime(year, 1, 1)).inDays.toString());
    final int isoWeek = ((dayOfYear - date.weekday + 10) / 7).floor();

    // Idempotent Check unless forced
    if (!force) {
      final existing = await (summaryDao.select(summaryDao.db.weeklySummaries)
            ..where((t) => t.year.equals(year) & t.isoWeek.equals(isoWeek)))
          .getSingleOrNull();
      if (existing != null) return; 
    }

    // Determine week bounds (assumes Mon->Sun simple ISO)
    final periodStart = date.subtract(Duration(days: date.weekday - 1)).millisecondsSinceEpoch;
    final periodEnd = date.add(Duration(days: 7 - date.weekday)).millisecondsSinceEpoch;

    // Pull Totals
    final budgetTotals = await budgetDao.getIncomeExpenseTotalsForRange(periodStart, periodEnd);
    final totalIncome = budgetTotals['income'] ?? 0.0;
    final totalExpense = budgetTotals['expense'] ?? 0.0;
    
    // Simplifications per specs for now targeting values not directly requested yet (e.g., debt and volatility via macros)
    // In production phase later we load exact portfolio stats here.
    final totalPortfolioValue = await portfolioDao.getPortfolioValueAt(DateTime.fromMillisecondsSinceEpoch(periodEnd));

    final assets = await portfolioDao.getAssets();
    double avgVolatility = 0.0;
    if (assets.isNotEmpty) {
      avgVolatility = assets.fold(0.0, (sum, a) => sum + (a.volatility ?? 0.0)) / assets.length;
    }
    
    final portfolioReturn = await portfolioDao.calculatePortfolioReturn(
      DateTime.fromMillisecondsSinceEpoch(periodStart),
      DateTime.fromMillisecondsSinceEpoch(periodEnd)
    );
    final sharpe = avgVolatility > 0 ? (portfolioReturn / avgVolatility) : 0.0;
    
    // Note: concentrationScore could use HHI, simplified for now
    double hhi = 0.0;
    final weights = await portfolioDao.getAllocationWeights();
    if (weights.isNotEmpty) {
      hhi = compute.calculateHHI(weights.values.toList());
    }

    final newSummary = WeeklySummariesCompanion.insert(
      id: const Uuid().v4(),
      year: year,
      isoWeek: isoWeek,
      periodStart: periodStart,
      periodEnd: periodEnd,
      totalIncome: totalIncome,
      totalExpense: totalExpense,
      savingsRate: compute.calculateSavingsRate(totalIncome, totalExpense),
      liquidityMonths: 0.0, // Needs deep asset parsing vs avg expenses, 0 is acceptable placeholder for DB schema config
      debtRatio: 0.0,
      portfolioReturn: portfolioReturn,
      volatility: avgVolatility,
      sharpe: sharpe,
      riskScore: compute.calculateRiskScore(
        volatilityScore: RiskNormalization.volatilityScore(avgVolatility),
        concentrationScore: RiskNormalization.concentrationScore(hhi),
        liquidityScore: RiskNormalization.liquidityScore(0.0),
        debtScore: RiskNormalization.debtScore(0.0),
        drawdownScore: RiskNormalization.drawdownScore(0.0),
      ),
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );

    await summaryDao.insertWeeklySummary(newSummary);
  }

  /// Monthly ID is defined by $year-$month
  Future<void> generateMonthlySummary(int year, int month, {bool force = false}) async {
    if (!force) {
      final existing = await (summaryDao.select(summaryDao.db.monthlySummaries)
            ..where((t) => t.year.equals(year) & t.month.equals(month)))
          .getSingleOrNull();

      if (existing != null) return;
    }

    final periodStart = DateTime(year, month, 1).millisecondsSinceEpoch;
    final periodEnd = DateTime(year, month + 1, 1).subtract(const Duration(milliseconds: 1)).millisecondsSinceEpoch;

    final budgetTotals = await budgetDao.getIncomeExpenseTotalsForRange(periodStart, periodEnd);
    final totalIncome = budgetTotals['income'] ?? 0.0;
    final totalExpense = budgetTotals['expense'] ?? 0.0;

    final assets = await portfolioDao.getAssets();
    double avgVolatility = 0.0;
    if (assets.isNotEmpty) {
      avgVolatility = assets.fold(0.0, (sum, a) => sum + (a.volatility ?? 0.0)) / assets.length;
    }
    
    final portfolioReturn = await portfolioDao.calculatePortfolioReturn(
      DateTime.fromMillisecondsSinceEpoch(periodStart),
      DateTime.fromMillisecondsSinceEpoch(periodEnd)
    );
    final sharpe = avgVolatility > 0 ? (portfolioReturn / avgVolatility) : 0.0;
    
    double hhi = 0.0;
    final weights = await portfolioDao.getAllocationWeights();
    if (weights.isNotEmpty) {
      hhi = compute.calculateHHI(weights.values.toList());
    }

    final newSummary = MonthlySummariesCompanion.insert(
      id: const Uuid().v4(),
      year: year,
      month: month,
      periodStart: periodStart,
      periodEnd: periodEnd,
      totalIncome: totalIncome,
      totalExpense: totalExpense,
      savingsRate: compute.calculateSavingsRate(totalIncome, totalExpense),
      liquidityMonths: 0.0, 
      debtRatio: 0.0,
      portfolioReturn: portfolioReturn,
      volatility: avgVolatility,
      sharpe: sharpe,
      riskScore: compute.calculateRiskScore(
        volatilityScore: RiskNormalization.volatilityScore(avgVolatility),
        concentrationScore: RiskNormalization.concentrationScore(hhi),
        liquidityScore: RiskNormalization.liquidityScore(0.0),
        debtScore: RiskNormalization.debtScore(0.0),
        drawdownScore: RiskNormalization.drawdownScore(0.0),
      ),
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );

    await summaryDao.insertMonthlySummary(newSummary);
  }

  /// Drop summaries matching the precise week and month boundaries of a newly ingested event
  Future<void> invalidatePeriod(DateTime date) async {
    final year = date.year;
    final int dayOfYear = int.parse(date.difference(DateTime(year, 1, 1)).inDays.toString());
    final int isoWeek = ((dayOfYear - date.weekday + 10) / 7).floor();
    final month = date.month;

    await summaryDao.deleteWeeklySummary(year, isoWeek);
    await summaryDao.deleteMonthlySummary(year, month);
  }
}

