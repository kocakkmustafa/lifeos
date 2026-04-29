/// Deterministic finance computations.
/// All functions are pure — no DB, no API.
class FinanceComputeService {
  /// Daily net budget = (monthlyIncome - monthlyFixedExpense) / 30
  static double dailyNetBudget({
    required double monthlyIncome,
    required double monthlyFixedExpense,
  }) {
    final net = monthlyIncome - monthlyFixedExpense;
    if (net <= 0) return 0;
    return (net / 30 * 100).roundToDouble() / 100; // round to 2 decimal places
  }

  /// Projected savings rate = targetSavingsRatePercent applied to monthly surplus.
  /// Returns the absolute monthly savings amount.
  static double monthlySavingsAmount({
    required double monthlyIncome,
    required double monthlyFixedExpense,
    required double targetSavingsRatePercent,
  }) {
    final surplus = monthlyIncome - monthlyFixedExpense;
    if (surplus <= 0) return 0;
    return (surplus * targetSavingsRatePercent / 100 * 100).roundToDouble() /
        100;
  }

  /// Emergency fund target = monthlyFixedExpense * emergencyFundMonths
  static double emergencyFundTarget({
    required double monthlyFixedExpense,
    required int emergencyFundMonths,
  }) {
    return monthlyFixedExpense * emergencyFundMonths;
  }

  /// Simple savings rate % = ((income - expense) / income) * 100
  /// Returns 0 if income is 0.
  static double savingsRatePercent({
    required double monthlyIncome,
    required double monthlyFixedExpense,
  }) {
    if (monthlyIncome <= 0) return 0;
    final rate = ((monthlyIncome - monthlyFixedExpense) / monthlyIncome) * 100;
    return rate.clamp(0, 100);
  }

  /// RESTORED: Legacy calculation for tests
  double calculateSavingsRate(double income, double expense) {
    if (income <= 0) return 0;
    return (income - expense) / income;
  }

  /// RESTORED: Debt to Asset ratio
  double calculateDebtRatio(double totalDebt, double totalAssets) {
    if (totalAssets <= 0) return 0;
    return totalDebt / totalAssets;
  }

  /// Calculates liquidity in months.
  double calculateLiquidityMonths(double totalAssets, double monthlyExpense) {
    if (monthlyExpense <= 0) return totalAssets > 0 ? 999.0 : 0.0;
    return totalAssets / monthlyExpense;
  }

  /// RESTORED: Herfindahl-Hirschman Index for concentration
  double calculateHHI(List<double> allocationPercentages) {
    if (allocationPercentages.isEmpty) return 0;
    return allocationPercentages.fold(0.0, (sum, p) => sum + (p * p));
  }

  /// RESTORED: Risk-adjusted return
  double calculateSharpe(double returnPct, double riskFreeRate, double stdDev) {
    if (stdDev <= 0) return 0;
    return (returnPct - riskFreeRate) / stdDev;
  }

  /// RESTORED: Holistic risk score using normalization engine
  double calculateRiskScore({
    required double volatilityScore,
    required double concentrationScore,
    required double liquidityScore,
    required double debtScore,
    required double drawdownScore,
  }) {
    // Weighted risk model
    return (volatilityScore * 0.3) +
        (concentrationScore * 0.2) +
        (liquidityScore * 0.1) +
        (debtScore * 0.2) +
        (drawdownScore * 0.2);
  }
}
