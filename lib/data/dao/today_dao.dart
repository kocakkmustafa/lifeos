import 'package:drift/drift.dart';
import 'package:lifeos/data/db/app_database.dart';
import 'package:lifeos/data/tables/global/routine_templates_table.dart';
import 'package:lifeos/data/tables/global/routine_schedules_table.dart';
import 'package:lifeos/data/tables/global/routine_tracker_links_table.dart';
import 'package:lifeos/data/tables/global/tracker_definitions_table.dart';
import 'package:lifeos/data/tables/global/tracker_entries_table.dart';

part 'today_dao.g.dart';

@DriftAccessor(tables: [
  RoutineTemplates,
  RoutineSchedules,
  RoutineTrackerLinks,
  TrackerDefinitions,
  TrackerEntries,
])
class TodayDao extends DatabaseAccessor<AppDatabase> with _$TodayDaoMixin {
  TodayDao(AppDatabase db) : super(db);

  Stream<List<RoutineWithSchedule>> watchEnabledRoutinesWithSchedules(
      String module) {
    final query = select(routineTemplates).join([
      innerJoin(
        routineSchedules,
        routineSchedules.routineId.equalsExp(routineTemplates.id),
      ),
    ])
      ..where(routineTemplates.module.equals(module))
      ..where(routineTemplates.deletedAt.isNull())
      ..where(routineSchedules.isEnabled.equals(true))
      ..where(routineSchedules.deletedAt.isNull());

    return query.watch().map((rows) {
      return rows.map((row) {
        final routine = row.readTable(routineTemplates);
        final schedule = row.readTable(routineSchedules);
        return RoutineWithSchedule(
          routineId: routine.id,
          title: routine.title,
          iconKey: routine.iconKey,
          themeKey: routine.themeKey,
          weekMask: schedule.weekMask,
        );
      }).toList();
    });
  }

  Stream<List<TrackerItemData>> watchRoutineTrackerItems(String routineId) {
    final query = select(routineTrackerLinks).join([
      innerJoin(
        trackerDefinitions,
        trackerDefinitions.id
            .equalsExp(routineTrackerLinks.trackerDefinitionId),
      ),
    ])
      ..where(routineTrackerLinks.routineId.equals(routineId))
      ..where(routineTrackerLinks.deletedAt.isNull())
      ..where(trackerDefinitions.deletedAt.isNull());

    return query.watch().map((rows) {
      return rows.map((row) {
        final link = row.readTable(routineTrackerLinks);
        final def = row.readTable(trackerDefinitions);
        return TrackerItemData(
          trackerKey: def.key,
          type: def.type,
          aggregation: def.aggregation,
          unit: def.unit,
          targetValue: link.targetValue,
        );
      }).toList();
    });
  }

  Stream<List<TrackerEntryRow>> watchEntriesForDay(
      DateTime dayStart, DateTime dayEnd,
      {String? module, int? limit, int? offset}) {
    final query = select(trackerEntries)
      ..where((e) => e.entryAt.isBiggerOrEqualValue(dayStart))
      ..where((e) => e.entryAt.isSmallerThanValue(dayEnd))
      ..where((e) => e.deletedAt.isNull());

    if (module != null) {
      query.where((e) => e.module.equals(module));
    }

    if (limit != null) {
      query.limit(limit, offset: offset);
    }

    query.orderBy(
        [(e) => OrderingTerm(expression: e.entryAt, mode: OrderingMode.asc)]);
    return query.watch();
  }
}

class RoutineWithSchedule {
  final String routineId;
  final String title;
  final String? iconKey;
  final String? themeKey;
  final int weekMask;
  RoutineWithSchedule(
      {required this.routineId,
      required this.title,
      this.iconKey,
      this.themeKey,
      required this.weekMask});
}

class TrackerItemData {
  final String trackerKey;
  final String type;
  final String aggregation;
  final String? unit;
  final double? targetValue;
  TrackerItemData(
      {required this.trackerKey,
      required this.type,
      required this.aggregation,
      this.unit,
      this.targetValue});
}
