import 'package:uuid/uuid.dart';

enum HealthMetricType {
  heartRate,
  bloodOxygen,
  bodyTemp,
  bloodGlucose,
  weight,
  bodyFat,
  muscleMass,
  sleepDuration,
  sleepQuality,
  stressLevel,
  energyLevel,
  steps,
  activeMinutes,
}

enum MetricSource {
  manual,
  wearable,
  healthApi,
  mock,
}

class HealthScoreModel {
  final DateTime date;
  final double fitnessScore; // 0-100
  final double dietScore;    // 0-100
  final double recoveryScore;// 0-100
  final double sleepScore;   // 0-100
  final double stressLevel;  // 0-10 (visual gradient)
  final double energyLevel;  // 0-10 (visual gradient)

  HealthScoreModel({
    required this.date,
    this.fitnessScore = 0,
    this.dietScore = 0,
    this.recoveryScore = 0,
    this.sleepScore = 0,
    this.stressLevel = 5,
    this.energyLevel = 5,
  });

  HealthScoreModel copyWith({
    DateTime? date,
    double? fitnessScore,
    double? dietScore,
    double? recoveryScore,
    double? sleepScore,
    double? stressLevel,
    double? energyLevel,
  }) {
    return HealthScoreModel(
      date: date ?? this.date,
      fitnessScore: fitnessScore ?? this.fitnessScore,
      dietScore: dietScore ?? this.dietScore,
      recoveryScore: recoveryScore ?? this.recoveryScore,
      sleepScore: sleepScore ?? this.sleepScore,
      stressLevel: stressLevel ?? this.stressLevel,
      energyLevel: energyLevel ?? this.energyLevel,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'date': date.toIso8601String(),
      'fitnessScore': fitnessScore,
      'dietScore': dietScore,
      'recoveryScore': recoveryScore,
      'sleepScore': sleepScore,
      'stressLevel': stressLevel,
      'energyLevel': energyLevel,
    };
  }

  factory HealthScoreModel.fromMap(Map<String, dynamic> map) {
    return HealthScoreModel(
      date: DateTime.parse(map['date']),
      fitnessScore: map['fitnessScore']?.toDouble() ?? 0.0,
      dietScore: map['dietScore']?.toDouble() ?? 0.0,
      recoveryScore: map['recoveryScore']?.toDouble() ?? 0.0,
      sleepScore: map['sleepScore']?.toDouble() ?? 0.0,
      stressLevel: map['stressLevel']?.toDouble() ?? 5.0,
      energyLevel: map['energyLevel']?.toDouble() ?? 5.0,
    );
  }
}

class FitnessProgressModel {
  final DateTime date;
  final int steps;
  final int activeMinutes;
  final int caloriesBurned;
  final bool workoutCompleted;
  final String? workoutPlanName;
  final double completionPercentage;

  FitnessProgressModel({
    required this.date,
    required this.steps,
    required this.activeMinutes,
    required this.caloriesBurned,
    required this.workoutCompleted,
    this.workoutPlanName,
    required this.completionPercentage,
  });

  Map<String, dynamic> toMap() {
    return {
      'date': date.toIso8601String(),
      'steps': steps,
      'activeMinutes': activeMinutes,
      'caloriesBurned': caloriesBurned,
      'workoutCompleted': workoutCompleted,
      'workoutPlanName': workoutPlanName,
      'completionPercentage': completionPercentage,
    };
  }

  factory FitnessProgressModel.fromMap(Map<String, dynamic> map) {
    return FitnessProgressModel(
      date: DateTime.parse(map['date']),
      steps: map['steps']?.toInt() ?? 0,
      activeMinutes: map['activeMinutes']?.toInt() ?? 0,
      caloriesBurned: map['caloriesBurned']?.toInt() ?? 0,
      workoutCompleted: map['workoutCompleted'] ?? false,
      workoutPlanName: map['workoutPlanName'],
      completionPercentage: map['completionPercentage']?.toDouble() ?? 0.0,
    );
  }
}

class NutritionProgressModel {
  final DateTime date;
  final int caloriesConsumed;
  final int calorieTarget;
  final int proteinConsumed;
  final int proteinTarget;
  final int carbsConsumed;
  final int carbsTarget;
  final int fatConsumed;
  final int fatTarget;
  final int waterConsumedMl;
  final int waterTargetMl;
  final List<String> mealsLogged;

