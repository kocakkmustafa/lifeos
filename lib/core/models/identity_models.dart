
enum GoalType { lose, gain, maintain }

enum DietType { standard, keto, vegan, intermittentFasting }

enum ExperienceLevel { beginner, intermediate, advanced }

enum ActivityLevel {
  sedentary,
  lightlyActive,
  moderatelyActive,
  veryActive,
  superActive
}

class Biometrics {
  final int age;
  final String gender; // 'Male', 'Female', or other
  final double height; // cm
  final double weight; // kg
  final double? neck; // cm
  final double? waist; // cm
  final double? hip; // cm

  Biometrics({
    required this.age,
    required this.gender,
    required this.height,
    required this.weight,
    this.neck,
    this.waist,
    this.hip,
  });

  Map<String, dynamic> toMap() => {
        'age': age,
        'gender': gender,
        'height': height,
        'weight': weight,
        'neck': neck,
        'waist': waist,
        'hip': hip,
      };

  factory Biometrics.fromMap(Map<String, dynamic> map) => Biometrics(
        age: map['age'] as int,
        gender: map['gender'] as String,
        height: (map['height'] as num).toDouble(),
        weight: (map['weight'] as num).toDouble(),
        neck: (map['neck'] as num?)?.toDouble(),
        waist: (map['waist'] as num?)?.toDouble(),
        hip: (map['hip'] as num?)?.toDouble(),
      );

  // Mifflin-St Jeor Equation
  double calculateBMR() {
    if (gender.toLowerCase() == 'male') {
      return (10 * weight) + (6.25 * height) - (5 * age) + 5;
    } else {
      return (10 * weight) + (6.25 * height) - (5 * age) - 161;
    }
  }

  Biometrics copyWith({
    int? age,
    String? gender,
    double? height,
    double? weight,
    double? neck,
    double? waist,
    double? hip,
  }) {
    return Biometrics(
      age: age ?? this.age,
      gender: gender ?? this.gender,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      neck: neck ?? this.neck,
      waist: waist ?? this.waist,
      hip: hip ?? this.hip,
    );
  }
}

class HealthProfile {
  final List<String> conditions;
  final List<String> medications;
  final List<String> supplements;
  final List<String> allergies;

  HealthProfile({
    this.conditions = const [],
    this.medications = const [],
    this.supplements = const [],
    this.allergies = const [],
  });

  HealthProfile copyWith({
    List<String>? conditions,
    List<String>? medications,
    List<String>? supplements,
    List<String>? allergies,
  }) {
    return HealthProfile(
      conditions: conditions ?? this.conditions,
      medications: medications ?? this.medications,
      supplements: supplements ?? this.supplements,
      allergies: allergies ?? this.allergies,
    );
  }

  Map<String, dynamic> toMap() => {
        'conditions': conditions,
        'medications': medications,
        'supplements': supplements,
        'allergies': allergies,
      };

  factory HealthProfile.fromMap(Map<String, dynamic> map) => HealthProfile(
        conditions: List<String>.from(map['conditions'] ?? []),
        medications: List<String>.from(map['medications'] ?? []),
        supplements: List<String>.from(map['supplements'] ?? []),
        allergies: List<String>.from(map['allergies'] ?? []),
      );
}

class FitnessRoutine {
  final ActivityLevel activityLevel;
  final int workoutsPerWeek;
  final List<int> workoutDays; // 1 = Monday, 7 = Sunday
  final String cardioPreference; // 'None', 'HIIT', 'LISS', etc.
  final String flexibilityPreference; // 'None', 'Yoga', 'Stretching'
  final GoalType goalType; // Moved goal here as it relates to routine

  FitnessRoutine({
    required this.activityLevel,
    required this.workoutsPerWeek,
    required this.workoutDays,
    this.cardioPreference = 'None',
    this.flexibilityPreference = 'None',
    required this.goalType,
  });

  Map<String, dynamic> toMap() => {
        'activityLevel': activityLevel.name,
        'workoutsPerWeek': workoutsPerWeek,
        'workoutDays': workoutDays,
        'cardioPreference': cardioPreference,
        'flexibilityPreference': flexibilityPreference,
        'goalType': goalType.name,
      };

  factory FitnessRoutine.fromMap(Map<String, dynamic> map) => FitnessRoutine(
        activityLevel: ActivityLevel.values
            .firstWhere((e) => e.name == map['activityLevel']),
        workoutsPerWeek: map['workoutsPerWeek'] as int,
        workoutDays: List<int>.from(map['workoutDays'] ?? []),
        cardioPreference: map['cardioPreference'] as String? ?? 'None',
        flexibilityPreference:
            map['flexibilityPreference'] as String? ?? 'None',
        goalType: GoalType.values.firstWhere((e) => e.name == map['goalType'],
            orElse: () => GoalType.maintain),
      );

  double get activityFactor {
    switch (activityLevel) {
      case ActivityLevel.sedentary:
        return 1.2;
      case ActivityLevel.lightlyActive:
        return 1.375;
      case ActivityLevel.moderatelyActive:
        return 1.55;
      case ActivityLevel.veryActive:
        return 1.725;
      case ActivityLevel.superActive:
        return 1.9;
    }
  }

