import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/domain/repositories/read/health_read_repository.dart';
import 'package:lifeos/data/database/app_database.dart' as db;
import 'package:drift/drift.dart';
import 'package:lifeos/data/mappers/health/health_mappers.dart';
import 'package:lifeos/domain/models/health/health_profile.dart';
import 'package:lifeos/domain/models/health/workout_exercise.dart';
import 'package:lifeos/domain/models/health/health_daily_log.dart';

class HealthReadRepositoryImpl implements HealthReadRepository {
  final db.AppDatabase _db;
  HealthReadRepositoryImpl(this._db);

  @override
  Future<HealthProfile?> getHealthProfile(String userId) async {
    final data =
        await (_db.select(_db.healthProfiles)
              ..where((t) => t.userId.equals(userId))
              ..where((t) => t.deletedAt.isNull()))
            .getSingleOrNull();
    return data != null ? HealthProfileMapper.fromData(data) : null;
  }

  @override
  Future<List<WorkoutExercise>> getWorkoutExercisesForProgram(
    String programId,
  ) async {
    final data =
        await (_db.select(_db.workoutExercises)
              ..where((t) => t.programId.equals(programId))
              ..where((t) => t.deletedAt.isNull()))
            .get();
    return data.map<WorkoutExercise>(WorkoutExerciseMapper.fromData).toList();
  }

  @override
  Future<HealthDailyLog?> getHealthDailyLog(String date) async {
    final data =
        await (_db.selectOwn(_db.healthDailyLogs)
              ..where((t) => t.date.equals(date))
              ..where((t) => t.deletedAt.isNull()))
            .getSingleOrNull();
    return data != null ? HealthDailyLogMapper.fromData(data) : null;
  }

  @override
  Future<List<HealthDailyLog>> getHealthDailyLogsPaginated({
    required int limit,
    String? lastDate,
  }) async {
    final query = _db.selectOwn(_db.healthDailyLogs)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([
        (t) => OrderingTerm(expression: t.date, mode: OrderingMode.desc),
      ])
      ..limit(limit);

    if (lastDate != null) {
      query.where((t) => t.date.isSmallerThanValue(lastDate));
    }

    final data = await query.get();
    return data.map<HealthDailyLog>(HealthDailyLogMapper.fromData).toList();
  }
}
