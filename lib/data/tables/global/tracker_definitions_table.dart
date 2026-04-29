import 'package:drift/drift.dart';
import 'package:lifeos/data/tables/global/sync_ready_table.dart';

@DataClassName('TrackerDefinitionRow')
class TrackerDefinitions extends SyncReadyTable {
  TextColumn get key => text().unique()();
  TextColumn get module => text()(); // health, finance, education, life
  TextColumn get type => text()(); // number, boolean, ...
  TextColumn get aggregation => text()(); // sum, last, ...
  TextColumn get unit => text().nullable()();
  RealColumn get min => real().nullable()();
  RealColumn get max => real().nullable()();
  RealColumn get step => real().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
}
