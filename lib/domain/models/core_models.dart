/// Domain read models for core entities. Data layer maps from Drift types to these.
library;


class UserProfileDto {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String name;
  final int age;
  final String gender;
  final double heightCm;
  final double weightKg;

  const UserProfileDto({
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

class AppSettingDto {
  final String themeMode;
  final bool reduceMotion;
  final bool onboardingCompleted;
  final int id;

  const AppSettingDto({
    required this.themeMode,
    required this.reduceMotion,
    required this.onboardingCompleted,
    required this.id,
  });
}
