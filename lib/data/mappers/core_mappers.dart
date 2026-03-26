import 'package:lifeos/domain/models/core_models.dart';
import 'package:lifeos/data/database/app_database.dart';

extension UserProfileMapping on UserProfileData {
  UserProfileDto toDomain() => UserProfileDto(
        id: id,
        createdAt: createdAt,
        updatedAt: updatedAt,
        deletedAt: deletedAt,
        name: name,
        age: age,
        gender: gender,
        heightCm: heightCm,
        weightKg: weightKg,
      );
}

extension AppSettingMapping on AppSettingData {
  AppSettingDto toDomain() => AppSettingDto(
        themeMode: themeMode,
        reduceMotion: reduceMotion,
        onboardingCompleted: onboardingCompleted,
        id: id,
      );
}
