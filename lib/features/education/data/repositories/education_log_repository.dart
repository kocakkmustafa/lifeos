import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/today/domain/models/daily_models.dart';
import 'package:lifeos/features/education/domain/entities/education_log.dart';

/// Read-only adapter for education logs (sourced from Today > DailySummary).
/// This repository abstracts the DailySummary structure into flat EducationLog entries.
class EducationLogRepository {
  /// Ensure requirements are met (dummy for consistency).
  Future<void> ensureBoxOpen() async => Future.value();

  /// Get logs for a specific date range.
  /// Aggregates all [EducationLog]s from [DailySummary]s in the range.
  List<EducationLog> listByDateRange(DateTime start, DateTime end) {
    if (!Hive.isBoxOpen('daily_summaries')) {
      return [];
    }

    final box = HiveService.dailySummariesBox;
    final startDate = DateTime(start.year, start.month, start.day);
    final endDate = DateTime(end.year, end.month, end.day);

    final logs = <EducationLog>[];

    // Optimize: if range is small, iterate keys?
    // Hive keys are strings "yyyy-MM-dd".
    // But iterating all values might be fast enough for local DB (< 5 years data).
    // Let's iterate all for now safely.

    for (var i = 0; i < box.length; i++) {
      final summary = box.getAt(i);
      if (summary == null) continue;

      final d = DateTime(
        summary.date.year,
        summary.date.month,
        summary.date.day,
      );
      if (d.isBefore(startDate) || d.isAfter(endDate)) continue;

      final educationData = summary.education;

      // Create a single aggregated log for the day's total focused time
      if (educationData.focusedMinutes > 0) {
        logs.add(
          EducationLog(
            id: '${summary.date.toIso8601String()}_generic',
            date: d,
            trackerId: 'generic_focus',
            minutesStudied: educationData.focusedMinutes.toInt(),
            tasksCompletedCount: educationData.completedTasks.length,
          ),
        );
      }
    }

    return logs;
  }

  /// Get logs for a specific tracker in a date range.
  List<EducationLog> listByTracker(
    String trackerId,
    DateTime start,
    DateTime end,
  ) {
    return listByDateRange(
      start,
      end,
    ).where((l) => l.trackerId == trackerId).toList();
  }

  /// Get total minutes studied for a specific tracker in a range.
  int totalMinutesForTracker(String trackerId, DateTime start, DateTime end) {
    return listByTracker(
      trackerId,
      start,
      end,
    ).fold(0, (sum, log) => sum + log.minutesStudied);
  }
}
