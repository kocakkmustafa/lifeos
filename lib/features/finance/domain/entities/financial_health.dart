import 'package:equatable/equatable.dart';

class FinancialHealthScore extends Equatable {
  final double totalScore; // 0-100
  final double savingsRate;
  final double emergencyFundCoverage; // Months
  final double debtToAssetRatio;
  final double diversificationScore;
  final double fireReadinessScore;
  final double riskScore; // 0-100 (Low to High Risk)
  final List<String> suggestions;

  const FinancialHealthScore({
    required this.totalScore,
    required this.savingsRate,
    required this.emergencyFundCoverage,
    required this.debtToAssetRatio,
    required this.diversificationScore,
    required this.fireReadinessScore,
    required this.riskScore,
    this.suggestions = const [],
  });

  @override
  List<Object?> get props => [
        totalScore,
        savingsRate,
        emergencyFundCoverage,
        debtToAssetRatio,
        diversificationScore,
        fireReadinessScore,
        riskScore,
        suggestions,
      ];
}