  FitnessRoutine copyWith({
    ActivityLevel? activityLevel,
    int? workoutsPerWeek,
    List<int>? workoutDays,
    String? cardioPreference,
    String? flexibilityPreference,
    GoalType? goalType,
  }) {
    return FitnessRoutine(
      activityLevel: activityLevel ?? this.activityLevel,
      workoutsPerWeek: workoutsPerWeek ?? this.workoutsPerWeek,
      workoutDays: workoutDays ?? this.workoutDays,
      cardioPreference: cardioPreference ?? this.cardioPreference,
      flexibilityPreference:
          flexibilityPreference ?? this.flexibilityPreference,
      goalType: goalType ?? this.goalType,
    );
  }
}

class SleepProfile {
  final double targetSleepHours;
  final String typicalBedtime; // HH:mm
  final String typicalWakeTime; // HH:mm

  SleepProfile({
    required this.targetSleepHours,
    required this.typicalBedtime,
    required this.typicalWakeTime,
  });

  SleepProfile copyWith({
    double? targetSleepHours,
    String? typicalBedtime,
    String? typicalWakeTime,
  }) {
    return SleepProfile(
      targetSleepHours: targetSleepHours ?? this.targetSleepHours,
      typicalBedtime: typicalBedtime ?? this.typicalBedtime,
      typicalWakeTime: typicalWakeTime ?? this.typicalWakeTime,
    );
  }

  Map<String, dynamic> toMap() => {
        'targetSleepHours': targetSleepHours,
        'typicalBedtime': typicalBedtime,
        'typicalWakeTime': typicalWakeTime,
      };

  factory SleepProfile.fromMap(Map<String, dynamic> map) => SleepProfile(
        targetSleepHours: (map['targetSleepHours'] as num).toDouble(),
        typicalBedtime: map['typicalBedtime'] as String,
        typicalWakeTime: map['typicalWakeTime'] as String,
      );
}

// Derived nutrition targets based on other profiles
class NutritionTargets {
  final int dailyCalories;
  final int proteinGrams;
  final int carbGrams;
  final int fatGrams;

  NutritionTargets({
    required this.dailyCalories,
    required this.proteinGrams,
    required this.carbGrams,
    required this.fatGrams,
  });

  NutritionTargets copyWith({
    int? dailyCalories,
    int? proteinGrams,
    int? carbGrams,
    int? fatGrams,
  }) {
    return NutritionTargets(
      dailyCalories: dailyCalories ?? this.dailyCalories,
      proteinGrams: proteinGrams ?? this.proteinGrams,
      carbGrams: carbGrams ?? this.carbGrams,
      fatGrams: fatGrams ?? this.fatGrams,
    );
  }

  Map<String, dynamic> toMap() => {
        'dailyCalories': dailyCalories,
        'proteinGrams': proteinGrams,
        'carbGrams': carbGrams,
        'fatGrams': fatGrams,
      };

  factory NutritionTargets.fromMap(Map<String, dynamic> map) =>
      NutritionTargets(
        dailyCalories: map['dailyCalories'] as int,
        proteinGrams: map['proteinGrams'] as int,
        carbGrams: map['carbGrams'] as int,
        fatGrams: map['fatGrams'] as int,
      );
}

class UserIdentity {
  final Biometrics biometrics;
  final HealthProfile health;
  final FitnessRoutine fitness;
  final SleepProfile sleep;
  final NutritionTargets calculatedTargets;

  UserIdentity({
    required this.biometrics,
    required this.health,
    required this.fitness,
    required this.sleep,
    required this.calculatedTargets,
  });

  UserIdentity copyWith({
    Biometrics? biometrics,
    HealthProfile? health,
    FitnessRoutine? fitness,
    SleepProfile? sleep,
    NutritionTargets? calculatedTargets,
  }) {
    return UserIdentity(
      biometrics: biometrics ?? this.biometrics,
      health: health ?? this.health,
      fitness: fitness ?? this.fitness,
      sleep: sleep ?? this.sleep,
      calculatedTargets: calculatedTargets ?? this.calculatedTargets,
    );
  }

  Map<String, dynamic> toMap() => {
        'biometrics': biometrics.toMap(),
        'health': health.toMap(),
        'fitness': fitness.toMap(),
        'sleep': sleep.toMap(),
        'calculatedTargets': calculatedTargets.toMap(),
      };

  factory UserIdentity.fromMap(Map<String, dynamic> map) => UserIdentity(
        biometrics:
            Biometrics.fromMap(Map<String, dynamic>.from(map['biometrics'])),
        health: HealthProfile.fromMap(Map<String, dynamic>.from(map['health'])),
        fitness:
            FitnessRoutine.fromMap(Map<String, dynamic>.from(map['fitness'])),
        sleep: SleepProfile.fromMap(Map<String, dynamic>.from(map['sleep'])),
        calculatedTargets: NutritionTargets.fromMap(
            Map<String, dynamic>.from(map['calculatedTargets'])),
      );
}
