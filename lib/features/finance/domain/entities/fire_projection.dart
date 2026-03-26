import 'package:equatable/equatable.dart';

class FireProjection extends Equatable {
  final double currentAnnualExpenses;
  final double requiredPortfolio; // 25x expenses
  final int yearsToFreedom;
  final double requiredMonthlyInvestment;
  final double currentPortfolioValue;
  final List<FireProjectionPoint> projectionCurve;

  const FireProjection({
    required this.currentAnnualExpenses,
    required this.requiredPortfolio,
    required this.yearsToFreedom,
    required this.requiredMonthlyInvestment,
    required this.currentPortfolioValue,
    this.projectionCurve = const [],
  });

  double get percentComplete => requiredPortfolio == 0
      ? 0
      : (currentPortfolioValue / requiredPortfolio).clamp(0.0, 1.0) * 100;

  @override
  List<Object?> get props => [
        currentAnnualExpenses,
        requiredPortfolio,
        yearsToFreedom,
        requiredMonthlyInvestment,
        currentPortfolioValue,
        projectionCurve,
      ];
}

class FireProjectionPoint extends Equatable {
  final int year;
  final double projectedValue;

  const FireProjectionPoint({required this.year, required this.projectedValue});

  @override
  List<Object?> get props => [year, projectedValue];
}
