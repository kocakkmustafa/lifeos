import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/app/di/search_index_provider.dart';
import 'package:lifeos/core/search/record_search.dart';
import 'package:lifeos/core/search/search_document.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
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

class RecordFiltersNotifier extends Notifier<RecordFilters> {
  @override
  RecordFilters build() => const RecordFilters();

  void toggleArea(int bit) => state = state.toggleArea(bit);
  void toggleMemory() => state = state.toggleMemory();

  /// Records that point to [entity]; null shows all again.
  void setEntity(String? entity) => state = RecordFilters(
    areas: state.areas,
    memoryOnly: state.memoryOnly,
    entity: entity,
  );
}

final recordFiltersProvider =
    NotifierProvider<RecordFiltersNotifier, RecordFilters>(
      RecordFiltersNotifier.new,
    );

/// Bits of the areas that are on now; follows every change of the category
/// permission. An unanswered category is off.
final searchAreasOnProvider = FutureProvider.autoDispose<int>((ref) async {
  await ref.watch(memoryCategoryPreferencesProvider.future);
  return SearchAreas.enabledMask(await SharedPreferences.getInstance());
});

int _dayKey(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

/// Hits of the active owner for the words, the date chips and the record
/// filters, only of the areas that are on.
final recordHitsProvider = FutureProvider.autoDispose<List<SearchHit>>((
  ref,
) async {
  ref.watch(appRefreshProvider);
  final raw = ref.watch(searchQueryProvider);
  final dates = ref.watch(searchFiltersProvider);
  final chosen = ref.watch(recordFiltersProvider);
  final mask = await ref.watch(searchAreasOnProvider.future);
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final (int? from, int? to) = switch (dates.preset) {
    SearchDatePreset.all => (null, null),
    SearchDatePreset.last7 => (
      _dayKey(today.subtract(const Duration(days: 6))),
      _dayKey(today),
    ),
    SearchDatePreset.last30 => (
      _dayKey(today.subtract(const Duration(days: 29))),
      _dayKey(today),
    ),
    SearchDatePreset.custom =>
      dates.customStart == null || dates.customEnd == null
          ? (null, null)
          : (_dayKey(dates.customStart!), _dayKey(dates.customEnd!)),
  };
  return searchRecords(
    ref.watch(searchIndexProvider),
    raw: raw,
    now: now,
    owner: RecordErasureHook.currentOwnerRef(),
    enabledMask: mask,
    filters: RecordSearchFilters(
      kinds: chosen.memoryOnly ? const [kKindMemory] : const [],
      areas: chosen.areas,
      entity: chosen.entity,
      fromDay: from,
      toDay: to,
    ),
  );
});

/// The record a hit opens, read again when it is opened: null when it is
/// gone, of another owner, or of an area that is off now.
final openedRecordProvider = FutureProvider.autoDispose
    .family<SearchHit?, String>((ref, id) async {
      ref.watch(appRefreshProvider);
      final mask = await ref.watch(searchAreasOnProvider.future);
      return ref
          .watch(searchIndexProvider)
          .open(
            id,
            owner: RecordErasureHook.currentOwnerRef(),
            enabledMask: mask,
          );
    });
