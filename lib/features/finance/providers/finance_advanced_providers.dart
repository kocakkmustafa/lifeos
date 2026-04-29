import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/finance/domain/entities/asset.dart';
import 'package:lifeos/features/finance/domain/services/finance_projection_service.dart';
import 'package:lifeos/features/finance/domain/services/goal_allocation_service.dart';
import 'package:lifeos/features/finance/providers/finance_provider.dart';

// ── FIRE Advanced State ──

final fireWithdrawalRateProvider = StateProvider<double>((ref) => 0.04);
final fireInflationRateProvider = StateProvider<double>((ref) => 0.03);
final fireAdvancedModeProvider = StateProvider<bool>((ref) => false);

// ── Composite Risk Score (derived) ──

final compositeRiskProvider = FutureProvider<CompositeRiskScore>((ref) async {
  final portfolio = await ref.watch(portfolioProvider.future);
  final health = await ref.watch(financialHealthProvider.future);

  return FinanceProjectionService.computeCompositeRisk(
    debtRatio: health.debtToAssetRatio,
    allocation: portfolio.allocation,
    liquidityMonths: health.emergencyFundCoverage,
  );
});

// ── Rebalance Analysis (derived) ──

final rebalanceAnalysisProvider =
    FutureProvider<RebalanceAnalysis>((ref) async {
  final portfolio = await ref.watch(portfolioProvider.future);
  final target = await ref.watch(targetAllocationProvider.future);
  final health = await ref.watch(financialHealthProvider.future);

  return FinanceProjectionService.analyzeRebalance(
    currentAllocation: portfolio.allocation,
    targetAllocation: target,
    totalPortfolioValue: portfolio.totalAssets,
    currentRiskScore: health.riskScore,
  );
});

// ── Monte Carlo (memoized via Riverpod caching) ──

final monteCarloProvider = FutureProvider<MonteCarloResult>((ref) async {
  final fire = await ref.watch(fireProjectionProvider.future);
  final portfolio = await ref.watch(portfolioProvider.future);
  final withdrawalRate = ref.watch(fireWithdrawalRateProvider);
  final inflationRate = ref.watch(fireInflationRateProvider);

  final allocation = portfolio.allocation;
  final meanReturn =
      FinanceProjectionService.weightedExpectedReturn(allocation);
  final volatility =
      FinanceProjectionService.estimatedVolatility(allocation) / 100;
  // Adjust expenses for inflation over 10-year horizon
  final adjustedExpenses = FinanceProjectionService.inflationAdjustedExpenses(
    fire.currentAnnualExpenses,
    inflationRate,
    10,
  );
  final target = FinanceProjectionService.fireTarget(
    adjustedExpenses,
    withdrawalRate,
  );

  return FinanceProjectionService.runMonteCarlo(
    currentPortfolio: fire.currentPortfolioValue,
    annualContribution: fire.requiredMonthlyInvestment * 12,
    meanReturn: meanReturn,
    volatility: volatility,
    targetPortfolio: target,
    maxYears: 30,
  );
});

// ── Portfolio Drift Detection ──

final portfolioDriftProvider = FutureProvider<bool>((ref) async {
  final analysis = await ref.watch(rebalanceAnalysisProvider.future);
  return analysis.driftDetected;
});

// ── Market Regime ──

final marketRegimeProvider = FutureProvider<MarketRegime>((ref) async {
  final portfolio = await ref.watch(portfolioProvider.future);
  final allocation = portfolio.allocation;
  final vol = FinanceProjectionService.estimatedVolatility(allocation) / 100;
  final dailyChange = portfolio.dailyGrowthPercent;
  // Approximate drawdown from history
  double peak = 0;
  double currentDd = 0;
  for (final spot in portfolio.history) {
    if (spot.y > peak) peak = spot.y;
  }
  if (peak > 0 && portfolio.history.isNotEmpty) {
    currentDd = (portfolio.history.last.y - peak) / peak * 100;
  }
  return FinanceProjectionService.detectRegime(
    portfolioVolatility: vol,
    currentDrawdown: currentDd,
    dailyChangePercent: dailyChange,
  );
});

// ── Capital Efficiency ──

