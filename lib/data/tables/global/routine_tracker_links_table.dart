import 'package:drift/drift.dart';
import 'package:lifeos/data/tables/global/sync_ready_table.dart';

@DataClassName('RoutineTrackerLinkRow')
class RoutineTrackerLinks extends SyncReadyTable {
  TextColumn get routineId => text()();
  TextColumn get trackerDefinitionId => text()();
  RealColumn get targetValue => real().nullable()();
}
