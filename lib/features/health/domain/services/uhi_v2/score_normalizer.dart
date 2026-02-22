/// Score normalization strategies for UHIv2.
///
/// Two strategies:
/// A) Threshold-based: piecewise-linear scoring using guideline thresholds
/// B) Baseline-trend: deviation from personal baseline, with capped effects
class ScoreNormalizer {
  ScoreNormalizer._();

  // ═══════════════════════════════════════════════════════════════════════════
  // A) THRESHOLD-BASED NORMALIZATION
  // ═══════════════════════════════════════════════════════════════════════════

  /// Piecewise-linear mapping from a metric value to a 0-100 score.
  ///
  /// [bands] must be sorted by ascending threshold. Each band maps a range
  /// to a score range. Values above the last band's threshold get the last
  /// band's max score. Values below the first band get minScore.
  ///
  /// Example for WHO Fitness (EqMin per week):
  /// ```
  /// bands: [
  ///   ScoreBand(threshold: 0,   scoreMin: 0,  scoreMax: 49),
  ///   ScoreBand(threshold: 75,  scoreMin: 50, scoreMax: 79),
  ///   ScoreBand(threshold: 150, scoreMin: 80, scoreMax: 99),
  ///   ScoreBand(threshold: 300, scoreMin: 100, scoreMax: 100),
  /// ]
  /// ```
  static double piecewiseLinear(double value, List<ScoreBand> bands) {
    if (bands.isEmpty) return 50;

    // Below first band
    if (value <= bands.first.threshold) return bands.first.scoreMin;

    // Above last band
    if (value >= bands.last.threshold) return bands.last.scoreMax;

    // Find enclosing bands
    for (int i = 0; i < bands.length - 1; i++) {
      final lo = bands[i];
      final hi = bands[i + 1];
      if (value >= lo.threshold && value < hi.threshold) {
        final t = (value - lo.threshold) / (hi.threshold - lo.threshold);
        return lo.scoreMax + t * (hi.scoreMin - lo.scoreMax);
      }
    }

    return bands.last.scoreMax;
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // B) BASELINE-TREND NORMALIZATION
  // ═══════════════════════════════════════════════════════════════════════════

  /// Compute deviation score relative to personal baseline.
  ///
  /// [current]: most recent measurement (or short rolling average)
  /// [baseline]: median of last 21-28 valid days
  /// [maxPenalty]: maximum penalty points for negative deviation
  /// [maxBonus]: maximum bonus points for positive deviation
  /// [higherIsBetter]: if true, current > baseline is positive
  ///
  /// Returns a modifier in [-maxPenalty, +maxBonus].
  static double baselineDeviation({
    required double current,
    required double baseline,
    double maxPenalty = 10,
    double maxBonus = 5,
    bool higherIsBetter = true,
  }) {
    if (baseline <= 0) return 0;

    final deviation = (current - baseline) / baseline;

    if (higherIsBetter) {
      if (deviation >= 0) {
        // Positive deviation: bonus, capped
        return (deviation * 20).clamp(0.0, maxBonus);
      } else {
        // Negative deviation: penalty, capped (magnitude then negate)
        final magnitude = (deviation.abs() * 30).clamp(0.0, maxPenalty);
        return -magnitude;
      }
    } else {
      // Lower is better (e.g., resting HR)
      if (deviation <= 0) {
        // Negative deviation = improvement: bonus
        return (deviation.abs() * 20).clamp(0.0, maxBonus);
      } else {
        // Positive deviation = worsening: penalty (magnitude then negate)
        final magnitude = (deviation * 30).clamp(0.0, maxPenalty);
        return -magnitude;
      }
    }
  }

  /// Compute personal baseline from time-series values.
  ///
  /// Uses median of the provided values (ideally last 21-28 days).
  static double computeBaseline(List<double> values) {
    if (values.isEmpty) return 0;
    final sorted = [...values]..sort();
    final mid = sorted.length ~/ 2;
    return sorted.length.isOdd
        ? sorted[mid]
        : (sorted[mid - 1] + sorted[mid]) / 2;
  }
}

/// A single band in the piecewise-linear scoring function.
class ScoreBand {
  final double threshold;
  final double scoreMin;
  final double scoreMax;

  const ScoreBand({
    required this.threshold,
    required this.scoreMin,
    required this.scoreMax,
  });
}
