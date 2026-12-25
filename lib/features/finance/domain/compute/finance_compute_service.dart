class FinanceComputeService {
  double calculateSavingsRate(double income, double expense) {
    if (income <= 0) return 0.0;
    return (income - expense) / income;
  }

  double calculateLiquidityMonths(double liquidAssets, double monthlyExpenses) {
    if (monthlyExpenses <= 0) return 0.0;
    return liquidAssets / monthlyExpenses;
  }

  double calculateDebtRatio(double totalDebt, double totalAssets) {
    if (totalAssets <= 0) return 0.0;
    return totalDebt / totalAssets;
  }

  double calculateHHI(List<double> weights) {
    return weights.fold(0.0, (sum, weight) => sum + (weight * weight));
  }

  double calculateSharpe(
    double returnRate,
    double riskFree,
    double volatility,
  ) {
    if (volatility <= 0) return 0.0;
    return (returnRate - riskFree) / volatility;
  }

  double calculateSortino(
    double returnRate,
    double riskFree,
    double downsideDeviation,
  ) {
    if (downsideDeviation <= 0) return 0.0;
    return (returnRate - riskFree) / downsideDeviation;
  }

  double calculateCalmar(double returnRate, double maxDrawdown) {
    if (maxDrawdown <= 0) return 0.0;
    return returnRate / maxDrawdown;
  }

  double calculateRiskScore({
    required double volatilityScore, // 0-100 normalized
    required double concentrationScore, // 0-100 normalized
    required double liquidityScore, // 0-100 normalized
    required double debtScore, // 0-100 normalized
    required double drawdownScore, // 0-100 normalized
  }) {
    // Custom weighted sum logic (example below based on prev spec, adjusted to names)
    return (volatilityScore * 0.30) +
        (concentrationScore * 0.20) +
        (liquidityScore * 0.10) +
        (debtScore * 0.20) +
        (drawdownScore * 0.20);
  }
}
