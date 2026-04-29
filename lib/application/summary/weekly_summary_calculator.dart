import 'dart:convert';
import 'package:crypto/crypto.dart';

import 'package:lifeos/data/database/app_database.dart' as db;
import 'package:lifeos/domain/summary/entities/weekly_summary.dart';

/// Compute logic for WeeklySummaries from raw DB logs.
/// Lives in application layer so it can use DB types; domain stays pure.
class WeeklySummaryCalculator {
  static WeeklySummary compute({
    required String weekStartDate,
    required List<db.HealthDailyLogData> healthLogs,
    required List<db.StudyDailyLogData> studyLogs,
    required List<db.RoutineLogData> routineLogs,
    required List<db.DailyEntryData> dailyEntries,
  }) {
    final start = DateTime.parse(weekStartDate);
    final end = start.add(const Duration(days: 6));
    final weekEndDate =
        '${end.year}-${end.month.toString().padLeft(2, '0')}-${end.day.toString().padLeft(2, '0')}';

    final metrics = <String, dynamic>{};

    double waterSum = 0;
    double sleepSum = 0;
    for (final log in healthLogs) {
      waterSum += log.waterMl;
      sleepSum += log.sleepHours;
    }
    metrics['health_water_sum'] = waterSum;
    metrics['health_sleep_avg'] =
        healthLogs.isEmpty ? 0.0 : _round2(sleepSum / healthLogs.length);
    metrics['health_log_count'] = healthLogs.length;

    double studyMinsSum = 0;
    int studySessions = 0;
    for (final log in studyLogs) {
      studyMinsSum += log.minutesStudied;
      if (log.completed) studySessions += 1;
    }
    metrics['study_minutes_sum'] = studyMinsSum;
    metrics['study_sessions_sum'] = studySessions;
    metrics['study_log_count'] = studyLogs.length;

    int routinesCompleted = 0;
    int routinesSkipped = 0;
    for (final log in routineLogs) {
      if (log.completed) {
        routinesCompleted++;
      } else {
        routinesSkipped++;
      }
    }
    metrics['routines_completed'] = routinesCompleted;
    metrics['routines_skipped'] = routinesSkipped;
    final totalRoutines = routinesCompleted + routinesSkipped;
    metrics['routines_completion_rate'] =
        totalRoutines == 0 ? 0.0 : _round2(routinesCompleted / totalRoutines);
    metrics['routine_log_count'] = routineLogs.length;

    int lifeEntriesCount = 0;
    for (final entry in dailyEntries) {
      if (entry.hasLifeEntry) {
        lifeEntriesCount++;
      }
    }
    metrics['life_entry_count'] = lifeEntriesCount;

    final hash =
        _generateHash(healthLogs, studyLogs, routineLogs, dailyEntries);

    return WeeklySummary(
      id: weekStartDate,
      weekStartDate: weekStartDate,
      weekEndDate: weekEndDate,
      sourceVersionHash: hash,
      metrics: metrics,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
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

  static double _round2(double value) {
    return double.parse(value.toStringAsFixed(2));
  }

  static String _generateHash(
    List<db.HealthDailyLogData> healthLogs,
    List<db.StudyDailyLogData> studyLogs,
    List<db.RoutineLogData> routineLogs,
    List<db.DailyEntryData> dailyEntries,
  ) {
    final buffer = StringBuffer();
    final h = healthLogs.map((l) => '${l.date}_${l.hashCode}').toList()..sort();
    final s = studyLogs.map((l) => '${l.date}_${l.hashCode}').toList()..sort();
    final r = routineLogs.map((l) => '${l.id}_${l.hashCode}').toList()..sort();
    final d = dailyEntries.map((l) => '${l.date}_${l.hashCode}').toList()
      ..sort();
    buffer.write('H:${h.join('|')}');
    buffer.write('S:${s.join('|')}');
    buffer.write('R:${r.join('|')}');
    buffer.write('D:${d.join('|')}');
    final bytes = utf8.encode(buffer.toString());
    return sha256.convert(bytes).toString();
  }
}
