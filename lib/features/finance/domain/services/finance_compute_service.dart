import 'dart:math' as math;
import 'package:lifeos/features/finance/domain/entities/asset.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart'
    hide AssetType;
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';

/// Risk metrics for portfolio analysis
class RiskMetrics {
  final double sortino;
  final double calmar;
  final double valueAtRisk95;
  final double valueAtRisk99;
  final double maximumDrawdown;
  final double compositeRiskScore;

  const RiskMetrics({
    required this.sortino,
    required this.calmar,
    required this.valueAtRisk95,
    required this.valueAtRisk99,
    required this.maximumDrawdown,
    required this.compositeRiskScore,
  });
}

class FinanceComputeService {
  FinanceComputeService._();

  static int debugComputeCount = 0;

  static double calculateTotalAssets(List<Asset> assets) {
    return assets.fold(0, (sum, asset) => sum + asset.totalValue);
  }

  static double calculateTotalLiabilities(List<Liability> liabilities) {
    return liabilities.fold(0, (sum, liability) => sum + liability.totalAmount);
  }

  static String formatCurrencyMillions(double value) {
    return "₺${(value / 1000000).toStringAsFixed(2)}M";
  }

  static Map<AssetType, double> calculateAllocation(List<Asset> assets) {
    final allocation = <AssetType, double>{};
    for (var asset in assets) {
      allocation[asset.type] = (allocation[asset.type] ?? 0) + asset.totalValue;
    }
    return allocation;
  }

  static String formatCurrencyThousands(double value) {
    return "₺${(value / 1000).toStringAsFixed(1)}K";
  }

  static String formatPercentage(double value) {
    final sign = value >= 0 ? "+" : "";
    return "$sign${value.toStringAsFixed(1)}%";
  }

  static FinanceSummary computeFinanceSummary({
    required List<DailyFinanceEntry> entries,
    required List<PortfolioAsset> assets,
    required PortfolioSnapshot? yesterdaySnap,
  }) {
    debugComputeCount++;
    double income = 0, expense = 0, savings = 0;
    for (final e in entries) {
      switch (e.type) {
        case FinanceEntryType.income:
          income += e.amount;
          break;
        case FinanceEntryType.expense:
          expense += e.amount;
          break;
        case FinanceEntryType.savings:
          savings += e.amount;
          break;
      }
    }

    final dailyNet = income - expense;
    double totalPortfolio = 0;
    for (final a in assets) {
      totalPortfolio += a.currentValue;
    }

    final yesterdayValue = yesterdaySnap?.totalValue ?? totalPortfolio;
    final dailyGain = totalPortfolio - yesterdayValue;
    final dailyChangePct = yesterdayValue > 0
        ? (dailyGain / yesterdayValue) * 100
        : 0.0;

    return FinanceSummary(
      totalPortfolio: totalPortfolio,
      dailyIncome: income,
      dailyExpense: expense,
      dailySavings: savings,
      dailyNet: dailyNet,
      dailyGain: dailyGain,
      dailyChangePercent: dailyChangePct,
    );
  }

  /// Calculate Sortino Ratio: (Return - Target) / Downside Deviation
  /// Focuses on downside volatility (bad volatility), not total volatility
  static double calculateSortinoRatio({
    required List<double> returns,
    required double annualizedReturn,
    double targetReturn = 0.0,
  }) {
    if (returns.isEmpty) return 0.0;

    // Calculate downside deviation (only negative returns)
    double downsideSum = 0.0;
    for (double ret in returns) {
      if (ret < targetReturn) {
        downsideSum += math.pow(ret - targetReturn, 2);
      }
    }

    double downsideDeviation = math.sqrt(downsideSum / returns.length);

    // Prevent division by zero
    if (downsideDeviation == 0) return 0.0;

    return (annualizedReturn - targetReturn) / downsideDeviation;
  }

  /// Calculate Calmar Ratio: Annualized Return / Maximum Drawdown
  /// Measures risk-adjusted return using worst peak-to-trough decline
  static double calculateCalmarRatio({
    required double annualizedReturn,
    required double maximumDrawdown,
  }) {
    // Prevent division by zero
    if (maximumDrawdown == 0 || maximumDrawdown.isNaN) return 0.0;

    return annualizedReturn / maximumDrawdown.abs();
  }

