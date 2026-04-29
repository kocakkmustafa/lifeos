class HealthDailyLog {
  final String id;
  final String date;
  final int caloriesConsumed;
  final int protein;
  final int carbs;
  final int fats;
  final int waterMl;
  final double sleepHours;
  final bool workoutCompleted;
  final int cardioMinutes;
  final bool stretchCompleted;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const HealthDailyLog({
    required this.id,
    required this.date,
    required this.caloriesConsumed,
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.waterMl,
    required this.sleepHours,
    required this.workoutCompleted,
    required this.cardioMinutes,
    required this.stretchCompleted,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
}
