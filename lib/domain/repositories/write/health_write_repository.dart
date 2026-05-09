import 'package:lifeos/domain/models/health/health_profile.dart';
import 'package:lifeos/domain/models/health/diet_target.dart';
import 'package:lifeos/domain/models/health/hydration_target.dart';
import 'package:lifeos/domain/models/health/sleep_target.dart';
import 'package:lifeos/domain/models/health/workout_program.dart';
import 'package:lifeos/domain/models/health/workout_exercise.dart';
import 'package:lifeos/domain/models/health/supplement.dart';
import 'package:lifeos/domain/models/health/health_daily_log.dart';

abstract class HealthWriteRepository {
  Future<void> insertHealthProfile(HealthProfile profile);
  Future<void> insertDietTarget(DietTarget target);
  Future<void> insertHydrationTarget(HydrationTarget target);
  Future<void> insertSleepTarget(SleepTarget target);
  Future<void> insertWorkoutProgram(WorkoutProgram program);
  Future<void> insertWorkoutExercise(WorkoutExercise exercise);
  Future<void> insertSupplementList(Supplement supplement);
  Future<void> insertHealthDailyLog(HealthDailyLog log);

  /// Persist a single bloodwork entry (one marker + value + date + note).
  ///
  /// Expected [entry] shape:
  /// ```
  /// {
  ///   'markerId': String,
  ///   'value': num,
  ///   'date': String (ISO-8601),
  ///   'note': String?,
  /// }
  /// ```
  ///
  /// Stored in a dedicated Hive box to avoid introducing a Drift migration
  /// right before store submission; the box is keyed by a generated UUID so
  /// multiple readings per marker per day are supported.
  Future<void> saveBloodworkEntry(Map<String, dynamic> entry);
}
