import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/utils/date_keys.dart';
import 'package:lifeos/data/repositories/streak_gate_writer.dart';

// ─── ENUMS ───────────────────────────────────────────────────────────────────

/// The user's current declared status for the day.
enum UserStatus { active, resting, sick, injured }

/// Classification of a single day in the streak timeline.
///
/// [paused] (D5 duraklatma) and [pending] (D5 yumuşak boşlukta henüz bitmemiş
/// bugün) are NEUTRAL: they neither count toward the streak nor break it.
enum StreakDayType {
  active,
  plannedRest,
  sick,
  injured,
  missed,
  paused,
  pending,
}

/// A closed pause interval, both ends inclusive, as `yyyy-MM-dd` local day
/// keys (lexicographic order == chronological order).
class StreakPauseRange {
  final String start;
  final String end;

  const StreakPauseRange({required this.start, required this.end});

  bool contains(String dateKey) =>
      dateKey.compareTo(start) >= 0 && dateKey.compareTo(end) <= 0;
}

// ─── MODELS ──────────────────────────────────────────────────────────────────

/// A single day in the streak timeline with its classification.
class StreakDay {
  final DateTime date;
  final StreakDayType type;

  /// Whether this day counts toward continuing the streak.
  /// Active, planned rest, sick, and injured days all preserve the streak.
  /// Only "missed" days break it.
  final bool countsForStreak;

  const StreakDay({
    required this.date,
    required this.type,
    required this.countsForStreak,
  });
}

/// Result of the recovery-aware streak calculation.
class StreakResult {
  final int currentStreak;
  final int longestStreak;
  final bool isActiveToday;
  final UserStatus status;
  final List<StreakDay> recentDays; // last 14 days

  const StreakResult({
    required this.currentStreak,
    required this.longestStreak,
    required this.isActiveToday,
    required this.status,
    required this.recentDays,
  });

  factory StreakResult.empty() => const StreakResult(
    currentStreak: 0,
    longestStreak: 0,
    isActiveToday: false,
    status: UserStatus.active,
    recentDays: [],
  );

  /// Convenience: the number of active days in the recent window.
  int get recentActiveDays =>
      recentDays.where((d) => d.type == StreakDayType.active).length;

  /// Convenience: the number of rest/recovery days in the recent window.
  int get recentRestDays => recentDays
      .where(
        (d) =>
            d.type == StreakDayType.plannedRest ||
            d.type == StreakDayType.sick ||
            d.type == StreakDayType.injured,
      )
      .length;
}

/// Represents a day's activity data used as input for streak calculation.
class DayActivity {
  final String dateKey; // yyyy-MM-dd
  final bool hasActivity; // true if the user logged meaningful activity

  const DayActivity({required this.dateKey, required this.hasActivity});
}

// ─── SERVICE ─────────────────────────────────────────────────────────────────

/// Recovery-aware streak service inspired by Gentler Streak.
///
/// Key principle: rest days, sick days, and injury days do NOT break streaks.
/// Only "missed" days (no activity AND no declared rest/sick/injured status)
/// break the streak chain.
class StreakService {
  const StreakService();

  // ── Public API ──────────────────────────────────────────────────────────

