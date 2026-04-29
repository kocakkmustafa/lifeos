class RoutineLog {
  final String id;
  final String routineId;
  final String date;
  final bool completed;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const RoutineLog({
    required this.id,
    required this.routineId,
    required this.date,
    required this.completed,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
}
