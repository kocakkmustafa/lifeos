import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/compute/finance_compute_service.dart';
import 'package:lifeos/domain/compute/risk_normalization.dart';
import 'package:lifeos/domain/compute/monte_carlo_service.dart';

void main() {
  group('FinanceComputeService', () {
    late FinanceComputeService service;

    setUp(() {
      service = FinanceComputeService();
    });

    test('calculateSavingsRate', () {
      expect(service.calculateSavingsRate(10000, 4000), 0.6); // 60%
      expect(service.calculateSavingsRate(0, 4000), 0.0);
    });

    test('calculateDebtRatio', () {
      expect(service.calculateDebtRatio(50000, 200000), 0.25);
      expect(service.calculateDebtRatio(50000, 0), 0.0);
    });

    test('calculateHHI', () {
      expect(service.calculateHHI([0.5, 0.5]), 0.5); // 0.25 + 0.25 = 0.5
      expect(service.calculateHHI([1.0]), 1.0); // Monopoly concentration 100%
      expect(service.calculateHHI([0.25, 0.25, 0.25, 0.25]), 0.25);
    });

    test('calculateSharpe', () {
      expect(service.calculateSharpe(0.10, 0.04, 0.15), 0.4);
      expect(service.calculateSharpe(0.10, 0.04, 0), 0.0);
    });

    test('risk score boundaries and clamping', () {
      final score = service.calculateRiskScore(
        volatilityScore: RiskNormalization.volatilityScore(
          0.50,
        ), // exceeds 0.40 max, capped at 100
        concentrationScore: RiskNormalization.concentrationScore(1.0), // max
        liquidityScore: RiskNormalization.liquidityScore(
          0,
        ), // 0 months is max risk 100
        debtScore: RiskNormalization.debtScore(1.0), // max
        drawdownScore: RiskNormalization.drawdownScore(
          1.0,
        ), // exceeds 0.50 max, capped at 100
      );

      // All rules cap out to 100 mathematically.
      // 100 * 0.3 + 100 * 0.2 + 100 * 0.1 + 100 * 0.2 + 100 * 0.2
      expect(score, closeTo(100.0, 0.01));

      final perfectScore = service.calculateRiskScore(
        volatilityScore: RiskNormalization.volatilityScore(0.0), // 0
        concentrationScore: RiskNormalization.concentrationScore(0.0), // 0
        liquidityScore: RiskNormalization.liquidityScore(
          24,
        ), // Above 12 is 0 risk
        debtScore: RiskNormalization.debtScore(0.0), // 0
        drawdownScore: RiskNormalization.drawdownScore(0.0), // 0
      );
      expect(perfectScore, 0.0);
    });
  });

  group('MonteCarloService', () {
    late MonteCarloService service;

    setUp(() {
      service = MonteCarloService();
    });

    test(
      'Isolate runner produces bounded results deterministically via seed',
      () async {
        const params = MonteCarloParams(
          initialPortfolio: 1000000,
          annualReturn: 0.07,
          volatility: 0.15,
          withdrawalRate: 0.04,
          years: 30,
          simulations: 1000,
          seed: 42, // Fixed deterministic distribution for testing
        );

        final result = await service.runSimulation(params);

        // Verify Isolate returned concrete data class
        expect(result.successProbability, greaterThanOrEqualTo(0.0));
        expect(result.successProbability, lessThanOrEqualTo(1.0));
        expect(result.earlyRuinProbability, greaterThanOrEqualTo(0.0));

        // For a 4% rule at 7% return over 30y, success rate is usually high
        expect(result.successProbability, greaterThan(0.50));

        expect(result.p90Outcome, greaterThanOrEqualTo(result.medianOutcome));
      },
    );
  });
}
