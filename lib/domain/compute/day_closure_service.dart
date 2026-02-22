import 'package:drift/drift.dart';
import '../../data/database/app_database.dart';
import 'routine_compute_service.dart';

/// Closes a day: finalizes scores, computes alignment, updates streaks.
///
/// Call this at end of day or when user taps "Close Day".
/// After closure, the day is locked (no accidental edits).
class DayClosureService {
  final AppDatabase _db;
  final RoutineComputeService _compute;

  DayClosureService(this._db, this._compute);

  /// Close the given date: finalize scores, mark aligned, lock logs.
  Future<void> closeDay(DateTime date) async {
    final dateStr = _formatDate(date);

    // 1. Gather routine completion data for the day
    final allRoutines = await _db.select(_db.routines).get();
    final dayLogs = await (_db.select(_db.routineLogs)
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

    // 2. Calculate alignment score (routine adherence % × 100)
    final alignmentScore = scheduledTotal > 0
        ? (completedTotal / scheduledTotal * 100)
        : 100.0;

    final dayAligned = _compute.isDayAligned(
      alignmentScore: alignmentScore,
      criticalTotal: criticalTotal,
      criticalCompleted: criticalCompleted,
    );

    // 3. Upsert DailyStatus
    await _db.into(_db.dailyStatus).insertOnConflictUpdate(
          DailyStatusCompanion.insert(
            date: dateStr,
            dayAligned: Value(dayAligned),
            closed: const Value(true),
          ),
        );

    // 4. Ensure DailyEntry exists for the day
    final existing = await (_db.select(_db.dailyEntries)
          ..where((e) => e.date.equals(dateStr)))
        .getSingleOrNull();

    if (existing == null) {
      await _db.into(_db.dailyEntries).insert(
            DailyEntriesCompanion.insert(
              date: dateStr,
              hasHealthEntry: false,
              hasFinanceEntry: false,
              hasEducationEntry: false,
              hasLifeEntry: false,
            ),
          );
    }
  }

  /// Mark a missed routine for yesterday if not completed.
  Future<List<String>> getMissedRoutineIds(DateTime yesterday) async {
    final dateStr = _formatDate(yesterday);
    final allRoutines = await _db.select(_db.routines).get();
    final dayLogs = await (_db.select(_db.routineLogs)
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

      final log = dayLogs.where((l) => l.routineId == routine.id).firstOrNull;
      if (log == null || !log.completed) {
        missed.add(routine.id);
      }
    }

    return missed;
  }

  /// Auto-create today's DailyEntry if it doesn't exist.
  Future<void> ensureTodayEntry() async {
    final dateStr = _formatDate(DateTime.now());
    final existing = await (_db.select(_db.dailyEntries)
          ..where((e) => e.date.equals(dateStr)))
        .getSingleOrNull();

    if (existing == null) {
      await _db.into(_db.dailyEntries).insert(
            DailyEntriesCompanion.insert(
              date: dateStr,
              hasHealthEntry: false,
              hasFinanceEntry: false,
              hasEducationEntry: false,
              hasLifeEntry: false,
            ),
          );
    }
  }

  String _formatDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
