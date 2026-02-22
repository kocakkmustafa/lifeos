import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/domain/compute/health/health_compute_service.dart';
import 'package:lifeos/application/services/onboarding_service.dart';
import 'package:lifeos/data/models/models.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/data/repositories/write/core_write_repository_impl.dart';
import 'package:lifeos/data/repositories/write/health_write_repository_impl.dart';
import 'package:lifeos/data/repositories/write/education_write_repository_impl.dart';
import 'package:lifeos/data/repositories/write/finance_write_repository_impl.dart';
import 'package:lifeos/data/repositories/write/life_write_repository_impl.dart';
import 'package:lifeos/data/repositories/write/cross_module_write_repository_impl.dart';

class HealthOnboardingState {
  // 1. Basic Info
  final int? age;
  final bool? isMale;
  final double? heightCm;
  final double? weightKg;

  // 2. Medical
  final List<String> illnesses;
  final List<String> medications;
  final List<String> allergies;

  // 3. Goal
  final String? goalType; // cut, bulk, maintain, recomposition

  // 4. Activity
  final double? activityFactor; 

  // 5. Diet Preference
  final String? dietPreference; 

  // 6. Workout Structure
  final String? splitType; 
  final int? weeklyFrequency;

  // 7. Exercises (Day -> List of exercises)
  final Map<String, List<Map<String, dynamic>>> workoutExercises;

  // 8. Cardio
  final int? cardioMinutesPerWeek;

  // 9. Hydration
  final int? hydrationMlPerDay;

  // 10. Sleep
  final double? sleepHoursPerNight;

  // 11. Supplements
  final List<Map<String, String>> supplements;

  // Calculated Baseline
  final double? bmr;
  final double? tdee;
  final double? targetCalories;
  final int? targetProteinG;
  final int? targetFatsG;
  final int? targetCarbsG;

  final bool isSubmitting;
  final String? error;

  const HealthOnboardingState({
    this.age,
    this.isMale,
    this.heightCm,
    this.weightKg,
    this.illnesses = const [],
    this.medications = const [],
    this.allergies = const [],
    this.goalType,
    this.activityFactor,
    this.dietPreference,
    this.splitType,
    this.weeklyFrequency,
    this.workoutExercises = const {},
    this.cardioMinutesPerWeek,
    this.hydrationMlPerDay,
    this.sleepHoursPerNight,
    this.supplements = const [],
    this.bmr,
    this.tdee,
    this.targetCalories,
    this.targetProteinG,
    this.targetFatsG,
    this.targetCarbsG,
    this.isSubmitting = false,
    this.error,
  });

  HealthOnboardingState copyWith({
    int? age,
    bool? isMale,
    double? heightCm,
    double? weightKg,
    List<String>? illnesses,
    List<String>? medications,
    List<String>? allergies,
    String? goalType,
    double? activityFactor,
    String? dietPreference,
    String? splitType,
    int? weeklyFrequency,
    Map<String, List<Map<String, dynamic>>>? workoutExercises,
    int? cardioMinutesPerWeek,
    int? hydrationMlPerDay,
    double? sleepHoursPerNight,
    List<Map<String, String>>? supplements,
    double? bmr,
    double? tdee,
    double? targetCalories,
    int? targetProteinG,
    int? targetFatsG,
    int? targetCarbsG,
    bool? isSubmitting,
    String? error,
  }) {
    return HealthOnboardingState(
      age: age ?? this.age,
      isMale: isMale ?? this.isMale,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      illnesses: illnesses ?? this.illnesses,
      medications: medications ?? this.medications,
      allergies: allergies ?? this.allergies,
      goalType: goalType ?? this.goalType,
      activityFactor: activityFactor ?? this.activityFactor,
      dietPreference: dietPreference ?? this.dietPreference,
      splitType: splitType ?? this.splitType,
      weeklyFrequency: weeklyFrequency ?? this.weeklyFrequency,
      workoutExercises: workoutExercises ?? this.workoutExercises,
      cardioMinutesPerWeek: cardioMinutesPerWeek ?? this.cardioMinutesPerWeek,
      hydrationMlPerDay: hydrationMlPerDay ?? this.hydrationMlPerDay,
      sleepHoursPerNight: sleepHoursPerNight ?? this.sleepHoursPerNight,
      supplements: supplements ?? this.supplements,
      bmr: bmr ?? this.bmr,
      tdee: tdee ?? this.tdee,
      targetCalories: targetCalories ?? this.targetCalories,
      targetProteinG: targetProteinG ?? this.targetProteinG,
      targetFatsG: targetFatsG ?? this.targetFatsG,
      targetCarbsG: targetCarbsG ?? this.targetCarbsG,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      error: error ?? this.error,
    );
  }
}

