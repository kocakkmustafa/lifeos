/// Pure deterministic functions for Life module computations.
/// All functions are static — no side effects, no DB access.
class LifeComputeService {
  /// Weighted Life Score (0–100).
  ///
  /// Weights: health 0.25, finance 0.25, education 0.20,
  ///          alignment 0.15, goalProgress 0.15
  static double calculateLifeScore({
    required double healthScore,
    required double financeScore,
    required double educationScore,
    required double alignmentScore,
    required double goalProgressScore,
  }) {
    final raw = healthScore * 0.25 +
        financeScore * 0.25 +
        educationScore * 0.20 +
        alignmentScore * 0.15 +
        goalProgressScore * 0.15;
    return (raw.clamp(0, 100) * 10).roundToDouble() / 10;
  }

  /// 6-axis radar values (each 0–10).
  static Map<String, double> calculateRadarAxes({
    required double health,
    required double finance,
    required double education,
    required double mindset,
    required double growth,
    required double discipline,
  }) {
    return {
      'Health': health.clamp(0, 10),
      'Finance': finance.clamp(0, 10),
      'Education': education.clamp(0, 10),
      'Mindset': mindset.clamp(0, 10),
      'Growth': growth.clamp(0, 10),
      'Discipline': discipline.clamp(0, 10),
    };
  }

  /// Momentum: delta between this-week and last-week alignment averages.
  /// Returns a map with delta (double) and direction (up/down/flat).
  static Map<String, dynamic> calculateMomentum({
    required double thisWeekAvg,
    required double lastWeekAvg,
  }) {
    final delta = ((thisWeekAvg - lastWeekAvg) * 10).roundToDouble() / 10;
    String direction;
    if (delta > 0.5) {
      direction = 'up';
    } else if (delta < -0.5) {
      direction = 'down';
    } else {
      direction = 'flat';
    }
    return {'delta': delta, 'direction': direction};
  }

  /// Discipline Index (0–10): average of module adherence scores.
  static double calculateDisciplineIndex({
    required double healthAdherence,
    required double educationAdherence,
    required double financeConsistency,
  }) {
    final avg = (healthAdherence + educationAdherence + financeConsistency) / 3;
    return (avg.clamp(0, 10) * 10).roundToDouble() / 10;
  }
}
