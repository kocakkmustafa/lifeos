class FinanceProfile {
  final String userId;
  final double monthlyIncome;
  final double monthlyFixedExpense;
  final String riskProfile;
  final String incomeType;
  final String payFrequency;
  final String currency;
  final String investmentHorizon;
  final double targetSavingsRatePercent;
  final int emergencyFundMonths;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const FinanceProfile({
    required this.userId,
    required this.monthlyIncome,
    required this.monthlyFixedExpense,
    required this.riskProfile,
    required this.incomeType,
    required this.payFrequency,
    required this.currency,
    required this.investmentHorizon,
    required this.targetSavingsRatePercent,
    required this.emergencyFundMonths,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
}
