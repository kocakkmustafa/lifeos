import 'package:drift/drift.dart';
import 'package:lifeos/data/tables/global/sync_ready_table.dart';

@DataClassName('RoutineTemplateRow')
class RoutineTemplates extends SyncReadyTable {
  TextColumn get module => text()();
  TextColumn get title => text()();
  TextColumn get iconKey => text().nullable()();
  TextColumn get themeKey => text().nullable()();
}
