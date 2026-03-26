import 'package:lifeos/domain/summary/entities/weekly_summary.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:lifeos/domain/core/clock.dart';

/// Pure compute logic for WeeklySummaries.
/// Aggregates daily data into a weekly view.
class WeeklySummaryCalculator {
  static WeeklySummary compute({
    required String weekStartDate,
    required List<dynamic> healthLogs,
    required List<dynamic> studyLogs,
    required List<dynamic> routineLogs,
    required List<dynamic> dailyEntries,
    required Clock clock,
  }) {
    final metrics = <String, dynamic>{
      'health_water_sum': 0,
      'health_sleep_avg': 0.0,
      'routines_completed': 0,
      'routines_skipped': 0,
      'routines_completion_rate': 0.0,
      'health_log_count': healthLogs.length,
    };

    int waterSum = 0;
    double sleepSum = 0.0;
    int healthCount = 0;

    for (final log in healthLogs) {
      waterSum += (log.waterMl as int? ?? 0);
      sleepSum += (log.sleepHours as num? ?? 0).toDouble();
      healthCount++;
    }

    metrics['health_water_sum'] = waterSum;
    metrics['health_sleep_avg'] =
        healthCount == 0 ? 0.0 : (sleepSum / healthCount);

    int completed = 0;
    int skipped = 0;
    for (final log in routineLogs) {
      if (log.completed == true) {
        completed++;
      } else {
        skipped++;
      }
    }

    metrics['routines_completed'] = completed;
    metrics['routines_skipped'] = skipped;
    int total = completed + skipped;
    metrics['routines_completion_rate'] =
        total == 0 ? 0.0 : (completed / total);

    return WeeklySummary(
      id: weekStartDate,
      weekStartDate: weekStartDate,
      weekEndDate: weekStartDate, // Mocked for now
      metrics: metrics,
      sourceVersionHash: _generateHash(healthLogs, routineLogs),
      createdAt: clock.now(),
      updatedAt: clock.now(),
    );
  }

  static String getWeekStartDate(DateTime date) {
    final daysToSubtract = date.weekday - 1;
    final monday = date.subtract(Duration(days: daysToSubtract));
    return '${monday.year}-${monday.month.toString().padLeft(2, '0')}-${monday.day.toString().padLeft(2, '0')}';
  }

  static String getMonthString(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}';
  }

  static String _generateHash(List<dynamic> health, List<dynamic> routines) {
    // Basic hash for idempotency tests
    final buffer = StringBuffer();
    buffer.write(health.length);
    buffer.write(routines.length);
    final bytes = utf8.encode(buffer.toString());
    return sha256.convert(bytes).toString();
  }
}
