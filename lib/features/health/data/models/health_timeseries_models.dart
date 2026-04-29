import 'package:uuid/uuid.dart';

// ─── Enums ───────────────────────────────────────────────────────────────────

enum WorkoutType { strength, cardio, hiit, flexibility, mobility, sport, other }

enum CardioZone { zone1, zone2, zone3, zone4, zone5 }

enum MovementPattern { push, pull, squat, hinge, carry, core, other }

enum BloodTestCategory {
  cbc,
  lipid,
  metabolic,
  thyroid,
  vitamin,
  liver,
  kidney,
  hormone,
  inflammatory
}

enum MealType { breakfast, lunch, dinner, snack, preworkout, postworkout }

enum RoutineFrequency { daily, weekly }

enum MoodLevel { terrible, bad, neutral, good, great }

enum DocumentType { mri, xray, ecg, labReport, prescription, other }

enum MetricDataSource { manual, wearable, healthApi, calculated, mock }

// ─── DailyHealthSnapshot ─────────────────────────────────────────────────────

class DailyHealthSnapshot {
  final DateTime date;
  final double healthIndex;
  final double fitnessScore;
  final double nutritionScore;
  final double recoveryScore;
  final double stressScore;
  final double mobilityScore;
  final double hydrationScore;
  final double? hrv;
  final int? restingHR;
  final double? weight;
  final double? vo2max;
  final double? sleepDebt;
  final double? readinessScore;
  final double confidence;

  const DailyHealthSnapshot({
    required this.date,
    required this.healthIndex,
    this.fitnessScore = 0,
    this.nutritionScore = 0,
    this.recoveryScore = 0,
    this.stressScore = 0,
    this.mobilityScore = 0,
    this.hydrationScore = 0,
    this.hrv,
    this.restingHR,
    this.weight,
    this.vo2max,
    this.sleepDebt,
    this.readinessScore,
    this.confidence = 0.5,
  });

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'healthIndex': healthIndex,
        'fitnessScore': fitnessScore,
        'nutritionScore': nutritionScore,
        'recoveryScore': recoveryScore,
        'stressScore': stressScore,
        'mobilityScore': mobilityScore,
        'hydrationScore': hydrationScore,
        'hrv': hrv,
        'restingHR': restingHR,
        'weight': weight,
        'vo2max': vo2max,
        'sleepDebt': sleepDebt,
        'readinessScore': readinessScore,
        'confidence': confidence,
      };

  factory DailyHealthSnapshot.fromJson(Map<String, dynamic> json) =>
      DailyHealthSnapshot(
        date: DateTime.parse(json['date'] as String),
        healthIndex: (json['healthIndex'] as num).toDouble(),
        fitnessScore: (json['fitnessScore'] as num?)?.toDouble() ?? 0,
        nutritionScore: (json['nutritionScore'] as num?)?.toDouble() ?? 0,
        recoveryScore: (json['recoveryScore'] as num?)?.toDouble() ?? 0,
        stressScore: (json['stressScore'] as num?)?.toDouble() ?? 0,
        mobilityScore: (json['mobilityScore'] as num?)?.toDouble() ?? 0,
        hydrationScore: (json['hydrationScore'] as num?)?.toDouble() ?? 0,
        hrv: (json['hrv'] as num?)?.toDouble(),
        restingHR: (json['restingHR'] as num?)?.toInt(),
        weight: (json['weight'] as num?)?.toDouble(),
        vo2max: (json['vo2max'] as num?)?.toDouble(),
        sleepDebt: (json['sleepDebt'] as num?)?.toDouble(),
        readinessScore: (json['readinessScore'] as num?)?.toDouble(),
        confidence: (json['confidence'] as num?)?.toDouble() ?? 0.5,
      );
}

// ─── ExerciseSet ─────────────────────────────────────────────────────────────

class ExerciseSet {
  final String exerciseName;
  final MovementPattern pattern;
  final int setNumber;
  final int reps;
  final double weight;
  final double? rpe;
  final bool isWarmup;

