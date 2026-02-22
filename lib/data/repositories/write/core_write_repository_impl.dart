import '../../../domain/repositories/write/core_write_repository.dart';
import '../../database/app_database.dart';
import 'package:drift/drift.dart';

class CoreWriteRepositoryImpl implements CoreWriteRepository {
  final AppDatabase db;
  CoreWriteRepositoryImpl(this.db);

  @override
  Future<void> insertUserProfile(UserProfilesCompanion profile) async {
    await db.into(db.userProfiles).insert(profile, mode: InsertMode.replace);
  }

  @override
  Future<void> updateAppSettings(AppSettingsCompanion settings) async {
    await db.into(db.appSettings).insert(settings, mode: InsertMode.replace);
  }
}
