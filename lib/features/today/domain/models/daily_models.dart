import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/storage/scope_key_move.dart';

part 'daily_models.g.dart';

@HiveType(typeId: 68)
class DailySummary {
  @HiveField(0)
  final DailyHealthData health;
  @HiveField(1)
  final DailyEducationData education;
  @HiveField(2)
  final DailyFinanceData finance;
  @HiveField(3)
  final DailyLifeData life;
  @HiveField(4)
  final DateTime date;

  const DailySummary({
    required this.health,
    required this.education,
    required this.finance,
    required this.life,
    required this.date,
  });

  Map<String, dynamic> toJson() {
    return {
      'health': health.toJson(),
      'education': education.toJson(),
      'finance': finance.toJson(),
      'life': life.toJson(),
      'date': date.toIso8601String(),
    };
  }

  factory DailySummary.fromJson(Map<String, dynamic> json) {
    return DailySummary(
      health: DailyHealthData.fromJson(json['health']),
      education: DailyEducationData.fromJson(json['education']),
      finance: DailyFinanceData.fromJson(json['finance']),
      life: DailyLifeData.fromJson(json['life']),
      date: DateTime.parse(json['date']),
    );
  }

  DailySummary copyWith({
    DailyHealthData? health,
    DailyEducationData? education,
    DailyFinanceData? finance,
    DailyLifeData? life,
    DateTime? date,
  }) {
    return DailySummary(
      health: health ?? this.health,
      education: education ?? this.education,
      finance: finance ?? this.finance,
      life: life ?? this.life,
      date: date ?? this.date,
    );
  }

  /// By content: the same day read from two keys is one record.
  @override
  bool operator ==(Object other) =>
      other is DailySummary && ScopeKeyMove.deepEq(toJson(), other.toJson());

  @override
  int get hashCode => date.hashCode;
}

// ─── NEW: Tracked Value for Event Sourcing ──────────────────────────

@HiveType(typeId: 69)
class TrackedValue {
  @HiveField(0)
  final dynamic manual;
  @HiveField(1)
  final dynamic auto;
  @HiveField(2)
  final dynamic ai;

  const TrackedValue({this.manual, this.auto, this.ai});

  dynamic get value => manual ?? auto ?? ai;

  T effective<T>(T defaultValue) {
    final val = manual ?? auto ?? ai;
    if (val == null) return defaultValue;
    if (val is T) return val;
    // Handle specific num conversions if needed
    if (T == double && val is int) return val.toDouble() as T;
    if (T == int && val is double) return val.toInt() as T;
    return val as T; // Will throw if type mismatch
  }

  double get confidence {
    if (manual != null) return 1.0;
    if (auto != null) return 0.8;
    if (ai != null) return 0.5;
    return 0.0;
  }

  String get source {
    if (manual != null) return 'manual';
    if (auto != null) return 'auto';
    if (ai != null) return 'ai';
    return 'none';
  }

  TrackedValue copyWith({dynamic manual, dynamic auto, dynamic ai}) {
    return TrackedValue(
      manual: manual ?? this.manual,
      auto: auto ?? this.auto,
      ai: ai ?? this.ai,
    );
  }

  Map<String, dynamic> toJson(Object? Function(dynamic value) toJsonT) => {
        'manual': manual != null ? toJsonT(manual) : null,
        'auto': auto != null ? toJsonT(auto) : null,
        'ai': ai != null ? toJsonT(ai) : null,
      };

  factory TrackedValue.fromJson(
      Map<String, dynamic> json, dynamic Function(Object? json) fromJsonT) {
    dynamic extract(dynamic data) {
      if (data is Map && data.containsKey('value')) return data['value'];
      return data;
    }

    return TrackedValue(
      manual:
          json['manual'] != null ? fromJsonT(extract(json['manual'])) : null,
      auto: json['auto'] != null ? fromJsonT(extract(json['auto'])) : null,
      ai: json['ai'] != null ? fromJsonT(extract(json['ai'])) : null,
    );
  }
}

// ─── NEW: Computed Stress Model ────────────────────────────────────

@HiveType(typeId: 70)
class ComputedStress {
  @HiveField(0)
  final int score; // 0-100
  @HiveField(1)
  final String label;
  @HiveField(2)
  final List<StressFactor> breakdown;
  @HiveField(3)
  final double confidence; // 0-100%

  const ComputedStress({
    required this.score,
    required this.label,
    required this.breakdown,
    this.confidence = 0.0,
  });

