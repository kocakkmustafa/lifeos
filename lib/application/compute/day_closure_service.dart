import 'package:drift/drift.dart';

import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/compute/routine_compute_service.dart';

/// Closes a day: finalizes scores, computes alignment, updates streaks.
/// Lives in application so it can use AppDatabase.
class DayClosureService {
  final AppDatabase _db;
  final RoutineComputeService _compute;

  DayClosureService(this._db, this._compute);

  Future<void> closeDay(DateTime date) async {
    final dateStr = _formatDate(date);

    final allRoutines = await _db.selectOwn(_db.routines).get();
    final dayLogs = await (_db.selectOwn(_db.routineLogs)
          ..where((l) => l.date.equals(dateStr)))
        .get();

    int criticalTotal = 0;
    int criticalCompleted = 0;
    int scheduledTotal = 0;
    int completedTotal = 0;

    for (final routine in allRoutines) {
      final scheduled = _compute.isScheduledForDate(
        frequencyType: routine.frequencyType,
        specificDaysJson: routine.specificDays,
        date: date,
      );
      if (!scheduled) continue;

      scheduledTotal++;
      final log = dayLogs.where((l) => l.routineId == routine.id).firstOrNull;
      final completed = log?.completed ?? false;

      if (completed) completedTotal++;

      if (routine.critical) {
        criticalTotal++;
        if (completed) criticalCompleted++;
      }
    }

    final alignmentScore =
        scheduledTotal > 0 ? (completedTotal / scheduledTotal * 100) : 100.0;

    final dayAligned = _compute.isDayAligned(
      alignmentScore: alignmentScore,
      criticalTotal: criticalTotal,
      criticalCompleted: criticalCompleted,
    );

    await _db.into(_db.dailyStatus).insertOnConflictUpdate(
          DailyStatusCompanion.insert(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            date: dateStr,
            dayAligned: Value(dayAligned),
            closed: const Value(true),
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );

    final existing = await (_db.selectOwn(_db.dailyEntries)
          ..where((e) => e.date.equals(dateStr)))
        .getSingleOrNull();

    if (existing == null) {
      await _db.into(_db.dailyEntries).insert(
            DailyEntriesCompanion.insert(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              date: dateStr,
              hasHealthEntry: false,
              hasFinanceEntry: false,
              hasEducationEntry: false,
              hasLifeEntry: false,
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
          );
    }
  }

  Future<List<String>> getMissedRoutineIds(DateTime yesterday) async {
    final dateStr = _formatDate(yesterday);
    final allRoutines = await _db.selectOwn(_db.routines).get();
    final dayLogs = await (_db.selectOwn(_db.routineLogs)
          ..where((l) => l.date.equals(dateStr)))
        .get();

    final missed = <String>[];

    for (final routine in allRoutines) {
      final scheduled = _compute.isScheduledForDate(
        frequencyType: routine.frequencyType,
        specificDaysJson: routine.specificDays,
        date: yesterday,
      );
      if (!scheduled) continue;

      final logsOfRoutine =
          dayLogs.where((l) => l.routineId == routine.id).toList();
      final completed = logsOfRoutine.any((l) => l.completed);
      // Bilinçli atlanan gün (L2.2) "missed" DEĞİLDİR — kullanıcı beyan etti.
      final skipped = logsOfRoutine.any((l) => l.skipped);
      if (!completed && !skipped) {
        missed.add(routine.id);
      }
    }

    return missed;
  }

  Future<void> ensureTodayEntry() async {
    final dateStr = _formatDate(DateTime.now());
    final existing = await (_db.selectOwn(_db.dailyEntries)
          ..where((e) => e.date.equals(dateStr)))
        .getSingleOrNull();

    if (existing == null) {
      await _db.into(_db.dailyEntries).insert(
            DailyEntriesCompanion.insert(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              date: dateStr,
              hasHealthEntry: false,
              hasFinanceEntry: false,
              hasEducationEntry: false,
              hasLifeEntry: false,
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
          );
    }
  }

  String _formatDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
