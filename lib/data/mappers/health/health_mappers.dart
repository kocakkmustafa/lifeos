import 'package:lifeos/domain/models/health/health_profile.dart';
import 'package:lifeos/domain/models/health/workout_program.dart';
import 'package:lifeos/domain/models/health/workout_exercise.dart';
import 'package:lifeos/domain/models/health/diet_target.dart';
import 'package:lifeos/domain/models/health/hydration_target.dart';
import 'package:lifeos/domain/models/health/sleep_target.dart';
import 'package:lifeos/domain/models/health/supplement.dart';
import 'package:lifeos/domain/models/health/health_daily_log.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:drift/drift.dart';

extension HealthProfileMapper on HealthProfile {
  static HealthProfile fromData(HealthProfileData data) {
    return HealthProfile(
      userId: data.userId,
      bmr: data.bmr,
      tdee: data.tdee,
      goalType: data.goalType,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      deletedAt: data.deletedAt,
    );
  }

  HealthProfilesCompanion toCompanion() {
    return HealthProfilesCompanion(
      userId: Value(userId),
      bmr: Value(bmr),
      tdee: Value(tdee),
      goalType: Value(goalType),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: Value(deletedAt),
    );
  }
}

extension WorkoutProgramMapper on WorkoutProgram {
  static WorkoutProgram fromData(WorkoutProgramData data) {
    return WorkoutProgram(
      id: data.id,
      userId: data.userId,
      splitType: data.splitType,
      weeklyFrequency: data.weeklyFrequency,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      deletedAt: data.deletedAt,
    );
  }

  WorkoutProgramsCompanion toCompanion() {
    return WorkoutProgramsCompanion(
      id: Value(id),
      userId: Value(userId),
      splitType: Value(splitType),
      weeklyFrequency: Value(weeklyFrequency),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: Value(deletedAt),
    );
  }
}

extension WorkoutExerciseMapper on WorkoutExercise {
  static WorkoutExercise fromData(WorkoutExerciseData data) {
    return WorkoutExercise(
      id: data.id,
      programId: data.programId,
      dayName: data.dayName,
      muscleGroup: data.muscleGroup,
      exerciseName: data.exerciseName,
      sets: data.sets,
      reps: data.reps,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      deletedAt: data.deletedAt,
    );
  }

  WorkoutExercisesCompanion toCompanion() {
    return WorkoutExercisesCompanion(
      id: Value(id),
      programId: Value(programId),
      dayName: Value(dayName),
      muscleGroup: Value(muscleGroup),
      exerciseName: Value(exerciseName),
      sets: Value(sets),
      reps: Value(reps),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: Value(deletedAt),
    );
  }
}

extension DietTargetMapper on DietTarget {
  static DietTarget fromData(DietTargetData data) {
    return DietTarget(
      id: data.id,
      calories: data.calories,
      proteinG: data.proteinG,
      carbsG: data.carbsG,
      fatsG: data.fatsG,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      deletedAt: data.deletedAt,
    );
  }

  DietTargetsCompanion toCompanion() {
    return DietTargetsCompanion(
      id: Value(id),
      calories: Value(calories),
      proteinG: Value(proteinG),
      carbsG: Value(carbsG),
      fatsG: Value(fatsG),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: Value(deletedAt),
    );
  }
}

extension HydrationTargetMapper on HydrationTarget {
  static HydrationTarget fromData(HydrationTargetData data) {
    return HydrationTarget(
      id: data.id,
      dailyMl: data.dailyMl,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      deletedAt: data.deletedAt,
    );
  }

  HydrationTargetsCompanion toCompanion() {
    return HydrationTargetsCompanion(
      id: Value(id),
      dailyMl: Value(dailyMl),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: Value(deletedAt),
    );
  }
}

extension SleepTargetMapper on SleepTarget {
  static SleepTarget fromData(SleepTargetData data) {
    return SleepTarget(
      id: data.id,
      targetHours: data.targetHours,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      deletedAt: data.deletedAt,
    );
  }

  SleepTargetsCompanion toCompanion() {
    return SleepTargetsCompanion(
      id: Value(id),
      targetHours: Value(targetHours),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: Value(deletedAt),
    );
  }
}

extension SupplementMapper on Supplement {
  static Supplement fromData(SupplementData data) {
    return Supplement(
      id: data.id,
      name: data.name,
      dosage: data.dosage,
      frequency: data.frequency,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      deletedAt: data.deletedAt,
    );
  }

  SupplementListsCompanion toCompanion() {
    return SupplementListsCompanion(
      id: Value(id),
      name: Value(name),
      dosage: Value(dosage),
      frequency: Value(frequency),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: Value(deletedAt),
    );
  }
}

extension HealthDailyLogMapper on HealthDailyLog {
  static HealthDailyLog fromData(HealthDailyLogData data) {
    return HealthDailyLog(
      id: data.id,
      date: data.date,
      caloriesConsumed: data.caloriesConsumed,
      protein: data.protein,
      carbs: data.carbs,
      fats: data.fats,
      waterMl: data.waterMl,
      sleepHours: data.sleepHours,
      workoutCompleted: data.workoutCompleted,
      cardioMinutes: data.cardioMinutes,
      stretchCompleted: data.stretchCompleted,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      deletedAt: data.deletedAt,
    );
  }

  HealthDailyLogsCompanion toCompanion() {
    return HealthDailyLogsCompanion(
      id: Value(id),
      date: Value(date),
      caloriesConsumed: Value(caloriesConsumed),
      protein: Value(protein),
      carbs: Value(carbs),
      fats: Value(fats),
      waterMl: Value(waterMl),
      sleepHours: Value(sleepHours),
      workoutCompleted: Value(workoutCompleted),
      cardioMinutes: Value(cardioMinutes),
      stretchCompleted: Value(stretchCompleted),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: Value(deletedAt),
    );
  }
}