final capitalEfficiencyProvider =
    FutureProvider<CapitalEfficiencyResult>((ref) async {
  final portfolio = await ref.watch(portfolioProvider.future);
  final health = await ref.watch(financialHealthProvider.future);
  final allocation = portfolio.allocation;
  final cashPercent = allocation[AssetType.cash] ?? 0;
  final totalAlloc = allocation.values.fold(0.0, (s, v) => s + v);
  final idleCash = totalAlloc > 0 ? cashPercent / totalAlloc * 100 : 0.0;
  final vol = FinanceProjectionService.estimatedVolatility(allocation) / 100;
  final ret = FinanceProjectionService.weightedExpectedReturn(allocation);

  return FinanceProjectionService.computeCapitalEfficiency(
    savingsRate: health.savingsRate,
    idleCashPercent: idleCash,
    portfolioReturn: ret,
    portfolioVolatility: vol > 0 ? vol : 0.01,
    allocationDiversification: health.diversificationScore,
  );
});

// ── Drawdown Analysis ──

final drawdownProvider = FutureProvider<DrawdownResult>((ref) async {
  final portfolio = await ref.watch(portfolioProvider.future);
  final history = portfolio.history.map((s) => s.y).toList();
  return FinanceProjectionService.computeDrawdown(portfolioHistory: history);
});

// ── Stress Test ──

final stressTestProvider = FutureProvider<List<StressTestResult>>((ref) async {
  final fire = await ref.watch(fireProjectionProvider.future);
  final portfolio = await ref.watch(portfolioProvider.future);
  final health = await ref.watch(financialHealthProvider.future);
  final allocation = portfolio.allocation;
  final growthRate = FinanceProjectionService.blendedExpectedReturn(allocation);
  final target = FinanceProjectionService.fireTarget(
    fire.currentAnnualExpenses,
    ref.watch(fireWithdrawalRateProvider),
  );

  return FinanceProjectionService.runStressTests(
    currentPortfolio: portfolio.netWorth,
    annualContribution: fire.requiredMonthlyInvestment * 12,
    currentGrowthRate: growthRate,
    fireTarget: target,
    currentRiskScore: health.riskScore,
  );
});

// ── Inflation Visualizer State ──

final inflationYearsSliderProvider = StateProvider<int>((ref) => 20);

// ══════════════════════════════
//  MAX-LEVEL PROVIDERS
// ══════════════════════════════

// ── Performance Ratios (Extended) ──

final performanceRatiosProvider =
    FutureProvider<PerformanceRatios>((ref) async {
  final portfolio = await ref.watch(portfolioProvider.future);
  final dd = await ref.watch(drawdownProvider.future);
  final allocation = portfolio.allocation;
  final ret = FinanceProjectionService.weightedExpectedReturn(allocation);
  final vol = FinanceProjectionService.estimatedVolatility(allocation) / 100;
  final downDev = FinanceProjectionService.estimateDownsideDeviation(vol);

  // Generate synthetic monthly returns from history for rolling metrics
  final history = portfolio.history.map((s) => s.y).toList();
  final monthlyReturns = <double>[];
  for (int i = 1; i < history.length; i++) {
    if (history[i - 1] > 0) {
      monthlyReturns.add((history[i] - history[i - 1]) / history[i - 1]);
    }
  }

  return FinanceProjectionService.computeExtendedPerformanceRatios(
    annualReturn: ret,
    annualVolatility: vol,
    maxDrawdown: dd.maxDrawdown,
    downsideDeviation: downDev,
    monthlyReturns: monthlyReturns,
  );
});

// ── VaR/CVaR ──

final varCvarProvider = FutureProvider<VarCvarResult>((ref) async {
  final portfolio = await ref.watch(portfolioProvider.future);
  final allocation = portfolio.allocation;
  final annualVol =
      FinanceProjectionService.estimatedVolatility(allocation) / 100;
  final annualRet = FinanceProjectionService.weightedExpectedReturn(allocation);

  return FinanceProjectionService.computeVarCvar(
    portfolioValue: portfolio.totalAssets,
    monthlyReturn: annualRet / 12,
    monthlyVolatility: annualVol / 3.46, // sqrt(12) ≈ 3.46
  );
});

// ── Stability Score ──