class HealthOnboardingNotifier extends StateNotifier<HealthOnboardingState> {
  final HealthComputeService _compute;
  final OnboardingService _onboardingService;

  HealthOnboardingNotifier(this._compute, this._onboardingService)
      : super(const HealthOnboardingState());

  void setBasicInfo({required int age, required bool isMale, required double heightCm, required double weightKg}) {
    state = state.copyWith(age: age, isMale: isMale, heightCm: heightCm, weightKg: weightKg);
    _recalculate();
  }

  void setMedical({required List<String> illnesses, required List<String> medications, required List<String> allergies}) {
    state = state.copyWith(illnesses: illnesses, medications: medications, allergies: allergies);
  }

  void setGoalType(String goalType) {
    state = state.copyWith(goalType: goalType);
    _recalculate();
  }

  void setActivityFactor(double factor) {
    state = state.copyWith(activityFactor: factor);
    _recalculate();
  }

  void setDietPreference(String pref) {
    state = state.copyWith(dietPreference: pref);
  }

  void setWorkoutStructure({required String splitType, required int weeklyFrequency}) {
    state = state.copyWith(splitType: splitType, weeklyFrequency: weeklyFrequency);
  }

  void setWorkoutExercises(Map<String, List<Map<String, dynamic>>> exercises) {
    state = state.copyWith(workoutExercises: exercises);
  }

  void setCardio(int minutes) {
    state = state.copyWith(cardioMinutesPerWeek: minutes);
  }

  void setHydration(int ml) {
    state = state.copyWith(hydrationMlPerDay: ml);
  }

  void setSleep(double hours) {
    state = state.copyWith(sleepHoursPerNight: hours);
  }

  void setSupplements(List<Map<String, String>> supps) {
    state = state.copyWith(supplements: supps);
  }

  void _recalculate() {
    if (state.age == null || state.weightKg == null || state.heightCm == null || state.isMale == null) return;
    
    // BMR
    final bmr = _compute.calculateBMR(
      weightKg: state.weightKg!,
      heightCm: state.heightCm!,
      age: state.age!,
      isMale: state.isMale!,
    );
    
    // TDEE
    final activity = state.activityFactor ?? 1.2;
    final tdee = _compute.calculateTDEE(bmr, activityFactor: activity);

    // Goal Adjustments & Macros
    double? targetCals;
    int? p, f, c;
    
    if (state.goalType != null) {
      targetCals = _compute.calculateGoalTDEE(tdee, goalType: state.goalType!);
      final macros = _compute.calculateMacros(
        targetCalories: targetCals,
        weightKg: state.weightKg!,
        goalType: state.goalType!,
      );
      p = macros['proteinG'];
      f = macros['fatsG'];
      c = macros['carbsG'];
    }

    state = state.copyWith(
      bmr: bmr,
      tdee: tdee,
      targetCalories: targetCals,
      targetProteinG: p,
      targetFatsG: f,
      targetCarbsG: c,
      hydrationMlPerDay: state.hydrationMlPerDay ?? (state.weightKg! * 35).round(),
      sleepHoursPerNight: state.sleepHoursPerNight ?? 8.0,
    );
  }