  const ExerciseSet({
    required this.exerciseName,
    this.pattern = MovementPattern.other,
    required this.setNumber,
    required this.reps,
    required this.weight,
    this.rpe,
    this.isWarmup = false,
  });

  Map<String, dynamic> toJson() => {
        'exerciseName': exerciseName,
        'pattern': pattern.index,
        'setNumber': setNumber,
        'reps': reps,
        'weight': weight,
        'rpe': rpe,
        'isWarmup': isWarmup,
      };

  factory ExerciseSet.fromJson(Map<String, dynamic> json) => ExerciseSet(
        exerciseName: json['exerciseName'] as String,
        pattern: MovementPattern.values[json['pattern'] as int? ?? 6],
        setNumber: (json['setNumber'] as num).toInt(),
        reps: (json['reps'] as num).toInt(),
        weight: (json['weight'] as num).toDouble(),
        rpe: (json['rpe'] as num?)?.toDouble(),
        isWarmup: json['isWarmup'] as bool? ?? false,
      );
}

// ─── WorkoutRecord ───────────────────────────────────────────────────────────

class WorkoutRecord {
  final String id;
  final DateTime date;
  final WorkoutType type;
  final String? programName;
  final String? sessionName;
  final int durationMinutes;
  final List<ExerciseSet> sets;
  final int? avgHeartRate;
  final int? maxHeartRate;
  final Map<CardioZone, int>? hrZoneMinutes;
  final int caloriesBurned;
  final String? notes;
  final bool hasInjuryFlag;
  final String? injuryNotes;
  final MetricDataSource source;

  WorkoutRecord({
    String? id,
    required this.date,
    required this.type,
    this.programName,
    this.sessionName,
    required this.durationMinutes,
    this.sets = const [],
    this.avgHeartRate,
    this.maxHeartRate,
    this.hrZoneMinutes,
    this.caloriesBurned = 0,
    this.notes,
    this.hasInjuryFlag = false,
    this.injuryNotes,
    this.source = MetricDataSource.manual,
  }) : id = id ?? const Uuid().v4();

  double get totalVolume => sets
      .where((s) => !s.isWarmup)
      .fold(0.0, (sum, s) => sum + s.reps * s.weight);

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'type': type.index,
        'programName': programName,
        'sessionName': sessionName,
        'durationMinutes': durationMinutes,
        'sets': sets.map((s) => s.toJson()).toList(),
        'avgHeartRate': avgHeartRate,
        'maxHeartRate': maxHeartRate,
        'hrZoneMinutes':
            hrZoneMinutes?.map((k, v) => MapEntry(k.index.toString(), v)),
        'caloriesBurned': caloriesBurned,
        'notes': notes,
        'hasInjuryFlag': hasInjuryFlag,
        'injuryNotes': injuryNotes,
        'source': source.index,
      };

  factory WorkoutRecord.fromJson(Map<String, dynamic> json) => WorkoutRecord(
        id: json['id'] as String?,
        date: DateTime.parse(json['date'] as String),
        type: WorkoutType.values[json['type'] as int? ?? 6],
        programName: json['programName'] as String?,
        sessionName: json['sessionName'] as String?,
        durationMinutes: (json['durationMinutes'] as num).toInt(),
        sets: (json['sets'] as List?)
                ?.map((s) =>
                    ExerciseSet.fromJson(Map<String, dynamic>.from(s as Map)))
                .toList() ??
            [],
        avgHeartRate: (json['avgHeartRate'] as num?)?.toInt(),
        maxHeartRate: (json['maxHeartRate'] as num?)?.toInt(),
        hrZoneMinutes: (json['hrZoneMinutes'] as Map?)?.map(
          (k, v) => MapEntry(
              CardioZone.values[int.parse(k as String)], (v as num).toInt()),
        ),
        caloriesBurned: (json['caloriesBurned'] as num?)?.toInt() ?? 0,
        notes: json['notes'] as String?,
        hasInjuryFlag: json['hasInjuryFlag'] as bool? ?? false,
        injuryNotes: json['injuryNotes'] as String?,
        source: MetricDataSource.values[json['source'] as int? ?? 0],
      );
}

