import 'package:drift/drift.dart';
import 'package:lifeos/data/tables/global/sync_ready_table.dart';

@DataClassName('GoalRow')
class Goals extends SyncReadyTable {
  TextColumn get module => text()();
  TextColumn get title => text()();
  TextColumn get goalType => text()();
  TextColumn get metricKey => text().nullable()();
  RealColumn get targetValue => real().nullable()();
  TextColumn get description => text().nullable()();
}
