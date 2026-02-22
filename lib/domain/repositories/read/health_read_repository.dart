import '../../../data/models/models.dart';

abstract class HealthReadRepository {
  Future<HealthProfile?> getHealthProfile(String userId);
  Future<List<WorkoutExercise>> getWorkoutExercisesForProgram(String programId);
  Future<HealthDailyLog?> getHealthDailyLog(String date);
}
