import 'dart:math';

import 'package:lifeos/features/finance/domain/entities/asset.dart';

/// Results from Monte Carlo simulation.
class MonteCarloResult {
  final double successProbability;
  final double worstCase;
  final double medianOutcome;
  final double percentile90;
  final List<List<double>> fanBands; // [p10, p25, p50, p75, p90] per year

  const MonteCarloResult({
    required this.successProbability,
    required this.worstCase,
    required this.medianOutcome,
    required this.percentile90,
    required this.fanBands,
  });
}

/// Rebalance analysis for a single asset class.
class RebalanceAction {
  final AssetType assetType;
  final double currentWeight;
  final double targetWeight;
  final double deviation;
  final double adjustmentValue; // positive = buy, negative = sell

  const RebalanceAction({
    required this.assetType,
    required this.currentWeight,
    required this.targetWeight,
    required this.deviation,
    required this.adjustmentValue,
  });

  bool get needsRebalance => deviation.abs() > 3.0;
  bool get isCritical => deviation.abs() > 7.0;
}

/// Full rebalance analysis result.
class RebalanceAnalysis {
  final List<RebalanceAction> actions;
  final double maxDeviation;
  final double estimatedRiskChange; // delta in composite risk score
  final bool driftDetected;

  const RebalanceAnalysis({
    required this.actions,
    required this.maxDeviation,
    required this.estimatedRiskChange,
    required this.driftDetected,
  });
}

/// Composite risk score breakdown.
class CompositeRiskScore {
  final double totalScore; // 0-100
  final double debtComponent;
  final double volatilityComponent;
  final double concentrationComponent; // Herfindahl
  final double liquidityComponent;
  final String riskLevel; // Low / Moderate / Elevated / High

  const CompositeRiskScore({
    required this.totalScore,
    required this.debtComponent,
    required this.volatilityComponent,
    required this.concentrationComponent,
    required this.liquidityComponent,
    required this.riskLevel,
  });
}

/// Market regime classification.
enum MarketRegime { expansion, neutral, stress }

/// Capital efficiency score breakdown.
class CapitalEfficiencyResult {
  final double totalScore; // 0-100
  final double savingsScore;
  final double liquidityEfficiency;
  final double riskAdjustedReturn;
  final double allocationOptimization;
  final String interpretation;

  const CapitalEfficiencyResult({
    required this.totalScore,
    required this.savingsScore,
    required this.liquidityEfficiency,
    required this.riskAdjustedReturn,
    required this.allocationOptimization,
    required this.interpretation,
  });
}

/// Drawdown analysis result.
class DrawdownResult {
  final double maxDrawdown;
  final double currentDrawdown;
  final int estimatedRecoveryMonths;
  final List<double> drawdownCurve; // monthly drawdown %

  const DrawdownResult({
    required this.maxDrawdown,
    required this.currentDrawdown,
    required this.estimatedRecoveryMonths,
    required this.drawdownCurve,
  });
}

/// Risk-adjusted performance ratios.
class PerformanceRatios {
  final double sharpeRatio;
  final double sortinoRatio;
  final double calmarRatio;
  final double informationRatio;
  final double timeWeightedReturn;
  final double moneyWeightedReturn;
  final double rollingSharpe12M;
  final double rollingVolatility12M;
  final String sharpeLabel;

  const PerformanceRatios({
    required this.sharpeRatio,
    required this.sortinoRatio,
    required this.calmarRatio,
    required this.informationRatio,
    this.timeWeightedReturn = 0,
    this.moneyWeightedReturn = 0,
    this.rollingSharpe12M = 0,
    this.rollingVolatility12M = 0,
    required this.sharpeLabel,
  });
}

/// Risk contribution per asset.
class AssetRiskContribution {
  final AssetType assetType;
  final double weight;
  final double marginalContribution;
  final double riskPercent; // % of total portfolio risk

  const AssetRiskContribution({
    required this.assetType,
    required this.weight,
    required this.marginalContribution,
    required this.riskPercent,
  });
}

/// Distribution shape metrics.
class DistributionMetrics {
  final double skewness;
  final double kurtosis;
  final String interpretation;

  const DistributionMetrics({
    required this.skewness,
    required this.kurtosis,
    required this.interpretation,
  });
}

/// Transaction cost estimate for rebalancing.
class TransactionCostEstimate {
  final double spreadCost;
  final double commissionCost;
  final double estimatedTaxCost;
  final double totalCost;

  const TransactionCostEstimate({
    required this.spreadCost,
    required this.commissionCost,
    required this.estimatedTaxCost,
    required this.totalCost,
  });
}

/// Cash flow efficiency metrics.
class CashflowEfficiency {
  final double cashDragPercent;
  final double runwayMonths;

  const CashflowEfficiency({
    required this.cashDragPercent,
    required this.runwayMonths,
  });
}

/// VaR / CVaR result.
class VarCvarResult {
  final double var95; // 95% confidence
  final double cvar95; // expected shortfall
  final String interpretation;

  const VarCvarResult({
    required this.var95,
    required this.cvar95,
    required this.interpretation,
  });
}

/// Portfolio stability meta score.
class PortfolioStabilityScore {
  final double totalScore;
  final double riskAdjComponent;
  final double drawdownComponent;
  final double liquidityComponent;
  final double diversComponent;
  final double savingsComponent;

  const PortfolioStabilityScore({
    required this.totalScore,
    required this.riskAdjComponent,
    required this.drawdownComponent,
    required this.liquidityComponent,
    required this.diversComponent,
    required this.savingsComponent,
  });
}

