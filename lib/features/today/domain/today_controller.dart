import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/database_provider.dart';
import '../../../domain/compute/routine_compute_service.dart';
import '../../../domain/compute/routine_providers.dart';
import '../../../domain/compute/day_closure_service.dart';
import 'models/today_card_models.dart';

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

  TodayController(this.db, this.compute, this.dayClosure);

  Future<List<TodayCardModel>> buildCards() async {
    final cards = <TodayCardModel>[];
    final now = DateTime.now();
    final weekday = now.weekday; // 1=Mon..7=Sun
    final todayStr = '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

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
      TodayCardModel(type: TodayCardType.healthDiet, title: 'Diet', subtitle: 'Track calories & macros'),
      TodayCardModel(type: TodayCardType.healthHydration, title: 'Hydration', subtitle: 'Track water intake'),
      TodayCardModel(type: TodayCardType.healthSleep, title: 'Sleep', subtitle: 'Log last night\'s sleep'),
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
          ..sort((a, b) => (b['date'] as String).compareTo(a['date'] as String));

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
}

// ── Provider ──────────────────────────────────────────────────────────

final todayControllerProvider = Provider<TodayController>((ref) {
  final db = ref.watch(appDatabaseV2Provider);
  final compute = ref.watch(routineComputeProvider);
  final dayClosure = ref.watch(dayClosureServiceProvider);
  return TodayController(db, compute, dayClosure);
});

/// Cached async provider — rebuilds when date or DB state changes.
final todayCardsProvider = FutureProvider<List<TodayCardModel>>((ref) async {
  final controller = ref.watch(todayControllerProvider);
  return controller.buildCards();
});
