import 'package:lifeos/domain/compute/monte_carlo_service.dart';

class FinanceOverview {
  final double totalPortfolioValue;
  final Map<String, double> allocation;
  final double savingsRate;
  final double debtRatio;
  final double liquidityMonths;
  final double riskScore;
  final MonteCarloResult monteCarloResult;

  const FinanceOverview({
    required this.totalPortfolioValue,
    required this.allocation,
    required this.savingsRate,
    required this.debtRatio,
    required this.liquidityMonths,
    required this.riskScore,
    required this.monteCarloResult,
  });
}
