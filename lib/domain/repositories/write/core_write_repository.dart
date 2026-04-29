import 'package:lifeos/domain/models/core/user_profile.dart';
import 'package:lifeos/domain/models/core/app_setting.dart';

abstract class CoreWriteRepository {
  Future<void> insertUserProfile(UserProfile profile);
  Future<void> updateAppSettings(AppSetting settings);
}
