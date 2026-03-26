import 'package:lifeos/domain/repositories/read/core_read_repository.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/mappers/core/core_mappers.dart';
import 'package:lifeos/domain/models/core/user_profile.dart';
import 'package:lifeos/domain/models/core/app_setting.dart';

class CoreReadRepositoryImpl implements CoreReadRepository {
  final AppDatabase db;
  CoreReadRepositoryImpl(this.db);

  @override
  Future<UserProfile?> getUserProfile(String id) async {
    final row = await (db.select(db.userProfiles)
          ..where((t) => t.id.equals(id))
          ..where((t) => t.deletedAt.isNull()))
        .getSingleOrNull();
    return row != null ? UserProfileMapper.fromData(row) : null;
  }

  @override
  Future<AppSetting?> getAppSettings() async {
    final row = await (db.select(db.appSettings)..limit(1)).getSingleOrNull();
    return row != null ? AppSettingMapper.fromData(row) : null;
  }
}
