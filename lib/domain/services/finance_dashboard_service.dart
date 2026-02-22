import '../../data/dao/budget_dao.dart';
import '../../data/dao/debt_dao.dart';
import '../../data/dao/portfolio_dao.dart';
import '../../data/dao/summary_dao.dart';
import '../compute/finance_compute_service.dart';
import '../compute/monte_carlo_service.dart';
import '../compute/risk_normalization.dart';
import '../models/finance_overview.dart';
import 'finance_macro_config_service.dart';
import 'summary_service.dart';

class FinanceDashboardService {
  final PortfolioDao portfolioDao;
  final BudgetDao budgetDao;
  final DebtDao debtDao;
  // SummaryDao and SummaryService included for potential auto-generation and reading historical aggregations
  final SummaryDao summaryDao;
  final SummaryService summaryService;
  final FinanceComputeService computeService;
  final FinanceMacroConfigService macroService;
  final MonteCarloService monteCarloService;

  FinanceDashboardService({
    required this.portfolioDao,
    required this.budgetDao,
    required this.debtDao,
    required this.summaryDao,
    required this.summaryService,
    required this.computeService,
    required this.macroService,
    required this.monteCarloService,
  });

  /// The singular aggregation endpoint for the dashboard UI.
  /// Combines core logic from all DAOs and isolated computation blocks.
  Future<FinanceOverview> getOverview() async {
    // 1. Portfolio
    final totalValue = await portfolioDao.getPortfolioTotalValue();
    final allocation = await portfolioDao.getAllocationWeights();

    // 2. Budget (current month)
    final now = DateTime.now();
    final totals = await budgetDao.getIncomeExpenseTotalsForMonth(now);
    final totalIncome = totals['income'] ?? 0.0;
    final totalExpense = totals['expense'] ?? 0.0;

    final savingsRate = computeService.calculateSavingsRate(totalIncome, totalExpense);

    // 3. Debt
    final totalDebt = await debtDao.getTotalDebt();
    final debtRatio = computeService.calculateDebtRatio(totalDebt, totalValue);

    // 4. Liquidity
    final monthlyExpenseAvg = totalExpense;
    final liquidityMonths = computeService.calculateLiquidityMonths(totalValue, monthlyExpenseAvg);

    // 5. Risk Score computation parts
    final assets = await portfolioDao.getAssets();
    double avgVolatility = 0.0;
    if (assets.isNotEmpty) {
      // Risk is nullable in some usages but Drift generates RealColumn for it so null aware is dead code; simplifying
      avgVolatility = assets.fold(0.0, (sum, a) => sum + a.volatility) / assets.length;
    }
    
    double hhi = 0.0;
    if (allocation.isNotEmpty) {
      hhi = computeService.calculateHHI(allocation.values.toList());
    }

    final riskScore = computeService.calculateRiskScore(
      volatilityScore: RiskNormalization.volatilityScore(avgVolatility),
      concentrationScore: RiskNormalization.concentrationScore(hhi),
      liquidityScore: RiskNormalization.liquidityScore(liquidityMonths),
      debtScore: RiskNormalization.debtScore(debtRatio),
      drawdownScore: RiskNormalization.drawdownScore(0.0), // Simplified to 0 
    );

    // 6. Asynchronous isolated Monte Carlo calculations
    final monteCarloResult = await monteCarloService.runSimulation(
      MonteCarloParams(
        initialPortfolio: totalValue,
        annualReturn: await macroService.getExpectedGrowthRate(),
        volatility: await macroService.getPortfolioVolatility(),
        withdrawalRate: macroService.getWithdrawalRate(),
        years: 20,
        simulations: 1000,
      )
    );

    return FinanceOverview(
      totalPortfolioValue: totalValue,
      allocation: allocation,
      savingsRate: savingsRate,
      debtRatio: debtRatio,
      liquidityMonths: liquidityMonths,
      riskScore: riskScore,
      monteCarloResult: monteCarloResult,
    );
  }
}
