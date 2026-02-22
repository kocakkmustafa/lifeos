import '../../../data/models/models.dart';

abstract class HealthWriteRepository {
  Future<void> insertHealthProfile(HealthProfilesCompanion profile);
  Future<void> insertDietTarget(DietTargetsCompanion target);
  Future<void> insertHydrationTarget(HydrationTargetsCompanion target);
  Future<void> insertSleepTarget(SleepTargetsCompanion target);
  Future<void> insertWorkoutProgram(WorkoutProgramsCompanion program);
  Future<void> insertWorkoutExercise(WorkoutExercisesCompanion exercise);
  Future<void> insertSupplementList(SupplementListsCompanion supplement);
  Future<void> insertHealthDailyLog(HealthDailyLogsCompanion log);
}
