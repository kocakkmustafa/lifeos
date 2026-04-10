/// Calculates the daily Life Score as a weighted average of 6 areas.
/// Each sub-score is 0-100. Weights are user-configurable (default equal).
class CalculateLifeScore {
  /// Default equal weights for each area.
  static const defaultWeights = {
    'health': 1.0,
    'finance': 1.0,
    'habits': 1.0,
    'mood': 1.0,
    'sleep': 1.0,
    'fitness': 1.0,
  };

  double call({
    required Map<String, double> scores,
    Map<String, double> weights = defaultWeights,
  }) {
    double weightedSum = 0;
    double totalWeight = 0;

    for (final area in scores.keys) {
      final w = weights[area] ?? 1.0;
      weightedSum += (scores[area] ?? 0) * w;
      totalWeight += w;
    }

    if (totalWeight == 0) return 0;
    return (weightedSum / totalWeight).clamp(0, 100);
  }

  /// Convert a mood value (1-10) to 0-100 scale.
  static double moodToScore(int? mood) => ((mood ?? 5) / 10 * 100).clamp(0, 100);

  /// Convert energy value (1-10) to 0-100 scale.
  static double energyToScore(int? energy) => ((energy ?? 5) / 10 * 100).clamp(0, 100);

  /// Convert sleep quality (1-5) to 0-100 scale.
  static double sleepToScore(int? quality) => ((quality ?? 3) / 5 * 100).clamp(0, 100);

  /// Convert habit completion rate (0.0-1.0) to 0-100 scale.
  static double habitsToScore(double rate) => (rate * 100).clamp(0, 100);

  /// Convert budget adherence (0.0-1.0+) to 0-100 scale.
  /// Over budget = lower score, under budget = higher score.
  static double financeToScore(double budgetRatio) {
    if (budgetRatio <= 0) return 100;
    if (budgetRatio >= 2) return 0;
    return ((1 - (budgetRatio - 1).abs()) * 100).clamp(0, 100);
  }

  /// Convert workout minutes to 0-100 (30 min = 100).
  static double fitnessToScore(int? minutes) {
    return ((minutes ?? 0) / 30 * 100).clamp(0, 100);
  }
}
