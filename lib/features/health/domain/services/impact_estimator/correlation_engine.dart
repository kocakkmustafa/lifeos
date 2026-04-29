import 'dart:math';

/// Correlation result between a behavior metric and a UHIv2 component.
class CorrelationResult {
  final String behaviorMetric;
  final String componentMetric;
  final double pearsonR;
  final int dataPointCount;
  final int windowDays;

  const CorrelationResult({
    required this.behaviorMetric,
    required this.componentMetric,
    required this.pearsonR,
    required this.dataPointCount,
    this.windowDays = 30,
  });

  /// Whether correlation meets minimum threshold (|r| >= 0.25).
  bool get meetsThreshold => pearsonR.abs() >= 0.25;

  /// Whether there is sufficient data (>= 20 points).
  bool get hasSufficientData => dataPointCount >= 20;
}

/// Computes Pearson correlation over rolling windows for Impact Estimator.
///
/// Used to detect which behavioral metrics correlate with UHIv2 components.
/// No medical claims — purely statistical pattern detection.
class CorrelationEngine {
  CorrelationEngine._();

  /// Minimum correlation threshold for actionable levers (|r| >= 0.25).
  static const double minCorrelationThreshold = 0.25;

  /// Minimum data points in rolling window (>= 20 recommended).
  static const int minDataPoints = 20;

  /// Default rolling window size in days.
  static const int defaultWindowDays = 30;

  /// Compute Pearson correlation between two aligned time-series.
  ///
  /// [seriesA], [seriesB]: aligned values (same length, same date ordering).
  /// Returns null if insufficient data (< 7 points) or degenerate case.
  static CorrelationResult? compute({
    required String behaviorMetric,
    required String componentMetric,
    required List<double> seriesA,
    required List<double> seriesB,
    int windowDays = defaultWindowDays,
  }) {
    final n = min(seriesA.length, seriesB.length);
    if (n < 7) return null;

    double sumA = 0, sumB = 0, sumAB = 0, sumA2 = 0, sumB2 = 0;
    for (int i = 0; i < n; i++) {
      sumA += seriesA[i];
      sumB += seriesB[i];
      sumAB += seriesA[i] * seriesB[i];
      sumA2 += seriesA[i] * seriesA[i];
      sumB2 += seriesB[i] * seriesB[i];
    }

    final num = n * sumAB - sumA * sumB;
    final den = sqrt((n * sumA2 - sumA * sumA) * (n * sumB2 - sumB * sumB));
    if (den == 0 || den.isNaN) return null;

    final r = (num / den).clamp(-1.0, 1.0);

    return CorrelationResult(
      behaviorMetric: behaviorMetric,
      componentMetric: componentMetric,
      pearsonR: r,
      dataPointCount: n,
      windowDays: windowDays,
    );
  }

  /// Check if a correlation result is valid for the Impact Estimator.
  static bool isValidForEstimator(CorrelationResult r) {
    return r.meetsThreshold && r.hasSufficientData;
  }
}