/// Crisis elasticity result.
class CrisisElasticityResult {
  final double recoveryYears20;
  final double recoveryYears40;

  const CrisisElasticityResult({
    required this.recoveryYears20,
    required this.recoveryYears40,
  });
}

/// Macro sensitivity scores.
class MacroSensitivity {
  final double interestRateSens;
  final double inflationSens;
  final double equityBeta;
  final double cryptoBeta;

  const MacroSensitivity({
    required this.interestRateSens,
    required this.inflationSens,
    required this.equityBeta,
    required this.cryptoBeta,
  });
}

/// Stress test scenario result.
class StressTestResult {
  final String scenarioName;
  final double shockPercent;
  final double portfolioAfter;
  final double portfolioLoss;
  final int fireDateShiftYears;
  final double riskScoreAfter;

  const StressTestResult({
    required this.scenarioName,
    required this.shockPercent,
    required this.portfolioAfter,
    required this.portfolioLoss,
    required this.fireDateShiftYears,
    required this.riskScoreAfter,
  });
}

/// Pure computation service — no Flutter dependencies, memoizable.
class FinanceProjectionService {
  // ── FIRE Projection ──

  /// Future Value with compound growth + regular contributions.
  /// FV = PV*(1+r)^n + PMT*[((1+r)^n - 1)/r]
  static double futureValue(
      double pv, double annualContribution, double r, int n) {
    if (r <= 0) return pv + annualContribution * n;
    return pv * pow(1 + r, n) + annualContribution * ((pow(1 + r, n) - 1) / r);
  }

  /// Years until portfolio reaches target.
  static int yearsToTarget(
      double pv, double annualContribution, double r, double target) {
    if (target <= pv) return 0;
    if (r <= 0 && annualContribution <= 0) return 999;
    for (int n = 1; n <= 100; n++) {
      if (futureValue(pv, annualContribution, r, n) >= target) return n;
    }
    return 100;
  }

  /// FIRE target = annual expenses / withdrawal rate.
  static double fireTarget(double annualExpenses, double withdrawalRate) {
    if (withdrawalRate <= 0) return double.infinity;
    return annualExpenses / withdrawalRate;
  }

  /// Inflation-adjusted future expenses.
  static double inflationAdjustedExpenses(
      double currentExpenses, double inflationRate, int years) {
    return currentExpenses * pow(1 + inflationRate, years);
  }

  /// Weighted expected return based on allocation.
  static double weightedExpectedReturn(Map<AssetType, double> allocation) {
    if (allocation.isEmpty) return 0.08;
    const expectedReturns = {
      AssetType.crypto: 0.15,
      AssetType.stock: 0.08,
      AssetType.etf: 0.07,
      AssetType.gold: 0.04,
      AssetType.realEstate: 0.06,
      AssetType.cash: 0.02,
    };
    double totalWeight = 0;
    double weightedSum = 0;
    for (final e in allocation.entries) {
      final ret = expectedReturns[e.key] ?? 0.05;
      weightedSum += e.value * ret;
      totalWeight += e.value;
    }
    return totalWeight > 0 ? weightedSum / totalWeight : 0.08;
  }

  /// Portfolio volatility estimate from allocation.
  static double estimatedVolatility(Map<AssetType, double> allocation) {
    if (allocation.isEmpty) return 0.15;
    const assetVolatility = {
      AssetType.crypto: 0.60,
      AssetType.stock: 0.18,
      AssetType.etf: 0.14,
      AssetType.gold: 0.12,
      AssetType.realEstate: 0.10,
      AssetType.cash: 0.01,
    };
    double totalWeight = 0;
    double weightedVar = 0;
    for (final e in allocation.entries) {
      final vol = assetVolatility[e.key] ?? 0.15;
      final w = e.value;
      weightedVar += w * w * vol * vol;
      totalWeight += w;
    }
    if (totalWeight <= 0) return 0.15;
    return sqrt(weightedVar) / totalWeight * 100;
  }

  // ── Monte Carlo ──

  /// Run Monte Carlo simulation (1000 paths).
  static MonteCarloResult runMonteCarlo({
    required double currentPortfolio,
    required double annualContribution,
    required double meanReturn,
    required double volatility,
    required double targetPortfolio,
    required int maxYears,
    int simulations = 1000,
  }) {
    final rng = Random(42); // deterministic seed for reproducibility
    final allFinalValues = <double>[];
    int successCount = 0;

    // For fan chart: collect values at each year
    final yearlyValues = List.generate(maxYears + 1, (_) => <double>[]);

    for (int sim = 0; sim < simulations; sim++) {
      double portfolio = currentPortfolio;
      yearlyValues[0].add(portfolio);
      bool hitTarget = false;

      for (int year = 1; year <= maxYears; year++) {
        // Log-normal return
        final z = _boxMullerZ(rng);
        final annualReturn = meanReturn + volatility * z;
        portfolio = portfolio * (1 + annualReturn) + annualContribution;
        if (portfolio < 0) portfolio = 0;
        yearlyValues[year].add(portfolio);
        if (portfolio >= targetPortfolio) hitTarget = true;
      }

      allFinalValues.add(portfolio);
      if (hitTarget) successCount++;
    }

    allFinalValues.sort();

    // Build fan bands: p10, p25, p50, p75, p90
    final fanBands = <List<double>>[];
    for (int year = 0; year <= maxYears; year++) {
      final vals = yearlyValues[year]..sort();
      if (vals.isEmpty) {
        fanBands.add([0, 0, 0, 0, 0]);
        continue;
      }
      fanBands.add([
        _percentile(vals, 10),
        _percentile(vals, 25),
        _percentile(vals, 50),
        _percentile(vals, 75),
        _percentile(vals, 90),
      ]);
    }

    return MonteCarloResult(
      successProbability: successCount / simulations * 100,
      worstCase: allFinalValues.first,
      medianOutcome: _percentile(allFinalValues, 50),
      percentile90: _percentile(allFinalValues, 90),
      fanBands: fanBands,
    );
  }

