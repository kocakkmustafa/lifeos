class GoalProgressLog {
  final String id;
  final String goalId;
  final String date;
  final double progressPercent;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const GoalProgressLog({
    required this.id,
    required this.goalId,
    required this.date,
    required this.progressPercent,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
}
