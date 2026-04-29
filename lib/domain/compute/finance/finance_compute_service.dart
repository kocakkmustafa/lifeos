
class FinanceComputeService {
  /// Computes the daily net change.
  /// Positive if income > expense.
  double calculateDailyNet(double income, double expense) {
    return income - expense;
  }

  /// Computes the savings rate (0.0 to 1.0).
  /// Excludes investments and withdrawals to pure income vs expense base.
  double calculateSavingsRate(double income, double expense) {
    if (income <= 0) return 0.0;
    double savings = income - expense;
    if (savings <= 0) return 0.0;
    return (savings / income).clamp(0.0, 1.0);
  }

  /// Computes liquidity proxy.
  /// If cash assets exist, returns cash / total_assets (0.0 to 1.0)
  double calculateLiquidityProxy({
    required double cashAssetsValue,
    required double totalAssetsValue,
  }) {
    if (totalAssetsValue <= 0) return 0.0;
    return (cashAssetsValue / totalAssetsValue).clamp(0.0, 1.0);
  }

  /// Computes debt/asset proxy.
  /// Uses monthly fixed obligations vs total portfolio value.
  double calculateDebtAssetProxy({
    required double monthlyFixedExpenses,
    required double portfolioTotalValue,
  }) {
    if (portfolioTotalValue <= 0) return 0.0;
    return monthlyFixedExpenses / portfolioTotalValue;
  }

  /// Simple debt ratio (debt / assets)
  double calculateDebtRatio(double assets, double debt) {
    if (assets <= 0) return 0.0;
    return debt / assets;
  }

  // HHI = sum(weight_i^2)
  double calculateHHI(List<double> weights) {
    return weights.fold(0.0, (sum, w) => sum + (w * w));
  }

  double calculateSharpe(
      double returnRate, double riskFreeRate, double volatility) {
    if (volatility <= 0) return 0.0;
    return (returnRate - riskFreeRate) / volatility;
  }

  // Returns 0 to 100 based on the 5 rules
  double calculateRiskScore({
    required double volatilityScore,
    required double concentrationScore,
    required double liquidityScore,
    required double debtScore,
    required double drawdownScore,
  }) {
    // Volatility 30%
    // Concentration 20%
    // Liquidity 10%
    // Debt 20%
    // Drawdown 20%
    return (volatilityScore * 0.30) +
        (concentrationScore * 0.20) +
        (liquidityScore * 0.10) +
        (debtScore * 0.20) +
        (drawdownScore * 0.20);
  }
}
