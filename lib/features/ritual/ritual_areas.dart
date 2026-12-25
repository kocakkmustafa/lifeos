/// L2-102 — which of the five areas the signed-in owner uses, for the
/// ritual's questions: a record in the last 30 days, or something set up
/// (a routine, an asset, a portfolio asset). Read only; every source that
/// fails counts as not in use (a question less, never a wrong one).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/ritual/ritual_plan.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';
import 'package:lifeos/features/routines/routines_list_screen.dart'
    show activeRoutinesProvider;
import 'package:lifeos/shared/design/tokens.dart' show LifeDomain;

/// Days a record keeps an area in use.
const int kRitualAreaDays = 30;

/// The areas in use at [now] (local).
Future<Set<LifeDomain>> ritualAreasInUse(Ref ref, DateTime now) async {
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
  final assets = any(ref.watch(assetsListProvider.future));
  final cutoff = ritualDateKey(
    ritualDay(now).subtract(const Duration(days: kRitualAreaDays)),
  );
  final health = safe(
    () => HiveService.readRecentHealthEntries(kRitualAreaDays).isNotEmpty,
  );
  final education = safe(
    () => HiveService.readRecentEducationEntries(kRitualAreaDays).isNotEmpty,
  );
  final finance = safe(() {
    final repo = ref.read(financeRepoProvider);
    if (repo.listAssets().isNotEmpty) return true;
    for (var i = 0; i <= kRitualAreaDays; i++) {
      final day = ritualDay(now).subtract(Duration(days: i));
      if (repo.listEntriesByDate(day).isNotEmpty) return true;
    }
    return false;
  });
  final journal = safe(
    () => HiveService.readJournalEntryDateKeys().any(
      (k) => k.compareTo(cutoff) >= 0,
    ),
  );
  final life = await routines || journal;
  final vehicle = await assets;
  return {
    if (health) LifeDomain.health,
    if (finance) LifeDomain.finance,
    if (education) LifeDomain.education,
    if (life) LifeDomain.life,
    if (vehicle) LifeDomain.vehicle,
  };
}
