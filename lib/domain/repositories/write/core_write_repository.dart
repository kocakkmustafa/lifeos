import '../../../data/models/models.dart';

abstract class CoreWriteRepository {
  Future<void> insertUserProfile(UserProfilesCompanion profile);
  Future<void> updateAppSettings(AppSettingsCompanion settings);
}
