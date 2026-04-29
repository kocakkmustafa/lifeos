import 'dart:math';

class FinanceComputeEngine {
  /// Savings Rate = (Income - Expense) / Income
  static double calculateSavingsRate(double totalIncome, double totalExpense) {
    if (totalIncome <= 0) return 0.0;
    return (totalIncome - totalExpense) / totalIncome;
  }

  /// Liquidity Months = Liquid Assets / Monthly Expenses
  static double calculateLiquidityMonths(
      double liquidAssets, double monthlyExpenses) {
    if (monthlyExpenses <= 0) return 0.0;
    return liquidAssets / monthlyExpenses;
  }

  /// Debt Ratio = Total Debt / Total Assets
  static double calculateDebtRatio(double totalDebt, double totalAssets) {
    if (totalAssets <= 0) return 0.0;
    return totalDebt / totalAssets;
  }

  /// HHI = Sum(weight_i^2)
  static double calculateHHI(List<double> weights) {
    return weights.fold(0.0, (sum, weight) => sum + (weight * weight));
  }

  /// Sharpe = (Return - RiskFreeRate) / Volatility
  static double calculateSharpeRatio(
      double expectedReturn, double riskFreeRate, double volatility) {
    if (volatility <= 0) return 0.0;
    return (expectedReturn - riskFreeRate) / volatility;
  }

  /// Sortino = (Return - RiskFreeRate) / DownsideDeviation
  static double calculateSortinoRatio(
      double expectedReturn, double riskFreeRate, double downsideDeviation) {
    if (downsideDeviation <= 0) return 0.0;
    return (expectedReturn - riskFreeRate) / downsideDeviation;
  }

  /// Calmar = Return / MaxDrawdown
  static double calculateCalmarRatio(
      double expectedReturn, double maxDrawdown) {
    if (maxDrawdown <= 0) return 0.0;
    return expectedReturn / maxDrawdown;
  }

  /// FIRE Target = Annual Expenses * 25 (4% rule default)
  static double calculateFIRETarget(double annualExpenses,
      {double withdrawalRate = 0.04}) {
    if (withdrawalRate <= 0) return 0.0;
    return annualExpenses / withdrawalRate;
  }

  /// Risk Score (0-100):
  /// Volatility (30%), Concentration (20%), Liquidity (10%), Debt Ratio (20%), Drawdown Risk (20%)
  static double calculateRiskScore({
    required double volatilityFactor, // 0-100 normalized
    required double concentrationFactor, // 0-100 normalized
    required double
        liquidityFactor, // 0-100 normalized (inverted: less liquidity = higher risk)
    required double debtRatioFactor, // 0-100 normalized
    required double drawdownRiskFactor, // 0-100 normalized
  }) {
    return (volatilityFactor * 0.30) +
        (concentrationFactor * 0.20) +
        (liquidityFactor * 0.10) +
        (debtRatioFactor * 0.20) +
        (drawdownRiskFactor * 0.20);
  }

  /// Monte Carlo Simulation
  /// Returns a map with success probability and mean ending balance.
  static Map<String, dynamic> runMonteCarloSimulation({
    required double initialBalance,
    required double targetBalance,
    required double expectedReturn, // annual
    required double volatility, // annual
    required int years,
    int runs = 1000,
  }) {
    int successes = 0;
    int earlyRuins = 0;
    double totalEndingBalance = 0;
    final random = Random();

    for (int i = 0; i < runs; i++) {
      double currentBalance = initialBalance;
      for (int y = 0; y < years; y++) {
        // Normally distributed return based on expected return and volatility
        double u1 = 1.0 - random.nextDouble();
        double u2 = 1.0 - random.nextDouble();
        double randStdNormal = sqrt(-2.0 * log(u1)) * cos(2.0 * pi * u2);

        double simulatedReturn = expectedReturn + (volatility * randStdNormal);
        currentBalance = currentBalance * (1 + simulatedReturn);

        if (currentBalance <= 0) {
          earlyRuins++;
          currentBalance = 0;
          break;
        }
      }
      totalEndingBalance += currentBalance;
      if (currentBalance >= targetBalance) {
        successes++;
      }
    }

    return {
      'successProbability': successes / runs,
      'earlyRuinProbability': earlyRuins / runs,
      'meanEndingBalance': totalEndingBalance / runs,
    };
  }
}