// ─── CardioRecord ────────────────────────────────────────────────────────────

class CardioRecord {
  final String id;
  final DateTime date;
  final String activityName;
  final int durationMinutes;
  final double? distanceKm;
  final int? avgHeartRate;
  final int? maxHeartRate;
  final Map<CardioZone, int> zoneMinutes;
  final int caloriesBurned;
  final MetricDataSource source;

  CardioRecord({
    String? id,
    required this.date,
    required this.activityName,
    required this.durationMinutes,
    this.distanceKm,
    this.avgHeartRate,
    this.maxHeartRate,
    this.zoneMinutes = const {},
    this.caloriesBurned = 0,
    this.source = MetricDataSource.manual,
  }) : id = id ?? const Uuid().v4();

  int get zone2Minutes => zoneMinutes[CardioZone.zone2] ?? 0;

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'activityName': activityName,
        'durationMinutes': durationMinutes,
        'distanceKm': distanceKm,
        'avgHeartRate': avgHeartRate,
        'maxHeartRate': maxHeartRate,
        'zoneMinutes':
            zoneMinutes.map((k, v) => MapEntry(k.index.toString(), v)),
        'caloriesBurned': caloriesBurned,
        'source': source.index,
      };

  factory CardioRecord.fromJson(Map<String, dynamic> json) => CardioRecord(
        id: json['id'] as String?,
        date: DateTime.parse(json['date'] as String),
        activityName: json['activityName'] as String,
        durationMinutes: (json['durationMinutes'] as num).toInt(),
        distanceKm: (json['distanceKm'] as num?)?.toDouble(),
        avgHeartRate: (json['avgHeartRate'] as num?)?.toInt(),
        maxHeartRate: (json['maxHeartRate'] as num?)?.toInt(),
        zoneMinutes: (json['zoneMinutes'] as Map?)?.map(
              (k, v) => MapEntry(CardioZone.values[int.parse(k as String)],
                  (v as num).toInt()),
            ) ??
            {},
        caloriesBurned: (json['caloriesBurned'] as num?)?.toInt() ?? 0,
        source: MetricDataSource.values[json['source'] as int? ?? 0],
      );
}

// ─── NutritionRecord ─────────────────────────────────────────────────────────

class NutritionRecord {
  final String id;
  final DateTime date;
  final MealType mealType;
  final String? mealName;
  final int calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double? fiberG;
  final double? sodiumMg;
  final double? potassiumMg;
  final double? magnesiumMg;
  final double? omega3G;
  final double? ironMg;
  final double? vitB12Mcg;
  final double? vitDIu;
  final double? zincMg;
  final double? glycemicLoad;
  final int? waterMl;
  final DateTime? mealTime;
  final String? barcode;
  final MetricDataSource source;

