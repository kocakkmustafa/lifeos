class Routine {
  final String id;
  final String moduleType;
  final String name;
  final String frequency;
  final String frequencyType;
  final String specificDays;
  final bool critical;
  final String streakType;

  /// JSON bag (default `'{}'`). Reserved keys per faz:
  /// - `reminderTime`: "HH:mm" string (faz 1.1)
  /// - `type`: sealed RoutineType payload (faz 1.2.1)
  /// - `trackerLinkIds`: List<String> (faz 1.3)
  final String metadataJson;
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
    this.metadataJson = '{}',
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
}
