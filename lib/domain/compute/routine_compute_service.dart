import 'dart:convert';

/// Pure compute functions for routine streaks and scheduling.
/// No DB access — takes data in, returns results out.
class RoutineComputeService {
  const RoutineComputeService();

  /// Whether a routine is scheduled for the given date.
  ///
  /// - `frequencyType`: `daily` | `weekly_specific_days`
  /// - `specificDaysJson`: JSON-encoded list of ISO weekday ints [1=Mon..7=Sun]
  bool isScheduledForDate({
    required String frequencyType,
    required String specificDaysJson,
    required DateTime date,
  }) {
    if (frequencyType == 'daily') return true;

    // weekly_specific_days
    try {
      final days = (jsonDecode(specificDaysJson) as List)
          .map((e) => e as int)
          .toList();
      return days.contains(date.weekday);
    } catch (_) {
      return true; // fallback: treat as daily
    }
  }

  /// Calculate current streak from a list of log entries.
  ///
  /// - `logs`: list of `{ 'date': 'YYYY-MM-DD', 'completed': bool }` maps
  ///   sorted by date descending (most recent first).
  /// - `streakType`: `strict` | `flexible`
  /// - For strict: streak breaks if a scheduled day was not completed.
  /// - For flexible: only counts completed days, ignores off-days.
  int getCurrentStreak({
    required List<Map<String, dynamic>> logs,
    required String streakType,
    required String frequencyType,
    required String specificDaysJson,
  }) {
    if (logs.isEmpty) return 0;

    int streak = 0;

    for (final log in logs) {
      final completed = log['completed'] as bool? ?? false;
      final dateStr = log['date'] as String;
      final date = DateTime.tryParse(dateStr);
      if (date == null) continue;

      if (streakType == 'flexible') {
        // Flexible: only count completed days
        if (completed) {
          streak++;
        }
        // Skip non-completed days silently
      } else {
        // Strict: break on any scheduled but not completed day
        final scheduled = isScheduledForDate(
          frequencyType: frequencyType,
          specificDaysJson: specificDaysJson,
          date: date,
        );

        if (!scheduled) continue; // not a scheduled day — skip
        if (completed) {
          streak++;
        } else {
          break; // streak broken
        }
      }
    }

    return streak;
  }

  /// Calculate the longest streak ever from logs (sorted desc).
  int getLongestStreak({
    required List<Map<String, dynamic>> logs,
    required String streakType,
    required String frequencyType,
    required String specificDaysJson,
  }) {
    if (logs.isEmpty) return 0;

    int longest = 0;
    int current = 0;

    // Process in chronological order (reverse of desc)
    final chronological = logs.reversed.toList();

    for (final log in chronological) {
      final completed = log['completed'] as bool? ?? false;
      final dateStr = log['date'] as String;
      final date = DateTime.tryParse(dateStr);
      if (date == null) continue;

      final scheduled = isScheduledForDate(
        frequencyType: frequencyType,
        specificDaysJson: specificDaysJson,
        date: date,
      );

      if (streakType == 'flexible') {
        if (completed) {
          current++;
          if (current > longest) longest = current;
        }
      } else {
        if (!scheduled) continue;
        if (completed) {
          current++;
          if (current > longest) longest = current;
        } else {
          current = 0;
        }
      }
    }

    return longest;
  }

  /// Whether a day is aligned.
  ///
  /// Rule: day_aligned = true if:
  ///   - daily alignment score >= 70  OR
  ///   - all critical routines completed
  bool isDayAligned({
    required double alignmentScore,
    required int criticalTotal,
    required int criticalCompleted,
  }) {
    if (alignmentScore >= 70) return true;
    if (criticalTotal > 0 && criticalCompleted >= criticalTotal) return true;
    return false;
  }

  /// Calculate discipline index: avg routine adherence (0–10 scale).
  ///
  /// `totalScheduled`: number of routines scheduled in period
  /// `totalCompleted`: number completed in period
  double disciplineIndex({
    required int totalScheduled,
    required int totalCompleted,
  }) {
    if (totalScheduled == 0) return 10.0;
    return (totalCompleted / totalScheduled * 10).clamp(0.0, 10.0);
  }
}
