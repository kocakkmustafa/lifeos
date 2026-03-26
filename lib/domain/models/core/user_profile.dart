class UserProfile {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String name;
  final int age;
  final String gender;
  final double heightCm;
  final double weightKg;

  const UserProfile({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.name,
    required this.age,
    required this.gender,
    required this.heightCm,
    required this.weightKg,
  });
}
