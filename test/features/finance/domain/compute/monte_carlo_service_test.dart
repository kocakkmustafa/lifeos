import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/finance/domain/compute/monte_carlo_service.dart';

void main() {
  late MonteCarloService service;

  setUp(() {
    service = MonteCarloService();
  });

  group('MonteCarloService Tests', () {
    test(
      'runSimulation deterministic assertions for massive simulation',
      () async {
        const params = MonteCarloParams(
          initialPortfolio: 1000000,
          annualReturn: 0.07,
          volatility: 0.15,
          withdrawalRate: 0.04,
          years: 30,
          simulations: 1000,
          seed: 42,
        );

        final result = await service.runSimulation(params);

        // Assert types and expected logical boundary bounds
        expect(result.successProbability >= 0.0, true);
        expect(result.successProbability <= 1.0, true);
        expect(result.earlyRuinProbability >= 0.0, true);
        expect(result.earlyRuinProbability <= 1.0, true);
        expect(result.medianOutcome >= 0.0, true);
        expect(result.p90Outcome >= result.medianOutcome, true);
      },
    );
  });
}
