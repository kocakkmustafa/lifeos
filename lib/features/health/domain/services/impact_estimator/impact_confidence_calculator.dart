/// Computes confidence for Impact Estimator outputs.
///
/// Never returns 1.0 — always leaves room for uncertainty.
class ImpactConfidenceCalculator {
  ImpactConfidenceCalculator._();

  /// Compute confidence based on:
  /// - Correlation strength |r|
  /// - Data density (0..1, based on point count)
  /// - Slope consistency (0..1, direction stability)
  /// - Low variance factor (0..1, stability of residuals)
  ///
  /// Formula: 0.4 * |r| + 0.3 * dataDensity + 0.2 * slopeConsistency + 0.1 * lowVarianceFactor
  static double compute({
    required double absCorrelation,
    double dataDensity = 0.7,
    double slopeConsistency = 0.6,
    double lowVarianceFactor = 0.5,
  }) {
    final raw =
        0.4 * absCorrelation.clamp(0.0, 1.0) +
        0.3 * dataDensity.clamp(0.0, 1.0) +
        0.2 * slopeConsistency.clamp(0.0, 1.0) +
        0.1 * lowVarianceFactor.clamp(0.0, 1.0);
    return raw.clamp(0.0, 0.99);
  }

  /// Compute data density from point count.
  /// 20 pts = ~0.5, 30 pts = ~0.7, 60+ pts = 1.0
  static double dataDensityFromPointCount(int count) {
    if (count < 7) return 0;
    if (count >= 60) return 1.0;
    return ((count - 7) / 53).clamp(0.0, 1.0);
  }

  /// Low confidence threshold — show "Low confidence" label below this.
  static const double lowConfidenceThreshold = 0.4;
}
