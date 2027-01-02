/// L2-102 — which of the five areas the signed-in owner uses, for the
/// ritual's questions: a record in the last 30 days, or something set up
/// (a routine, a vehicle, a portfolio asset). Read only; every source that
/// fails counts as not in use (a question less, never a wrong one).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/ritual/ritual_plan.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';
import 'package:lifeos/features/routines/routines_list_screen.dart'
    show activeRoutinesProvider;

/// Days a record keeps an area in use.
const int kRitualAreaDays = 30;

/// The areas in use at [now] (local).
/// How far back the wall-clock reads of [ritualAreasInUse] go before its
/// own window is applied (a passed-in day far from the wall still fits).
const int kRitualAreaReadDays = 400;

Future<Set<RitualArea>> ritualAreasInUse(Ref ref, DateTime now) async {
  bool safe(bool Function() read) {
    try {
      return read();
    } on Object {
      return false;
    }
  }

  // Watched before the first gap, so a change of either reads again.
  Future<bool> any(Future<List<Object?>> f) =>
      f.then((v) => v.isNotEmpty, onError: (Object _) => false);
  final routines = any(ref.watch(activeRoutinesProvider.future));
  // Of the things saved as assets only a vehicle: the area asks about one.
  final vehicles = any(
    ref
        .watch(assetsListProvider.future)
        .then((all) => all.where((a) => a.kind == 'vehicle').toList()),
  );
  final today = ritualDay(now);
  final cutoff = ritualDateKey(
    DateTime(today.year, today.month, today.day - kRitualAreaDays),
  );
  final todayKey = ritualDateKey(today);
  // The stores cut by the wall clock; the window here is the passed-in day's
  // (a wide read, then the ritual's own dates).
  bool inWindow(List<Map<String, dynamic>> rows) => rows.any((e) {
    final k = e['dateKey'] as String? ?? '';
    return k.compareTo(cutoff) >= 0 && k.compareTo(todayKey) <= 0;
  });
  final health = safe(
    () => inWindow(HiveService.readRecentHealthEntries(kRitualAreaReadDays)),
  );
  final education = safe(
    () => inWindow(HiveService.readRecentEducationEntries(kRitualAreaReadDays)),
  );
  Future<bool> money() async {
    try {
      final repo = ref.read(financeRepoProvider);
      if (repo.listAssets().isNotEmpty) return true;
      // Calendar days, not 24 hours: a clock change keeps every date.
      final entries = await repo.entriesBetween(
        DateTime(today.year, today.month, today.day - kRitualAreaDays),
        today,
      );
      return entries.isNotEmpty;
    } on Object {
      return false;
    }
  }

  final moneyInUse = money();
  final journal = safe(
    () => HiveService.readJournalEntryDateKeys().any(
      (k) => k.compareTo(cutoff) >= 0,
    ),
  );
  final finance = await moneyInUse;
  final life = await routines || journal;
  final vehicle = await vehicles;
  return {
    if (health) RitualArea.health,
    if (finance) RitualArea.finance,
    if (education) RitualArea.education,
    if (life) RitualArea.life,
    if (vehicle) RitualArea.vehicle,
  };
}
