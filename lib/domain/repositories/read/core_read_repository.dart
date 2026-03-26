import 'package:lifeos/domain/models/core/user_profile.dart';
import 'package:lifeos/domain/models/core/app_setting.dart';

abstract class CoreReadRepository {
  Future<UserProfile?> getUserProfile(String id);
  Future<AppSetting?> getAppSettings();
}
