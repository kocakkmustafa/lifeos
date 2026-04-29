import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/gamification/streak_gamification_service.dart';

/// Generates comprehensive CSV and summary reports from LifeOS data.
class ReportGenerator {
  const ReportGenerator();

  /// Generate a weekly summary report as structured text.
  String generateWeeklySummary({DateTime? weekStart}) {
    final start = weekStart ??
        DateTime.now().subtract(Duration(days: DateTime.now().weekday - 1));
    final end = start.add(const Duration(days: 6));
    final fmt = DateFormat('yyyy-MM-dd');

    final buf = StringBuffer();
    buf.writeln('LIFEOS WEEKLY REPORT');
    buf.writeln('Period: ${fmt.format(start)} to ${fmt.format(end)}');
    buf.writeln('Generated: ${fmt.format(DateTime.now())}');
    buf.writeln('=' * 50);

    // Health summary
    buf.writeln('\nHEALTH');
    buf.writeln('-' * 30);
    final health = HiveService.readRecentHealthEntries(7);
    if (health.isNotEmpty) {
      double totalSleep = 0;
      double totalWater = 0;
      int workoutDays = 0;
      for (final h in health) {
        totalSleep += (h['sleepHours'] as num?)?.toDouble() ?? 0;
        totalWater += (h['waterMl'] as num?)?.toDouble() ?? 0;
        if (h['workoutCompleted'] == true) workoutDays++;
      }
      buf.writeln('  Avg Sleep: ${(totalSleep / health.length).toStringAsFixed(1)}h');
      buf.writeln('  Avg Water: ${(totalWater / health.length).round()}ml');
      buf.writeln('  Workout Days: $workoutDays/${health.length}');
    } else {
      buf.writeln('  No health data for this period.');
    }

    // Education summary
    buf.writeln('\nEDUCATION');
    buf.writeln('-' * 30);
    final education = HiveService.readRecentEducationEntries(7);
    if (education.isNotEmpty) {
      double totalMinutes = 0;
      int activeDays = 0;
      for (final e in education) {
        final min = (e['minutesStudied'] as num?)?.toDouble() ?? 0;
        totalMinutes += min;
        if (min > 0) activeDays++;
      }
      buf.writeln('  Total Study: ${totalMinutes.round()} min');
      buf.writeln('  Active Days: $activeDays/${education.length}');
      buf.writeln('  Avg/Day: ${(totalMinutes / education.length).round()} min');
    } else {
      buf.writeln('  No education data for this period.');
    }

    // Finance summary
    buf.writeln('\nFINANCE');
    buf.writeln('-' * 30);
    final finance = HiveService.readRecentFinanceEntries(7);
    if (finance.isNotEmpty) {
      double totalIncome = 0;
      double totalExpense = 0;
      for (final f in finance) {
        final amount = (f['amount'] as num?)?.toDouble() ?? 0;
        final type = f['type'] as String? ?? '';
        if (type == 'income') {
          totalIncome += amount;
        } else {
          totalExpense += amount;
        }
      }
      buf.writeln('  Income: ${totalIncome.toStringAsFixed(2)}');
      buf.writeln('  Expense: ${totalExpense.toStringAsFixed(2)}');
      buf.writeln('  Net: ${(totalIncome - totalExpense).toStringAsFixed(2)}');
    } else {
      buf.writeln('  No finance data for this period.');
    }

    // Streaks
    buf.writeln('\nSTREAKS');
    buf.writeln('-' * 30);
    final streaks = const StreakGamificationService().computeStreaks();
    buf.writeln('  Health: ${streaks.health.current} days (best: ${streaks.health.longest})');
    buf.writeln('  Education: ${streaks.education.current} days (best: ${streaks.education.longest})');
    buf.writeln('  Finance: ${streaks.finance.current} days (best: ${streaks.finance.longest})');
    buf.writeln('  Journal: ${streaks.journal.current} days (best: ${streaks.journal.longest})');

    buf.writeln('');
    buf.writeln('=' * 50);
    buf.writeln('End of Report');

    return buf.toString();
  }

  /// Generate health entries as CSV.
  String generateHealthCsv({int days = 30}) {
    final entries = HiveService.readRecentHealthEntries(days);
    if (entries.isEmpty) return 'No data';

    final buf = StringBuffer();
    buf.writeln('date,sleep_hours,water_ml,calories,workout,cardio_min,stretch');

    for (final e in entries) {
      buf.writeln([
        e['dateKey'] ?? '',
        e['sleepHours'] ?? '',
        e['waterMl'] ?? '',
        e['caloriesConsumed'] ?? '',
        e['workoutCompleted'] ?? false,
        e['cardioMinutes'] ?? '',
        e['stretchCompleted'] ?? false,
      ].join(','));
    }

    return buf.toString();
  }

  /// Generate finance entries as CSV.
  String generateFinanceCsv({int days = 30}) {
    final entries = HiveService.readRecentFinanceEntries(days);
    if (entries.isEmpty) return 'No data';

    final buf = StringBuffer();
    buf.writeln('date,type,category,amount,note');

    for (final e in entries) {
      buf.writeln([
        e['dateKey'] ?? '',
        e['type'] ?? '',
        e['category'] ?? '',
        e['amount'] ?? 0,
        '"${(e['note'] ?? '').toString().replaceAll('"', '""')}"',
      ].join(','));
    }

    return buf.toString();
  }

  /// Generate a full JSON export of all data.
  String generateFullJsonExport() {
    final data = HiveService.exportAll();
    return const JsonEncoder.withIndent('  ').convert(data);
  }
}
