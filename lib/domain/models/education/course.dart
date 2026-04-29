class Course {
  final String id;
  final String name;
  final String type;
  final String startDate;
  final String? endDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const Course({
    required this.id,
    required this.name,
    required this.type,
    required this.startDate,
    this.endDate,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
}
