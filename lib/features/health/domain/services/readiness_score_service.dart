import 'dart:math';

/// Daily readiness-to-train level.
enum ReadinessLevel { high, moderate, low }

/// Final readiness score with label, recommendation, and per-component breakdown.
///
/// Inspired by Oura Readiness Score and Fitbit Daily Readiness.
/// Weights:
///   - Sleep score       30 %
///   - HRV trend         25 %
///   - Resting HR trend  15 %
///   - Previous day strain 20 %
///   - Stress level      10 %
class ReadinessScore {
  /// Overall readiness score 0-100.
  final int score;

  /// Turkish label: 'Hazir', 'Dikkatli Ol', 'Dinlen'.
  final String label;

  /// Actionable Turkish recommendation.
  final String recommendation;

  /// Categorical level.
  final ReadinessLevel level;

  /// Per-component normalised scores (0-100 each).
  final Map<String, double> breakdown;

  const ReadinessScore({
    required this.score,
    required this.label,
    required this.recommendation,
    required this.level,
    required this.breakdown,
  });

  @override
  String toString() =>
      'ReadinessScore(score=$score, level=$level, label=$label)';
}

/// Input data for readiness computation.
class ReadinessInput {
  /// Sleep sub-score 0-100 (from SleepScoreService or equivalent).
  final double sleepScore;

  /// Today's HRV RMSSD (ms). Null when unavailable.
  final double? currentHrv;

  /// 30-day baseline HRV RMSSD (ms). Null when unavailable.
  final double? baselineHrv;

  /// Today's resting heart rate (bpm). Null when unavailable.
  final double? currentRhr;

  /// 30-day baseline resting heart rate (bpm). Null when unavailable.
  final double? baselineRhr;

  /// Previous day training load score 0-100 (higher = more strain).
  final double previousDayLoadScore;

  /// Stress score 0-100 where 100 = maximum stress.
  final double stressScore;

  /// Accumulated sleep debt in hours.
  final double sleepDebtHours;

  const ReadinessInput({
    required this.sleepScore,
    this.currentHrv,
    this.baselineHrv,
    this.currentRhr,
    this.baselineRhr,
    this.previousDayLoadScore = 50,
    this.stressScore = 50,
    this.sleepDebtHours = 0,
  });
}

/// Computes a daily readiness-to-train score (0-100) combining sleep, HRV,
/// resting heart rate, strain, and stress.
///
/// Component weights:
///   sleep         30 %
///   HRV trend     25 %
///   RHR trend     15 %
///   strain        20 %
///   stress        10 %
class ReadinessScoreService {
  const ReadinessScoreService();

  ReadinessScore compute(ReadinessInput input) {
    final sleepComponent = input.sleepScore;
    final hrvComponent = _computeHrvScore(input);
    final rhrComponent = _computeRhrScore(input);
    // Invert load so 100 = fully recovered, 0 = maxed out.
    final strainComponent = (100 - input.previousDayLoadScore).clamp(0, 100);
    // Invert stress so 100 = no stress.
    final stressComponent = (100 - input.stressScore).clamp(0, 100);

    // Apply sleep-debt penalty to the sleep component (up to -25 pts).
    final sleepDebtPenalty = min(input.sleepDebtHours * 5, 25.0);
    final adjustedSleep = (sleepComponent - sleepDebtPenalty).clamp(0.0, 100.0);

    final raw = adjustedSleep * 0.30 +
        hrvComponent * 0.25 +
        rhrComponent * 0.15 +
        strainComponent * 0.20 +
        stressComponent * 0.10;

    final score = raw.round().clamp(0, 100);
    final level = _level(score);

    return ReadinessScore(
      score: score,
      label: _label(level),
      recommendation: _recommendation(score),
      level: level,
      breakdown: {
        'sleep': adjustedSleep,
        'hrv': hrvComponent,
        'rhr': rhrComponent,
        'strain': strainComponent.toDouble(),
        'stress': stressComponent.toDouble(),
      },
    );
  }

  // ─── Component helpers ──────────────────────────────────────────────────

  double _computeHrvScore(ReadinessInput input) {
    if (input.currentHrv == null || input.baselineHrv == null) return 50.0;
    if (input.baselineHrv! <= 0) return 50.0;
    // Positive deviation = good (HRV above baseline).
    final deviation =
        (input.currentHrv! - input.baselineHrv!) / input.baselineHrv!;
    // Map deviation [-0.5..+0.5] -> [0..100] centered at 50.
    return (50 + deviation * 100).clamp(0, 100);
  }

  double _computeRhrScore(ReadinessInput input) {
    if (input.currentRhr == null || input.baselineRhr == null) return 50.0;
    if (input.baselineRhr! <= 0) return 50.0;
    // Negative deviation = good (RHR below baseline).
    final deviation =
        (input.baselineRhr! - input.currentRhr!) / input.baselineRhr!;
    return (50 + deviation * 100).clamp(0, 100);
  }

  // ─── Classification ─────────────────────────────────────────────────────

  ReadinessLevel _level(int score) {
    if (score >= 70) return ReadinessLevel.high;
    if (score >= 40) return ReadinessLevel.moderate;
    return ReadinessLevel.low;
  }

  String _label(ReadinessLevel level) {
    switch (level) {
      case ReadinessLevel.high:
        return 'Hazir';
      case ReadinessLevel.moderate:
        return 'Dikkatli Ol';
      case ReadinessLevel.low:
        return 'Dinlen';
    }
  }

  String _recommendation(int score) {
    if (score >= 85) {
      return 'Harika toparlanma! Bugun agir antrenman yapabilirsin.';
    }
    if (score >= 70) {
      return 'Iyi durumdasin. Normal antrenman programina devam et.';
    }
    if (score >= 55) {
      return 'Ortalama hazirlik. Bedenini dinle, gerekirse yogunlugu dusur.';
    }
    if (score >= 40) {
      return 'Ortalamanin altinda. Hafif aktivite veya esneme tercih et.';
    }
    return 'Dinlenme gunu oneriliyor. Beslenme ve uyku oncelikli olsun.';
  }
}
