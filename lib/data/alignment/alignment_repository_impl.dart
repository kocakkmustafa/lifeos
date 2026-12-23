import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/core/database/owned_rows.dart';
import 'package:lifeos/domain/alignment/entities/alignment_reason.dart';
import 'package:lifeos/domain/alignment/repositories/alignment_repository.dart';
import 'package:lifeos/domain/alignment/services/alignment_calculator.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/alignment/alignment_mapper.dart';

class AlignmentRepositoryImpl implements AlignmentRepository {
  final AppDatabase _db;
  final _uuid = const Uuid();

  AlignmentRepositoryImpl(this._db);

  @override
  Future<AlignmentDayInput> fetchDaySnapshot(String dateKey) async {
    final allRoutines = await (_db.selectOwn(_db.routines)
          ..where((t) => t.deletedAt.isNull()))
        .get();

    final logsQuery = _db.selectOwn(_db.routineLogs)
      ..where((t) => t.date.equals(dateKey))
      ..where((t) => t.deletedAt.isNull());
    final logs = await logsQuery.get();

    int? selfRatingRaw;

    int plannedDone = 0;
    int plannedPartial = 0;
    int plannedMissed = 0;
    int adHocDone = 0;

    List<String> completedNames = [];
    List<String> missedNames = [];

    final logMap = {for (var log in logs) log.routineId: log.completed};

    int expectedCount = 0;

    for (var routine in allRoutines) {
      if (!routine.critical) {
        expectedCount++;

        if (logMap.containsKey(routine.id)) {
          final isDone = logMap[routine.id]!;
          if (isDone) {
            plannedDone++;
            completedNames.add(routine.name);
          } else {
            plannedPartial++;
          }
        } else {
          plannedMissed++;
          missedNames.add(routine.name);
        }
      } else {
        if (logMap.containsKey(routine.id) && logMap[routine.id]!) {
          adHocDone++;
          completedNames.add('[AdHoc] ${routine.name}');
        }
      }
    }

    return AlignmentDayInput(
      dateKey: dateKey,
      expectedRoutinesCount: expectedCount,
      plannedDone: plannedDone,
      plannedPartial: plannedPartial,
      plannedMissed: plannedMissed,
      adHocDone: adHocDone,
      selfRatingRaw: selfRatingRaw,
      completedNames: completedNames,
      missedNames: missedNames,
    );
  }

  @override
  Future<void> upsertAlignmentDay(String dateKey, ComputedAlignmentDay day) async {
    final now = DateTime.now().toUtc();

    final owner = OwnedRows.forWrite();
    String? existingId;
    final existing = await (_db.selectOwn(_db.alignmentDays)
          ..where((t) => t.date.equals(dateKey)))
        .getSingleOrNull();
    existingId = existing?.id;

    final id = existingId ?? _uuid.v4();
    final companion = toAlignmentDaysCompanion(id, dateKey, day);

    final prepared = companion.copyWith(
      ownerRef: Value(owner),
      id: Value(id),
      createdAt: Value(now),
      updatedAt: Value(now),
    );

    await _db.into(_db.alignmentDays).insertOnConflictUpdate(prepared);
  }
}
