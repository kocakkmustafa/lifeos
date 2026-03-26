import 'dart:math';

class MonteCarloService {
  Map<String, dynamic> simulateRetirement({
    required double initialPortfolio,
    required double annualReturn,
    required double volatility,
    required double withdrawalRate,
    required int years,
    required int simulations,
  }) {
    int successes = 0;
    int earlyRuins = 0;
    List<double> endingBalances = [];
    final random = Random();

    for (int i = 0; i < simulations; i++) {
      double currentBalance = initialPortfolio;
      double annualWithdrawal = initialPortfolio * withdrawalRate;

      for (int y = 0; y < years; y++) {
        // Normally distributed return
        double u1 = 1.0 - random.nextDouble();
        double u2 = 1.0 - random.nextDouble();
        double randStdNormal = sqrt(-2.0 * log(u1)) * cos(2.0 * pi * u2);

        double simulatedReturn = annualReturn + (volatility * randStdNormal);

        currentBalance = currentBalance * (1 + simulatedReturn);
        currentBalance -= annualWithdrawal;

        // Inflation adjust withdrawal for next year (assuming 3% default for simulation simplicity if not passed)
        annualWithdrawal *= 1.03;

        if (currentBalance <= 0) {
          earlyRuins++;
          currentBalance = 0;
          break;
        }
      }

      endingBalances.add(currentBalance);
      if (currentBalance > 0) {
        successes++;
      }
    }

    endingBalances.sort();
    double medianOutcome = endingBalances.isNotEmpty
        ? endingBalances[(simulations * 0.50).floor()]
        : 0;
    double p90Outcome = endingBalances.isNotEmpty
        ? endingBalances[(simulations * 0.90).floor()]
        : 0; // 90th percentile (good outcome)

    return {
      'successProbability': successes / simulations,
      'earlyRuinProbability': earlyRuins / simulations,
      'medianOutcome': medianOutcome,
      'p90Outcome': p90Outcome,
    };
  }
}
