import 'package:lifeos/domain/models/core/user_profile.dart';
import 'package:lifeos/domain/models/core/app_setting.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:drift/drift.dart';

extension UserProfileMapper on UserProfile {
  static UserProfile fromData(UserProfileData data) {
    return UserProfile(
      id: data.id,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      deletedAt: data.deletedAt,
      name: data.name,
      age: data.age,
      gender: data.gender,
      heightCm: data.heightCm,
      weightKg: data.weightKg,
    );
  }

  UserProfilesCompanion toCompanion() {
    return UserProfilesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: Value(deletedAt),
      name: Value(name),
      age: Value(age),
      gender: Value(gender),
      heightCm: Value(heightCm),
      weightKg: Value(weightKg),
    );
  }
}

extension AppSettingMapper on AppSetting {
  static AppSetting fromData(AppSettingData data) {
    return AppSetting(
      id: data.id,
      themeMode: data.themeMode,
      reduceMotion: data.reduceMotion,
      onboardingCompleted: data.onboardingCompleted,
    );
  }

  AppSettingsCompanion toCompanion() {
    return AppSettingsCompanion(
      id: Value(id),
      themeMode: Value(themeMode),
      reduceMotion: Value(reduceMotion),
      onboardingCompleted: Value(onboardingCompleted),
    );
  }
}
