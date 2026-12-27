import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/app/di/found_record_delete.dart';
import 'package:lifeos/app/di/search_index_provider.dart';
import 'package:lifeos/app/di/search_language_provider.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';
import 'package:lifeos/core/safety/mentor_limits_switch.dart';
import 'package:lifeos/core/search/health_sums.dart';
import 'package:lifeos/core/search/record_search.dart';
import 'package:lifeos/core/search/search_document.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/search/sourced_answer.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';
import 'package:lifeos/features/search/presentation/search_providers.dart';

/// What the person chose for the records next to the words: areas (their
/// bits), only the memory, one entity.
class RecordFilters {
  const RecordFilters({this.areas = 0, this.memoryOnly = false, this.entity});

  final int areas;
  final bool memoryOnly;
  final String? entity;

  RecordFilters toggleArea(int bit) =>
      RecordFilters(areas: areas ^ bit, memoryOnly: memoryOnly, entity: entity);

  RecordFilters toggleMemory() =>
      RecordFilters(areas: areas, memoryOnly: !memoryOnly, entity: entity);
}

/// Owner key of the active account; rebuilt at once on every account switch,
/// erasure or restore (the data lifetime), so nothing chosen or found under
/// one account stays on the screen of the next.
///
/// It carries the data lifetime too: an erasure or a restore under the same
/// owner is a new value, so the hits, the opened record and the filters are
/// built again (empty while the wipe runs).
final searchOwnerProvider =
    Provider.autoDispose<({String owner, int lifetime})>((ref) {
      void changed() => ref.invalidateSelf();
      BackupLifecycle.changes.addListener(changed);
      ref.onDispose(() => BackupLifecycle.changes.removeListener(changed));
      return (
        owner: RecordErasureHook.currentOwnerRef(),
        lifetime: BackupLifecycle.revision,
      );
    });

class RecordFiltersNotifier extends Notifier<RecordFilters> {
  /// Empty again for every owner: a filter chosen under one account is never
  /// shown to the next.
  /// Empty again too when the areas change: an entity of an area just turned
  /// off is not kept.
  @override
  RecordFilters build() {
    ref.watch(searchOwnerProvider);
    ref.watch(searchAreasOnProvider);
    return const RecordFilters();
  }

  void toggleArea(int bit) => state = state.toggleArea(bit);
  void toggleMemory() => state = state.toggleMemory();

  /// L2-094: the filters of a ready view.
  void choose(RecordFilters filters) => state = filters;

  /// Records that point to [entity]; null shows all again.
  void setEntity(String? entity) => state = RecordFilters(
    areas: state.areas,
    memoryOnly: state.memoryOnly,
    entity: entity,
  );
}

/// Lives while the search screen does.
final recordFiltersProvider =
    NotifierProvider.autoDispose<RecordFiltersNotifier, RecordFilters>(
      RecordFiltersNotifier.new,
    );

/// Bits of the areas that are on now; follows every change of the category
/// permission. An unanswered category is off.
final searchAreasOnProvider = FutureProvider.autoDispose<int>((ref) async {
  await ref.watch(memoryCategoryPreferencesProvider.future);
  return SearchAreas.enabledMask(await SharedPreferences.getInstance());
});

