import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/providers/plan_providers.dart';
import 'package:lifeos/features/today/domain/services/today_compute_service.dart';

// ─── CARDIO VIEW MODEL ──────────────────────────────────────────

class CardioSessionVM {
  final String id;
  final String name;
  final String? zone;
  final int targetMinutes;
  final int loggedMinutes;
  final bool isDone;

  const CardioSessionVM({
    required this.id,
    required this.name,
    this.zone,
    required this.targetMinutes,
    required this.loggedMinutes,
    required this.isDone,
  });
}

class CardioProgramVM {
  final String programName;
  final int loggedMinutes;
  final int targetMinutes;
  final double progress;
  final List<CardioSessionVM> sessions;

  const CardioProgramVM({
    required this.programName,
    required this.loggedMinutes,
    required this.targetMinutes,
    required this.progress,
    required this.sessions,
  });
}

final cardioProgramVMProvider = Provider.family<CardioProgramVM, DateTime>((
  ref,
  date,
) {
  final plan = ref.watch(cardioPlanProvider);
  final entries = ref.watch(healthEntriesProvider(date));

  final result = TodayComputeService.computeCardio(
    plan: plan,
    entries: entries,
  );

  final sessions = plan.sessions.map((session) {
    final done = result.sessionLogs[session.id] ?? 0;
    return CardioSessionVM(
      id: session.id,
      name: session.name,
      zone: session.zone,
      targetMinutes: session.targetMinutes,
      loggedMinutes: done.toInt(),
      isDone: done >= session.targetMinutes,
    );
  }).toList();

  return CardioProgramVM(
    programName: plan.programName,
    loggedMinutes: result.totalLogged.toInt(),
    targetMinutes: result.targetMinutes,
    progress: result.progress,
    sessions: sessions,
  );
});

// ─── STRETCH VIEW MODEL ─────────────────────────────────────────

class StretchSessionVM {
  final String id;
  final String name;
  final String? bodyArea;
  final int targetMinutes;
  final int loggedMinutes;
  final bool isDone;

  const StretchSessionVM({
    required this.id,
    required this.name,
    this.bodyArea,
    required this.targetMinutes,
    required this.loggedMinutes,
    required this.isDone,
  });
}

class StretchProgramVM {
  final String programName;
  final int loggedMinutes;
  final int targetMinutes;
  final double progress;
  final List<StretchSessionVM> sessions;

  const StretchProgramVM({
    required this.programName,
    required this.loggedMinutes,
    required this.targetMinutes,
    required this.progress,
    required this.sessions,
  });
}

final stretchProgramVMProvider = Provider.family<StretchProgramVM, DateTime>((
  ref,
  date,
) {
  final plan = ref.watch(stretchPlanProvider);
  final entries = ref.watch(healthEntriesProvider(date));

  final result = TodayComputeService.computeStretch(
    plan: plan,
    entries: entries,
  );

  final sessions = plan.moves.map((move) {
    final done = result.sessionLogs[move.id] ?? 0;
    return StretchSessionVM(
      id: move.id,
      name: move.name,
      bodyArea: move.bodyArea,
      targetMinutes: move.targetMinutes,
      loggedMinutes: done.toInt(),
      isDone: done >= move.targetMinutes,
    );
  }).toList();

  return StretchProgramVM(
    programName: plan.programName,
    loggedMinutes: result.totalLogged.toInt(),
    targetMinutes: result.targetMinutes,
    progress: result.progress,
    sessions: sessions,
  );
});

// ─── DIET VIEW MODEL ────────────────────────────────────────────

class DietMealItemVM {
  final String id;
  final String foodName;
  final String mealName;
  final int kcal;
  final bool isEaten;

  const DietMealItemVM({
    required this.id,
    required this.foodName,
    required this.mealName,
    required this.kcal,
    required this.isEaten,
  });
}

class DietMealGroupVM {
  final String mealName;
  final int totalKcal;
  final int eatenKcal;
  final List<DietMealItemVM> items;

  const DietMealGroupVM({
    required this.mealName,
    required this.totalKcal,
    required this.eatenKcal,
    required this.items,
  });
}

class DietFrontVM {
  final int consumedKcal;
  final int targetKcal;
  final double progress;
  final int remainingKcal;
  final List<DietMealGroupVM> mealGroups;

  const DietFrontVM({
    required this.consumedKcal,
    required this.targetKcal,
    required this.progress,
    required this.remainingKcal,
    required this.mealGroups,
  });
}

final dietFrontVMProvider = Provider.family<DietFrontVM, DateTime>((ref, date) {
  final plan = ref.watch(dietPlanProvider);
  final entries = ref.watch(healthEntriesProvider(date));

  final result = TodayComputeService.computeDiet(plan: plan, entries: entries);

  final mealGroups = plan.mealOrder
      .toSet()
      .map((mealName) {
        final mealItems = plan.items
            .where((i) => i.mealName == mealName)
            .toList();

        final groupTotalKcal = mealItems.fold<int>(
          0,
          (sum, item) => sum + item.kcal,
        );
        final groupEatenKcal = mealItems
            .where((item) => result.eatenIds.contains(item.id))
            .fold<int>(0, (sum, item) => sum + item.kcal);

        final itemVMs = mealItems.map((item) {
          final isEaten = result.eatenIds.contains(item.id);
          return DietMealItemVM(
            id: item.id,
            foodName: item.foodName,
            mealName: item.mealName,
            kcal: item.kcal,
            isEaten: isEaten,
          );
        }).toList();

        return DietMealGroupVM(
          mealName: mealName,
          totalKcal: groupTotalKcal,
          eatenKcal: groupEatenKcal,
          items: itemVMs,
        );
      })
      .where((group) => group.items.isNotEmpty)
      .toList();

  return DietFrontVM(
    consumedKcal: result.consumed,
    targetKcal: result.target,
    progress: result.progress,
    remainingKcal: result.remaining,
    mealGroups: mealGroups,
  );
});

// ─── HYDRATION VIEW MODEL ───────────────────────────────────────

class HydrationFrontVM {
  final int totalMl;
  final int targetMl;
  final double progress;
  final List<DailyEntry> entries;

  const HydrationFrontVM({
    required this.totalMl,
    required this.targetMl,
    required this.progress,
    required this.entries,
  });
}

final hydrationFrontVMProvider = Provider.family<HydrationFrontVM, DateTime>((
  ref,
  date,
) {
  final entries = ref.watch(healthEntriesProvider(date));

  // Hedef kullanıcı ayarından gelir (DEFTER L-019) — eskiden
  // computeHydration'ın sabit 3000 varsayılanı kullanılıyordu.
  final result = TodayComputeService.computeHydration(
    entries: entries,
    targetMl: ref.watch(hydrationGoalMlProvider).round(),
  );

  return HydrationFrontVM(
    totalMl: result.totalMl,
    targetMl: result.targetMl,
    progress: result.progress,
    entries: result.entries,
  );
});