  NutritionRecord({
    String? id,
    required this.date,
    required this.mealType,
    this.mealName,
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    this.fiberG,
    this.sodiumMg,
    this.potassiumMg,
    this.magnesiumMg,
    this.omega3G,
    this.ironMg,
    this.vitB12Mcg,
    this.vitDIu,
    this.zincMg,
    this.glycemicLoad,
    this.waterMl,
    this.mealTime,
    this.barcode,
    this.source = MetricDataSource.manual,
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'mealType': mealType.index,
        'mealName': mealName,
        'calories': calories,
        'proteinG': proteinG,
        'carbsG': carbsG,
        'fatG': fatG,
        'fiberG': fiberG,
        'sodiumMg': sodiumMg,
        'potassiumMg': potassiumMg,
        'magnesiumMg': magnesiumMg,
        'omega3G': omega3G,
        'ironMg': ironMg,
        'vitB12Mcg': vitB12Mcg,
        'vitDIu': vitDIu,
        'zincMg': zincMg,
        'glycemicLoad': glycemicLoad,
        'waterMl': waterMl,
        'mealTime': mealTime?.toIso8601String(),
        'barcode': barcode,
        'source': source.index,
      };

  factory NutritionRecord.fromJson(Map<String, dynamic> json) =>
      NutritionRecord(
        id: json['id'] as String?,
        date: DateTime.parse(json['date'] as String),
        mealType: MealType.values[json['mealType'] as int? ?? 0],
        mealName: json['mealName'] as String?,
        calories: (json['calories'] as num).toInt(),
        proteinG: (json['proteinG'] as num).toDouble(),
        carbsG: (json['carbsG'] as num).toDouble(),
        fatG: (json['fatG'] as num).toDouble(),
        fiberG: (json['fiberG'] as num?)?.toDouble(),
        sodiumMg: (json['sodiumMg'] as num?)?.toDouble(),
        potassiumMg: (json['potassiumMg'] as num?)?.toDouble(),
        magnesiumMg: (json['magnesiumMg'] as num?)?.toDouble(),
        omega3G: (json['omega3G'] as num?)?.toDouble(),
        ironMg: (json['ironMg'] as num?)?.toDouble(),
        vitB12Mcg: (json['vitB12Mcg'] as num?)?.toDouble(),
        vitDIu: (json['vitDIu'] as num?)?.toDouble(),
        zincMg: (json['zincMg'] as num?)?.toDouble(),
        glycemicLoad: (json['glycemicLoad'] as num?)?.toDouble(),
        waterMl: (json['waterMl'] as num?)?.toInt(),
        mealTime: json['mealTime'] != null
            ? DateTime.parse(json['mealTime'] as String)
            : null,
        barcode: json['barcode'] as String?,
        source: MetricDataSource.values[json['source'] as int? ?? 0],
      );
}

// ─── BloodTestRecord ─────────────────────────────────────────────────────────

class BloodTestMarker {
  final String name;
  final double value;
  final String unit;
  final double? refLow;
  final double? refHigh;

  const BloodTestMarker({
    required this.name,
    required this.value,
    required this.unit,
    this.refLow,
    this.refHigh,
  });

  bool get isNormal =>
      (refLow == null || value >= refLow!) &&
      (refHigh == null || value <= refHigh!);

  bool get isLow => refLow != null && value < refLow!;
  bool get isHigh => refHigh != null && value > refHigh!;

  Map<String, dynamic> toJson() => {
        'name': name,
        'value': value,
        'unit': unit,
        'refLow': refLow,
        'refHigh': refHigh,
      };

  factory BloodTestMarker.fromJson(Map<String, dynamic> json) =>
      BloodTestMarker(
        name: json['name'] as String,
        value: (json['value'] as num).toDouble(),
        unit: json['unit'] as String,
        refLow: (json['refLow'] as num?)?.toDouble(),
        refHigh: (json['refHigh'] as num?)?.toDouble(),
      );
}

class BloodTestRecord {
  final String id;
  final DateTime date;
  final BloodTestCategory category;
  final String? labName;
  final List<BloodTestMarker> markers;
  final String? notes;

  BloodTestRecord({
    String? id,
    required this.date,
    required this.category,
    this.labName,
    required this.markers,
    this.notes,
  }) : id = id ?? const Uuid().v4();

  int get abnormalCount => markers.where((m) => !m.isNormal).length;

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'category': category.index,
        'labName': labName,
        'markers': markers.map((m) => m.toJson()).toList(),
        'notes': notes,
      };

  factory BloodTestRecord.fromJson(Map<String, dynamic> json) =>
      BloodTestRecord(
        id: json['id'] as String?,
        date: DateTime.parse(json['date'] as String),
        category: BloodTestCategory.values[json['category'] as int? ?? 0],
        labName: json['labName'] as String?,
        markers: (json['markers'] as List?)
                ?.map((m) => BloodTestMarker.fromJson(
                    Map<String, dynamic>.from(m as Map)))
                .toList() ??
            [],
        notes: json['notes'] as String?,
      );
}