  NutritionProgressModel({
    required this.date,
    required this.caloriesConsumed,
    required this.calorieTarget,
    required this.proteinConsumed,
    required this.proteinTarget,
    required this.carbsConsumed,
    required this.carbsTarget,
    required this.fatConsumed,
    required this.fatTarget,
    this.waterConsumedMl = 0,
    this.waterTargetMl = 2500,
    this.mealsLogged = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'date': date.toIso8601String(),
      'caloriesConsumed': caloriesConsumed,
      'calorieTarget': calorieTarget,
      'proteinConsumed': proteinConsumed,
      'proteinTarget': proteinTarget,
      'carbsConsumed': carbsConsumed,
      'carbsTarget': carbsTarget,
      'fatConsumed': fatConsumed,
      'fatTarget': fatTarget,
      'waterConsumedMl': waterConsumedMl,
      'waterTargetMl': waterTargetMl,
      'mealsLogged': mealsLogged,
    };
  }

  factory NutritionProgressModel.fromMap(Map<String, dynamic> map) {
    return NutritionProgressModel(
      date: DateTime.parse(map['date']),
      caloriesConsumed: map['caloriesConsumed']?.toInt() ?? 0,
      calorieTarget: map['calorieTarget']?.toInt() ?? 2000,
      proteinConsumed: map['proteinConsumed']?.toInt() ?? 0,
      proteinTarget: map['proteinTarget']?.toInt() ?? 150,
      carbsConsumed: map['carbsConsumed']?.toInt() ?? 0,
      carbsTarget: map['carbsTarget']?.toInt() ?? 200,
      fatConsumed: map['fatConsumed']?.toInt() ?? 0,
      fatTarget: map['fatTarget']?.toInt() ?? 60,
      waterConsumedMl: map['waterConsumedMl']?.toInt() ?? 0,
      waterTargetMl: map['waterTargetMl']?.toInt() ?? 2500,
      mealsLogged: List<String>.from(map['mealsLogged'] ?? []),
    );
  }
}

class VitalMeasurementModel {
  final String id;
  final HealthMetricType type;
  final double value;
  final String unit;
  final DateTime timestamp;
  final MetricSource source;

  VitalMeasurementModel({
    String? id,
    required this.type,
    required this.value,
    required this.unit,
    required this.timestamp,
    required this.source,
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type.index,
      'value': value,
      'unit': unit,
      'timestamp': timestamp.toIso8601String(),
      'source': source.index,
    };
  }

  factory VitalMeasurementModel.fromMap(Map<String, dynamic> map) {
    return VitalMeasurementModel(
      id: map['id'],
      type: HealthMetricType.values[map['type'] as int],
      value: map['value']?.toDouble() ?? 0.0,
      unit: map['unit'] ?? '',
      timestamp: DateTime.parse(map['timestamp']),
      source: MetricSource.values[map['source'] as int],
    );
  }
}

class MedicationScheduleModel {
  final String id;
  final String name;
  final String dosage;
  final DateTime scheduledTime;
  final bool isTaken;
  final String? type; // 'medication' or 'supplement'

  MedicationScheduleModel({
    required this.id,
    required this.name,
    required this.dosage,
    required this.scheduledTime,
    this.isTaken = false,
    this.type = 'medication',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'dosage': dosage,
      'scheduledTime': scheduledTime.toIso8601String(),
      'isTaken': isTaken,
      'type': type,
    };
  }

  factory MedicationScheduleModel.fromMap(Map<String, dynamic> map) {
    return MedicationScheduleModel(
      id: map['id'],
      name: map['name'],
      dosage: map['dosage'],
      scheduledTime: DateTime.parse(map['scheduledTime']),
      isTaken: map['isTaken'] ?? false,
      type: map['type'],
    );
  }
}

class BodyCompositionModel {
  final DateTime date;
  final double weight;
  final double? bodyFatPercentage;
  final double? muscleMassPercentage;
  
  BodyCompositionModel({
    required this.date,
    required this.weight,
    this.bodyFatPercentage,
    this.muscleMassPercentage,
  });

  Map<String, dynamic> toMap() {
    return {
      'date': date.toIso8601String(),
      'weight': weight,
      'bodyFatPercentage': bodyFatPercentage,
      'muscleMassPercentage': muscleMassPercentage,
    };
  }

  factory BodyCompositionModel.fromMap(Map<String, dynamic> map) {
    return BodyCompositionModel(
      date: DateTime.parse(map['date']),
      weight: map['weight']?.toDouble() ?? 0.0,
      bodyFatPercentage: map['bodyFatPercentage']?.toDouble(),
      muscleMassPercentage: map['muscleMassPercentage']?.toDouble(),
    );
  }
}