  Future<void> submit() async {
    state = state.copyWith(isSubmitting: true, error: null);
    
    try {
      final uuid = const Uuid();
      final userId = 'user_${uuid.v4().substring(0, 8)}';
      
      // Compute final daily structure date
      final now = DateTime.now();
      final todayStr = '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      // Maps to DB Models
      final coreProfile = UserProfilesCompanion.insert(
        id: userId,
        name: 'User',
        age: state.age ?? 25,
        gender: state.isMale == true ? 'male' : 'female',
        heightCm: state.heightCm ?? 170,
        weightKg: state.weightKg ?? 70,
      );

      final settingsProfile = AppSettingsCompanion.insert(
        themeMode: const Value('system'),
        onboardingCompleted: const Value(true),
      );

      final healthProfile = HealthProfilesCompanion.insert(
        userId: userId,
        bmr: state.bmr ?? 0.0,
        tdee: state.tdee ?? 0.0,
        goalType: state.goalType ?? 'maintain',
      );

      final dietID = uuid.v4();
      final dietTarget = DietTargetsCompanion.insert(
        id: dietID,
        calories: state.targetCalories?.round() ?? 0,
        proteinG: state.targetProteinG ?? 0,
        carbsG: state.targetCarbsG ?? 0,
        fatsG: state.targetFatsG ?? 0,
      );

      final hydrationID = uuid.v4();
      final hydrationTarget = HydrationTargetsCompanion.insert(
        id: hydrationID,
        dailyMl: state.hydrationMlPerDay ?? 2000,
      );

      final sleepID = uuid.v4();
      final sleepTarget = SleepTargetsCompanion.insert(
        id: sleepID,
        targetHours: state.sleepHoursPerNight ?? 8.0,
      );

      final programID = uuid.v4();
      final workoutProgram = WorkoutProgramsCompanion.insert(
        id: programID,
        userId: userId,
        splitType: state.splitType ?? 'General',
        weeklyFrequency: state.weeklyFrequency ?? 3,
      );

      final workoutExercises = <WorkoutExercisesCompanion>[];
      state.workoutExercises.forEach((day, exercises) {
        for (final ex in exercises) {
          workoutExercises.add(WorkoutExercisesCompanion.insert(
            id: uuid.v4(),
            programId: programID,
            dayName: day,
            muscleGroup: ex['muscleGroup'] ?? '',
            exerciseName: ex['exerciseName'] ?? '',
            sets: ex['sets'] ?? 3,
            reps: ex['reps'] ?? '10-12',
          ));
        }
      });

      final supplementsList = <SupplementListsCompanion>[];
      for (final supp in state.supplements) {
        supplementsList.add(SupplementListsCompanion.insert(
          id: uuid.v4(),
          name: supp['name'] ?? '',
          dosage: supp['dosage'] ?? '',
          frequency: supp['frequency'] ?? 'Daily',
        ));
      }

      final initialDailyEntry = DailyEntriesCompanion.insert(
        date: todayStr,
        hasHealthEntry: false,
        hasFinanceEntry: false,
        hasEducationEntry: false,
        hasLifeEntry: false,
      );

      await _onboardingService.completeHealthOnboarding(
        coreProfile: coreProfile,
        settingsProfile: settingsProfile,
        healthProfile: healthProfile,
        dietTarget: dietTarget,
        hydrationTarget: hydrationTarget,
        sleepTarget: sleepTarget,
        workoutProgram: workoutProgram,
        workoutExercises: workoutExercises,
        supplements: supplementsList,
        initialDailyEntry: initialDailyEntry,
      );

      state = state.copyWith(isSubmitting: false);
    } catch (e) {
      state = state.copyWith(isSubmitting: false, error: e.toString());
    }
  }
}

// ── Providers ─────────────────────────────────────────────────────────────

final onboardingServiceProvider = Provider<OnboardingService>((ref) {
  final db = ref.watch(appDatabaseV2Provider);
  return OnboardingService(
    CoreWriteRepositoryImpl(db),
    HealthWriteRepositoryImpl(db),
    EducationWriteRepositoryImpl(db),
    FinanceWriteRepositoryImpl(db),
    LifeWriteRepositoryImpl(db),
    CrossModuleWriteRepositoryImpl(db),
  );
});

final healthComputeProvider = Provider<HealthComputeService>((ref) {
  return HealthComputeService();
});

final healthOnboardingProvider = StateNotifierProvider<HealthOnboardingNotifier, HealthOnboardingState>((ref) {
  return HealthOnboardingNotifier(
    ref.watch(healthComputeProvider), 
    ref.watch(onboardingServiceProvider)
  );
});
