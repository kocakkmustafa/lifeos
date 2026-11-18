import 'dart:isolate';
import 'dart:math';
import 'package:lifeos/core/config/app_constants.dart';

/// FIRE (Financial Independence, Retire Early) variants
enum FireVariant {
  regularFire, // Full FIRE - stop all work
  coastFire, // Coast to retirement, minimal expenses
  baristaFire, // Part-time work to cover expenses
  fatFire, // Retire with higher lifestyle
}

/// Withdrawal strategies for portfolio
enum WithdrawalStrategy {
  constantDollar, // Fixed dollar amount annually, adjusted for inflation
  percentagePortfolio, // Percentage of current portfolio
  guardrails, // Dynamic based on portfolio performance
}

/// Immutable parameters for the Monte Carlo isolate
class MonteCarloParams {
  final double initialPortfolio;
  final double annualReturn;
  final double volatility;
  final double withdrawalRate;
  final int years;
  final int simulations;
  final int? seed;
  final double? inflationRate; // Dynamic inflation parameter
  final String countryCode;
  final FireVariant fireVariant;
  final WithdrawalStrategy withdrawalStrategy;
  final double? targetReturnForSortino; // For Sortino ratio calculations

  const MonteCarloParams({
    required this.initialPortfolio,
    required this.annualReturn,
    required this.volatility,
    required this.withdrawalRate,
    this.years = 20,
    this.simulations = 1000,
    this.seed,
    this.inflationRate,
    this.countryCode = 'US',
    this.fireVariant = FireVariant.regularFire,
    this.withdrawalStrategy = WithdrawalStrategy.constantDollar,
    this.targetReturnForSortino = 0.0,
  });
}

/// Comprehensive Monte Carlo simulation result
class MonteCarloResult {
  final double successProbability;
  final double earlyRuinProbability;
  final double medianOutcome;
  final double p10Outcome;
  final double p25Outcome;
  final double p75Outcome;
  final double p90Outcome;
  final double worstCaseOutcome;
  final List<double> allOutcomes;
  final double averageOutcome;
  final Map<String, dynamic> sequenceOfReturnsRisk;

  const MonteCarloResult({
    required this.successProbability,
    required this.earlyRuinProbability,
    required this.medianOutcome,
    required this.p10Outcome,
    required this.p25Outcome,
    required this.p75Outcome,
    required this.p90Outcome,
    required this.worstCaseOutcome,
    required this.allOutcomes,
    required this.averageOutcome,
    required this.sequenceOfReturnsRisk,
  });
}

class MonteCarloService {
  /// Gets inflation rate based on country code from AppConstants
  static double _getInflationRate(String countryCode, double? override) {
    if (override != null) {
      return override;
    }

    switch (countryCode.toUpperCase()) {
      case 'US':
        return AppConstants.inflationRateUnitedStates;
      case 'CA':
        return AppConstants.inflationRateCanada;
      case 'UK':
        return AppConstants.inflationRateUnitedKingdom;
      case 'EU':
      case 'DE':
      case 'FR':
      case 'NL':
        return AppConstants.inflationRateEurozone;
      case 'AU':
        return AppConstants.inflationRateAustralia;
      case 'JP':
        return AppConstants.inflationRateJapan;
      case 'TR': // Turkey - high inflation environment
        return 0.40; // ~40% as of 2026
      default:
        return AppConstants.inflationRateDefault;
    }
  }

  /// Runs the Monte Carlo simulation in an isolate to prevent UI thread blocking.
  Future<MonteCarloResult> runSimulation(MonteCarloParams params) async {
    return await Isolate.run(() => _simulate(params));
  }