  static double _boxMullerZ(Random rng) {
    final u1 = rng.nextDouble();
    final u2 = rng.nextDouble();
    return sqrt(-2 * log(u1 == 0 ? 0.0001 : u1)) * cos(2 * pi * u2);
  }

  static double _percentile(List<double> sorted, int p) {
    if (sorted.isEmpty) return 0;
    final idx =
        ((p / 100) * (sorted.length - 1)).round().clamp(0, sorted.length - 1);
    return sorted[idx];
  }

  // ── Rebalance Analysis ──

  static RebalanceAnalysis analyzeRebalance({
    required Map<AssetType, double> currentAllocation,
    required Map<AssetType, double> targetAllocation,
    required double totalPortfolioValue,
    required double currentRiskScore,
  }) {
    final actions = <RebalanceAction>[];
    double maxDev = 0;

    final allKeys = {...currentAllocation.keys, ...targetAllocation.keys};
    for (final key in allKeys) {
      final current = currentAllocation[key] ?? 0.0;
      final target = targetAllocation[key] ?? 0.0;
      final deviation = current - target;
      final adjustmentValue = totalPortfolioValue * (target - current) / 100;

      actions.add(RebalanceAction(
        assetType: key,
        currentWeight: current,
        targetWeight: target,
        deviation: deviation,
        adjustmentValue: adjustmentValue,
      ));

      if (deviation.abs() > maxDev) maxDev = deviation.abs();
    }

    // Estimate risk change after rebalance (simplified)
    final riskChange = maxDev > 7
        ? -5.0
        : maxDev > 3
            ? -2.0
            : 0.0;

    return RebalanceAnalysis(
      actions: actions,
      maxDeviation: maxDev,
      estimatedRiskChange: riskChange,
      driftDetected: maxDev > 5.0,
    );
  }

  // ── Composite Risk Score ──

  static CompositeRiskScore computeCompositeRisk({
    required double debtRatio,
    required Map<AssetType, double> allocation,
    required double liquidityMonths,
  }) {
    // Debt component (0-100): higher debt = higher risk
    final debtScore = (debtRatio * 100).clamp(0.0, 100.0);

    // Volatility component (0-100)
    final vol = estimatedVolatility(allocation);
    final volScore = (vol / 0.6 * 100).clamp(0.0, 100.0);

    // Concentration Index (Herfindahl): sum of squared weights
    final totalAlloc = allocation.values.fold(0.0, (s, v) => s + v);
    double hhi = 0;
    if (totalAlloc > 0) {
      for (final v in allocation.values) {
        final w = v / totalAlloc;
        hhi += w * w;
      }
    }
    // HHI ranges 1/N to 1; normalize to 0-100
    final n = allocation.length;
    final minHhi = n > 0 ? 1.0 / n : 1.0;
    final concScore = n > 1
        ? ((hhi - minHhi) / (1.0 - minHhi) * 100).clamp(0.0, 100.0)
        : 100.0;

    // Liquidity risk: fewer months = higher risk
    final liqScore = ((6 - liquidityMonths).clamp(0.0, 6.0) / 6 * 100);

    // Composite: 0.4*debt + 0.3*vol + 0.2*conc + 0.1*liq
    final composite =
        0.4 * debtScore + 0.3 * volScore + 0.2 * concScore + 0.1 * liqScore;
    final total = composite.clamp(0.0, 100.0);

    String level;
    if (total < 25) {
      level = 'Low';
    } else if (total < 50) {
      level = 'Moderate';
    } else if (total < 75) {
      level = 'Elevated';
    } else {
      level = 'High';
    }

    return CompositeRiskScore(
      totalScore: total,
      debtComponent: debtScore,
      volatilityComponent: volScore,
      concentrationComponent: concScore,
      liquidityComponent: liqScore,
      riskLevel: level,
    );
  }

  // ── Institutional Forward Return Blending ──

  /// Institutional forecasts by asset class (annualized %).
  static const Map<AssetType, double> institutionalForecasts = {
    AssetType.stock: 0.07,
    AssetType.etf: 0.065,
    AssetType.crypto: 0.12,
    AssetType.gold: 0.04,
    AssetType.realEstate: 0.055,
    AssetType.cash: 0.025,
  };

  /// Blended expected return = 0.7 * historical + 0.3 * institutional.
  static double blendedExpectedReturn(Map<AssetType, double> allocation) {
    final historical = weightedExpectedReturn(allocation);
    if (allocation.isEmpty) return historical;

    double totalWeight = 0;
    double instSum = 0;
    for (final e in allocation.entries) {
      final inst = institutionalForecasts[e.key] ?? 0.05;
      instSum += e.value * inst;
      totalWeight += e.value;
    }
    final institutional = totalWeight > 0 ? instSum / totalWeight : 0.06;
    return 0.7 * historical + 0.3 * institutional;
  }

  // ── Market Regime ──

  /// Determine market regime from portfolio metrics.
  static MarketRegime detectRegime({
    required double portfolioVolatility, // 0-1 scale
    required double currentDrawdown, // negative %
    required double dailyChangePercent,
  }) {
    // Stress: drawdown > 15% or vol spike
    if (currentDrawdown < -15 || portfolioVolatility > 0.35) {
      return MarketRegime.stress;
    }
    // Expansion: positive momentum and low vol
    if (dailyChangePercent > 0 && portfolioVolatility < 0.15) {
      return MarketRegime.expansion;
    }
    return MarketRegime.neutral;
  }

