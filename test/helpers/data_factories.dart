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
    ownerRef: 'guest',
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

/// v2 L-044 — çalışma logu haftalık özete GİRDİ oldu (taslak hesaplayıcı
/// `studyLogs`'u alıp hiç kullanmıyordu).
StudyDailyLogData testStudyDailyLog({
  String? id,
  required String date,
  String courseId = 'course-1',
  int minutesStudied = 0,
  bool completed = false,
  DateTime? createdAt,
  DateTime? updatedAt,
}) {
  final now = DateTime.now();
  return StudyDailyLogData(
    id: id ?? 'study-$date',
    date: date,
    courseId: courseId,
    minutesStudied: minutesStudied,
    completed: completed,
    createdAt: createdAt ?? now,
    updatedAt: updatedAt ?? now,
  );
}

/// v2 L-044 — günlük girişi haftalık özete GİRDİ oldu.
DailyEntryData testDailyEntry({
  String? id,
  required String date,
  bool hasHealthEntry = false,
  bool hasEducationEntry = false,
  bool hasFinanceEntry = false,
  bool hasLifeEntry = false,
  DateTime? createdAt,
  DateTime? updatedAt,
}) {
  final now = DateTime.now();
  return DailyEntryData(
    ownerRef: 'guest',
    id: id ?? 'entry-$date',
    date: date,
    hasHealthEntry: hasHealthEntry,
    hasEducationEntry: hasEducationEntry,
    hasFinanceEntry: hasFinanceEntry,
    hasLifeEntry: hasLifeEntry,
    createdAt: createdAt ?? now,
    updatedAt: updatedAt ?? now,
  );
}

/// v2 L-044 — hizalama günü haftalık özete GİRDİ oldu.
AlignmentDay testAlignmentDay({
  String? id,
  required String date,
  int overallScore = 0,
  int routineScore = 0,
  int? selfScore,
  double completenessRatio = 1.0,
  String reasonsJson = '[]',
  String sourceHash = 'h',
  DateTime? createdAt,
  DateTime? updatedAt,
}) {
  final now = DateTime.now();
  return AlignmentDay(
    ownerRef: 'guest',
    id: id ?? 'align-$date',
    date: date,
    overallScore: overallScore,
    routineScore: routineScore,
    selfScore: selfScore,
    completenessRatio: completenessRatio,
    reasonsJson: reasonsJson,
    sourceHash: sourceHash,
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