  Map<String, dynamic> toJson() => {
        'score': score,
        'label': label,
        'breakdown': breakdown.map((e) => e.toJson()).toList(),
        'confidence': confidence,
      };

  factory ComputedStress.fromJson(Map<String, dynamic> json) {
    return ComputedStress(
      score: json['score'] ?? 0,
      label: json['label'] ?? 'Unknown',
      breakdown: (json['breakdown'] as List?)
              ?.map((e) => StressFactor.fromJson(e))
              .toList() ??
          [],
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

@HiveType(typeId: 71)
class StressFactor {
  @HiveField(0)
  final String name; // e.g. "Sleep Debt"
  @HiveField(1)
  final double impact; // 0.0 - 1.0 (Contribution to stress)
  @HiveField(2)
  final String status; // "Optimal", "High"

  const StressFactor(
      {required this.name, required this.impact, required this.status});

  Map<String, dynamic> toJson() =>
      {'name': name, 'impact': impact, 'status': status};
  factory StressFactor.fromJson(Map<String, dynamic> json) => StressFactor(
        name: json['name'] ?? '',
        impact: (json['impact'] as num?)?.toDouble() ?? 0.0,
        status: json['status'] ?? '',
      );
}

@HiveType(typeId: 60)
class DailyHealthData {
  // Fitness
  @HiveField(0)
  final String fitnessProgramName;
  @HiveField(1)
  final double fitnessProgress;
  @HiveField(2)
  final bool isFitnessCompleted; // Could be tracked, keeping simple for now
  @HiveField(3)
  final int workoutDurationMinutes;
  @HiveField(4)
  final int caloriesBurned;
  @HiveField(5)
  final List<WorkoutExercise> exercises;

  // Cardio
  @HiveField(6)
  final String cardioProgramName;
  @HiveField(7)
  final int cardioDurationMinutes;
  @HiveField(8)
  final int cardioTargetMinutes;
  @HiveField(9)
  final bool isCardioCompleted;

  // Diet
  @HiveField(10)
  final TrackedValue caloriesConsumed; // Now Tracked
  @HiveField(11)
  final int caloriesGoal;
  @HiveField(12)
  final TrackedValue waterIntakeMl; // Now Tracked
  @HiveField(13)
  final int waterGoalMl;
  @HiveField(14)
  final String nextMeal;
  @HiveField(15)
  final double dietProgress; // Derived
  @HiveField(16)
  final List<DailyMeal> meals;

  // Sleep
  @HiveField(17)
  final TrackedValue sleepDuration; // Now Tracked
  @HiveField(18)
  final int sleepQualityScore;
  @HiveField(19)
  final TrackedValue sleepEfficiency; // Now Tracked
  @HiveField(20)
  final Map<String, double> sleepStages;
  @HiveField(21)
  final bool sleepTargetMet;

  // Stress
  @HiveField(22)
  final ComputedStress stress; // New Complex Object

  // Meds
  @HiveField(24)
  final List<DailyMed> meds;

  // Helpers
  int get caloriesRemaining => caloriesGoal - caloriesConsumed.effective(0);
  int get medsTaken => meds.where((m) => m.isTaken).length;
  int get medsTotal => meds.length;

  const DailyHealthData({
    required this.fitnessProgramName,
    required this.fitnessProgress,
    required this.isFitnessCompleted,
    this.workoutDurationMinutes = 0,
    this.caloriesBurned = 0,
    this.exercises = const [],
    this.cardioProgramName = "",
    this.cardioDurationMinutes = 0,
    this.cardioTargetMinutes = 0,
    this.isCardioCompleted = false,
    required this.caloriesConsumed,
    required this.caloriesGoal,
    required this.waterIntakeMl,
    this.waterGoalMl = 2500,
    required this.nextMeal,
    required this.dietProgress,
    this.meals = const [],
    required this.sleepDuration,
    this.sleepQualityScore = 0,
    required this.sleepEfficiency,
    this.sleepStages = const {},
    required this.sleepTargetMet,
    required this.stress,
    required this.meds,
  });

  DailyHealthData copyWith({
    String? fitnessProgramName,
    double? fitnessProgress,
    bool? isFitnessCompleted,
    int? workoutDurationMinutes,
    int? caloriesBurned,
    List<WorkoutExercise>? exercises,
    String? cardioProgramName,
    int? cardioDurationMinutes,
    int? cardioTargetMinutes,
    bool? isCardioCompleted,
    TrackedValue? caloriesConsumed,
    int? caloriesGoal,
    TrackedValue? waterIntakeMl,
    int? waterGoalMl,
    String? nextMeal,
    double? dietProgress,
    List<DailyMeal>? meals,
    TrackedValue? sleepDuration,
    int? sleepQualityScore,
    TrackedValue? sleepEfficiency,
    Map<String, double>? sleepStages,
    bool? sleepTargetMet,
    ComputedStress? stress,
    List<DailyMed>? meds,
  }) {
    return DailyHealthData(
      fitnessProgramName: fitnessProgramName ?? this.fitnessProgramName,
      fitnessProgress: fitnessProgress ?? this.fitnessProgress,
      isFitnessCompleted: isFitnessCompleted ?? this.isFitnessCompleted,
      workoutDurationMinutes:
          workoutDurationMinutes ?? this.workoutDurationMinutes,
      caloriesBurned: caloriesBurned ?? this.caloriesBurned,
      exercises: exercises ?? this.exercises,
      cardioProgramName: cardioProgramName ?? this.cardioProgramName,
      cardioDurationMinutes:
          cardioDurationMinutes ?? this.cardioDurationMinutes,
      cardioTargetMinutes: cardioTargetMinutes ?? this.cardioTargetMinutes,
      isCardioCompleted: isCardioCompleted ?? this.isCardioCompleted,
      caloriesConsumed: caloriesConsumed ?? this.caloriesConsumed,
      caloriesGoal: caloriesGoal ?? this.caloriesGoal,
      waterIntakeMl: waterIntakeMl ?? this.waterIntakeMl,
      waterGoalMl: waterGoalMl ?? this.waterGoalMl,
      nextMeal: nextMeal ?? this.nextMeal,
      dietProgress: dietProgress ?? this.dietProgress,
      meals: meals ?? this.meals,
      sleepDuration: sleepDuration ?? this.sleepDuration,
      sleepQualityScore: sleepQualityScore ?? this.sleepQualityScore,
      sleepEfficiency: sleepEfficiency ?? this.sleepEfficiency,
      sleepStages: sleepStages ?? this.sleepStages,
      sleepTargetMet: sleepTargetMet ?? this.sleepTargetMet,
      stress: stress ?? this.stress,
      meds: meds ?? this.meds,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fitnessProgramName': fitnessProgramName,
      'fitnessProgress': fitnessProgress,
      'isFitnessCompleted': isFitnessCompleted,
      'workoutDurationMinutes': workoutDurationMinutes,
      'caloriesBurned': caloriesBurned,
      'exercises': exercises.map((e) => e.toJson()).toList(),
      'cardioProgramName': cardioProgramName,
      'cardioDurationMinutes': cardioDurationMinutes,
      'cardioTargetMinutes': cardioTargetMinutes,
      'isCardioCompleted': isCardioCompleted,
      'caloriesConsumed': caloriesConsumed.toJson((v) => v),
      'caloriesGoal': caloriesGoal,
      'waterIntakeMl': waterIntakeMl.toJson((v) => v),
      'waterGoalMl': waterGoalMl,
      'nextMeal': nextMeal,
      'dietProgress': dietProgress,
      'meals': meals.map((e) => e.toJson()).toList(),
      'sleepDuration': sleepDuration.toJson((v) => v),
      'sleepQualityScore': sleepQualityScore,
      'sleepEfficiency': sleepEfficiency.toJson((v) => v),
      'sleepStages': sleepStages,
      'sleepTargetMet': sleepTargetMet,
      'stress': stress.toJson(),
      'meds': meds.map((e) => e.toJson()).toList(),
    };
  }

  factory DailyHealthData.fromJson(Map<String, dynamic> json) {
    return DailyHealthData(
      fitnessProgramName: json['fitnessProgramName'] ?? '',
      fitnessProgress: (json['fitnessProgress'] as num?)?.toDouble() ?? 0.0,
      isFitnessCompleted: json['isFitnessCompleted'] ?? false,
      workoutDurationMinutes: json['workoutDurationMinutes'] ?? 0,
      caloriesBurned: json['caloriesBurned'] ?? 0,
      exercises: (json['exercises'] as List?)
              ?.map((e) => WorkoutExercise.fromJson(e))
              .toList() ??
          [],
      cardioProgramName: json['cardioProgramName'] ?? '',
      cardioDurationMinutes: json['cardioDurationMinutes'] ?? 0,
      cardioTargetMinutes: json['cardioTargetMinutes'] ?? 0,
      isCardioCompleted: json['isCardioCompleted'] ?? false,
      caloriesConsumed:
          TrackedValue.fromJson(json['caloriesConsumed'], (j) => j as int),
      caloriesGoal: json['caloriesGoal'] ?? 0,
      waterIntakeMl:
          TrackedValue.fromJson(json['waterIntakeMl'], (j) => j as int),
      waterGoalMl: json['waterGoalMl'] ?? 2500,
      nextMeal: json['nextMeal'] ?? '',
      dietProgress: (json['dietProgress'] as num?)?.toDouble() ?? 0.0,
      meals: (json['meals'] as List?)
              ?.map((e) => DailyMeal.fromJson(e))
              .toList() ??
          [],
      sleepDuration: TrackedValue.fromJson(
          json['sleepDuration'], (j) => (j as num).toDouble()),
      sleepQualityScore: json['sleepQualityScore'] ?? 0,
      sleepEfficiency: TrackedValue.fromJson(
          json['sleepEfficiency'], (j) => (j as num).toDouble()),
      sleepStages: (json['sleepStages'] as Map?)?.cast<String, double>() ?? {},
      sleepTargetMet: json['sleepTargetMet'] ?? false,
      stress: ComputedStress.fromJson(json['stress']),
      meds:
          (json['meds'] as List?)?.map((e) => DailyMed.fromJson(e)).toList() ??
              [],
    );
  }
}

// ─── Existing Sub-Models (Unchanged mostly) ────────────────────────

@HiveType(typeId: 61)
class DailyMeal {
  @HiveField(0)
  final String name;
  @HiveField(1)
  final int calories;
  @HiveField(2)
  final bool isCompleted;
  @HiveField(3)
  final List<String> foods;

  const DailyMeal(
      {required this.name,
      required this.calories,
      required this.foods,
      this.isCompleted = false});

  DailyMeal copyWith({bool? isCompleted}) {
    return DailyMeal(
        name: name,
        calories: calories,
        foods: foods,
        isCompleted: isCompleted ?? this.isCompleted);
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'calories': calories,
        'isCompleted': isCompleted,
        'foods': foods,
      };

  factory DailyMeal.fromJson(Map<String, dynamic> json) => DailyMeal(
        name: json['name'] ?? '',
        calories: json['calories'] ?? 0,
        isCompleted: json['isCompleted'] ?? false,
        foods: (json['foods'] as List?)?.cast<String>() ?? [],
      );
}

@HiveType(typeId: 62)
class WorkoutExercise {
  @HiveField(0)
  final String name;
  @HiveField(1)
  final String setsReps;
  @HiveField(2)
  final bool isCompleted;

  const WorkoutExercise(
      {required this.name, required this.setsReps, this.isCompleted = false});

  WorkoutExercise copyWith({bool? isCompleted}) {
    return WorkoutExercise(
        name: name,
        setsReps: setsReps,
        isCompleted: isCompleted ?? this.isCompleted);
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'setsReps': setsReps,
        'isCompleted': isCompleted,
      };

  factory WorkoutExercise.fromJson(Map<String, dynamic> json) =>
      WorkoutExercise(
        name: json['name'] ?? '',
        setsReps: json['setsReps'] ?? '',
        isCompleted: json['isCompleted'] ?? false,
      );
}

@HiveType(typeId: 63)
class DailyMed {
  @HiveField(0)
  final String name;
  @HiveField(1)
  final String time;
  @HiveField(2)
  final bool isTaken;
  @HiveField(3)
  final DateTime? takenAt;

  const DailyMed(
      {required this.name,
      required this.time,
      this.isTaken = false,
      this.takenAt});

  DailyMed copyWith({bool? isTaken, DateTime? takenAt}) {
    return DailyMed(
        name: name,
        time: time,
        isTaken: isTaken ?? this.isTaken,
        takenAt: takenAt ?? this.takenAt);
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'time': time,
        'isTaken': isTaken,
        'takenAt': takenAt?.toIso8601String(),
      };

  factory DailyMed.fromJson(Map<String, dynamic> json) => DailyMed(
        name: json['name'] ?? '',
        time: json['time'] ?? '',
        isTaken: json['isTaken'] ?? false,
        takenAt:
            json['takenAt'] != null ? DateTime.parse(json['takenAt']) : null,
      );
}

@HiveType(typeId: 64)
class DailyEducationData {
  @HiveField(0)
  final double focusedMinutes;
  @HiveField(1)
  final double goalMinutes;
  @HiveField(2)
  final List<DailyTask> activeTasks;
  @HiveField(3)
  final List<DailyTask> completedTasks;

  const DailyEducationData({
    required this.focusedMinutes,
    required this.goalMinutes,
    required this.activeTasks,
    required this.completedTasks,
  });

  Map<String, dynamic> toJson() => {
        'focusedMinutes': focusedMinutes,
        'goalMinutes': goalMinutes,
        'activeTasks': activeTasks.map((e) => e.toJson()).toList(),
        'completedTasks': completedTasks.map((e) => e.toJson()).toList(),
      };

  factory DailyEducationData.fromJson(Map<String, dynamic> json) =>
      DailyEducationData(
        focusedMinutes: (json['focusedMinutes'] as num?)?.toDouble() ?? 0.0,
        goalMinutes: (json['goalMinutes'] as num?)?.toDouble() ?? 0.0,
        activeTasks: (json['activeTasks'] as List?)
                ?.map((e) => DailyTask.fromJson(e))
                .toList() ??
            [],
        completedTasks: (json['completedTasks'] as List?)
                ?.map((e) => DailyTask.fromJson(e))
                .toList() ??
            [],
      );
}

@HiveType(typeId: 65)
class DailyTask {
  @HiveField(0)
  final String title;
  @HiveField(1)
  final double progress;
  @HiveField(2)
  final bool isCompleted;

  const DailyTask(
      {required this.title, required this.progress, required this.isCompleted});

  Map<String, dynamic> toJson() =>
      {'title': title, 'progress': progress, 'isCompleted': isCompleted};
  factory DailyTask.fromJson(Map<String, dynamic> json) => DailyTask(
        title: json['title'] ?? '',
        progress: (json['progress'] as num?)?.toDouble() ?? 0.0,
        isCompleted: json['isCompleted'] ?? false,
      );
}

@HiveType(typeId: 66)
class DailyFinanceData {
  @HiveField(0)
  final double todayNetChange;
  @HiveField(1)
  final double todayIncome;
  @HiveField(2)
  final double todayExpense;
  @HiveField(3)
  final double todaySavings;
  @HiveField(4)
  final List<double> intradayTrend;

  const DailyFinanceData({
    required this.todayNetChange,
    required this.todayIncome,
    required this.todayExpense,
    required this.todaySavings,
    required this.intradayTrend,
  });

  Map<String, dynamic> toJson() => {
        'todayNetChange': todayNetChange,
        'todayIncome': todayIncome,
        'todayExpense': todayExpense,
        'todaySavings': todaySavings,
        'intradayTrend': intradayTrend
      };

  factory DailyFinanceData.fromJson(Map<String, dynamic> json) =>
      DailyFinanceData(
        todayNetChange: (json['todayNetChange'] as num?)?.toDouble() ?? 0.0,
        todayIncome: (json['todayIncome'] as num?)?.toDouble() ?? 0.0,
        todayExpense: (json['todayExpense'] as num?)?.toDouble() ?? 0.0,
        todaySavings: (json['todaySavings'] as num?)?.toDouble() ?? 0.0,
        intradayTrend: (json['intradayTrend'] as List?)?.cast<double>() ?? [],
      );
}

@HiveType(typeId: 67)
class DailyLifeData {
  @HiveField(0)
  final int alignmentScore;
  @HiveField(1)
  final String aiComment;

  const DailyLifeData({required this.alignmentScore, required this.aiComment});

  Map<String, dynamic> toJson() =>
      {'alignmentScore': alignmentScore, 'aiComment': aiComment};
  factory DailyLifeData.fromJson(Map<String, dynamic> json) => DailyLifeData(
        alignmentScore: json['alignmentScore'] ?? 0,
        aiComment: json['aiComment'] ?? '',
      );
}

// ─── Event Sourcing Enums ──────────────────────────────────────────

enum LifeOSModule {
  health,
  education,
  finance,
  life,
}

enum LifeOSEntity {
  workout,
  cardio,
  meal,
  calories,
  water,
  sleepDuration,
  sleepEfficiency,
  sleepQuality,
  stress,
  meds,
  task,
  focus,
  expense,
  income,
  habit,
  reflection,
}

enum LifeOSAction {
  set,
  toggle,
  complete,
  update,
  delete,
}

enum LifeOSSource {
  manual,
  auto,
  ai,
}
