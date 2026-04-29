class Supplement {
  final String id;
  final String name;
  final String dosage;
  final String frequency;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const Supplement({
    required this.id,
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
}
