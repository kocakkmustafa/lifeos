import 'package:lifeos/domain/repositories/write/core_write_repository.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:drift/drift.dart';
import 'package:lifeos/data/mappers/core/core_mappers.dart';
import 'package:lifeos/domain/models/core/user_profile.dart';
import 'package:lifeos/domain/models/core/app_setting.dart';

class CoreWriteRepositoryImpl implements CoreWriteRepository {
  final AppDatabase db;
  CoreWriteRepositoryImpl(this.db);

  @override
  Future<void> insertUserProfile(UserProfile profile) async {
    await db
        .into(db.userProfiles)
        .insert(profile.toCompanion(), mode: InsertMode.replace);
  }

  @override
  Future<void> updateAppSettings(AppSetting settings) async {
    await db
        .into(db.appSettings)
        .insert(settings.toCompanion(), mode: InsertMode.replace);
  }
}
