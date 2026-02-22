import '../../../domain/repositories/read/core_read_repository.dart';
import '../../database/app_database.dart';
import '../../models/models.dart';

class CoreReadRepositoryImpl implements CoreReadRepository {
  final AppDatabase db;
  CoreReadRepositoryImpl(this.db);

  @override
  Future<UserProfile?> getUserProfile(String id) async {
    return (db.select(db.userProfiles)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  @override
  Future<AppSetting?> getAppSettings() async {
    return (db.select(db.appSettings)..limit(1)).getSingleOrNull();
  }
}