  /// The pure computation function executed inside the isolate.
  static MonteCarloResult _simulate(MonteCarloParams params) {
    final inflationRate = _getInflationRate(
      params.countryCode,
      params.inflationRate,
    );

    int successes = 0;
    int earlyRuins = 0;
    List<double> endingBalances = [];
    List<int> ruinYears = [];
    final random = Random(params.seed);

    for (int i = 0; i < params.simulations; i++) {
      double currentBalance = params.initialPortfolio;
      double annualWithdrawal = params.initialPortfolio * params.withdrawalRate;
      bool ruined = false;
      int ruinYear = 0;

      for (int y = 0; y < params.years; y++) {
        // Box-Muller transform for normal distribution
        double u1 = 1.0 - random.nextDouble();
        double u2 = 1.0 - random.nextDouble();
        double randStdNormal = sqrt(-2.0 * log(u1)) * cos(2.0 * pi * u2);

        // Calculate simulated return for the year
        double simulatedReturn =
            params.annualReturn + (params.volatility * randStdNormal);

        // Apply market variations
        currentBalance = currentBalance * (1 + simulatedReturn);

        // Calculate withdrawal based on strategy
        double withdrawal = _calculateWithdrawal(
          currentBalance,
          annualWithdrawal,
          params.withdrawalStrategy,
          y,
        );

        currentBalance -= withdrawal;

        // Inflation adjustment - dynamic based on country/parameter
        annualWithdrawal *= (1 + inflationRate);

        if (currentBalance <= 0) {
          if (!ruined) {
            earlyRuins++;
            ruined = true;
            ruinYear = y;
          }
          currentBalance = 0;
          break;
        }
      }

      endingBalances.add(currentBalance);
      if (currentBalance > 0) {
        successes++;
      } else if (ruined) {
        ruinYears.add(ruinYear);
      }
    }

    // Calculate percentiles
    endingBalances.sort();
    double medianOutcome = 0.0;
    double p10Outcome = 0.0;
    double p25Outcome = 0.0;
    double p75Outcome = 0.0;
    double p90Outcome = 0.0;
    double worstCaseOutcome = 0.0;
    double averageOutcome = 0.0;

    if (endingBalances.isNotEmpty) {
      medianOutcome = endingBalances[(params.simulations * 0.50).floor()];
      p10Outcome = endingBalances[(params.simulations * 0.10).floor()];
      p25Outcome = endingBalances[(params.simulations * 0.25).floor()];
      p75Outcome = endingBalances[(params.simulations * 0.75).floor()];
      p90Outcome = endingBalances[(params.simulations * 0.90).floor()];
      worstCaseOutcome = endingBalances[0];
      averageOutcome =
          endingBalances.fold(0.0, (a, b) => a + b) / params.simulations;
    }

    // Sequence of Returns Risk Analysis
    Map<String, dynamic> sorAnalysis = _analyzeSequenceOfReturnsRisk(ruinYears);

    return MonteCarloResult(
      successProbability: successes / params.simulations,
      earlyRuinProbability: earlyRuins / params.simulations,
      medianOutcome: medianOutcome,
      p10Outcome: p10Outcome,
      p25Outcome: p25Outcome,
      p75Outcome: p75Outcome,
      p90Outcome: p90Outcome,
      worstCaseOutcome: worstCaseOutcome,
      allOutcomes: endingBalances,
      averageOutcome: averageOutcome,
      sequenceOfReturnsRisk: sorAnalysis,
    );
  }

  /// Calculate withdrawal based on strategy
  static double _calculateWithdrawal(
    double currentBalance,
    double baseWithdrawal,
    WithdrawalStrategy strategy,
    int year,
  ) {
    switch (strategy) {
      case WithdrawalStrategy.constantDollar:
        return baseWithdrawal;
      case WithdrawalStrategy.percentagePortfolio:
        // Dynamic withdrawal: 4% of current portfolio
        return currentBalance * 0.04;
      case WithdrawalStrategy.guardrails:
        // Dynamic guardrails strategy
        // If portfolio is 20% above baseline, increase withdrawal
        // If portfolio is 20% below baseline, decrease withdrawal
        final baselineBalance =
            baseWithdrawal / 0.04; // Back-calculate original
        if (currentBalance > baselineBalance * 1.20) {
          return baseWithdrawal * 1.10;
        } else if (currentBalance < baselineBalance * 0.80) {
          return baseWithdrawal * 0.90;
        }
        return baseWithdrawal;
    }
  }

  /// Analyze sequence of returns risk - when ruin occurs
  static Map<String, dynamic> _analyzeSequenceOfReturnsRisk(
    List<int> ruinYears,
  ) {
    if (ruinYears.isEmpty) {
      return {
        'hasSequenceRisk': false,
        'averageRuinYear': 0,
        'earliestRuin': 0,
        'latestRuin': 0,
      };
    }

    ruinYears.sort();
    double avgRuin = ruinYears.fold(0.0, (a, b) => a + b) / ruinYears.length;

    return {
      'hasSequenceRisk': true,
      'averageRuinYear': avgRuin,
      'earliestRuin': ruinYears.first,
      'latestRuin': ruinYears.last,
      'ruinCount': ruinYears.length,
    };
  }
}
