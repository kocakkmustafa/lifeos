import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/finance/domain/compute/monte_carlo_service.dart';

void main() {
  late MonteCarloService service;

  setUp(() {
    service = MonteCarloService();
  });

  group('MonteCarloService Tests', () {
    test('simulateRetirement deterministic assertions for massive simulation',
        () {
      final result = service.simulateRetirement(
        initialPortfolio: 1000000,
        annualReturn: 0.07,
        volatility: 0.15,
        withdrawalRate: 0.04, // 40k withdraw
        years: 30,
        simulations: 1000,
      );

      // We cannot assert exact median or exact win rate natively because of Random() distribution.
      // But we can assert types and expected logical boundary bounds.
      expect(result.containsKey('successProbability'), true);
      expect(result.containsKey('earlyRuinProbability'), true);
      expect(result.containsKey('medianOutcome'), true);
      expect(result.containsKey('p90Outcome'), true);

      expect(
          result['successProbability'] >= 0.0 &&
              result['successProbability'] <= 1.0,
          true);
      expect(
          result['earlyRuinProbability'] >= 0.0 &&
              result['earlyRuinProbability'] <= 1.0,
          true);
      expect(result['medianOutcome'] >= 0.0, true);
      expect(result['p90Outcome'] >= result['medianOutcome'], true);
    });
  });
}
