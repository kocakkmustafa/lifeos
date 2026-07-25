/// Pure aggregate analytics over a user's routines and their completion logs.
///
/// No Flutter / DB imports → trivially unit-testable. The analytics screen
/// feeds it data resolved from the repositories; `now` is injectable so the
/// 30-day window is deterministic under test.
library;

class RoutineAnalyticsInput {
  final String name;

  /// Canonical module string: health | life | education | finance.
  final String moduleType;

  /// Completed-day dates as 'YYYY-MM-DD' strings (completed days only).
  final List<String> completedDates;

  const RoutineAnalyticsInput({
    required this.name,
    required this.moduleType,
    required this.completedDates,
  });
}

class RoutineAnalytics {
  final int activeRoutines;
  final int totalCompletions;
  final int last30Completions;

  /// Average per-routine 30-day completion rate, 0..1.
  final double avgConsistency30d;

  /// Routine with the most completions in the last 30 days (null if none).
  final String? topRoutineName;
  final int topRoutineLast30;

  /// v2 L-031(d) — en çok tamamlama yapılan hafta günü **indeksi**
  /// (1=Pazartesi … 7=Pazar; null = hiç kayıt yok). Eskiden burada Türkçe
  /// etiket üretiliyor ve UI onu ham basıyordu → 10 dilde Türkçe.
  /// Hesap katmanı dil bilmez; etiketi `WeekdayLabels.short` verir.
  final int? strongestWeekday;

  /// All-time completions per moduleType.
  final Map<String, int> completionsByModule;

  const RoutineAnalytics({
    required this.activeRoutines,
    required this.totalCompletions,
    required this.last30Completions,
    required this.avgConsistency30d,
    required this.topRoutineName,
    required this.topRoutineLast30,
    required this.strongestWeekday,
    required this.completionsByModule,
  });

  static const empty = RoutineAnalytics(
    activeRoutines: 0,
    totalCompletions: 0,
    last30Completions: 0,
    avgConsistency30d: 0,
    topRoutineName: null,
    topRoutineLast30: 0,
    strongestWeekday: null,
    completionsByModule: {},
  );
}

/// Compute the aggregate analytics. The 30-day window is [today-29 .. today]
/// inclusive (30 calendar days). `now` defaults to the wall clock.
RoutineAnalytics computeRoutineAnalytics(
  List<RoutineAnalyticsInput> routines, {
  DateTime? now,
}) {
  if (routines.isEmpty) return RoutineAnalytics.empty;

  final t = now ?? DateTime.now();
  final today = DateTime(t.year, t.month, t.day);
  final cutoff = today.subtract(const Duration(days: 29));

  var total = 0;
  var last30 = 0;
  var consistencySum = 0.0;
  String? topName;
  var topLast30 = 0;
  final byModule = <String, int>{};
  final byWeekday = List<int>.filled(7, 0);

  for (final r in routines) {
    total += r.completedDates.length;
    byModule[r.moduleType] =
        (byModule[r.moduleType] ?? 0) + r.completedDates.length;

    var rLast30 = 0;
    for (final ds in r.completedDates) {
      final d = DateTime.tryParse(ds);
      if (d == null) continue;
      final day = DateTime(d.year, d.month, d.day);
      if (!day.isBefore(cutoff) && !day.isAfter(today)) rLast30++;
      byWeekday[d.weekday - 1]++; // Dart: 1=Mon..7=Sun
    }
    last30 += rLast30;
    consistencySum += rLast30 / 30.0;
    if (rLast30 > topLast30) {
      topLast30 = rLast30;
      topName = r.name;
    }
  }

  int? strongest;
  var maxWd = 0;
  for (var i = 0; i < 7; i++) {
    if (byWeekday[i] > maxWd) {
      maxWd = byWeekday[i];
      strongest = i + 1;
    }
  }

  return RoutineAnalytics(
    activeRoutines: routines.length,
    totalCompletions: total,
    last30Completions: last30,
    avgConsistency30d: consistencySum / routines.length,
    topRoutineName: topLast30 > 0 ? topName : null,
    topRoutineLast30: topLast30,
    strongestWeekday: strongest,
    completionsByModule: byModule,
  );
}
