import 'dart:convert';

enum RoutineType { strength, cardio, mobility }
enum HeartRateZone { zone1, zone2, zone3, zone4, zone5 }
enum SupplementType { routine, performance }

/// ── PHYSICAL TRAINING ──────────────────────────────────────────────

class StrengthSet {
  final double weight;
  final int reps;
  final int rpe;
  final int restTimeSeconds;

  StrengthSet({
    required this.weight,
    required this.reps,
    required this.rpe,
    required this.restTimeSeconds,
  });

  Map<String, dynamic> toMap() => {
    'weight': weight,
    'reps': reps,
    'rpe': rpe,
    'restTimeSeconds': restTimeSeconds,
  };

  factory StrengthSet.fromMap(Map<String, dynamic> map) => StrengthSet(
    weight: (map['weight'] as num).toDouble(),
    reps: map['reps'] as int,
    rpe: map['rpe'] as int,
    restTimeSeconds: map['restTimeSeconds'] as int,
  );
}

class WorkoutSession {
  final String id;
  final DateTime timestamp;
  final RoutineType type;
  final String programName;
  final List<Map<String, List<StrengthSet>>> exercises; // Exercise Name -> List of Sets
  final Map<String, dynamic>? cardioData; // distance, duration, pace, hrZone
  final String? focusArea; // for mobility
  final String performanceNote;

  WorkoutSession({
    required this.id,
    required this.timestamp,
    required this.type,
    required this.programName,
    this.exercises = const [],
    this.cardioData,
    this.focusArea,
    this.performanceNote = '',
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'timestamp': timestamp.toIso8601String(),
    'type': type.name,
    'programName': programName,
    'exercises': exercises.map((e) => e.map((k, v) => MapEntry(k, v.map((s) => s.toMap()).toList()))).toList(),
    'cardioData': cardioData,
    'focusArea': focusArea,
    'performanceNote': performanceNote,
    'category': 'workout',
  };
}

/// ── NUTRITION & FUEL ───────────────────────────────────────────────

class NutritionLog {
  final double protein;
  final double carbs;
  final double fat;
  final double sugar;
  final double fiber;
  final double sodium;
  final int waterMl;
  final int waterTargetMl;
  final int caffeineMg;
  final DateTime? lastMealTime;
  final bool isFastingActive;
  final DateTime? fastingStart;

  NutritionLog({
    this.protein = 0,
    this.carbs = 0,
    this.fat = 0,
    this.sugar = 0,
    this.fiber = 0,
    this.sodium = 0,
    this.waterMl = 0,
    this.waterTargetMl = 2500,
    this.caffeineMg = 0,
    this.lastMealTime,
    this.isFastingActive = false,
    this.fastingStart,
  });

  Map<String, dynamic> toMap() => {
    'protein': protein,
    'carbs': carbs,
    'fat': fat,
    'sugar': sugar,
    'fiber': fiber,
    'sodium': sodium,
    'waterMl': waterMl,
    'waterTargetMl': waterTargetMl,
    'caffeineMg': caffeineMg,
    'lastMealTime': lastMealTime?.toIso8601String(),
    'isFastingActive': isFastingActive,
    'fastingStart': fastingStart?.toIso8601String(),
    'category': 'nutrition',
  };
}

/// ── SUPPLEMENTS ───────────────────────────────────────────────────

class SupplementItem {
  final String name;
  final SupplementType type;
  final int currentServings;
  final int warningLevel;

  SupplementItem({
    required this.name,
    required this.type,
    required this.currentServings,
    required this.warningLevel,
  });

  Map<String, dynamic> toMap() => {
    'name': name,
    'type': type.name,
    'currentServings': currentServings,
    'warningLevel': warningLevel,
  };
}

/// ── BIOMETRICS ────────────────────────────────────────────────────

class BioMetricLog {
  final double weightKg;
  final double bodyFatPct;
  final double muscleMassKg;
  final Map<String, double> measurements; // waist, chest, etc.
  final int restingHR;
  final String bloodPressure;
  final double bloodSugar;

  BioMetricLog({
    required this.weightKg,
    this.bodyFatPct = 0,
    this.muscleMassKg = 0,
    this.measurements = const {},
    this.restingHR = 0,
    this.bloodPressure = '',
    this.bloodSugar = 0,
  });

  Map<String, dynamic> toMap() => {
    'weightKg': weightKg,
    'bodyFatPct': bodyFatPct,
    'muscleMassKg': muscleMassKg,
    'measurements': measurements,
    'restingHR': restingHR,
    'bloodPressure': bloodPressure,
    'bloodSugar': bloodSugar,
    'category': 'biometrics',
  };
}

/// ── RECOVERY ──────────────────────────────────────────────────────

class RecoveryLog {
  final double sleepHours;
  final int sleepQuality; // 1-100
  final int deepSleepMin;
  final int remSleepMin;
  final List<String> sorenessMap;

  RecoveryLog({
    this.sleepHours = 0,
    this.sleepQuality = 0,
    this.deepSleepMin = 0,
    this.remSleepMin = 0,
    this.sorenessMap = const [],
  });

  double get readinessScore {
    // readiness = (SleepQuality * 0.6) + ((10 - SorenessCount) * 4)
    // Capped at 10.
    final sorenessImpact = (10 - sorenessMap.length) * 0.4;
    final sleepImpact = (sleepQuality / 100) * 0.6 * 10;
    return (sleepImpact + sorenessImpact).clamp(0, 10);
  }

  Map<String, dynamic> toMap() => {
    'sleepHours': sleepHours,
    'sleepQuality': sleepQuality,
    'deepSleepMin': deepSleepMin,
    'remSleepMin': remSleepMin,
    'sorenessMap': sorenessMap,
    'readinessScore': readinessScore,
    'category': 'recovery',
  };
}
