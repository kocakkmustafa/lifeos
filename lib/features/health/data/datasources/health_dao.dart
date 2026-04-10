import 'package:drift/drift.dart';

import '../../../../shared/database/app_database.dart';
import '../../../../shared/database/tables.dart';

part 'health_dao.g.dart';

@DriftAccessor(tables: [SleepLogs, WorkoutLogs, NutritionLogs])
class HealthDao extends DatabaseAccessor<AppDatabase> with _$HealthDaoMixin {
  HealthDao(super.db);

  // Sleep
  Future<int> insertSleep(SleepLogsCompanion entry) =>
      into(sleepLogs).insert(entry);

  Future<List<SleepLog>> getSleepLogs(int userId, DateTime start, DateTime end) =>
      (select(sleepLogs)
            ..where((t) =>
                t.userId.equals(userId) &
                t.sleepEnd.isBiggerOrEqualValue(start) &
                t.sleepEnd.isSmallerOrEqualValue(end))
            ..orderBy([(t) => OrderingTerm.desc(t.sleepEnd)]))
          .get();

  // Workout
  Future<int> insertWorkout(WorkoutLogsCompanion entry) =>
      into(workoutLogs).insert(entry);

  Future<List<WorkoutLog>> getWorkoutLogs(
          int userId, DateTime start, DateTime end) =>
      (select(workoutLogs)
            ..where((t) =>
                t.userId.equals(userId) &
                t.performedAt.isBiggerOrEqualValue(start) &
                t.performedAt.isSmallerOrEqualValue(end))
            ..orderBy([(t) => OrderingTerm.desc(t.performedAt)]))
          .get();

  // Nutrition
  Future<int> insertNutrition(NutritionLogsCompanion entry) =>
      into(nutritionLogs).insert(entry);

  Future<List<NutritionLog>> getNutritionLogs(
          int userId, DateTime start, DateTime end) =>
      (select(nutritionLogs)
            ..where((t) =>
                t.userId.equals(userId) &
                t.consumedAt.isBiggerOrEqualValue(start) &
                t.consumedAt.isSmallerOrEqualValue(end))
            ..orderBy([(t) => OrderingTerm.desc(t.consumedAt)]))
          .get();
}
