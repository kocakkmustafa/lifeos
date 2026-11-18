/// Per-component confidence calculator for UHIv2.
///
/// Confidence is computed from three orthogonal signals:
/// - [dataCompleteness]: fraction of expected fields present (0..1)
/// - [measurementDensity]: #points relative to recommended minimum (0..1)
/// - [sourceQuality]: auto vs manual ratio; auto slightly higher (0..1)
///
/// Formula:
///   confidence_i = clamp(0..1, 0.45*dataCompleteness + 0.35*measurementDensity + 0.20*sourceQuality)
///
/// Confidence shrinkage toward neutral 70:
///   score_adj = 70 + confidence * (score_raw - 70)
///
/// This prevents sparse data from producing extreme scores.
class ConfidenceCalculator {
  ConfidenceCalculator._();

  /// Weights for the three confidence components.
  static const double wData = 0.45;
  static const double wDensity = 0.35;
  static const double wSource = 0.20;

  /// Neutral anchor point for confidence shrinkage.
  static const double neutralAnchor = 70.0;

  /// Compute per-component confidence score.
  static double computeConfidence({
    required double dataCompleteness,
    required double measurementDensity,
    required double sourceQuality,
  }) {
    final raw =
        wData * dataCompleteness.clamp(0, 1) +
        wDensity * measurementDensity.clamp(0, 1) +
        wSource * sourceQuality.clamp(0, 1);
    return raw.clamp(0.0, 1.0);
  }

  /// Apply confidence shrinkage toward neutral anchor.
  ///
  /// If confidence is low, the score moves closer to [neutralAnchor] (70),
  /// preventing harsh penalties or inflated scores from sparse data.
  ///
  /// Formula: score_adj = 70 + confidence * (score_raw - 70)
  static double applyShrinkage(double rawScore, double confidence) {
    return neutralAnchor + confidence * (rawScore - neutralAnchor);
  }

  /// Compute data completeness from present/expected field counts.
  ///
  /// [presentFields]: number of data fields actually present
  /// [expectedFields]: number of data fields expected for full score
  static double dataCompleteness(int presentFields, int expectedFields) {
    if (expectedFields <= 0) return 0;
    return (presentFields / expectedFields).clamp(0.0, 1.0);
  }

  /// Compute measurement density from actual/recommended data point counts.
  ///
  /// [actualPoints]: number of data points in the measurement window
  /// [recommendedMinimum]: expected minimum for reliable scoring
  static double measurementDensity(int actualPoints, int recommendedMinimum) {
    if (recommendedMinimum <= 0) return 1.0;
    return (actualPoints / recommendedMinimum).clamp(0.0, 1.0);
  }

  /// Compute source quality.
  ///
  /// Automatic data sources get a slight reliability boost (0.85 base)
  /// Manual data that is consistent also scores well (0.75 base)
  /// Mixed sources interpolate.
  ///
  /// [autoFraction]: 0..1 fraction of data from automatic sources
  /// [isConsistent]: whether manual entries show consistent patterns
  static double sourceQuality({
    required double autoFraction,
    bool isConsistent = true,
  }) {
    const autoBase = 0.85;
    const manualBase = 0.70;
    const manualConsistentBonus = 0.10;

    final manualScore = manualBase + (isConsistent ? manualConsistentBonus : 0);
    return (autoFraction * autoBase + (1 - autoFraction) * manualScore).clamp(
      0.0,
      1.0,
    );
  }

  /// Compute weighted mean confidence across active components.
  static double weightedMeanConfidence(
    Map<String, double> confidences,
    Map<String, double> weights,
  ) {
    double sumWeightedConf = 0;
    double sumWeights = 0;
    for (final key in confidences.keys) {
      final w = weights[key] ?? 0;
      sumWeightedConf += w * confidences[key]!;
      sumWeights += w;
    }
    return sumWeights > 0 ? sumWeightedConf / sumWeights : 0;
  }
}
