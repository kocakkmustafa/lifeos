import 'package:drift/drift.dart';
import 'package:lifeos/data/tables/global/sync_ready_table.dart';

@DataClassName('TrackerEntryRow')
class TrackerEntries extends SyncReadyTable {
  DateTimeColumn get entryAt => dateTime()();
  TextColumn get module => text()();
  TextColumn get trackerKey => text()();
  RealColumn get valueNum => real().nullable()();
  IntColumn get valueInt => integer().nullable()();
  BoolColumn get valueBool => boolean().nullable()();
  TextColumn get valueText => text().nullable()();
  TextColumn get source =>
      text().withDefault(const Constant('manual'))(); // manual/api
  TextColumn get note => text().nullable()();
}