  /// Calculate a recovery-aware streak from activity data and day statuses.
  ///
  /// [activities] — list of days with activity flags (from Hive logs).
  /// [dayStatuses] — map of dateKey -> UserStatus for days the user explicitly
  ///                 marked as rest/sick/injured.
  /// [currentStatus] — the user's declared status for today.
  ///
  /// D5 (LIFE-128) optional parameters; with their defaults the behaviour is
  /// exactly the legacy one:
  /// [now] — injectable clock (tests); defaults to `DateTime.now()`.
  /// [softGap] — soft gap: a SINGLE missed day between counting days does not
  ///   break the streak and is not added to the count; two consecutive missed
  ///   days break it; a second forgiven miss within the same 7-day window
  ///   (< 7 calendar days after the previous forgiven one) breaks it. Today
  ///   without activity is still pending (neutral), not a miss.
  ///   Same family as the routine "flexible" grace (streak_engine graceDays=1),
  ///   but this engine adds the 7-day window and works on recovery-aware day
  ///   statuses, so the rule lives here (see [_scan]), not in streak_engine.
  /// [pausedSince] — open pause: every day from this day key to today
  ///   (inclusive) is neutral (neither breaks nor counts).
  /// [pausedRanges] — closed pause intervals (kept after resume, so the
  ///   pre-pause streak continues across the paused days).
  /// [isPaused] — optional per-day pause predicate (e.g. the habit screen's
  ///   `StreakPreferences.pausedPredicate`); a day is paused if any of
  ///   [pausedSince], [pausedRanges] or this predicate says so.
  static StreakResult calculateStreak({
    required List<DayActivity> activities,
    required Map<String, UserStatus> dayStatuses,
    required UserStatus currentStatus,
    int maxDaysBack = 365,
    DateTime? now,
    bool softGap = false,
    String? pausedSince,
    List<StreakPauseRange> pausedRanges = const [],
    bool Function(DateTime day)? isPaused,
  }) {
    final today = now ?? DateTime.now();
    final todayKey = dateKeyFromDate(today);

    // Build a lookup set of active date keys
    final activeDates = <String>{};
    for (final a in activities) {
      if (a.hasActivity) activeDates.add(a.dateKey);
    }

    // Classify each day going back maxDaysBack days
    final allDays = <StreakDay>[];
    for (int i = 0; i < maxDaysBack; i++) {
      // Takvim günü aritmetiği (yaz saati geçişinde 24 saat çıkarmak bir günü
      // atlar ya da yineler).
      final date = DateTime(today.year, today.month, today.day - i);
      final key = dateKeyFromDate(date);
      final hasActivity = activeDates.contains(key);
      final declaredStatus = key == todayKey ? currentStatus : dayStatuses[key];

      // D5: duraklatılan gün etkinlik ya da beyan olsa da nötrdür (ne sayılır
      // ne kırar); bu yüzden duraklatma sınıflandırmadan ÖNCE uygulanır.
      final paused =
          (pausedSince != null &&
              key.compareTo(pausedSince) >= 0 &&
              key.compareTo(todayKey) <= 0) ||
          pausedRanges.any((r) => r.contains(key)) ||
          (isPaused != null && isPaused(date));

      var dayType = paused
          ? StreakDayType.paused
          : _classifyDay(
              hasActivity: hasActivity,
              declaredStatus: declaredStatus,
            );

      if (dayType == StreakDayType.missed && softGap && key == todayKey) {
        dayType = StreakDayType.pending;
      }

      allDays.add(
        StreakDay(
          date: date,
          type: dayType,
          countsForStreak:
              dayType != StreakDayType.missed &&
              dayType != StreakDayType.paused &&
              dayType != StreakDayType.pending,
        ),
      );
    }

    final scan = _scan(allDays, softGap: softGap);
    final currentStreak = scan.current;
    final longestStreak = scan.longest;

    // Recent 14 days (already in newest-first order, reverse for chronological)
    final recent14 = allDays.take(14).toList().reversed.toList();

    final isActiveToday =
        activeDates.contains(todayKey) || currentStatus == UserStatus.active;

    return StreakResult(
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      isActiveToday: isActiveToday,
      status: currentStatus,
      recentDays: recent14,
    );
  }

  /// Calculate streak for a specific module by reading Hive data.
  static StreakResult computeModuleStreak({
    required String module,
    int maxDaysBack = 365,
    DateTime? now,
    bool softGap = false,
    String? pausedSince,
    List<StreakPauseRange> pausedRanges = const [],
  }) {
    final dateKeys = _getModuleDateKeys(module, maxDaysBack);
    final activities = dateKeys
        .map((k) => DayActivity(dateKey: k, hasActivity: true))
        .toList();
    final dayStatuses = _parseHiveDayStatuses();
    final currentStatus =
        dayStatuses[dateKeyFromDate(now ?? DateTime.now())] ??
        _parseHiveCurrentStatus();

    return calculateStreak(
      activities: activities,
      dayStatuses: dayStatuses,
      currentStatus: currentStatus,
      maxDaysBack: maxDaysBack,
      now: now,
      softGap: softGap,
      pausedSince: pausedSince,
      pausedRanges: pausedRanges,
    );
  }

