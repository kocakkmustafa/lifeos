import 'dart:convert';

/// Data contract for the Health Score Engine.
/// Contains all necessary daily inputs to compute the score.
class HealthInputsDaily {
  final DateTime date;
  
  // Profile
  final int ageYears;
  final int sexAtBirth; // male=1, female=0
  final double heightCm;
  final double weightKg;
  
  // Activity
  final int steps;
  final int activeMinutesModerate;
  final int activeMinutesVigorous;
  final bool strengthTrainingDone;
  final int workoutPlannedCount;
  final int workoutCompletedCount;

  // Sleep
  final int totalSleepMinutes; // TST
  final int timeInBedMinutes; // TIB

  // Recovery / Physiology
  final List<int>? rrIntervalsMs;
  final double? rmssdProvided;
  final int? restingHeartRate;

  // Stress
  final List<int>? pss10Responses; // 0-4 scale per item
  final int? pss10Total; // 0-40

  // Nutrition
  final int? caloriesTarget;
  final int? caloriesConsumed;
  final int? proteinTargetG;
  final int? proteinConsumedG;
  final int? carbTargetG;
  final int? carbConsumedG;
  final int? fatTargetG;
  final int? fatConsumedG;

  HealthInputsDaily({
    required this.date,
    this.ageYears = 30, // Default fallback
    this.sexAtBirth = 1, // Default male
    this.heightCm = 175,
    this.weightKg = 75,
    this.steps = 0,
    this.activeMinutesModerate = 0,
    this.activeMinutesVigorous = 0,
    this.strengthTrainingDone = false,
    this.workoutPlannedCount = 0,
    this.workoutCompletedCount = 0,
    this.totalSleepMinutes = 0,
    this.timeInBedMinutes = 0,
    this.rrIntervalsMs,
    this.rmssdProvided,
    this.restingHeartRate,
    this.pss10Responses,
    this.pss10Total,
    this.caloriesTarget,
    this.caloriesConsumed,
    this.proteinTargetG,
    this.proteinConsumedG,
    this.carbTargetG,
    this.carbConsumedG,
    this.fatTargetG,
    this.fatConsumedG,
  });

  // Calculate BMI
  double get bmi => weightKg / ((heightCm / 100) * (heightCm / 100));
}

/// Rolling 30-day baselines for relative scoring.
class Baselines30d {
  final double? rmssdBaseline;
  final int? rhrBaseline;
  final int? sleepMinutesBaseline;
  final int? stepsBaseline;

  Baselines30d({
    this.rmssdBaseline,
    this.rhrBaseline,
    this.sleepMinutesBaseline,
    this.stepsBaseline,
  });

  Map<String, dynamic> toMap() {
    return {
      'rmssdBaseline': rmssdBaseline,
      'rhrBaseline': rhrBaseline,
      'sleepMinutesBaseline': sleepMinutesBaseline,
      'stepsBaseline': stepsBaseline,
    };
  }

  factory Baselines30d.fromMap(Map<String, dynamic> map) {
    return Baselines30d(
      rmssdBaseline: map['rmssdBaseline']?.toDouble(),
      rhrBaseline: map['rhrBaseline']?.toInt(),
      sleepMinutesBaseline: map['sleepMinutesBaseline']?.toInt(),
      stepsBaseline: map['stepsBaseline']?.toInt(),
    );
  }
}

/// Explainable breakdown item for the UI.
class ScoreBreakdownItem {
  final String domain;
  final double score0to100;
  final String summary;
  final List<String> reasons;
  final List<String> nextActions;
  final double confidence0to1;

  ScoreBreakdownItem({
    required this.domain,
    required this.score0to100,
    required this.summary,
    required this.reasons,
    required this.nextActions,
    required this.confidence0to1,
  });
}

/// The final result from the engine.
class HealthScoreResult {
  final DateTime date;
  final double overallScore;
  final double confidence;
  
  // Sub-scores
  final double fitnessScore;
  final double sleepScore;
  final double recoveryScore; // HRV-based
  final double nutritionScore;
  final double stressScore;
  
  final List<ScoreBreakdownItem> breakdown;

  HealthScoreResult({
    required this.date,
    required this.overallScore,
    required this.confidence,
    required this.fitnessScore,
    required this.sleepScore,
    required this.recoveryScore,
    required this.nutritionScore,
    required this.stressScore,
    required this.breakdown,
  });
}
