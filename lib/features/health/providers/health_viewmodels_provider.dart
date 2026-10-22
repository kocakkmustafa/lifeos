import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/health/domain/services/sleep_score_service.dart';
import 'package:lifeos/features/health/domain/entities/questionnaire.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';

// ─── STRESS & MIND VIEW MODEL ───────────────────────────────────

class StressAnalyticsVM {
  final PSS10Result? pss10;
  final List<double> dailyStressHistory;

  /// Locale-neutral number ("3.0"); the screen wraps it in an l10n string.
  final String averageStressText;
  final int breathworkSessions;

  const StressAnalyticsVM({
    this.pss10,
    required this.dailyStressHistory,
    required this.averageStressText,
    required this.breathworkSessions,
  });
}

final stressAnalyticsVMProvider = Provider<StressAnalyticsVM>((ref) {
  final pss10 = ref.watch(latestPSS10Provider);
  final dailyStress = ref.watch(dailyStressValuesProvider);
  final breathwork = ref.watch(breathworkSessionsWeekProvider);

  String avgStr = '';
  if (dailyStress.isNotEmpty) {
    final avg = dailyStress.fold(0.0, (a, b) => a + b) / dailyStress.length;
    avgStr = avg.toStringAsFixed(1);
  }

  return StressAnalyticsVM(
    pss10: pss10,
    dailyStressHistory: dailyStress,
    averageStressText: avgStr,
    breathworkSessions: breathwork,
  );
});

// ─── RECOVERY CENTER VIEW MODELS ────────────────────────────────

class SleepDurationVM {
  final List<double> recentDurations;
  final double averageHours;
  final bool meetsAASM;
  final double sleepDebtHours;

  const SleepDurationVM({
    required this.recentDurations,
    required this.averageHours,
    required this.meetsAASM,
    required this.sleepDebtHours,
  });
}

final sleepDurationVMProvider = FutureProvider<SleepDurationVM>((ref) async {
  final durations = await ref.watch(sleepDurationsProvider.future);

  final recent = durations.length > 7
      ? durations.sublist(durations.length - 7)
      : durations;
  final avg = recent.isEmpty
      ? 0.0
      : recent.fold(0.0, (a, b) => a + b) / recent.length;
  final debt = SleepScoreService.computeSleepDebt(recent);

  return SleepDurationVM(
    recentDurations: recent,
    averageHours: avg,
    meetsAASM: avg >= 7.0,
    sleepDebtHours: debt,
  );
});

class BaselineTrendVM {
  final double currentValue;
  final double medianBaseline;

  const BaselineTrendVM({
    required this.currentValue,
    required this.medianBaseline,
  });
}

final hrvTrendVMProvider = FutureProvider<BaselineTrendVM>((ref) async {
  final values = await ref.watch(hrvValuesProvider.future);
  return _computeTrend(values);
});

final rhrTrendVMProvider = FutureProvider<BaselineTrendVM>((ref) async {
  final values = await ref.watch(restingHRValuesProvider.future);
  return _computeTrend(values);
});

BaselineTrendVM _computeTrend(List<double> values) {
  final recent = values.length > 14
      ? values.sublist(values.length - 14)
      : values;
  final current = recent.isNotEmpty ? recent.last : 0.0;
  final sorted = [...recent]..sort();
  final median = sorted.isEmpty
      ? 0.0
      : sorted.length.isOdd
      ? sorted[sorted.length ~/ 2]
      : (sorted[sorted.length ~/ 2 - 1] + sorted[sorted.length ~/ 2]) / 2;

  return BaselineTrendVM(currentValue: current, medianBaseline: median);
}