  // ── Capital Efficiency ──

  static CapitalEfficiencyResult computeCapitalEfficiency({
    required double savingsRate,
    required double idleCashPercent,
    required double portfolioReturn,
    required double portfolioVolatility,
    required double allocationDiversification, // 0-100
  }) {
    // Savings score: 0-100 (target 20%+)
    final savingsScore = (savingsRate / 30 * 100).clamp(0.0, 100.0);

    // Liquidity efficiency: too much idle cash is inefficient
    final liqEff = ((20 - idleCashPercent).clamp(0.0, 20.0) / 20 * 100);

    // Risk-adjusted return (Sharpe-like): return / vol
    final sharpe =
        portfolioVolatility > 0 ? (portfolioReturn / portfolioVolatility) : 0.0;
    final riskAdjScore = (sharpe / 1.5 * 100).clamp(0.0, 100.0);

    // Allocation optimization
    final allocScore = allocationDiversification.clamp(0.0, 100.0);

    final total = 0.3 * savingsScore +
        0.25 * liqEff +
        0.25 * riskAdjScore +
        0.2 * allocScore;

    String interpretation;
    if (total >= 80) {
      interpretation = 'Highly efficient capital deployment';
    } else if (total >= 60) {
      interpretation = 'Good efficiency, minor optimization possible';
    } else if (total >= 40) {
      interpretation =
          'Capital underutilized — review idle cash and allocation';
    } else {
      interpretation = 'Significant capital inefficiency detected';
    }

    return CapitalEfficiencyResult(
      totalScore: total.clamp(0.0, 100.0),
      savingsScore: savingsScore,
      liquidityEfficiency: liqEff,
      riskAdjustedReturn: riskAdjScore,
      allocationOptimization: allocScore,
      interpretation: interpretation,
    );
  }

  // ── Drawdown Analysis ──

  static DrawdownResult computeDrawdown({
    required List<double> portfolioHistory, // monthly values
  }) {
    if (portfolioHistory.length < 2) {
      return const DrawdownResult(
        maxDrawdown: 0,
        currentDrawdown: 0,
        estimatedRecoveryMonths: 0,
        drawdownCurve: [],
      );
    }

    double peak = portfolioHistory.first;
    double maxDd = 0;
    final ddCurve = <double>[];

    for (final value in portfolioHistory) {
      if (value > peak) peak = value;
      final dd = (value - peak) / peak * 100;
      ddCurve.add(dd);
      if (dd < maxDd) maxDd = dd;
    }

    final currentDd = ddCurve.last;

    // Estimate recovery time: months to recover at avg growth rate
    int recoveryMonths = 0;
    if (currentDd < -1) {
      final avgMonthlyGrowth = portfolioHistory.length > 1
          ? (portfolioHistory.last / portfolioHistory.first - 1) /
              portfolioHistory.length
          : 0.005;
      if (avgMonthlyGrowth > 0) {
        final deficit = peak - portfolioHistory.last;
        recoveryMonths = (deficit / (portfolioHistory.last * avgMonthlyGrowth))
            .ceil()
            .clamp(0, 120);
      } else {
        recoveryMonths = 999;
      }
    }

    return DrawdownResult(
      maxDrawdown: maxDd,
      currentDrawdown: currentDd,
      estimatedRecoveryMonths: recoveryMonths,
      drawdownCurve: ddCurve,
    );
  }

  // ── Herfindahl Concentration Index ──

  static double herfindahlIndex(Map<AssetType, double> allocation) {
    final total = allocation.values.fold(0.0, (s, v) => s + v);
    if (total <= 0) return 1.0;
    double hhi = 0;
    for (final v in allocation.values) {
      final w = v / total;
      hhi += w * w;
    }
    return hhi;
  }

  /// Max single-asset weight.
  static double maxConcentration(Map<AssetType, double> allocation) {
    final total = allocation.values.fold(0.0, (s, v) => s + v);
    if (total <= 0) return 100;
    double maxW = 0;
    for (final v in allocation.values) {
      final w = v / total * 100;
      if (w > maxW) maxW = w;
    }
    return maxW;
  }

  // ── Inflation Impact ──

  static double inflationErodedValue(
      double nominal, double inflationRate, int years) {
    if (inflationRate <= 0) return nominal;
    return nominal / pow(1 + inflationRate, years);
  }

  // ── Portfolio Stress Test ──

  static List<StressTestResult> runStressTests({
    required double currentPortfolio,
    required double annualContribution,
    required double currentGrowthRate,
    required double fireTarget,
    required double currentRiskScore,
  }) {
    const scenarios = [
      {'name': '2008 Financial Crisis', 'shock': -0.35},
      {'name': 'COVID Pandemic', 'shock': -0.20},
      {'name': 'Crypto Winter', 'shock': -0.60},
      {'name': 'Stagflation', 'shock': -0.15},
    ];

    return scenarios.map((s) {
      final shock = s['shock'] as double;
      final name = s['name'] as String;
      final portfolioAfter = currentPortfolio * (1 + shock);
      final loss = currentPortfolio - portfolioAfter;

      // FIRE date shift: recalculate years with reduced portfolio
      final baseYears = yearsToTarget(
          currentPortfolio, annualContribution, currentGrowthRate, fireTarget);
      final shockedYears = yearsToTarget(
          portfolioAfter.clamp(0, double.infinity),
          annualContribution,
          currentGrowthRate,
          fireTarget);
      final shift = shockedYears - baseYears;

      // Risk score increase estimate
      final riskAfter = (currentRiskScore + shock.abs() * 30).clamp(0.0, 100.0);

      return StressTestResult(
        scenarioName: name,
        shockPercent: shock * 100,
        portfolioAfter: portfolioAfter.clamp(0, double.infinity),
        portfolioLoss: loss,
        fireDateShiftYears: shift,
        riskScoreAfter: riskAfter,
      );
    }).toList();
  }

