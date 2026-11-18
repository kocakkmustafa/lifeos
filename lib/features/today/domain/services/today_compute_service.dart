import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/data/models/plan_models.dart';

class CardioComputeResult {
  final double totalLogged;
  final int targetMinutes;
  final double progress;
  final Map<String, double> sessionLogs;

  CardioComputeResult({
    required this.totalLogged,
    required this.targetMinutes,
    required this.progress,
    required this.sessionLogs,
  });
}

class StretchComputeResult {
  final double totalLogged;
  final int targetMinutes;
  final double progress;
  final Map<String, double> sessionLogs;

  StretchComputeResult({
    required this.totalLogged,
    required this.targetMinutes,
    required this.progress,
    required this.sessionLogs,
  });
}

class DietComputeResult {
  final int consumed;
  final int target;
  final double progress;
  final int remaining;
  final Set<String> eatenIds;
  final int protein;
  final int carbs;
  final int fat;

  DietComputeResult({
    required this.consumed,
    required this.target,
    required this.progress,
    required this.remaining,
    required this.eatenIds,
    this.protein = 0,
    this.carbs = 0,
    this.fat = 0,
  });
}

class HydrationComputeResult {
  final int totalMl;
  final int targetMl;
  final double progress;
  final List<DailyEntry> entries;

  HydrationComputeResult({
    required this.totalMl,
    required this.targetMl,
    required this.progress,
    required this.entries,
  });
}

class TodayComputeService {
  TodayComputeService._();

  static int debugComputeCount = 0;

  static CardioComputeResult computeCardio({
    required CardioPlanToday plan,
    required List<DailyEntry> entries,
  }) {
    debugComputeCount++;
    double totalLogged = 0;
    final sessionLogs = <String, double>{};

    for (final e in entries) {
      if (e.trackerType == TrackerTypes.cardioMinutes) {
        totalLogged += e.value;
        final sid = e.meta?['sessionId'] as String? ?? 'unknown';
        sessionLogs[sid] = (sessionLogs[sid] ?? 0) + e.value;
      }
    }

    final targetMinutes = plan.totalTargetMinutes;
    final progress = targetMinutes > 0
        ? (totalLogged / targetMinutes).clamp(0.0, 1.0)
        : 0.0;

    return CardioComputeResult(
      totalLogged: totalLogged,
      targetMinutes: targetMinutes,
      progress: progress,
      sessionLogs: sessionLogs,
    );
  }

  static StretchComputeResult computeStretch({
    required StretchPlanToday plan,
    required List<DailyEntry> entries,
  }) {
    debugComputeCount++;
    double totalLogged = 0;
    final sessionLogs = <String, double>{};

    for (final e in entries) {
      if (e.trackerType == TrackerTypes.stretchMinutes) {
        totalLogged += e.value;
        final sid = e.meta?['sessionId'] as String? ?? 'unknown';
        sessionLogs[sid] = (sessionLogs[sid] ?? 0) + e.value;
      }
    }

    final targetMinutes = plan.totalTargetMinutes;
    final progress = targetMinutes > 0
        ? (totalLogged / targetMinutes).clamp(0.0, 1.0)
        : 0.0;

    return StretchComputeResult(
      totalLogged: totalLogged,
      targetMinutes: targetMinutes,
      progress: progress,
      sessionLogs: sessionLogs,
    );
  }

  static DietComputeResult computeDiet({
    required DietPlanToday plan,
    required List<DailyEntry> entries,
  }) {
    debugComputeCount++;
    final eatenIds = <String>{};
    double totalConsumed = 0;

    for (final e in entries) {
      if (e.trackerType == TrackerTypes.dietKcal) {
        if (e.source != EntrySources.aiEstimated) {
          totalConsumed += e.value;
        }
        final iId = e.meta?['itemId'] as String?;
        if (iId != null) {
          eatenIds.add(iId);
        }
      }
    }

    final consumed = totalConsumed.toInt();
    final target = plan.targetKcal;
    final progress = target > 0 ? (consumed / target).clamp(0.0, 1.5) : 0.0;
    final remaining = target - consumed;

    // Derived from entries or meta
    double protein = 0, carbs = 0, fat = 0;
    for (final e in entries) {
      if (e.trackerType == TrackerTypes.dietKcal) {
        protein += (e.meta?['protein'] as num?)?.toDouble() ?? 0;
        carbs += (e.meta?['carbs'] as num?)?.toDouble() ?? 0;
        fat += (e.meta?['fat'] as num?)?.toDouble() ?? 0;
      }
    }

    return DietComputeResult(
      consumed: consumed,
      target: target,
      progress: progress,
      remaining: remaining,
      eatenIds: eatenIds,
      protein: protein.toInt(),
      carbs: carbs.toInt(),
      fat: fat.toInt(),
    );
  }

  static HydrationComputeResult computeHydration({
    required List<DailyEntry> entries,
    int targetMl = 3000,
  }) {
    debugComputeCount++;
    final waterEntries =
        entries.where((e) => e.trackerType == TrackerTypes.hydrationMl).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    final totalMl = waterEntries.fold(0.0, (sum, e) => sum + e.value).toInt();
    final progress = targetMl > 0 ? (totalMl / targetMl).clamp(0.0, 1.5) : 0.0;

    return HydrationComputeResult(
      totalMl: totalMl,
      targetMl: targetMl,
      progress: progress,
      entries: waterEntries,
    );
  }
}
