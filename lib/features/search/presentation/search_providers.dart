import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/storage/hive_service.dart';

enum SearchDatePreset { all, last7, last30, custom }

class SearchFilters {
  final SearchDatePreset preset;
  final DateTime? customStart;
  final DateTime? customEnd;
  final bool includeArchived;
  final String? categoryId;

  const SearchFilters({
    required this.preset,
    required this.customStart,
    required this.customEnd,
    required this.includeArchived,
    required this.categoryId,
  });

  SearchFilters copyWith({
    SearchDatePreset? preset,
    DateTime? customStart,
    DateTime? customEnd,
    bool? includeArchived,
    String? categoryId,
  }) {
    return SearchFilters(
      preset: preset ?? this.preset,
      customStart: customStart ?? this.customStart,
      customEnd: customEnd ?? this.customEnd,
      includeArchived: includeArchived ?? this.includeArchived,
      categoryId: categoryId ?? this.categoryId,
    );
  }
}

class SearchFiltersNotifier extends Notifier<SearchFilters> {
  @override
  SearchFilters build() {
    return const SearchFilters(
      preset: SearchDatePreset.all,
      customStart: null,
      customEnd: null,
      includeArchived: false,
      categoryId: null,
    );
  }

  void setPreset(SearchDatePreset preset) {
    state = state.copyWith(preset: preset);
  }

  void setCustomRange(DateTime start, DateTime end) {
    final s = DateTime(start.year, start.month, start.day);
    final e = DateTime(end.year, end.month, end.day);
    state = state.copyWith(
      preset: SearchDatePreset.custom,
      customStart: s,
      customEnd: e,
    );
  }

  void setIncludeArchived(bool value) {
    state = state.copyWith(includeArchived: value);
  }

  void setCategoryId(String? id) {
    state = state.copyWith(categoryId: id);
  }
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String value) {
    state = value;
  }
}

final searchFiltersProvider =
    NotifierProvider<SearchFiltersNotifier, SearchFilters>(
      SearchFiltersNotifier.new,
    );

class SearchEntryHit {
  final TrackerEntry entry;
  final String categoryTitle;
  final bool categoryArchived;
  final String searchText;

  const SearchEntryHit({
    required this.entry,
    required this.categoryTitle,
    required this.categoryArchived,
    required this.searchText,
  });
}

class SearchData {
  final List<Tracker> categories;
  final List<SearchEntryHit> entries;

  const SearchData({required this.categories, required this.entries});
}

class SearchResults<T> {
  final List<T> items;
  final int total;

  const SearchResults({required this.items, required this.total});
}

final searchDataProvider = FutureProvider.autoDispose<SearchData>((ref) async {
  ref.watch(appRefreshProvider);
  try {
    final categories = HiveService.readTrackers()
        .map(Tracker.fromMap)
        .where((c) => !c.isDeleted)
        .toList();
    final byId = {for (final c in categories) c.id: c};
    final entriesRaw = HiveService.readTrackerEntries();
    final entries = <SearchEntryHit>[];
    for (final raw in entriesRaw) {
      final entry = TrackerEntry.fromMap(raw);
      if (entry.isDeleted) continue;
      final cat = byId[entry.trackerId];
      final title = cat?.title ?? '';
      final archived = cat?.isArchived ?? false;
      final value = _entryValueText(entry);
      final searchText =
          '${title.toLowerCase()} ${entry.dateKey} ${value.toLowerCase()} ${(entry.note ?? '').toLowerCase()}';
      entries.add(
        SearchEntryHit(
          entry: entry,
          categoryTitle: title,
          categoryArchived: archived,
          searchText: searchText,
        ),
      );
    }
    return SearchData(categories: categories, entries: entries);
  } catch (error) {
    await HiveService.appendLog({
      'level': 'error',
      'tag': 'search',
      'message': 'search_data_load_failed',
      'timestamp': DateTime.now().toIso8601String(),
      'data': {'error': error.toString()},
    });
    rethrow;
  }
});

final filteredCategoriesProvider = Provider.autoDispose<SearchResults<Tracker>>(
  (ref) {
    final data = ref.watch(searchDataProvider).asData?.value;
    if (data == null) return const SearchResults(items: [], total: 0);
    final query = ref.watch(searchQueryProvider).trim().toLowerCase();
    final filters = ref.watch(searchFiltersProvider);
    var items = data.categories.where((c) => !c.isDeleted);
    if (!filters.includeArchived) {
      items = items.where((c) => !c.isArchived);
    }
    if (query.isNotEmpty) {
      items = items.where((c) => c.title.toLowerCase().contains(query));
    } else {
      return const SearchResults(items: [], total: 0);
    }
    final all = items.toList();
    final limited = all.take(50).toList();
    return SearchResults(items: limited, total: all.length);
  },
);

final filteredEntriesProvider =
    Provider.autoDispose<SearchResults<SearchEntryHit>>((ref) {
      final data = ref.watch(searchDataProvider).asData?.value;
      if (data == null) return const SearchResults(items: [], total: 0);
      final query = ref.watch(searchQueryProvider).trim().toLowerCase();
      final filters = ref.watch(searchFiltersProvider);
      if (query.isEmpty) return const SearchResults(items: [], total: 0);
      final range = _resolveRange(filters);
      var items = data.entries.where((e) => !e.entry.isDeleted);
      if (!filters.includeArchived) {
        items = items.where((e) => !e.categoryArchived);
      }
      if (filters.categoryId != null) {
        items = items.where((e) => e.entry.trackerId == filters.categoryId);
      }
      if (range != null) {
        items = items.where(
          (e) => _isInRange(e.entry.entryDate, range.start, range.end),
        );
      }
      items = items.where((e) => e.searchText.contains(query));
      final all = items.toList();
      all.sort((a, b) => b.entry.occurredAt.compareTo(a.entry.occurredAt));
      final limited = all.take(100).toList();
      return SearchResults(items: limited, total: all.length);
    });

DateTimeRange? _resolveRange(SearchFilters filters) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  switch (filters.preset) {
    case SearchDatePreset.all:
      return null;
    case SearchDatePreset.last7:
      final start = today.subtract(const Duration(days: 6));
      return DateTimeRange(start: start, end: today);
    case SearchDatePreset.last30:
      final start = today.subtract(const Duration(days: 29));
      return DateTimeRange(start: start, end: today);
    case SearchDatePreset.custom:
      if (filters.customStart == null || filters.customEnd == null) return null;
      return DateTimeRange(
        start: filters.customStart!,
        end: filters.customEnd!,
      );
  }
}

bool _isInRange(DateTime value, DateTime start, DateTime end) {
  final d = DateTime(value.year, value.month, value.day);
  return !d.isBefore(start) && !d.isAfter(end);
}

String _entryValueText(TrackerEntry entry) {
  if (entry.valueText != null && entry.valueText!.trim().isNotEmpty) {
    return entry.valueText!;
  }
  if (entry.valueBool != null) {
    return entry.valueBool! ? 'true' : 'false';
  }
  if (entry.valueNum != null) {
    return entry.valueNum!.toString();
  }
  return entry.value.toString();
}