// ─── MedicalDocument ─────────────────────────────────────────────────────────

class MedicalDocument {
  final String id;
  final DateTime date;
  final DocumentType type;
  final String title;
  final String? description;
  final String encryptedFilePath;
  final String? mimeType;
  final int fileSizeBytes;

  MedicalDocument({
    String? id,
    required this.date,
    required this.type,
    required this.title,
    this.description,
    required this.encryptedFilePath,
    this.mimeType,
    this.fileSizeBytes = 0,
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'type': type.index,
        'title': title,
        'description': description,
        'encryptedFilePath': encryptedFilePath,
        'mimeType': mimeType,
        'fileSizeBytes': fileSizeBytes,
      };

  factory MedicalDocument.fromJson(Map<String, dynamic> json) =>
      MedicalDocument(
        id: json['id'] as String?,
        date: DateTime.parse(json['date'] as String),
        type: DocumentType.values[json['type'] as int? ?? 5],
        title: json['title'] as String,
        description: json['description'] as String?,
        encryptedFilePath: json['encryptedFilePath'] as String,
        mimeType: json['mimeType'] as String?,
        fileSizeBytes: (json['fileSizeBytes'] as num?)?.toInt() ?? 0,
      );
}

// ─── MedicationRecord ────────────────────────────────────────────────────────

class MedicationRecord {
  final String id;
  final String name;
  final String dosage;
  final String? category; // medication / supplement
  final DateTime startDate;
  final DateTime? endDate;
  final bool isCyclic;
  final int? cycleDaysOn;
  final int? cycleDaysOff;
  final List<DateTime> scheduledTimes;
  final List<String> sideEffects;
  final int? effectivenessRating; // 1-5
  final double? monthlyCost;
  final String? notes;

  MedicationRecord({
    String? id,
    required this.name,
    required this.dosage,
    this.category = 'supplement',
    required this.startDate,
    this.endDate,
    this.isCyclic = false,
    this.cycleDaysOn,
    this.cycleDaysOff,
    this.scheduledTimes = const [],
    this.sideEffects = const [],
    this.effectivenessRating,
    this.monthlyCost,
    this.notes,
  }) : id = id ?? const Uuid().v4();

  bool get isActive => endDate == null || endDate!.isAfter(DateTime.now());

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'dosage': dosage,
        'category': category,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate?.toIso8601String(),
        'isCyclic': isCyclic,
        'cycleDaysOn': cycleDaysOn,
        'cycleDaysOff': cycleDaysOff,
        'scheduledTimes':
            scheduledTimes.map((t) => t.toIso8601String()).toList(),
        'sideEffects': sideEffects,
        'effectivenessRating': effectivenessRating,
        'monthlyCost': monthlyCost,
        'notes': notes,
      };

  factory MedicationRecord.fromJson(Map<String, dynamic> json) =>
      MedicationRecord(
        id: json['id'] as String?,
        name: json['name'] as String,
        dosage: json['dosage'] as String,
        category: json['category'] as String?,
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: json['endDate'] != null
            ? DateTime.parse(json['endDate'] as String)
            : null,
        isCyclic: json['isCyclic'] as bool? ?? false,
        cycleDaysOn: (json['cycleDaysOn'] as num?)?.toInt(),
        cycleDaysOff: (json['cycleDaysOff'] as num?)?.toInt(),
        scheduledTimes: (json['scheduledTimes'] as List?)
                ?.map((t) => DateTime.parse(t as String))
                .toList() ??
            [],
        sideEffects: List<String>.from(json['sideEffects'] ?? []),
        effectivenessRating: (json['effectivenessRating'] as num?)?.toInt(),
        monthlyCost: (json['monthlyCost'] as num?)?.toDouble(),
        notes: json['notes'] as String?,
      );
}

// ─── RoutineCompletionRecord ─────────────────────────────────────────────────

class RoutineItem {
  final String id;
  final String name;
  final String icon;
  final RoutineFrequency frequency;
  final bool isCompleted;
  final int currentStreak;
  final int bestStreak;

