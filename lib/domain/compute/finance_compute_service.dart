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
    return (surplus * targetSavingsRatePercent / 100 * 100).roundToDouble() / 100;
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
}