  /// Calculate Maximum Drawdown
  /// Peak-to-trough decline from highest point
  static double calculateMaximumDrawdown(List<double> portfolioValues) {
    if (portfolioValues.isEmpty) return 0.0;

    double maxDrawdown = 0.0;
    double peakValue = portfolioValues[0];

    for (double value in portfolioValues) {
      if (value > peakValue) {
        peakValue = value;
      }
      double drawdown = (peakValue - value) / peakValue;
      if (drawdown > maxDrawdown) {
        maxDrawdown = drawdown;
      }
    }

    return maxDrawdown;
  }

  /// Calculate Value at Risk (VaR) at given confidence level
  /// Historical simulation approach using return percentiles
  static double calculateValueAtRisk({
    required List<double> returns,
    required double confidenceLevel, // 0.95 for 95%, 0.99 for 99%
  }) {
    if (returns.isEmpty) return 0.0;

    List<double> sortedReturns = List.from(returns);
    sortedReturns.sort();

    // VaR is the return at the given percentile
    int index = ((1 - confidenceLevel) * sortedReturns.length).floor();
    index = math.max(0, math.min(index, sortedReturns.length - 1));

    return sortedReturns[index];
  }

  /// Calculate comprehensive risk metrics for a portfolio
  static RiskMetrics calculateRiskMetrics({
    required List<double> returns,
    required List<double> portfolioValues,
    required double annualizedReturn,
    double targetReturn = 0.0,
  }) {
    // Maximum Drawdown
    double maxDD = calculateMaximumDrawdown(portfolioValues);

    // Sortino Ratio
    double sortino = calculateSortinoRatio(
      returns: returns,
      annualizedReturn: annualizedReturn,
      targetReturn: targetReturn,
    );

    // Calmar Ratio
    double calmar = calculateCalmarRatio(
      annualizedReturn: annualizedReturn,
      maximumDrawdown: maxDD,
    );

    // VaR at 95% and 99%
    double varAt95 = calculateValueAtRisk(
      returns: returns,
      confidenceLevel: 0.95,
    );
    double varAt99 = calculateValueAtRisk(
      returns: returns,
      confidenceLevel: 0.99,
    );

    // Composite Risk Score (0-100, lower is less risky)
    double compositeScore = _calculateCompositeRiskScore(
      sortino: sortino,
      calmar: calmar,
      maxDrawdown: maxDD,
      varAt95: varAt95,
    );

    return RiskMetrics(
      sortino: sortino,
      calmar: calmar,
      valueAtRisk95: varAt95,
      valueAtRisk99: varAt99,
      maximumDrawdown: maxDD,
      compositeRiskScore: compositeScore,
    );
  }

  /// Calculate composite risk score combining multiple metrics
  /// Normalizes different metrics to 0-100 scale
  static double _calculateCompositeRiskScore({
    required double sortino,
    required double calmar,
    required double maxDrawdown,
    required double varAt95,
  }) {
    // Weight the components
    const double sortinoWeight = 0.3;
    const double calmarWeight = 0.3;
    const double maxDDWeight = 0.25;
    const double varWeight = 0.15;

    // Normalize Sortino (higher is better, cap at 2.0 = score 0)
    double sortinoScore = math.max(0, math.min(100, 100 - (sortino * 50)));

    // Normalize Calmar (higher is better, cap at 1.0 = score 0)
    double calmarScore = math.max(0, math.min(100, 100 - (calmar * 100)));

    // Normalize Max Drawdown (0-1 range, convert to 0-100 risk score)
    double maxDDScore = math.max(0, math.min(100, maxDrawdown * 100));

    // Normalize VaR (most negative is worst, range typically -0.3 to 0)
    double varScore = math.max(0, math.min(100, (varAt95.abs() * 200)));

    // Weighted composite
    double composite =
        (sortinoScore * sortinoWeight +
        calmarScore * calmarWeight +
        maxDDScore * maxDDWeight +
        varScore * varWeight);

    return math.max(0, math.min(100, composite));
  }
}
