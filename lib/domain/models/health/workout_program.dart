class WorkoutProgram {
  final String id;
  final String userId;
  final String splitType;
  final int weeklyFrequency;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const WorkoutProgram({
    required this.id,
    required this.userId,
    required this.splitType,
    required this.weeklyFrequency,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
}
