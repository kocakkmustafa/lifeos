import 'package:drift/drift.dart';
import 'package:lifeos/data/tables/global/sync_ready_table.dart';

@DataClassName('UserPreference')
class UserPreferences extends SyncReadyTable {
  TextColumn get weightUnit => text().withDefault(const Constant('kg'))();
  TextColumn get waterUnit => text().withDefault(const Constant('ml'))();
  TextColumn get currencyCode => text().withDefault(const Constant('TRY'))();
}
