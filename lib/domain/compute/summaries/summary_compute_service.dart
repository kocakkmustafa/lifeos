class SummaryComputeService {
  /// Aggregates a list of daily health adherence scores into a single summary score.
  double computeAverageHealthScore(List<double> dailyScores) {
    if (dailyScores.isEmpty) return 0.0;
    double sum = dailyScores.fold(0.0, (prev, curr) => prev + curr);
    return sum / dailyScores.length;
  }

  /// Aggregates a list of daily education scores into a single summary score.
  double computeAverageEducationScore(List<double> dailyScores) {
    if (dailyScores.isEmpty) return 0.0;
    double sum = dailyScores.fold(0.0, (prev, curr) => prev + curr);
    return sum / dailyScores.length;
  }

  /// Computes a composite finance score (0-100) based on savings rate for the period.
  /// Rule: target savings rate of 20% gives 100 score. 0% gives 0 score.
  double computeSummaryFinanceScore({required double periodSavingsRate}) {
    if (periodSavingsRate <= 0) return 0.0;
    // 0.20 -> 100 score means multiplier of 500
    return (periodSavingsRate * 500.0).clamp(0.0, 100.0);
  }

  /// Aggregates a list of daily life alignment scores into a single summary score.
  double computeAverageLifeScore(List<double> dailyScores) {
    if (dailyScores.isEmpty) return 0.0;
    double sum = dailyScores.fold(0.0, (prev, curr) => prev + curr);
    return sum / dailyScores.length;
  }

  /// Given the 4 module scores, computes the overall LifeOS aggregate score for the period.
  double computeOverallLifeOsScore({
    required double healthScore,
    required double educationScore,
    required double financeScore,
    required double lifeScore,
  }) {
    // Equal weighting 25% each for now
    return (healthScore + educationScore + financeScore + lifeScore) / 4.0;
  }
}
