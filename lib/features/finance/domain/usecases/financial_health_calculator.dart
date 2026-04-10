/// Calculates a financial health score between 0 and 100.
///
/// All input ratios must be between 0.0 and 1.0:
/// - [budgetCompliance]: How well the user sticks to their budget (0 = none, 1 = perfect).
/// - [savingsRate]: Fraction of income saved (0 = nothing, 1 = all).
/// - [debtToIncomeRatio]: Total debt payments / gross income (0 = no debt, 1 = all income goes to debt).
///
/// Formula:
///   score = budgetCompliance * 0.4
///         + savingsRate * 0.3
///         + (1 - debtToIncomeRatio).clamp(0, 1) * 0.3
///
/// Returns a value in the range [0, 100].
double calculateFinancialHealth({
  required double budgetCompliance,
  required double savingsRate,
  required double debtToIncomeRatio,
}) {
  final clampedBudget = budgetCompliance.clamp(0.0, 1.0);
  final clampedSavings = savingsRate.clamp(0.0, 1.0);
  final debtFactor = (1.0 - debtToIncomeRatio).clamp(0.0, 1.0);

  final raw = clampedBudget * 0.4 + clampedSavings * 0.3 + debtFactor * 0.3;
  return (raw * 100).clamp(0.0, 100.0);
}