  // ── Behavioral Insights ──

  /// Generate data-driven behavioral finance insights.
  static List<String> generateBehavioralInsights({
    required double savingsRate,
    required double savingsRateLastQuarter,
    required double riskScore,
    required double riskScoreLastMonth,
    required double expenseGrowth,
    required double incomeGrowth,
    required double portfolioVolatility,
  }) {
    final insights = <String>[];

    // Savings drop during volatility spike
    if (portfolioVolatility > 0.25 &&
        savingsRate < savingsRateLastQuarter - 3) {
      insights.add(
          'Savings rate dropped ${(savingsRateLastQuarter - savingsRate).toStringAsFixed(1)}% during high volatility — avoid panic-driven behavioral shifts.');
    }

    // Expense increase after income boost
    if (incomeGrowth > 5 && expenseGrowth > incomeGrowth * 0.5) {
      insights.add(
          'Lifestyle inflation detected: expenses grew ${expenseGrowth.toStringAsFixed(0)}% alongside ${incomeGrowth.toStringAsFixed(0)}% income increase.');
    }

    // Risk appetite shift
    if ((riskScore - riskScoreLastMonth).abs() > 10) {
      final direction =
          riskScore > riskScoreLastMonth ? 'increased' : 'decreased';
      insights.add(
          'Risk appetite $direction significantly (${(riskScore - riskScoreLastMonth).abs().toStringAsFixed(0)} pts) — reassess alignment with long-term strategy.');
    }

    // Positive reinforcement
    if (savingsRate > 25 && savingsRate > savingsRateLastQuarter) {
      insights.add(
          'Savings discipline strengthening: rate up ${(savingsRate - savingsRateLastQuarter).toStringAsFixed(1)}% quarter-over-quarter.');
    }

    // Low diversification warning during growth
    if (portfolioVolatility < 0.10 && riskScore > 50) {
      insights.add(
          'Portfolio risk elevated despite low market volatility — hidden concentration risk detected.');
    }

    if (insights.isEmpty) {
      insights.add(
          'No significant behavioral patterns detected. Portfolio behavior is consistent.');
    }

    return insights;
  }

  // ══════════════════════════════════════════════════════
  //  MAX-LEVEL ADDITIONS
  // ══════════════════════════════════════════════════════

  // ── 1. Performance Ratios ──

  static const double _riskFreeRate = 0.04; // 4% T-bill proxy

  static PerformanceRatios computePerformanceRatios({
    required double annualReturn,
    required double annualVolatility,
    required double maxDrawdown,
    required double downsideDeviation,
    double benchmarkReturn = 0.08,
    double trackingError = 0.05,
  }) {
    final sharpe = annualVolatility > 0
        ? (annualReturn - _riskFreeRate) / annualVolatility
        : 0.0;
    final sortino = downsideDeviation > 0
        ? (annualReturn - _riskFreeRate) / downsideDeviation
        : 0.0;
    final calmar =
        maxDrawdown.abs() > 0 ? annualReturn / maxDrawdown.abs() : 0.0;
    final info = trackingError > 0
        ? (annualReturn - benchmarkReturn) / trackingError
        : 0.0;

    String label;
    if (sharpe >= 2) {
      label = 'Excellent';
    } else if (sharpe >= 1) {
      label = 'Good';
    } else if (sharpe >= 0.5) {
      label = 'Average';
    } else {
      label = 'Poor';
    }

    return PerformanceRatios(
      sharpeRatio: sharpe,
      sortinoRatio: sortino,
      calmarRatio: calmar,
      informationRatio: info,
      sharpeLabel: label,
    );
  }

  /// Extended performance ratios with TWR, IRR, rolling metrics.
  static PerformanceRatios computeExtendedPerformanceRatios({
    required double annualReturn,
    required double annualVolatility,
    required double maxDrawdown,
    required double downsideDeviation,
    required List<double> monthlyReturns,
    double benchmarkReturn = 0.08,
    double trackingError = 0.05,
  }) {
    final base = computePerformanceRatios(
      annualReturn: annualReturn,
      annualVolatility: annualVolatility,
      maxDrawdown: maxDrawdown,
      downsideDeviation: downsideDeviation,
      benchmarkReturn: benchmarkReturn,
      trackingError: trackingError,
    );

    // Time-Weighted Return (geometric chain of monthly returns)
    double twr = 1.0;
    for (final r in monthlyReturns) {
      twr *= (1 + r);
    }
    final twrAnnualized = monthlyReturns.length >= 12
        ? pow(twr, 12.0 / monthlyReturns.length) - 1
        : twr - 1;

    // Money-Weighted Return (simplified IRR via Newton's method)
    final irr = _approximateIRR(monthlyReturns);

    // Rolling 12M Sharpe
    double rollingSharpe = 0;
    double rollingVol = 0;
    if (monthlyReturns.length >= 12) {
      final last12 = monthlyReturns.sublist(monthlyReturns.length - 12);
      final mean12 = last12.fold(0.0, (s, v) => s + v) / 12;
      final var12 =
          last12.fold(0.0, (s, v) => s + (v - mean12) * (v - mean12)) / 12;
      rollingVol = sqrt(var12) * sqrt(12); // annualize
      rollingSharpe =
          rollingVol > 0 ? (mean12 * 12 - _riskFreeRate) / rollingVol : 0;
    }

    return PerformanceRatios(
      sharpeRatio: base.sharpeRatio,
      sortinoRatio: base.sortinoRatio,
      calmarRatio: base.calmarRatio,
      informationRatio: base.informationRatio,
      timeWeightedReturn: twrAnnualized.toDouble(),
      moneyWeightedReturn: irr,
      rollingSharpe12M: rollingSharpe,
      rollingVolatility12M: rollingVol,
      sharpeLabel: base.sharpeLabel,
    );
  }

