import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/utils/date_keys.dart';

// ─── ENUMS ───────────────────────────────────────────────────────────────────

/// The user's current declared status for the day.
enum UserStatus { active, resting, sick, injured }

/// Classification of a single day in the streak timeline.
enum StreakDayType { active, plannedRest, sick, injured, missed }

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
  static StreakResult calculateStreak({
    required List<DayActivity> activities,
    required Map<String, UserStatus> dayStatuses,
    required UserStatus currentStatus,
    int maxDaysBack = 365,
  }) {
    final today = DateTime.now();
    final todayKey = dateKeyFromDate(today);

    // Build a lookup set of active date keys
    final activeDates = <String>{};
    for (final a in activities) {
      if (a.hasActivity) activeDates.add(a.dateKey);
    }

    // Classify each day going back maxDaysBack days
    final allDays = <StreakDay>[];
    for (int i = 0; i < maxDaysBack; i++) {
      final date = DateTime(
        today.year,
        today.month,
        today.day,
      ).subtract(Duration(days: i));
      final key = dateKeyFromDate(date);
      final hasActivity = activeDates.contains(key);
      final declaredStatus = key == todayKey ? currentStatus : dayStatuses[key];

      final dayType = _classifyDay(
        hasActivity: hasActivity,
        declaredStatus: declaredStatus,
      );

      allDays.add(
        StreakDay(
          date: date,
          type: dayType,
          countsForStreak: dayType != StreakDayType.missed,
        ),
      );
    }

    // Calculate current streak (from today backwards)
    int currentStreak = 0;
    for (final day in allDays) {
      if (day.countsForStreak) {
        currentStreak++;
      } else {
        break;
      }
    }

    // Calculate longest streak across the entire window
    int longestStreak = 0;
    int running = 0;
    // Iterate oldest-first for longest streak calculation
    for (int i = allDays.length - 1; i >= 0; i--) {
      if (allDays[i].countsForStreak) {
        running++;
        if (running > longestStreak) longestStreak = running;
      } else {
        running = 0;
      }
    }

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
  }) {
    final dateKeys = _getModuleDateKeys(module, maxDaysBack);
    final activities = dateKeys
        .map((k) => DayActivity(dateKey: k, hasActivity: true))
        .toList();
    final dayStatuses = _parseHiveDayStatuses();
    final currentStatus = _parseHiveCurrentStatus();

    return calculateStreak(
      activities: activities,
      dayStatuses: dayStatuses,
      currentStatus: currentStatus,
      maxDaysBack: maxDaysBack,
    );
  }

  /// Calculate the overall streak across all modules.
  /// A day counts as active if ANY module had activity.
  static StreakResult computeOverallStreak({int maxDaysBack = 365}) {
    final allDateKeys = <String>{};
    for (final module in ['health', 'education', 'finance', 'journal']) {
      allDateKeys.addAll(_getModuleDateKeys(module, maxDaysBack));
    }

    final activities = allDateKeys
        .map((k) => DayActivity(dateKey: k, hasActivity: true))
        .toList();
    final dayStatuses = _parseHiveDayStatuses();
    final currentStatus = _parseHiveCurrentStatus();

    return calculateStreak(
      activities: activities,
      dayStatuses: dayStatuses,
      currentStatus: currentStatus,
      maxDaysBack: maxDaysBack,
    );
  }

  /// Mark today with a specific user status (rest / sick / injured).
  static Future<void> markTodayStatus(UserStatus status) async {
    final todayKey = dateKeyFromDate(DateTime.now());
    await HiveService.writeStreakDayStatus(todayKey, status);
    await HiveService.writeCurrentUserStatus(status);
  }

  /// Clear today's status back to active.
  static Future<void> clearTodayStatus() async {
    final todayKey = dateKeyFromDate(DateTime.now());
    await HiveService.removeStreakDayStatus(todayKey);
    await HiveService.writeCurrentUserStatus(UserStatus.active);
  }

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

  static List<String> _getModuleDateKeys(String module, int days) {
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