  const RoutineItem({
    required this.id,
    required this.name,
    this.icon = '✓',
    required this.frequency,
    this.isCompleted = false,
    this.currentStreak = 0,
    this.bestStreak = 0,
  });

  RoutineItem copyWith(
          {bool? isCompleted, int? currentStreak, int? bestStreak}) =>
      RoutineItem(
        id: id,
        name: name,
        icon: icon,
        frequency: frequency,
        isCompleted: isCompleted ?? this.isCompleted,
        currentStreak: currentStreak ?? this.currentStreak,
        bestStreak: bestStreak ?? this.bestStreak,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'icon': icon,
        'frequency': frequency.index,
        'isCompleted': isCompleted,
        'currentStreak': currentStreak,
        'bestStreak': bestStreak,
      };

  factory RoutineItem.fromJson(Map<String, dynamic> json) => RoutineItem(
        id: json['id'] as String,
        name: json['name'] as String,
        icon: json['icon'] as String? ?? '✓',
        frequency: RoutineFrequency.values[json['frequency'] as int? ?? 0],
        isCompleted: json['isCompleted'] as bool? ?? false,
        currentStreak: (json['currentStreak'] as num?)?.toInt() ?? 0,
        bestStreak: (json['bestStreak'] as num?)?.toInt() ?? 0,
      );
}

class RoutineCompletionRecord {
  final DateTime date;
  final List<RoutineItem> dailyItems;
  final List<RoutineItem> weeklyItems;

  const RoutineCompletionRecord({
    required this.date,
    this.dailyItems = const [],
    this.weeklyItems = const [],
  });

  double get dailyCompliancePercent {
    if (dailyItems.isEmpty) return 0;
    return dailyItems.where((i) => i.isCompleted).length /
        dailyItems.length *
        100;
  }

  double get weeklyCompliancePercent {
    if (weeklyItems.isEmpty) return 0;
    return weeklyItems.where((i) => i.isCompleted).length /
        weeklyItems.length *
        100;
  }

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'dailyItems': dailyItems.map((i) => i.toJson()).toList(),
        'weeklyItems': weeklyItems.map((i) => i.toJson()).toList(),
      };

  factory RoutineCompletionRecord.fromJson(Map<String, dynamic> json) =>
      RoutineCompletionRecord(
        date: DateTime.parse(json['date'] as String),
        dailyItems: (json['dailyItems'] as List?)
                ?.map((i) =>
                    RoutineItem.fromJson(Map<String, dynamic>.from(i as Map)))
                .toList() ??
            [],
        weeklyItems: (json['weeklyItems'] as List?)
                ?.map((i) =>
                    RoutineItem.fromJson(Map<String, dynamic>.from(i as Map)))
                .toList() ??
            [],
      );
}

// ─── BodyMeasurementRecord ───────────────────────────────────────────────────

class BodyMeasurementRecord {
  final String id;
  final DateTime date;
  final double? chestCm;
  final double? waistCm;
  final double? hipsCm;
  final double? leftArmCm;
  final double? rightArmCm;
  final double? leftThighCm;
  final double? rightThighCm;
  final double? leftCalfCm;
  final double? rightCalfCm;
  final double? neckCm;
  final double? shouldersCm;

