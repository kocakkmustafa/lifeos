import 'package:drift/drift.dart';
import 'package:lifeos/data/tables/global/sync_ready_table.dart';

@DataClassName('RoutineScheduleRow')
class RoutineSchedules extends SyncReadyTable {
  TextColumn get routineId => text()(); // reference to RoutineTemplates.id
  IntColumn get weekMask => integer()();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();
}
