class DailyAlignmentLog {
  final String id;
  final String date;
  final double alignmentScore;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const DailyAlignmentLog({
    required this.id,
    required this.date,
    required this.alignmentScore,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
}

// Equivalent to LifeDailyLog in repository interfaces
typedef LifeDailyLog = DailyAlignmentLog;
