import 'package:lifeos/domain/models/health/health_profile.dart';
import 'package:lifeos/domain/models/health/workout_exercise.dart';
import 'package:lifeos/domain/models/health/health_daily_log.dart';

abstract class HealthReadRepository {
  Future<HealthProfile?> getHealthProfile(String userId);
  Future<List<WorkoutExercise>> getWorkoutExercisesForProgram(String programId);
  Future<HealthDailyLog?> getHealthDailyLog(String date);

  /// Paginated fetch for health daily logs to prevent loading all history at once.
  /// Uses cursor-based pagination (lastDate) for better performance than OFFSET.
  Future<List<HealthDailyLog>> getHealthDailyLogsPaginated({
    required int limit,
    String? lastDate,
  });
}