  /// Approximate IRR using Newton's method on monthly returns.
  static double _approximateIRR(List<double> monthlyReturns) {
    if (monthlyReturns.isEmpty) return 0;
    // Simplified: geometric mean annualized
    double product = 1;
    for (final r in monthlyReturns) {
      product *= (1 + r);
    }
    if (product <= 0) return -1;
    final n = monthlyReturns.length;
    return pow(product, 12.0 / n).toDouble() - 1;
  }

  /// Estimate downside deviation from volatility (simplified).
  static double estimateDownsideDeviation(double vol) {
    return vol * 0.7; // downside typically ~70% of total vol
  }

  // ── Risk Contribution per Asset ──

  static List<AssetRiskContribution> computeRiskContributions(
      Map<AssetType, double> allocation) {
    const assetVolatility = {
      AssetType.crypto: 0.60,
      AssetType.stock: 0.18,
      AssetType.etf: 0.14,
      AssetType.gold: 0.12,
      AssetType.realEstate: 0.10,
      AssetType.cash: 0.01,
    };

    final total = allocation.values.fold(0.0, (s, v) => s + v);
    if (total <= 0) return [];

    // RC_i = w_i * σ_i * (w_i * σ_i) / σ_portfolio
    double portfolioVar = 0;
    final contributions = <AssetRiskContribution>[];

    for (final e in allocation.entries) {
      final w = e.value / total;
      final vol = assetVolatility[e.key] ?? 0.15;
      portfolioVar += w * w * vol * vol;
    }
    final portfolioVol = sqrt(portfolioVar);

    for (final e in allocation.entries) {
      final w = e.value / total;
      final vol = assetVolatility[e.key] ?? 0.15;
      final marginal = w * vol * vol / (portfolioVol > 0 ? portfolioVol : 1);
      final pct = portfolioVol > 0 ? (w * marginal / portfolioVol) * 100 : 0.0;

      contributions.add(AssetRiskContribution(
        assetType: e.key,
        weight: w * 100,
        marginalContribution: marginal,
        riskPercent: pct,
      ));
    }

    contributions.sort((a, b) => b.riskPercent.compareTo(a.riskPercent));
    return contributions;
  }

  // ── Skewness & Kurtosis ──

  static DistributionMetrics computeDistributionMetrics(List<double> returns) {
    if (returns.length < 4) {
      return const DistributionMetrics(
        skewness: 0,
        kurtosis: 3,
        interpretation: 'Insufficient data',
      );
    }

    final n = returns.length.toDouble();
    final mean = returns.fold(0.0, (s, v) => s + v) / n;
    double m2 = 0, m3 = 0, m4 = 0;
    for (final r in returns) {
      final d = r - mean;
      m2 += d * d;
      m3 += d * d * d;
      m4 += d * d * d * d;
    }
    m2 /= n;
    m3 /= n;
    m4 /= n;

    final stddev = sqrt(m2);
    final skew = stddev > 0 ? m3 / (stddev * stddev * stddev) : 0.0;
    final kurt = m2 > 0 ? m4 / (m2 * m2) : 3.0;

    String interp;
    if (skew < -0.5 && kurt > 4) {
      interp =
          'Left-skewed with fat tails — higher crash risk than normal distribution suggests.';
    } else if (skew > 0.5) {
      interp =
          'Right-skewed returns — occasional large gains offset moderate losses.';
    } else if (kurt > 4) {
      interp =
          'Leptokurtic (fat tails) — extreme events more likely than expected.';
    } else {
      interp = 'Near-normal distribution — standard risk metrics are reliable.';
    }

    return DistributionMetrics(
      skewness: skew,
      kurtosis: kurt,
      interpretation: interp,
    );
  }

  // ── Transaction Cost Simulation ──

  static TransactionCostEstimate estimateTransactionCosts({
    required List<RebalanceAction> actions,
    required double totalPortfolioValue,
  }) {
    const assetSpread = {
      AssetType.stock: 0.001, // 10bps
      AssetType.etf: 0.0005, // 5bps
      AssetType.crypto: 0.003, // 30bps
      AssetType.gold: 0.002,
      AssetType.realEstate: 0.01, // 100bps
      AssetType.cash: 0.0,
    };
    const commissionRate = 0.001; // 10bps flat
    const capitalGainsTaxRate = 0.15;

    double spread = 0, commission = 0, tax = 0;
    for (final a in actions) {
      if (!a.needsRebalance) continue;
      final tradeValue = a.adjustmentValue.abs();
      spread += tradeValue * (assetSpread[a.assetType] ?? 0.001);
      commission += tradeValue * commissionRate;
      // Tax only on sells with assumed 20% gain
      if (a.adjustmentValue < 0) {
        tax += tradeValue * 0.20 * capitalGainsTaxRate;
      }
    }

    return TransactionCostEstimate(
      spreadCost: spread,
      commissionCost: commission,
      estimatedTaxCost: tax,
      totalCost: spread + commission + tax,
    );
  }

