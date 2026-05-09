import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/compute/routine_compute_service.dart';
import 'package:lifeos/application/compute/day_closure_service.dart';
import 'package:lifeos/features/today/domain/models/today_card_models.dart';
import 'package:lifeos/domain/core/clock.dart';

/// Reads DB state and generates the dynamic list of cards
/// to show on the Today screen for the current date.
///
/// Rules:
///   Health:  If today matches a workout_program day → healthWorkout
///            Always → healthDiet, healthHydration, healthSleep
///   Education: Always → educationStudy
///   Finance: Always → financeQuickEntry
///   Life: Always → lifeAlignment
///   Routines: All routines scheduled for today → one card each with streak
class TodayController {
  final dynamic db; // AppDatabase
  final RoutineComputeService compute;
  final DayClosureService dayClosure;
  final Clock clock;

  TodayController(this.db, this.compute, this.dayClosure, this.clock);

  Future<List<TodayCardModel>> buildCards() async {
    final cards = <TodayCardModel>[];
    final now = clock.now();
    final weekday = now.weekday; // 1=Mon..7=Sun
    final todayStr =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    // ── Ensure daily entry exists ──
    await dayClosure.ensureTodayEntry();

    // ── Health ─────────────────────────────────────────────
    try {
      final programs = await db.select(db.workoutPrograms).get();
      if (programs.isNotEmpty) {
        final program = programs.first;
        if (weekday <= (program.weeklyFrequency as int? ?? 3)) {
          cards.add(const TodayCardModel(
            type: TodayCardType.healthWorkout,
            title: 'Workout',
            subtitle: 'Today\'s training session',
          ));
        }
      }
    } catch (_) {}

    cards.addAll(const [
      TodayCardModel(
          type: TodayCardType.healthDiet,
          title: 'Diet',
          subtitle: 'Track calories & macros'),
      TodayCardModel(
          type: TodayCardType.healthHydration,
          title: 'Hydration',
          subtitle: 'Track water intake'),
      TodayCardModel(
          type: TodayCardType.healthSleep,
          title: 'Sleep',
          subtitle: 'Log last night\'s sleep'),
    ]);

    // ── Education ──────────────────────────────────────────
    cards.add(const TodayCardModel(
      type: TodayCardType.educationStudy,
      title: 'Study',
      subtitle: 'Today\'s learning progress',
    ));

    // ── Finance ────────────────────────────────────────────
    cards.add(const TodayCardModel(
      type: TodayCardType.financeQuickEntry,
      title: 'Finance',
      subtitle: 'Quick transaction entry',
    ));

    // ── Life ───────────────────────────────────────────────
    cards.add(const TodayCardModel(
      type: TodayCardType.lifeAlignment,
      title: 'Alignment',
      subtitle: 'Rate today\'s alignment',
    ));

    // ── Routines (DB-driven) ───────────────────────────────
    try {
      final routines = await db.select(db.routines).get();
      final allLogs = await db.select(db.routineLogs).get();

      // Check yesterday for missed badges
      final yesterday = now.subtract(const Duration(days: 1));
      final missedIds = await dayClosure.getMissedRoutineIds(yesterday);

      for (final routine in routines) {
        final scheduled = compute.isScheduledForDate(
          frequencyType: routine.frequencyType,
          specificDaysJson: routine.specificDays,
          date: now,
        );
        if (!scheduled) continue;

        // Calculate current streak
        final routineLogs = allLogs
            .where((l) => l.routineId == routine.id)
            .map((l) => {'date': l.date, 'completed': l.completed})
            .toList()
          ..sort(
              (a, b) => (b['date'] as String).compareTo(a['date'] as String));

        final streak = compute.getCurrentStreak(
          logs: routineLogs,
          streakType: routine.streakType,
          frequencyType: routine.frequencyType,
          specificDaysJson: routine.specificDays,
        );

        // Check if completed today
        final todayLog = allLogs
            .where((l) => l.routineId == routine.id && l.date == todayStr)
            .firstOrNull;
        final completedToday = todayLog?.completed ?? false;

        final missed = missedIds.contains(routine.id);

        String subtitle = '🔥 $streak day streak';
        if (completedToday) subtitle = '✅ Done today · $subtitle';
        if (missed) subtitle = '⚠️ Missed yesterday · $subtitle';

        cards.add(TodayCardModel(
          type: TodayCardType.routine,
          title: routine.name,
          subtitle: subtitle,
          routineId: routine.id,
          streak: streak,
          completedToday: completedToday,
          missedYesterday: missed,
          critical: routine.critical,
        ));
      }
    } catch (_) {}

    return cards;
  }

  /// Hive key prefix for non-routine task toggle overrides.
  ///
  /// Value shape: `today_task_override:{configId}:{YYYY-MM-DD}` -> bool.
  /// Persisted in the encrypted secure-settings box so module cards whose
  /// completion is normally derived (diet/sleep/etc.) retain their manual
  /// check state across app restarts.
  static const String taskOverrideKeyPrefix = 'today_task_override';

  /// Build the Hive override key for a card/day pair.
  static String overrideKey(String configId, DateTime date) {
    final dateStr =
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return '$taskOverrideKeyPrefix:$configId:$dateStr';
  }

  /// Read the persisted manual toggle override for a given card/day, or null
  /// when the user has never overridden it (fall back to derived completion).
  static bool? readOverride(String configId, DateTime date) {
    final raw = HiveService.readSecureSetting(overrideKey(configId, date));
    if (raw is bool) return raw;
    return null;
  }

  /// Persist a Today card toggle.
  ///
  /// For cards backed by a DB routine (`routineId != null`) this upserts a row
  /// in `routine_logs` for the given date. For generic module cards
  /// (diet/sleep/etc.) the completion flag is stored in the encrypted
  /// secure-settings Hive box under [overrideKey].
  Future<void> toggleTask({
    required String configId,
    required bool completed,
    String? routineId,
    DateTime? date,
  }) async {
    final now = clock.now();
    final target = date ?? now;
    final dateStr =
        '${target.year.toString().padLeft(4, '0')}-${target.month.toString().padLeft(2, '0')}-${target.day.toString().padLeft(2, '0')}';

    if (routineId != null && routineId.isNotEmpty) {
      try {
        final typedDb = db as AppDatabase;
        final existing = await (typedDb.select(typedDb.routineLogs)
              ..where((l) =>
                  l.routineId.equals(routineId) & l.date.equals(dateStr)))
            .getSingleOrNull();
        final nowUtc = DateTime.now().toUtc();
        if (existing == null) {
          await typedDb.into(typedDb.routineLogs).insert(
                RoutineLogsCompanion.insert(
                  id: const Uuid().v4(),
                  routineId: routineId,
                  date: dateStr,
                  completed: completed,
                  createdAt: nowUtc,
                  updatedAt: nowUtc,
                ),
              );
        } else {
          await (typedDb.update(typedDb.routineLogs)
                ..where((l) => l.id.equals(existing.id)))
              .write(RoutineLogsCompanion(
            completed: Value(completed),
            updatedAt: Value(nowUtc),
          ));
        }
      } catch (_) {
        // Fall back to Hive override if DB write fails.
        await HiveService.writeSecureSetting(
            overrideKey(configId, target), completed);
      }
      return;
    }

    // Non-routine cards: persist in encrypted secure-settings box.
    await HiveService.writeSecureSetting(
        overrideKey(configId, target), completed);
  }
}

// Providers live in app/di/today_providers.dart: todayControllerProvider, todayCardsProvider.
