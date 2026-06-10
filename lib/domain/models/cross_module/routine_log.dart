class RoutineLog {
  final String id;
  final String routineId;
  final String date;
  final bool completed;
  /// Per-day numeric value (faz 1.2.3). Null for Checkbox routines.
  /// For Quantity: "3" out of `metadata.type.target=3`.
  /// For Duration: minutes done.
  /// For TargetByDate: cumulative-or-daily progress toward goal.
  final double? value;
  /// Optional free-text note recorded with the completion.
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const RoutineLog({
    required this.id,
    required this.routineId,
    required this.date,
    required this.completed,
    this.value,
    this.note,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
}
