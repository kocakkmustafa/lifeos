class HydrationTarget {
  final String id;
  final int dailyMl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const HydrationTarget({
    required this.id,
    required this.dailyMl,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
}
