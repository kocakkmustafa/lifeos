import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/domain/repositories/write/health_write_repository.dart';
import 'package:lifeos/domain/repositories/write/education_write_repository.dart';
import 'package:lifeos/domain/repositories/write/finance_write_repository.dart';
import 'package:lifeos/domain/repositories/write/life_write_repository.dart';
import 'package:lifeos/domain/repositories/write/core_write_repository.dart';
import 'package:lifeos/domain/repositories/write/cross_module_write_repository.dart';
import 'package:lifeos/domain/models/core/user_profile.dart';
import 'package:lifeos/domain/models/core/app_setting.dart';
import 'package:lifeos/domain/models/health/health_profile.dart';
import 'package:lifeos/domain/models/health/diet_target.dart';
import 'package:lifeos/domain/models/health/hydration_target.dart';
import 'package:lifeos/domain/models/health/sleep_target.dart';
import 'package:lifeos/domain/models/health/workout_program.dart';
import 'package:lifeos/domain/models/health/workout_exercise.dart';
import 'package:lifeos/domain/models/health/supplement.dart';
import 'package:lifeos/domain/models/education/education_profile.dart';
import 'package:lifeos/domain/models/education/course.dart';
import 'package:lifeos/domain/models/education/study_program.dart';
import 'package:lifeos/domain/models/finance/finance_profile.dart';
import 'package:lifeos/domain/models/finance/asset.dart';
import 'package:lifeos/domain/models/life/life_profile.dart';
import 'package:lifeos/domain/models/life/long_term_goal.dart';
import 'package:lifeos/domain/models/cross_module/daily_entry.dart';

/// The ONLY service UI should use to handle Onboarding.
/// STRICTLY WRITE-ONLY boundary.
class OnboardingService {
  final CoreWriteRepository _coreRepo;
  final HealthWriteRepository _healthRepo;
  final EducationWriteRepository _eduRepo;
  final FinanceWriteRepository _financeRepo;
  final LifeWriteRepository _lifeRepo;
  final CrossModuleWriteRepository _crossModuleRepo;

  OnboardingService(
    this._coreRepo,
    this._healthRepo,
    this._eduRepo,
    this._financeRepo,
    this._lifeRepo,
    this._crossModuleRepo,
  );

  /// Saves the complete onboarding profile across all modules.
  Future<void> completeOnboarding({
    required UserProfile coreProfile,
    required HealthProfile healthProfile,
    required EducationProfile eduProfile,
    required FinanceProfile financeProfile,
    required LifeProfile lifeProfile,
  }) async {
    await HealthValueConsent.require();
    await _coreRepo.insertUserProfile(coreProfile);
    await _healthRepo.insertHealthProfile(healthProfile);
    await _eduRepo.insertEducationProfile(eduProfile);
    await _financeRepo.insertFinanceProfile(financeProfile);
    await _lifeRepo.insertLifeProfile(lifeProfile);
  }

  /// Specialized method for Health Onboarding Engine.
  /// Saves the complete health identity and configures the environment.
  Future<void> completeHealthOnboarding({
    required UserProfile coreProfile,
    required AppSetting settingsProfile,
    required HealthProfile healthProfile,
    required DietTarget dietTarget,
    required HydrationTarget hydrationTarget,
    required SleepTarget sleepTarget,
    required WorkoutProgram workoutProgram,
    required List<WorkoutExercise> workoutExercises,
    required List<Supplement> supplements,
    required DailyEntry initialDailyEntry,
  }) async {
    // Everything after the profile is health data of the person.
    await HealthValueConsent.require();
    // 1. Core Profile & Settings
    await _coreRepo.insertUserProfile(coreProfile);
    await _coreRepo.updateAppSettings(settingsProfile);

    // 2. Health Root Profile
    await _healthRepo.insertHealthProfile(healthProfile);

    // 3. Targets
    await _healthRepo.insertDietTarget(dietTarget);
    await _healthRepo.insertHydrationTarget(hydrationTarget);
    await _healthRepo.insertSleepTarget(sleepTarget);

    // 4. Workout Program & Exercises
    await _healthRepo.insertWorkoutProgram(workoutProgram);
    for (final exercise in workoutExercises) {
      await _healthRepo.insertWorkoutExercise(exercise);
    }

    // 5. Supplements
    for (final supp in supplements) {
      await _healthRepo.insertSupplementList(supp);
    }

    // 6. Initialize Today
    await _crossModuleRepo.insertDailyEntry(initialDailyEntry);
  }

  /// Specialized method for Education Onboarding Engine.
  /// Saves the active education focuses, scheduled study programs, and prepares Today.
  Future<void> completeEducationOnboarding({
    required EducationProfile eduProfile,
    required AppSetting settingsProfile,
    required List<Course> courses,
    required List<StudyProgram> studyPrograms,
    required DailyEntry initialDailyEntry,
  }) async {
    // 1. Settings (Mark completed)
    await _coreRepo.updateAppSettings(settingsProfile);

    // 2. Education Root Profile
    await _eduRepo.insertEducationProfile(eduProfile);

    // 3. Insert Courses
    for (final course in courses) {
      await _eduRepo.insertCourse(course);
    }

    // 4. Insert Study Programs
    for (final program in studyPrograms) {
      await _eduRepo.insertStudyProgram(program);
    }

    // 5. Initialize Today (with hasEducationEntry flag)
    await _crossModuleRepo.insertDailyEntry(initialDailyEntry);
  }

  /// Specialized method for Finance Onboarding Engine.
  /// Saves the finance identity, profile, optional assets, and prepares Today.
  Future<void> completeFinanceOnboarding({
    required FinanceProfile financeProfile,
    required AppSetting settingsProfile,
    required List<Asset> assets,
    required DailyEntry initialDailyEntry,
  }) async {
    // 1. Settings (Mark completed)
    await _coreRepo.updateAppSettings(settingsProfile);

    // 2. Finance Root Profile (upsert)
    await _financeRepo.insertFinanceProfile(financeProfile);

    // 3. Insert Assets (if any)
    for (final asset in assets) {
      await _financeRepo.insertAsset(asset);
    }

    // 4. Initialize Today (with hasFinanceEntry flag)
    await _crossModuleRepo.insertDailyEntry(initialDailyEntry);
  }

  /// Specialized method for Life Onboarding Engine.
  /// Saves the life identity, vision goals, and prepares Today.
  Future<void> completeLifeOnboarding({
    required LifeProfile lifeProfile,
    required AppSetting settingsProfile,
    required List<LongTermGoal> goals,
    required DailyEntry initialDailyEntry,
  }) async {
    // 1. Settings
    await _coreRepo.updateAppSettings(settingsProfile);

    // 2. Life Root Profile (upsert)
    await _lifeRepo.insertLifeProfile(lifeProfile);

    // 3. Insert Long-Term Goals
    for (final goal in goals) {
      await _lifeRepo.insertLongTermGoal(goal);
    }

    // 4. Initialize Today
    await _crossModuleRepo.insertDailyEntry(initialDailyEntry);
  }
}
