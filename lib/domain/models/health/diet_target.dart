class DietTarget {
  final String id;
  final int calories;
  final int proteinG;
  final int carbsG;
  final int fatsG;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const DietTarget({
    required this.id,
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatsG,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
}