final stabilityScoreProvider =
    FutureProvider<PortfolioStabilityScore>((ref) async {
  final perf = await ref.watch(performanceRatiosProvider.future);
  final dd = await ref.watch(drawdownProvider.future);
  final health = await ref.watch(financialHealthProvider.future);

  return FinanceProjectionService.computeStabilityScore(
    sharpeRatio: perf.sharpeRatio,
    maxDrawdown: dd.maxDrawdown,
    liquidityMonths: health.emergencyFundCoverage,
    diversificationScore: health.diversificationScore,
    savingsRate: health.savingsRate,
  );
});

// ── Crisis Elasticity ──

final crisisElasticityProvider =
    FutureProvider<CrisisElasticityResult>((ref) async {
  final portfolio = await ref.watch(portfolioProvider.future);
  final ret =
      FinanceProjectionService.weightedExpectedReturn(portfolio.allocation);

  return FinanceProjectionService.computeCrisisElasticity(annualReturn: ret);
});

// ── Macro Sensitivity ──

final macroSensitivityProvider = FutureProvider<MacroSensitivity>((ref) async {
  final portfolio = await ref.watch(portfolioProvider.future);
  return FinanceProjectionService.computeMacroSensitivity(portfolio.allocation);
});

// ══════════════════════════════════
//  HYBRID VERSION PROVIDERS
// ══════════════════════════════════

// ── Risk Contributions per Asset ──

final riskContributionsProvider =
    FutureProvider<List<AssetRiskContribution>>((ref) async {
  final portfolio = await ref.watch(portfolioProvider.future);
  return FinanceProjectionService.computeRiskContributions(
      portfolio.allocation);
});

// ── Distribution Metrics (Skewness/Kurtosis) ──

final distributionMetricsProvider =
    FutureProvider<DistributionMetrics>((ref) async {
  final portfolio = await ref.watch(portfolioProvider.future);
  final history = portfolio.history.map((s) => s.y).toList();
  final returns = <double>[];
  for (int i = 1; i < history.length; i++) {
    if (history[i - 1] > 0) {
      returns.add((history[i] - history[i - 1]) / history[i - 1]);
    }
  }
  return FinanceProjectionService.computeDistributionMetrics(returns);
});

// ── Transaction Cost Estimate ──

final transactionCostProvider =
    FutureProvider<TransactionCostEstimate>((ref) async {
  final analysis = await ref.watch(rebalanceAnalysisProvider.future);
  final portfolio = await ref.watch(portfolioProvider.future);
  return FinanceProjectionService.estimateTransactionCosts(
    actions: analysis.actions,
    totalPortfolioValue: portfolio.totalAssets,
  );
});

// ── Cashflow Efficiency ──

final cashflowEfficiencyProvider =
    FutureProvider<CashflowEfficiency>((ref) async {
  final portfolio = await ref.watch(portfolioProvider.future);
  final fire = await ref.watch(fireProjectionProvider.future);
  final allocation = portfolio.allocation;
  final cashValue =
      (allocation[AssetType.cash] ?? 0) / 100 * portfolio.totalAssets;
  final ret = FinanceProjectionService.weightedExpectedReturn(allocation);

  return FinanceProjectionService.computeCashflowEfficiency(
    liquidAssets: cashValue,
    totalAssets: portfolio.totalAssets,
    monthlyExpenses: fire.currentAnnualExpenses / 12,
    portfolioReturn: ret,
  );
});

// ── Multi-Goal Capital Engine ──

final financialGoalsProvider = StateProvider<List<FinancialGoal>>((ref) => [
      const FinancialGoal(
        id: 'retirement',
        name: 'Retirement',
        category: GoalCategory.retirement,
        targetAmount: 1000000,
        timeHorizonYears: 25,
        currentAllocation: 50000,
        monthlyContribution: 1000,
      ),
      const FinancialGoal(
        id: 'house',
        name: 'House Down Payment',
        category: GoalCategory.house,
        targetAmount: 200000,
        timeHorizonYears: 7,
        currentAllocation: 15000,
        monthlyContribution: 800,
      ),
      const FinancialGoal(
        id: 'emergency',
        name: 'Emergency Fund',
        category: GoalCategory.emergency,
        targetAmount: 30000,
        timeHorizonYears: 2,
        currentAllocation: 12000,
        monthlyContribution: 500,
      ),
    ]);

final goalAnalysisProvider =
    FutureProvider<List<GoalAnalysisResult>>((ref) async {
  final goals = ref.watch(financialGoalsProvider);
  return GoalAllocationService.analyzeAllGoals(goals);
});