int _dayKey(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

/// Day keys of the date chips of the search screen, by the calendar.
(int?, int?) searchChipDays(SearchFilters dates, DateTime now) {
  DateTime back(int n) => DateTime(now.year, now.month, now.day - n);
  return switch (dates.preset) {
    SearchDatePreset.all => (null, null),
    SearchDatePreset.last7 => (_dayKey(back(6)), _dayKey(back(0))),
    SearchDatePreset.last30 => (_dayKey(back(29)), _dayKey(back(0))),
    SearchDatePreset.custom =>
      dates.customStart == null || dates.customEnd == null
          ? (null, null)
          : (_dayKey(dates.customStart!), _dayKey(dates.customEnd!)),
  };
}

/// A record deleted, changed or taken back in the database while it is on
/// screen: it is read again shortly after the last write. The old answer
/// stays until the new one is there (no flicker while many are written); an
/// account switch still empties it at once, through [searchOwnerProvider].
void _askAgainAfterWrites(Ref ref) {
  Timer? soon;
  ref.onDispose(() => soon?.cancel());
  ref.listen(searchedTablesChangedProvider, (_, _) {
    soon?.cancel();
    soon = Timer(const Duration(milliseconds: 300), ref.invalidateSelf);
  });
}

/// Hits of the active owner for the words, the date chips and the record
/// filters, only of the areas that are on.
final recordHitsProvider = FutureProvider.autoDispose<List<SearchHit>>((
  ref,
) async {
  ref.watch(appDayProvider);
  ref.watch(appRefreshProvider);
  _askAgainAfterWrites(ref);
  final raw = ref.watch(searchQueryProvider);
  final dates = ref.watch(searchFiltersProvider);
  final chosen = ref.watch(recordFiltersProvider);
  final mask = await ref.watch(searchAreasOnProvider.future);
  final owner = ref.watch(searchOwnerProvider).owner;
  final now = DateTime.now();
  final (from, to) = searchChipDays(dates, now);
  return searchRecords(
    ref.watch(searchIndexProvider),
    raw: raw,
    now: now,
    owner: owner,
    enabledMask: mask,
    filters: RecordSearchFilters(
      kinds: chosen.memoryOnly ? const [kKindMemory] : const [],
      // A chosen area that was turned off since has no chip any more: it
      // no longer filters.
      areas: chosen.areas & mask,
      entity: chosen.entity,
      fromDay: from,
      toDay: to,
    ),
    // Only when a meaning part is bound (kMeaningSearch); else the words.
    meaning: true,
    // L2-105: whole questions, in the language the app speaks now.
    language: ref.watch(searchLanguageProvider),
  );
});

/// The record a hit opens, read again when it is opened: null when it is
/// gone, of another owner, or of an area that is off now.
final openedRecordProvider = FutureProvider.autoDispose
    .family<SearchHit?, String>((ref, id) async {
      ref.watch(appRefreshProvider);
      _askAgainAfterWrites(ref);
      final owner = ref.watch(searchOwnerProvider).owner;
      final mask = await ref.watch(searchAreasOnProvider.future);
      return ref
          .watch(searchIndexProvider)
          .open(id, owner: owner, enabledMask: mask);
    });

/// Whether the opened record [id] can be deleted alone from its view.
final foundRecordDeletableProvider = FutureProvider.autoDispose
    .family<bool, String>((ref, id) async {
      final hit = await ref.watch(openedRecordProvider(id).future);
      return hit != null &&
          await ref.watch(foundRecordDeleteProvider).offered(hit);
    });

/// L2-095: what the search can answer for its hits with proof, or null:
/// the sum of the records found when they are all money of one kind, one
/// currency and one direction, computed again from the records themselves,
/// each opened for the active owner and the areas on now. No model takes
/// part. Null (nothing shown) when the list may be cut or a source cannot be
/// opened.
final recordAnswerProvider = FutureProvider.autoDispose<ProvedAnswer?>((
  ref,
) async {
  final hits = await ref.watch(recordHitsProvider.future);
  final draft = draftFromHits(hits, limit: kSearchDefaultLimit);
  if (draft == null) return null;
  final owner = ref.watch(searchOwnerProvider).owner;
  final mask = await ref.watch(searchAreasOnProvider.future);
  final opened = await ref
      .watch(searchIndexProvider)
      .openAll(draft.refs, owner: owner, enabledMask: mask);
  if (opened == null || !sameAsShown(opened, hits)) return null;
  // L2-103: health records of one kind and unit get their proved sums.
  if (ref.watch(mentorLimitsOnProvider)) {
    final health = proveHealthSums(opened);
    if (health != null) return health;
  }
  return proveSearchAnswer(draft, opened);
});
