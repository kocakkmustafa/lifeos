class DailyEntry {
  final String id;
  final String date;
  final bool hasHealthEntry;
  final bool hasEducationEntry;
  final bool hasFinanceEntry;
  final bool hasLifeEntry;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const DailyEntry({
    required this.id,
    required this.date,
    required this.hasHealthEntry,
    required this.hasEducationEntry,
    required this.hasFinanceEntry,
    required this.hasLifeEntry,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
}
