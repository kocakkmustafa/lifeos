import '../../domain/repositories/write/health_write_repository.dart';
import '../../domain/repositories/write/education_write_repository.dart';
import '../../domain/repositories/write/finance_write_repository.dart';
import '../../domain/repositories/write/life_write_repository.dart';
import '../../domain/repositories/write/core_write_repository.dart';
import '../../domain/repositories/write/cross_module_write_repository.dart';
import '../../data/models/models.dart';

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
    required UserProfilesCompanion coreProfile,
    required HealthProfilesCompanion healthProfile,
    required EducationProfilesCompanion eduProfile,
    required FinanceProfilesCompanion financeProfile,
    required LifeProfilesCompanion lifeProfile,
  }) async {
    await _coreRepo.insertUserProfile(coreProfile);
    await _healthRepo.insertHealthProfile(healthProfile);
    await _eduRepo.insertEducationProfile(eduProfile);
    await _financeRepo.insertFinanceProfile(financeProfile);
    await _lifeRepo.insertLifeProfile(lifeProfile);
  }

  /// Specialized method for Health Onboarding Engine.
  /// Saves the complete health identity and configures the environment.
  Future<void> completeHealthOnboarding({
    required UserProfilesCompanion coreProfile,
    required AppSettingsCompanion settingsProfile,
    required HealthProfilesCompanion healthProfile,
    required DietTargetsCompanion dietTarget,
    required HydrationTargetsCompanion hydrationTarget,
    required SleepTargetsCompanion sleepTarget,
    required WorkoutProgramsCompanion workoutProgram,
    required List<WorkoutExercisesCompanion> workoutExercises,
    required List<SupplementListsCompanion> supplements,
    required DailyEntriesCompanion initialDailyEntry,
  }) async {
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
    required EducationProfilesCompanion eduProfile,
    required AppSettingsCompanion settingsProfile,
    required List<CoursesCompanion> courses,
    required List<StudyProgramsCompanion> studyPrograms,
    required DailyEntriesCompanion initialDailyEntry,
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
    required FinanceProfilesCompanion financeProfile,
    required AppSettingsCompanion settingsProfile,
    required List<AssetsCompanion> assets,
    required DailyEntriesCompanion initialDailyEntry,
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
    required LifeProfilesCompanion lifeProfile,
    required AppSettingsCompanion settingsProfile,
    required List<LongTermGoalsCompanion> goals,
    required DailyEntriesCompanion initialDailyEntry,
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

