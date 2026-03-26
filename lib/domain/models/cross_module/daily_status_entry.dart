class DailyStatusEntry {
  final String id;
  final String date;
  final double healthScore;
  final double educationScore;
  final double financeScore;
  final double lifeScore;
  final bool dayAligned;
  final bool closed;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const DailyStatusEntry({
    required this.id,
    required this.date,
    required this.healthScore,
    required this.educationScore,
    required this.financeScore,
    required this.lifeScore,
    required this.dayAligned,
    required this.closed,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
}
