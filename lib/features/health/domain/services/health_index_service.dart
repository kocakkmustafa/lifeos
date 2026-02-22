import 'dart:math';

/// Input contract for the Health Index computation engine.
class HealthIndexInput {
  final double fitnessLoadScore;    // 0-100
  final double nutritionCompliance; // 0-100
  final double recoveryScore;       // 0-100
  final double stressIndex;         // 0-100 (100 = no stress)
  final double mobilityScore;       // 0-100
  final double hydrationScore;      // 0-100
  final double? hrv;
  final int? restingHR;
  final double? bodyweightKg;
  final double? bodyweightTrendDelta;
  final double? vo2max;
  final double sleepDebtHours;
  final double readinessScore;      // 0-100

  const HealthIndexInput({
    this.fitnessLoadScore = 50,
    this.nutritionCompliance = 50,
    this.recoveryScore = 50,
    this.stressIndex = 50,
    this.mobilityScore = 50,
    this.hydrationScore = 50,
    this.hrv,
    this.restingHR,
    this.bodyweightKg,
    this.bodyweightTrendDelta,
    this.vo2max,
    this.sleepDebtHours = 0,
    this.readinessScore = 50,
  });
}

/// Result of the Health Index computation.
class HealthIndexResult {
  final double overallIndex;        // 0-100
  final double fitnessLoadScore;
  final double nutritionCompliance;
  final double recoveryScore;
  final double stressIndex;
  final double mobilityScore;
  final double hydrationScore;
  final double? hrvScore;
  final double? restingHRScore;
  final double? vo2maxScore;
  final double sleepDebtPenalty;
  final double readinessScore;
  final double confidence;
  final String aiSummary;

  const HealthIndexResult({
    required this.overallIndex,
    required this.fitnessLoadScore,
    required this.nutritionCompliance,
    required this.recoveryScore,
    required this.stressIndex,
    required this.mobilityScore,
    required this.hydrationScore,
    this.hrvScore,
    this.restingHRScore,
    this.vo2maxScore,
    required this.sleepDebtPenalty,
    required this.readinessScore,
    required this.confidence,
    required this.aiSummary,
  });
}

/// Computes a composite Health Index (0-100) from weighted health dimensions.
class HealthIndexService {
  HealthIndexService._();

  // Dimension weights (sum = 1.0)
  static const _weights = {
    'fitness': 0.18,
    'nutrition': 0.15,
    'recovery': 0.14,
    'stress': 0.10,
    'mobility': 0.08,
    'hydration': 0.07,
    'hrv': 0.08,
    'restingHR': 0.05,
    'vo2max': 0.05,
    'readiness': 0.10,
  };

