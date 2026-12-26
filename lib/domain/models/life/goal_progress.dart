/// L2-084: one kept progress step of a long-term goal or plan.
class GoalProgress {
  const GoalProgress({
    required this.id,
    required this.goalId,
    required this.day,
    required this.percent,
  });

  final String id;
  final String goalId;

  /// The day the step was said for (`yyyy-MM-dd`).
  final DateTime day;

  /// 0 to 100.
  final double percent;
}
