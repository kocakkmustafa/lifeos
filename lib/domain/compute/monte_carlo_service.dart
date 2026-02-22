import 'dart:isolate';
import 'dart:math';

/// Immutable parameters for the Monte Carlo isolate
class MonteCarloParams {
  final double initialPortfolio;
  final double annualReturn;
  final double volatility;
  final double withdrawalRate;
  final int years;
  final int simulations;
  final int? seed;

  const MonteCarloParams({
    required this.initialPortfolio,
    required this.annualReturn,
    required this.volatility,
    required this.withdrawalRate,
    this.years = 20,
    this.simulations = 1000,
    this.seed,
  });
}

class MonteCarloResult {
  final double successProbability;
  final double earlyRuinProbability;
  final double medianOutcome;
  final double p90Outcome;

  const MonteCarloResult({
    required this.successProbability,
    required this.earlyRuinProbability,
    required this.medianOutcome,
    required this.p90Outcome,
  });
}

class MonteCarloService {
  /// Runs the Monte Carlo simulation in an isolate to prevent UI thread blocking.
  Future<MonteCarloResult> runSimulation(MonteCarloParams params) async {
    return await Isolate.run(() => _simulate(params));
  }

  /// The pure computation function executed inside the isolate.
  static MonteCarloResult _simulate(MonteCarloParams params) {
    int successes = 0;
    int earlyRuins = 0;
    List<double> endingBalances = [];
    final random = Random(params.seed);

    for (int i = 0; i < params.simulations; i++) {
      double currentBalance = params.initialPortfolio;
      double annualWithdrawal = params.initialPortfolio * params.withdrawalRate;

      for (int y = 0; y < params.years; y++) {
        // Box-Muller transform for normal distribution
        double u1 = 1.0 - random.nextDouble();
        double u2 = 1.0 - random.nextDouble();
        double randStdNormal = sqrt(-2.0 * log(u1)) * cos(2.0 * pi * u2);

        // Calculate simulated return for the year
        double simulatedReturn = params.annualReturn + (params.volatility * randStdNormal);
        
        // Apply market variations
        currentBalance = currentBalance * (1 + simulatedReturn);
        // Withdraw living expenses
        currentBalance -= annualWithdrawal;

        // Inflation adjustment (3% fixed for simulation consistency)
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

    // Calculate percentiles
    endingBalances.sort();
    double medianOutcome = 0.0;
    double p90Outcome = 0.0;
    
    if (endingBalances.isNotEmpty) {
      medianOutcome = endingBalances[(params.simulations * 0.50).floor()];
      p90Outcome = endingBalances[(params.simulations * 0.90).floor()];
    }

    return MonteCarloResult(
      successProbability: successes / params.simulations,
      earlyRuinProbability: earlyRuins / params.simulations,
      medianOutcome: medianOutcome,
      p90Outcome: p90Outcome,
    );
  }
}
