import 'package:lifeos/data/database/app_database.dart';

HealthDailyLogData testHealthDailyLog({
  String? id,
  required String date,
  int waterMl = 0,
  double sleepHours = 0.0,
  int caloriesConsumed = 0,
  int protein = 0,
  int carbs = 0,
  int fats = 0,
  bool workoutCompleted = false,
  int cardioMinutes = 0,
  bool stretchCompleted = false,
  DateTime? createdAt,
  DateTime? updatedAt,
}) {
  final now = DateTime.now();
  return HealthDailyLogData(
    id: id ?? 'id-$date',
    date: date,
    waterMl: waterMl,
    sleepHours: sleepHours,
    caloriesConsumed: caloriesConsumed,
    protein: protein,
    carbs: carbs,
    fats: fats,
    workoutCompleted: workoutCompleted,
    cardioMinutes: cardioMinutes,
    stretchCompleted: stretchCompleted,
    createdAt: createdAt ?? now,
    updatedAt: updatedAt ?? now,
  );
}

RoutineLogData testRoutineLog({
  required String id,
  required String routineId,
  required String date,
  bool completed = false,
  bool skipped = false,
  DateTime? createdAt,
  DateTime? updatedAt,
}) {
  final now = DateTime.now();
  return RoutineLogData(
    id: id,
    routineId: routineId,
    date: date,
    completed: completed,
    skipped: skipped,
    createdAt: createdAt ?? now,
    updatedAt: updatedAt ?? now,
  );
}