  /// Calculate the overall streak across all modules.
  /// A day counts as active if ANY module had activity.
  static StreakResult computeOverallStreak({
    int maxDaysBack = 365,
    Set<String>? moneyDays,
    DateTime? now,
    bool softGap = false,
    String? pausedSince,
    List<StreakPauseRange> pausedRanges = const [],
  }) {
    final allDateKeys = <String>{};
    for (final module in ['health', 'education', 'finance', 'journal']) {
      allDateKeys.addAll(
        _getModuleDateKeys(module, maxDaysBack, moneyDays: moneyDays),
      );
    }

    final activities = allDateKeys
        .map((k) => DayActivity(dateKey: k, hasActivity: true))
        .toList();
    final dayStatuses = _parseHiveDayStatuses();
    final currentStatus =
        dayStatuses[dateKeyFromDate(now ?? DateTime.now())] ??
        _parseHiveCurrentStatus();

    return calculateStreak(
      activities: activities,
      dayStatuses: dayStatuses,
      currentStatus: currentStatus,
      maxDaysBack: maxDaysBack,
      now: now,
      softGap: softGap,
      pausedSince: pausedSince,
      pausedRanges: pausedRanges,
    );
  }

  /// Mark today with a specific user status (rest / sick / injured).
  /// The account is taken once, before any await (L2-041).
  static Future<void> markTodayStatus(UserStatus status) async {
    final scope = HiveService.currentScope();
    final todayKey = dateKeyFromDate(DateTime.now());
    await StreakGateWriter.setDay(scope, todayKey, status.name);
    await StreakGateWriter.setCurrent(scope, status.name);
  }

  /// Clear today's status back to active.
  static Future<void> clearTodayStatus() async {
    final scope = HiveService.currentScope();
    final todayKey = dateKeyFromDate(DateTime.now());
    await StreakGateWriter.clearDay(scope, todayKey);
    await StreakGateWriter.setCurrent(scope, UserStatus.active.name);
  }

  /// L2-103: whether the active account marked [day] as a sick day.
  static bool isSickOn(DateTime day) =>
      _parseHiveDayStatuses()[dateKeyFromDate(day)] == UserStatus.sick;

  /// L2-103: marks [day] of [scope] as a sick day, or takes the mark back.
  /// Only that day's own mark is written, so the next day starts without one.
  static Future<void> setSickOn(
    DateTime day, {
    required bool sick,
    required String scope,
  }) => sick
      ? StreakGateWriter.setDay(
          scope,
          dateKeyFromDate(day),
          UserStatus.sick.name,
        )
      : StreakGateWriter.clearDay(scope, dateKeyFromDate(day));

  /// Parse raw Hive day statuses into typed map.
  static Map<String, UserStatus> _parseHiveDayStatuses() {
    final raw = HiveService.readStreakDayStatuses();
    final result = <String, UserStatus>{};
    for (final entry in raw.entries) {
      final status = _parseUserStatus(entry.value?.toString());
      if (status != null) {
        result[entry.key] = status;
      }
    }
    return result;
  }

  /// Parse raw Hive current status into UserStatus.
  static UserStatus _parseHiveCurrentStatus() {
    final raw = HiveService.readCurrentUserStatus();
    return _parseUserStatus(raw?.toString()) ?? UserStatus.active;
  }

  /// Parse a string into UserStatus.
  static UserStatus? _parseUserStatus(String? value) {
    if (value == null) return null;
    switch (value) {
      case 'active':
        return UserStatus.active;
      case 'resting':
        return UserStatus.resting;
      case 'sick':
        return UserStatus.sick;
      case 'injured':
        return UserStatus.injured;
      default:
        return null;
    }
  }

  // ── Private helpers ─────────────────────────────────────────────────────

