class HealthProfile {
  final String userId;
  final double bmr;
  final double tdee;
  final String goalType;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const HealthProfile({
    required this.userId,
    required this.bmr,
    required this.tdee,
    required this.goalType,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
}
