import '../../../data/models/models.dart';

abstract class CoreReadRepository {
  Future<UserProfile?> getUserProfile(String id);
  Future<AppSetting?> getAppSettings();
}
