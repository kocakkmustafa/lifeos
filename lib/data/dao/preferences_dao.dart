import 'package:drift/drift.dart';
import 'package:lifeos/data/db/app_database.dart';
import 'package:lifeos/data/tables/global/user_preferences_table.dart';

part 'preferences_dao.g.dart';

@DriftAccessor(tables: [UserPreferences])
class PreferencesDao extends DatabaseAccessor<AppDatabase>
    with _$PreferencesDaoMixin {
  PreferencesDao(AppDatabase db) : super(db);

  Stream<UserPreference?> watchSingle() {
    return select(userPreferences).watchSingleOrNull();
  }

  Future<void> upsert(UserPreferencesCompanion row) {
    return into(userPreferences).insertOnConflictUpdate(row);
  }
}