  // ── Cash Flow Efficiency ──

  static CashflowEfficiency computeCashflowEfficiency({
    required double liquidAssets,
    required double totalAssets,
    required double monthlyExpenses,
    required double portfolioReturn,
  }) {
    // Cash drag: opportunity cost of holding cash vs investing
    final cashPercent =
        totalAssets > 0 ? (liquidAssets / totalAssets) * 100 : 0.0;
    final cashDrag = cashPercent * portfolioReturn; // lost return per year

    // Runway: months of expenses covered by liquid assets
    final runway = monthlyExpenses > 0 ? liquidAssets / monthlyExpenses : 0.0;

    return CashflowEfficiency(
      cashDragPercent: cashDrag,
      runwayMonths: runway,
    );
  }

  // ── 2. Beta & Correlation ──

  /// Portfolio beta vs market proxy.
  static double portfolioBeta(Map<AssetType, double> allocation) {
    const assetBetas = {
      AssetType.stock: 1.0,
      AssetType.etf: 0.95,
      AssetType.crypto: 1.8,
      AssetType.gold: 0.05,
      AssetType.realEstate: 0.45,
      AssetType.cash: 0.0,
    };
    final total = allocation.values.fold(0.0, (s, v) => s + v);
    if (total <= 0) return 1.0;
    double weighted = 0;
    for (final e in allocation.entries) {
      weighted += (e.value / total) * (assetBetas[e.key] ?? 0.5);
    }
    return weighted;
  }

  /// Correlation matrix between asset types (simplified model).
  static Map<String, double> correlationMatrix(List<AssetType> types) {
    const corr = {
      'stock-etf': 0.92,
      'stock-crypto': 0.35,
      'stock-gold': -0.05,
      'stock-realEstate': 0.55,
      'stock-cash': 0.0,
      'etf-crypto': 0.30,
      'etf-gold': -0.03,
      'etf-realEstate': 0.50,
      'etf-cash': 0.0,
      'crypto-gold': 0.10,
      'crypto-realEstate': 0.15,
      'crypto-cash': 0.0,
      'gold-realEstate': 0.15,
      'gold-cash': 0.0,
      'realEstate-cash': 0.0,
    };

    final result = <String, double>{};
    for (int i = 0; i < types.length; i++) {
      for (int j = i; j < types.length; j++) {
        final a = types[i].name;
        final b = types[j].name;
        if (i == j) {
          result['$a-$b'] = 1.0;
        } else {
          final key1 = '$a-$b';
          final key2 = '$b-$a';
          result[key1] = corr[key1] ?? corr[key2] ?? 0.2;
        }
      }
    }
    return result;
  }

  // ── 3. VaR & CVaR ──

  static VarCvarResult computeVarCvar({
    required double portfolioValue,
    required double monthlyReturn,
    required double monthlyVolatility,
  }) {
    // VaR(95%) = μ - Z_0.95 * σ (1-month horizon)
    const z95 = 1.645;
    final var95 = -(monthlyReturn - z95 * monthlyVolatility) * portfolioValue;
    // CVaR ≈ tail mean beyond VaR (approximate)
    final cvar95 = var95 * 1.25; // standard approximation for normal

    final pctLoss = var95 / portfolioValue * 100;

    return VarCvarResult(
      var95: var95,
      cvar95: cvar95,
      interpretation:
          'In worst 5% cases, expected 1M loss ≈ ${pctLoss.toStringAsFixed(1)}%',
    );
  }

  // ── 4. Sequence of Returns Risk ──

  /// Probability of early ruin (negative returns in first 5 years).
  static double sequenceOfReturnsRisk({
    required double meanReturn,
    required double volatility,
    required double withdrawalRate,
    int simulations = 1000,
  }) {
    final rng = Random(99);
    int earlyRuinCount = 0;

    for (int s = 0; s < simulations; s++) {
      double portfolio = 1.0; // normalized
      bool ruined = false;
      for (int y = 1; y <= 5; y++) {
        final z = _boxMullerZ(rng);
        final r = meanReturn + volatility * z;
        portfolio = portfolio * (1 + r) - withdrawalRate;
        if (portfolio <= 0) {
          ruined = true;
          break;
        }
      }
      if (ruined) earlyRuinCount++;
    }

    return earlyRuinCount / simulations * 100;
  }

  // ── 5. Efficient Frontier ──

  /// Generate efficient frontier points (simplified mean-variance).
  static List<List<double>> efficientFrontierPoints({
    required Map<AssetType, double> allocation,
  }) {
    final baseReturn = weightedExpectedReturn(allocation);
    final baseVol = estimatedVolatility(allocation) / 100;

    // Generate points along the frontier
    final points = <List<double>>[];
    for (double riskMult = 0.3; riskMult <= 2.5; riskMult += 0.1) {
      final vol = baseVol * riskMult;
      // Simplified: return scales sub-linearly with risk
      final ret = _riskFreeRate + (baseReturn - _riskFreeRate) * sqrt(riskMult);
      points.add([vol * 100, ret * 100]); // [risk%, return%]
    }
    return points;
  }

  /// Current portfolio position on the frontier.
  static List<double> portfolioFrontierPosition(
      Map<AssetType, double> allocation) {
    final vol = estimatedVolatility(allocation); // already in % form
    final ret = weightedExpectedReturn(allocation) * 100;
    return [vol, ret];
  }

  // ── 6. Real vs Nominal Return ──

  static double realReturn(double nominalReturn, double inflationRate) {
    return (1 + nominalReturn) / (1 + inflationRate) - 1;
  }

