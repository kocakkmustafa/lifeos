class Routine {
  final String id;
  final String moduleType;
  final String name;
  final String frequency;
  final String frequencyType;
  final String specificDays;
  final bool critical;
  final String streakType;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const Routine({
    required this.id,
    required this.moduleType,
    required this.name,
    required this.frequency,
    required this.frequencyType,
    required this.specificDays,
    required this.critical,
    required this.streakType,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
}