  /// Main entry point: compute the composite health index.
  static HealthIndexResult computeIndex(HealthIndexInput input) {
    double weightedSum = 0;
    double totalWeight = 0;
    double confidence = 1.0;

    // Core dimensions always available
    weightedSum += input.fitnessLoadScore * _weights['fitness']!;
    totalWeight += _weights['fitness']!;

    weightedSum += input.nutritionCompliance * _weights['nutrition']!;
    totalWeight += _weights['nutrition']!;

    weightedSum += input.recoveryScore * _weights['recovery']!;
    totalWeight += _weights['recovery']!;

    weightedSum += input.stressIndex * _weights['stress']!;
    totalWeight += _weights['stress']!;

    weightedSum += input.mobilityScore * _weights['mobility']!;
    totalWeight += _weights['mobility']!;

    weightedSum += input.hydrationScore * _weights['hydration']!;
    totalWeight += _weights['hydration']!;

    weightedSum += input.readinessScore * _weights['readiness']!;
    totalWeight += _weights['readiness']!;

    // Optional dimensions
    double? hrvScore;
    if (input.hrv != null && input.hrv! > 0) {
      hrvScore = _normalizeHRV(input.hrv!);
      weightedSum += hrvScore * _weights['hrv']!;
      totalWeight += _weights['hrv']!;
    } else {
      confidence -= 0.10;
    }

    double? restingHRScore;
    if (input.restingHR != null && input.restingHR! > 0) {
      restingHRScore = _normalizeRestingHR(input.restingHR!);
      weightedSum += restingHRScore * _weights['restingHR']!;
      totalWeight += _weights['restingHR']!;
    } else {
      confidence -= 0.05;
    }

    double? vo2maxScore;
    if (input.vo2max != null && input.vo2max! > 0) {
      vo2maxScore = _normalizeVO2max(input.vo2max!);
      weightedSum += vo2maxScore * _weights['vo2max']!;
      totalWeight += _weights['vo2max']!;
    } else {
      confidence -= 0.05;
    }

    // Normalize to 0-100
    double rawIndex = totalWeight > 0 ? weightedSum / totalWeight : 50;

    // Sleep debt penalty: each hour of debt reduces index
    double sleepPenalty = _computeSleepDebtPenalty(input.sleepDebtHours);
    rawIndex = (rawIndex - sleepPenalty).clamp(0, 100).toDouble();

    confidence = confidence.clamp(0.3, 1.0).toDouble();

    final aiSummary = _generateSummary(
      index: rawIndex,
      input: input,
      hrvScore: hrvScore,
    );

    return HealthIndexResult(
      overallIndex: rawIndex,
      fitnessLoadScore: input.fitnessLoadScore,
      nutritionCompliance: input.nutritionCompliance,
      recoveryScore: input.recoveryScore,
      stressIndex: input.stressIndex,
      mobilityScore: input.mobilityScore,
      hydrationScore: input.hydrationScore,
      hrvScore: hrvScore,
      restingHRScore: restingHRScore,
      vo2maxScore: vo2maxScore,
      sleepDebtPenalty: sleepPenalty,
      readinessScore: input.readinessScore,
      confidence: confidence,
      aiSummary: aiSummary,
    );
  }

  /// Normalize HRV (rMSSD) to 0-100 score.
  /// Population range roughly 20-100ms for adults.
  static double _normalizeHRV(double rmssd) {
    if (rmssd <= 15) return 10;
    if (rmssd >= 100) return 95;
    return 10 + (rmssd - 15) / (100 - 15) * 85;
  }

  /// Normalize resting HR to 0-100 (lower is better).
  static double _normalizeRestingHR(int rhr) {
    if (rhr <= 45) return 95;
    if (rhr >= 100) return 10;
    return 95 - (rhr - 45) / (100 - 45) * 85;
  }

  /// Normalize VO2max to 0-100 (age-independent simplified).
  static double _normalizeVO2max(double vo2max) {
    if (vo2max <= 20) return 10;
    if (vo2max >= 60) return 98;
    return 10 + (vo2max - 20) / (60 - 20) * 88;
  }

  /// Each hour of sleep debt reduces index by 2 points, max 15.
  static double _computeSleepDebtPenalty(double debtHours) {
    return min(debtHours.abs() * 2.0, 15.0);
  }

  /// Generate a brief AI summary based on the computed index and inputs.
  static String _generateSummary({
    required double index,
    required HealthIndexInput input,
    double? hrvScore,
  }) {
    final insights = <String>[];

    if (index >= 85) {
      insights.add('Excellent health state');
    } else if (index >= 70) {
      insights.add('Good overall health');
    } else if (index >= 50) {
      insights.add('Moderate health -- room for improvement');
    } else {
      insights.add('Health needs attention');
    }

    if (input.recoveryScore < 50) {
      insights.add('prioritize recovery');
    }
    if (input.sleepDebtHours > 3) {
      insights.add('clear sleep debt');
    }
    if (input.hydrationScore < 40) {
      insights.add('increase water intake');
    }
    if (input.nutritionCompliance < 50) {
      insights.add('improve nutrition adherence');
    }
    if (input.stressIndex < 40) {
      insights.add('manage stress levels');
    }
    if (hrvScore != null && hrvScore < 40) {
      insights.add('HRV below optimal');
    }

    if (insights.length > 3) {
      return '${insights[0]}, ${insights[1]} & ${insights[2]}.';
    }
    return '${insights.join(', ')}.';
  }
}
