import '../../../domain/repositories/read/health_read_repository.dart';
import '../../database/app_database.dart';
import '../../models/models.dart';

class HealthReadRepositoryImpl implements HealthReadRepository {
  final AppDatabase db;
  HealthReadRepositoryImpl(this.db);

  @override
  Future<HealthProfile?> getHealthProfile(String userId) async {
    return (db.select(db.healthProfiles)..where((t) => t.userId.equals(userId))).getSingleOrNull();
  }

  @override
  Future<List<WorkoutExercise>> getWorkoutExercisesForProgram(String programId) async {
    return (db.select(db.workoutExercises)..where((t) => t.programId.equals(programId))).get();
  }

  @override
  Future<HealthDailyLog?> getHealthDailyLog(String date) async {
    return (db.select(db.healthDailyLogs)..where((t) => t.date.equals(date))).getSingleOrNull();
  }
}
