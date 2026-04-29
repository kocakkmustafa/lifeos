class LongTermGoal {
  final String id;
  final String horizon;
  final String title;
  final String description;
  final String targetDate;
  final String? linkedModule;
  final String? measurableTarget;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const LongTermGoal({
    required this.id,
    required this.horizon,
    required this.title,
    required this.description,
    required this.targetDate,
    this.linkedModule,
    this.measurableTarget,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
}