  /// Calendar-day distance between two local dates (DST-safe: a local-midnight
  /// difference across a spring-forward is 6 days 23 h, `inDays` would say 6).
  static int _calendarDaysBetween(DateTime from, DateTime to) => DateTime.utc(
    to.year,
    to.month,
    to.day,
  ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

  /// Single scan (oldest-first) giving both the current and longest streak.
  /// [days] is newest-first. Neutral days (paused / pending) are transparent.
  /// Without [softGap] a missed day always breaks (legacy behaviour).
  static ({int current, int longest}) _scan(
    List<StreakDay> days, {
    required bool softGap,
  }) {
    bool neutral(StreakDay d) =>
        d.type == StreakDayType.paused || d.type == StreakDayType.pending;

    int running = 0;
    int longest = 0;
    bool lastCounting = false; // last non-neutral day was a counting day
    DateTime? lastForgiven; // forgiven miss inside the current run

    for (int i = days.length - 1; i >= 0; i--) {
      final d = days[i];
      if (neutral(d)) continue;
      if (d.countsForStreak) {
        running++;
        lastCounting = true;
        if (running > longest) longest = running;
        continue;
      }
      // Missed day.
      var forgive = false;
      if (softGap && lastCounting) {
        // Next newer non-neutral day must be counting (or none: still open).
        StreakDay? newer;
        for (int j = i - 1; j >= 0; j--) {
          if (!neutral(days[j])) {
            newer = days[j];
            break;
          }
        }
        final bridged = newer == null || newer.countsForStreak;
        final windowFree =
            lastForgiven == null ||
            _calendarDaysBetween(lastForgiven, d.date) >= 7;
        forgive = bridged && windowFree;
      }
      if (forgive) {
        lastForgiven = d.date;
        lastCounting = false;
      } else {
        running = 0;
        lastForgiven = null;
        lastCounting = false;
      }
    }
    return (current: running, longest: longest);
  }

  static StreakDayType _classifyDay({
    required bool hasActivity,
    UserStatus? declaredStatus,
  }) {
    // If user logged activity, it's an active day regardless of status
    if (hasActivity) return StreakDayType.active;

    // If user declared a special status, honor it
    if (declaredStatus != null) {
      switch (declaredStatus) {
        case UserStatus.resting:
          return StreakDayType.plannedRest;
        case UserStatus.sick:
          return StreakDayType.sick;
        case UserStatus.injured:
          return StreakDayType.injured;
        case UserStatus.active:
          // Declared active but no activity logged — missed
          return StreakDayType.missed;
      }
    }

    // No activity and no declared status — missed
    return StreakDayType.missed;
  }

  /// L2-088: the days with a record per module, from the same readers as
  /// [computeOverallStreak] (health, education, finance, journal).
  static Map<String, Set<String>> recordDayKeysByModule({
    int maxDaysBack = 365,
    Set<String>? moneyDays,
  }) => {
    for (final module in ['health', 'education', 'finance', 'journal'])
      module: _getModuleDateKeys(
        module,
        maxDaysBack,
        moneyDays: moneyDays,
      ).toSet(),
  };

  /// [moneyDays]: the days with a money entry of an owner whose entries are
  /// records (L2-229); null: the day's box is read.
  static List<String> _getModuleDateKeys(
    String module,
    int days, {
    Set<String>? moneyDays,
  }) {
    try {
      switch (module) {
        case 'health':
          return HiveService.readRecentHealthEntries(days)
              .map((e) => e['dateKey'] as String? ?? '')
              .where((k) => k.isNotEmpty)
              .toSet()
              .toList();
        case 'education':
          return HiveService.readRecentEducationEntries(days)
              .map((e) => e['dateKey'] as String? ?? '')
              .where((k) => k.isNotEmpty)
              .toSet()
              .toList();
        case 'finance':
          if (moneyDays != null) {
            final from = dateKeyFromDate(
              DateTime.now().subtract(Duration(days: days)),
            );
            return [
              for (final d in moneyDays)
                if (d.compareTo(from) >= 0) d,
            ];
          }
          return HiveService.readRecentFinanceEntries(days)
              .map((e) => e['dateKey'] as String? ?? '')
              .where((k) => k.isNotEmpty)
              .toSet()
              .toList();
        case 'journal':
          // v2 L-089: eskiden legacy `lifeos_daily_notes` kutusu okunuyordu —
          // kutu hiç dolmadığı için günlük streak'i YAPISAL olarak hep 0'dı.
          // Gerçek kaynak: `journal_entries`.
          return HiveService.readJournalEntryDateKeys();
        default:
          return [];
      }
    } catch (_) {
      return [];
    }
  }

  // Legacy compatibility: simple category streak (non-recovery-aware)
  static int computeCategoryStreak({
    required String categoryId,
    int maxDaysBack = 365,
  }) {
    final today = DateTime.now();
    int streak = 0;

    for (int i = 0; i < maxDaysBack; i++) {
      final dt = today.subtract(Duration(days: i));
      final key = dateKeyFromDate(dt);
      final entries = HiveService.readCategoryEntries()
          .where((e) => e['categoryId'] == categoryId && e['dateKey'] == key)
          .toList();
      if (entries.isEmpty) break;
      final ok = entries.any(
        (e) => (e['value'] as num?) != null && (e['value'] as num) > 0,
      );
      if (!ok) break;

      streak++;
    }

    return streak;
  }
}
