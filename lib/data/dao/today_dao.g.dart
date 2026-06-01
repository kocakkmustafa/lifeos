// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'today_dao.dart';

// ignore_for_file: type=lint
mixin _$TodayDaoMixin on DatabaseAccessor<AppDatabase> {
  $RoutineTemplatesTable get routineTemplates =>
      attachedDatabase.routineTemplates;
  $RoutineSchedulesTable get routineSchedules =>
      attachedDatabase.routineSchedules;
  $RoutineTrackerLinksTable get routineTrackerLinks =>
      attachedDatabase.routineTrackerLinks;
  $TrackerDefinitionsTable get trackerDefinitions =>
      attachedDatabase.trackerDefinitions;
  $TrackerEntriesTable get trackerEntries => attachedDatabase.trackerEntries;
  TodayDaoManager get managers => TodayDaoManager(this);
}

class TodayDaoManager {
  final _$TodayDaoMixin _db;
  TodayDaoManager(this._db);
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
  $$TrackerDefinitionsTableTableManager get trackerDefinitions =>
      $$TrackerDefinitionsTableTableManager(
        _db.attachedDatabase,
        _db.trackerDefinitions,
      );
  $$TrackerEntriesTableTableManager get trackerEntries =>
      $$TrackerEntriesTableTableManager(
        _db.attachedDatabase,
        _db.trackerEntries,
      );
}
