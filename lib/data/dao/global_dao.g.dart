// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'global_dao.dart';

// ignore_for_file: type=lint
mixin _$GlobalDaoMixin on DatabaseAccessor<AppDatabase> {
  $TrackerDefinitionsTable get trackerDefinitions =>
      attachedDatabase.trackerDefinitions;
  $RoutineTemplatesTable get routineTemplates =>
      attachedDatabase.routineTemplates;
  $RoutineSchedulesTable get routineSchedules =>
      attachedDatabase.routineSchedules;
  $RoutineTrackerLinksTable get routineTrackerLinks =>
      attachedDatabase.routineTrackerLinks;
  $GoalsTable get goals => attachedDatabase.goals;
  $TrackerEntriesTable get trackerEntries => attachedDatabase.trackerEntries;
  GlobalDaoManager get managers => GlobalDaoManager(this);
}

class GlobalDaoManager {
  final _$GlobalDaoMixin _db;
  GlobalDaoManager(this._db);
  $$TrackerDefinitionsTableTableManager get trackerDefinitions =>
      $$TrackerDefinitionsTableTableManager(
        _db.attachedDatabase,
        _db.trackerDefinitions,
      );
  $$RoutineTemplatesTableTableManager get routineTemplates =>
      $$RoutineTemplatesTableTableManager(
        _db.attachedDatabase,
        _db.routineTemplates,
      );
  $$RoutineSchedulesTableTableManager get routineSchedules =>
      $$RoutineSchedulesTableTableManager(
        _db.attachedDatabase,
        _db.routineSchedules,
      );
  $$RoutineTrackerLinksTableTableManager get routineTrackerLinks =>
      $$RoutineTrackerLinksTableTableManager(
        _db.attachedDatabase,
        _db.routineTrackerLinks,
      );
  $$GoalsTableTableManager get goals =>
      $$GoalsTableTableManager(_db.attachedDatabase, _db.goals);
  $$TrackerEntriesTableTableManager get trackerEntries =>
      $$TrackerEntriesTableTableManager(
        _db.attachedDatabase,
        _db.trackerEntries,
      );
}
