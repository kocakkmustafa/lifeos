/// System Strain Engine — Allostatic Load Trend Approximation.
///
/// Unifies physiological load signals into a single 0-100 strain index.
/// Each subcomponent is normalized 0-100, then combined with equal weights.
///
/// Higher score = more systemic strain.
/// NOT a clinical measurement. Behavioral indicator only.
library;

/// Strain severity category.
enum StrainCategory { low, moderate, elevated, high }

/// Result of the System Strain computation.
class SystemStrainScore {
  final double restingHRTrend;
  final double hrvDeviation;
  final double sleepDebt;
  final double stressScore;
  final double trainingLoadSpike;
  final double finalScore;
  final StrainCategory category;
  final List<String> contributingFactors;

  const SystemStrainScore({
    required this.restingHRTrend,
    required this.hrvDeviation,
    required this.sleepDebt,
    required this.stressScore,
    required this.trainingLoadSpike,
    required this.finalScore,
    required this.category,
    this.contributingFactors = const [],
  });

  Map<String, dynamic> toJson() => {
    'restingHRTrend': restingHRTrend,
    'hrvDeviation': hrvDeviation,
    'sleepDebt': sleepDebt,
    'stressScore': stressScore,
    'trainingLoadSpike': trainingLoadSpike,
    'finalScore': finalScore,
    'category': category.name,
    'contributingFactors': contributingFactors,
  };
}

/// Service for computing system strain.
class SystemStrainService {
  SystemStrainService._();

  /// Compute the composite system strain score.
  ///
  /// All inputs should be raw values; the service normalizes them to 0-100.
  ///
  /// [restingHRCurrent]: latest resting HR (bpm)
  /// [restingHRBaseline]: 21-day median resting HR (bpm)
  /// [hrvCurrent]: latest HRV RMSSD (ms)
  /// [hrvBaseline]: 21-day median HRV (ms)
  /// [sleepDebtHours]: accumulated sleep debt (hours)
  /// [stressScoreInverse]: stress health score (0-100, where 100 = no stress)
  /// [currentWeekLoad]: sRPE total this week
  /// [previousWeekLoad]: sRPE total previous week
  static SystemStrainScore compute({
    required double restingHRCurrent,
    required double restingHRBaseline,
    required double hrvCurrent,
    required double hrvBaseline,
    required double sleepDebtHours,
    required double stressScoreInverse,
    required double currentWeekLoad,
    required double previousWeekLoad,
  }) {
    final factors = <String>[];

    // 1. Resting HR trend (elevated = more strain)
    // Normalize: 0% above baseline = 0 strain, 15%+ above = 100
    final rhrPctAbove = restingHRBaseline > 0
        ? ((restingHRCurrent - restingHRBaseline) / restingHRBaseline * 100)
              .clamp(0.0, 15.0)
        : 0.0;
    final rhrStrain = (rhrPctAbove / 15 * 100).clamp(0.0, 100.0);
    if (rhrStrain > 40) {
      factors.add(
        'Resting HR elevated ${rhrPctAbove.toStringAsFixed(1)}% above baseline',
      );
    }

    // 2. HRV deviation (below baseline = more strain)
    // Normalize: 0% below = 0, 30%+ below = 100
    final hrvPctBelow = hrvBaseline > 0
        ? ((hrvBaseline - hrvCurrent) / hrvBaseline * 100).clamp(0.0, 30.0)
        : 0.0;
    final hrvStrain = (hrvPctBelow / 30 * 100).clamp(0.0, 100.0);
    if (hrvStrain > 40) {
      factors.add(
        'HRV ${hrvPctBelow.toStringAsFixed(1)}% below personal baseline',
      );
    }

    // 3. Sleep debt (more debt = more strain)
    // Normalize: 0h = 0, 10h+ = 100
    final sleepStrain = (sleepDebtHours / 10 * 100).clamp(0.0, 100.0);
    if (sleepStrain > 40) {
      factors.add(
        'Sleep debt: ${sleepDebtHours.toStringAsFixed(1)} hours accumulated',
      );
    }

    // 4. Stress (invert: low stress score = high strain)
    // stressScoreInverse: 100 = no stress, 0 = max stress
    final stressStrain = (100 - stressScoreInverse).clamp(0.0, 100.0);
    if (stressStrain > 60) {
      factors.add('Elevated perceived stress');
    }

    // 5. Training load spike (acute:chronic ratio)
    // Normalize: ratio 1.0 = 0 strain, 2.0+ = 100
    double loadStrain = 0;
    if (previousWeekLoad > 0) {
      final ratio = currentWeekLoad / previousWeekLoad;
      loadStrain = ((ratio - 1.0) / 1.0 * 100).clamp(0.0, 100.0);
      if (loadStrain > 50) {
        factors.add(
          'Training load spike: ${(ratio * 100).toStringAsFixed(0)}% of last week',
        );
      }
    }

    // Composite: equal weights (20% each)
    final finalScore =
        (rhrStrain * 0.20 +
                hrvStrain * 0.20 +
                sleepStrain * 0.20 +
                stressStrain * 0.20 +
                loadStrain * 0.20)
            .clamp(0.0, 100.0);

    final category = _categorize(finalScore);

    return SystemStrainScore(
      restingHRTrend: rhrStrain,
      hrvDeviation: hrvStrain,
      sleepDebt: sleepStrain,
      stressScore: stressStrain,
      trainingLoadSpike: loadStrain,
      finalScore: finalScore,
      category: category,
      contributingFactors: factors,
    );
  }

  static StrainCategory _categorize(double score) {
    if (score >= 75) return StrainCategory.high;
    if (score >= 50) return StrainCategory.elevated;
    if (score >= 25) return StrainCategory.moderate;
    return StrainCategory.low;
  }
}
