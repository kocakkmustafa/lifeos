class SleepTarget {
  final String id;
  final double targetHours;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const SleepTarget({
    required this.id,
    required this.targetHours,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
}