  BodyMeasurementRecord({
    String? id,
    required this.date,
    this.chestCm,
    this.waistCm,
    this.hipsCm,
    this.leftArmCm,
    this.rightArmCm,
    this.leftThighCm,
    this.rightThighCm,
    this.leftCalfCm,
    this.rightCalfCm,
    this.neckCm,
    this.shouldersCm,
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'chestCm': chestCm,
        'waistCm': waistCm,
        'hipsCm': hipsCm,
        'leftArmCm': leftArmCm,
        'rightArmCm': rightArmCm,
        'leftThighCm': leftThighCm,
        'rightThighCm': rightThighCm,
        'leftCalfCm': leftCalfCm,
        'rightCalfCm': rightCalfCm,
        'neckCm': neckCm,
        'shouldersCm': shouldersCm,
      };

  factory BodyMeasurementRecord.fromJson(Map<String, dynamic> json) =>
      BodyMeasurementRecord(
        id: json['id'] as String?,
        date: DateTime.parse(json['date'] as String),
        chestCm: (json['chestCm'] as num?)?.toDouble(),
        waistCm: (json['waistCm'] as num?)?.toDouble(),
        hipsCm: (json['hipsCm'] as num?)?.toDouble(),
        leftArmCm: (json['leftArmCm'] as num?)?.toDouble(),
        rightArmCm: (json['rightArmCm'] as num?)?.toDouble(),
        leftThighCm: (json['leftThighCm'] as num?)?.toDouble(),
        rightThighCm: (json['rightThighCm'] as num?)?.toDouble(),
        leftCalfCm: (json['leftCalfCm'] as num?)?.toDouble(),
        rightCalfCm: (json['rightCalfCm'] as num?)?.toDouble(),
        neckCm: (json['neckCm'] as num?)?.toDouble(),
        shouldersCm: (json['shouldersCm'] as num?)?.toDouble(),
      );
}

// ─── MoodRecord ──────────────────────────────────────────────────────────────

class MoodRecord {
  final String id;
  final DateTime date;
  final MoodLevel mood;
  final int? anxietyScore; // 0-10
  final int? burnoutScore; // 0-10
  final int? mentalClarity; // 1-10
  final double? deepWorkHours;
  final double? screenTimeHours;
  final int? breathworkMinutes;
  final String? notes;

  MoodRecord({
    String? id,
    required this.date,
    required this.mood,
    this.anxietyScore,
    this.burnoutScore,
    this.mentalClarity,
    this.deepWorkHours,
    this.screenTimeHours,
    this.breathworkMinutes,
    this.notes,
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'mood': mood.index,
        'anxietyScore': anxietyScore,
        'burnoutScore': burnoutScore,
        'mentalClarity': mentalClarity,
        'deepWorkHours': deepWorkHours,
        'screenTimeHours': screenTimeHours,
        'breathworkMinutes': breathworkMinutes,
        'notes': notes,
      };

  factory MoodRecord.fromJson(Map<String, dynamic> json) => MoodRecord(
        id: json['id'] as String?,
        date: DateTime.parse(json['date'] as String),
        mood: MoodLevel.values[json['mood'] as int? ?? 2],
        anxietyScore: (json['anxietyScore'] as num?)?.toInt(),
        burnoutScore: (json['burnoutScore'] as num?)?.toInt(),
        mentalClarity: (json['mentalClarity'] as num?)?.toInt(),
        deepWorkHours: (json['deepWorkHours'] as num?)?.toDouble(),
        screenTimeHours: (json['screenTimeHours'] as num?)?.toDouble(),
        breathworkMinutes: (json['breathworkMinutes'] as num?)?.toInt(),
        notes: json['notes'] as String?,
      );
}

// ─── BiometricReading ────────────────────────────────────────────────────────

class BiometricReading {
  final String id;
  final DateTime timestamp;
  final String metricKey;
  final double value;
  final String unit;
  final MetricDataSource source;

  BiometricReading({
    String? id,
    required this.timestamp,
    required this.metricKey,
    required this.value,
    required this.unit,
    this.source = MetricDataSource.manual,
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toJson() => {
        'id': id,
        'timestamp': timestamp.toIso8601String(),
        'metricKey': metricKey,
        'value': value,
        'unit': unit,
        'source': source.index,
      };

  factory BiometricReading.fromJson(Map<String, dynamic> json) =>
      BiometricReading(
        id: json['id'] as String?,
        timestamp: DateTime.parse(json['timestamp'] as String),
        metricKey: json['metricKey'] as String,
        value: (json['value'] as num).toDouble(),
        unit: json['unit'] as String,
        source: MetricDataSource.values[json['source'] as int? ?? 0],
      );
}