  // ── 7. After-Tax Return ──

  static const Map<AssetType, double> defaultTaxRates = {
    AssetType.stock: 0.15,
    AssetType.etf: 0.15,
    AssetType.crypto: 0.20,
    AssetType.gold: 0.10,
    AssetType.realEstate: 0.20,
    AssetType.cash: 0.25,
  };

  static double afterTaxReturn(double grossReturn, double taxRate) {
    return grossReturn * (1 - taxRate);
  }

  static double weightedAfterTaxReturn(Map<AssetType, double> allocation) {
    if (allocation.isEmpty) return 0.06;
    const expectedReturns = {
      AssetType.crypto: 0.15,
      AssetType.stock: 0.08,
      AssetType.etf: 0.07,
      AssetType.gold: 0.04,
      AssetType.realEstate: 0.06,
      AssetType.cash: 0.02,
    };
    double totalWeight = 0;
    double weightedSum = 0;
    for (final e in allocation.entries) {
      final gross = expectedReturns[e.key] ?? 0.05;
      final tax = defaultTaxRates[e.key] ?? 0.15;
      weightedSum += e.value * afterTaxReturn(gross, tax);
      totalWeight += e.value;
    }
    return totalWeight > 0 ? weightedSum / totalWeight : 0.06;
  }

  // ── 8. Portfolio Stability Score ──

  static PortfolioStabilityScore computeStabilityScore({
    required double sharpeRatio,
    required double maxDrawdown,
    required double liquidityMonths,
    required double diversificationScore,
    required double savingsRate,
  }) {
    // Risk-adjusted return: sharpe mapped to 0-100
    final riskAdj = (sharpeRatio / 2.0 * 100).clamp(0.0, 100.0);
    // Drawdown: smaller is better (0% = 100, -50% = 0)
    final ddScore = ((50 + maxDrawdown) / 50 * 100).clamp(0.0, 100.0);
    // Liquidity: 6+ months = 100
    final liqScore = (liquidityMonths / 6 * 100).clamp(0.0, 100.0);
    // Diversification direct
    final divScore = diversificationScore.clamp(0.0, 100.0);
    // Savings: 30%+ = 100
    final savScore = (savingsRate / 30 * 100).clamp(0.0, 100.0);

    final total = 0.25 * riskAdj +
        0.20 * ddScore +
        0.20 * liqScore +
        0.20 * divScore +
        0.15 * savScore;

    return PortfolioStabilityScore(
      totalScore: total.clamp(0.0, 100.0),
      riskAdjComponent: riskAdj,
      drawdownComponent: ddScore,
      liquidityComponent: liqScore,
      diversComponent: divScore,
      savingsComponent: savScore,
    );
  }

  // ── 9. Crisis Elasticity ──

  static CrisisElasticityResult computeCrisisElasticity({
    required double annualReturn,
  }) {
    // Time to recovery = ln(1/(1-drop)) / ln(1+r)
    double recovery(double drop) {
      if (annualReturn <= 0) return 99;
      return log(1 / (1 - drop)) / log(1 + annualReturn);
    }

    return CrisisElasticityResult(
      recoveryYears20: recovery(0.20),
      recoveryYears40: recovery(0.40),
    );
  }

  // ── 10. Portfolio Entropy ──

  /// Shannon entropy: H = -Σ(wi * ln(wi)). Higher = better diversification.
  static double portfolioEntropy(Map<AssetType, double> allocation) {
    final total = allocation.values.fold(0.0, (s, v) => s + v);
    if (total <= 0) return 0;
    double entropy = 0;
    for (final v in allocation.values) {
      final w = v / total;
      if (w > 0) entropy -= w * log(w);
    }
    return entropy;
  }

  /// Max possible entropy for N assets.
  static double maxEntropy(int n) {
    return n > 0 ? log(n.toDouble()) : 0;
  }

  // ── 11. Macro Sensitivity ──

  static MacroSensitivity computeMacroSensitivity(
      Map<AssetType, double> allocation) {
    final total = allocation.values.fold(0.0, (s, v) => s + v);
    if (total <= 0) {
      return const MacroSensitivity(
          interestRateSens: 0, inflationSens: 0, equityBeta: 0, cryptoBeta: 0);
    }

    // Interest rate sensitivity (bonds/RE negative, cash positive)
    const irSens = {
      AssetType.stock: -0.3,
      AssetType.etf: -0.2,
      AssetType.crypto: -0.1,
      AssetType.gold: 0.3,
      AssetType.realEstate: -0.5,
      AssetType.cash: 0.4,
    };
    // Inflation sensitivity
    const infSens = {
      AssetType.stock: 0.1,
      AssetType.etf: 0.1,
      AssetType.crypto: 0.3,
      AssetType.gold: 0.6,
      AssetType.realEstate: 0.4,
      AssetType.cash: -0.5,
    };

    double irTotal = 0, infTotal = 0;
    double eqWeight = 0, cryptoWeight = 0;
    for (final e in allocation.entries) {
      final w = e.value / total;
      irTotal += w * (irSens[e.key] ?? 0);
      infTotal += w * (infSens[e.key] ?? 0);
      if (e.key == AssetType.stock || e.key == AssetType.etf) eqWeight += w;
      if (e.key == AssetType.crypto) cryptoWeight += w;
    }

    return MacroSensitivity(
      interestRateSens: irTotal,
      inflationSens: infTotal,
      equityBeta: eqWeight * 1.0, // direct equity exposure
      cryptoBeta: cryptoWeight * 1.8, // crypto has higher beta
    );
  }
}
