import 'package:lifeos/features/life/models/life_models.dart';

class LifeComputeResult {
  final double lifeScore;
  final Map<String, double> radarAxes;
  final String strategicMessage;
  final double freedomScore;
  final double financialRunwayMonths;

  LifeComputeResult({
    required this.lifeScore,
    required this.radarAxes,
    required this.strategicMessage,
    required this.freedomScore,
    required this.financialRunwayMonths,
  });
}

class LifeComputeService {
  LifeComputeService._();

  static int debugComputeCount = 0;

  static double computeFreedomScore(double netWorth) {
    // 1M = 10.0 Freedom Score
    return (netWorth / 1000000 * 10).clamp(0.0, 10.0);
  }

  static double computeFinancialRunway(
    double netWorth, {
    double monthlyBurn = 15000,
  }) {
    return netWorth <= 0 ? 0.0 : netWorth / monthlyBurn;
  }

  static LifeComputeResult computeDashboard({
    required LifeMetric satisfaction,
    required LifeMetric discipline,
    required LifeMetric growth,
    required LifeMetric energy,
    required LifeMetric alignment,
    required double netWorth,
  }) {
    debugComputeCount++;
    final fScore = computeFreedomScore(netWorth);
    final fRunway = computeFinancialRunway(netWorth);

    // Composite Score
    // Note: satisfaction, discipline, growth, energy, alignment are 0-10
    final lifeScore =
        (satisfaction.value * 10 +
            fScore * 10 +
            growth.value * 10 +
            alignment.value * 10 +
            discipline.value * 10) /
        5;

    // Radar Axes
    final radarAxes = {
      'Health': energy.value.clamp(0.0, 10.0),
      'Finance': fScore.clamp(0.0, 10.0),
      'Education': growth.value.clamp(0.0, 10.0),
      'Mindset': alignment.value.clamp(0.0, 10.0),
      'Growth': growth.value.clamp(0.0, 10.0),
      'Discipline': discipline.value.clamp(0.0, 10.0),
    };

    // Strategic Message
    String weakest = 'Health';
    double weakestVal = 10.1;
    String strongest = 'Health';
    double strongestVal = -0.1;

    for (final entry in radarAxes.entries) {
      final value = entry.value;
      if (value < weakestVal) {
        weakestVal = value;
        weakest = entry.key;
      }
      if (value >= strongestVal) {
        strongestVal = value;
        strongest = entry.key;
      }
    }

    final message =
        '$weakest progress lags behind $strongest. Consider rebalancing effort.';

    return LifeComputeResult(
      lifeScore: lifeScore,
      radarAxes: radarAxes,
      strategicMessage: message,
      freedomScore: fScore,
      financialRunwayMonths: fRunway,
    );
  }
}
