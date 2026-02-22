class LifeComputeService {
  /// Computes daily life score which is basically the alignment score (0-100).
  /// If [alignmentScore] > 100, clamped to 100.
  double calculateDailyLifeScore(double alignmentScore) {
    if (alignmentScore < 0) return 0.0;
    return alignmentScore.clamp(0.0, 100.0);
  }

  /// Computes the momentum by comparing a baseline average against a recent average.
  /// Example: last 7 days vs previous 7 days.
  /// Returns a positive value if improving, negative if degrading.
  double calculateMomentum({
    required double baselineAverage,
    required double recentAverage,
  }) {
    return recentAverage - baselineAverage;
  }

  /// Computes goal progress percentage (0.0 to 1.0).
  double calculateGoalProgress({
    required double currentValue,
    required double targetValue,
  }) {
    if (targetValue <= 0) return 0.0;
    if (currentValue < 0) return 0.0;
    return (currentValue / targetValue).clamp(0.0, 1.0);
  }
}
