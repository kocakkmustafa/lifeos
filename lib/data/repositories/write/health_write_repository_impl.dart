import '../../../domain/repositories/write/health_write_repository.dart';
import '../../database/app_database.dart';
import 'package:drift/drift.dart';

class HealthWriteRepositoryImpl implements HealthWriteRepository {
  final AppDatabase db;
  HealthWriteRepositoryImpl(this.db);

  @override
  Future<void> insertHealthProfile(HealthProfilesCompanion profile) async {
    await db.into(db.healthProfiles).insert(profile, mode: InsertMode.replace);
  }

  @override
  Future<void> insertDietTarget(DietTargetsCompanion target) async {
    await db.into(db.dietTargets).insert(target, mode: InsertMode.replace);
  }

  @override
  Future<void> insertHydrationTarget(HydrationTargetsCompanion target) async {
    await db.into(db.hydrationTargets).insert(target, mode: InsertMode.replace);
  }

  @override
  Future<void> insertSleepTarget(SleepTargetsCompanion target) async {
    await db.into(db.sleepTargets).insert(target, mode: InsertMode.replace);
  }

  @override
  Future<void> insertWorkoutProgram(WorkoutProgramsCompanion program) async {
    await db.into(db.workoutPrograms).insert(program, mode: InsertMode.replace);
  }

  @override
  Future<void> insertWorkoutExercise(WorkoutExercisesCompanion exercise) async {
    await db.into(db.workoutExercises).insert(exercise, mode: InsertMode.replace);
  }

  @override
  Future<void> insertSupplementList(SupplementListsCompanion supplement) async {
    await db.into(db.supplementLists).insert(supplement, mode: InsertMode.replace);
  }

  @override
  Future<void> insertHealthDailyLog(HealthDailyLogsCompanion log) async {
    await db.into(db.healthDailyLogs).insert(log, mode: InsertMode.replace);
  }
}
