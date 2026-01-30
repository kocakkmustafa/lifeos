import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/app_refresh.dart';
import '../../../core/utils/date_keys.dart';
import '../../../core/domain/category_models.dart';
import '../../../core/services/category_providers.dart';

class WeeklyDayRow {
  final String dateKey;
  final Map<String, bool> completedByCategoryId;

  const WeeklyDayRow({
    required this.dateKey,
    required this.completedByCategoryId,
  });
}

class WeeklyCategorySummary {
  final Category category;
  final List<bool> valuesNewestToOldest;
  final int count;
  final int bestStreak;

  const WeeklyCategorySummary({
    required this.category,
    required this.valuesNewestToOldest,
    required this.count,
    required this.bestStreak,
  });
}

class WeeklySummary {
  final List<WeeklyDayRow> days; // newest -> oldest
  final List<WeeklyCategorySummary> categories;

  final String weakestLabel;

  const WeeklySummary({
    required this.days,
    required this.categories,
    required this.weakestLabel,
  });
}

int _bestStreak(List<bool> valuesOldestToNewest) {
  int best = 0;
  int current = 0;
  for (final v in valuesOldestToNewest) {
    if (v) {
      current++;
      if (current > best) best = current;
    } else {
      current = 0;
    }
  }
  return best;
}

final weeklySummaryProvider = Provider<WeeklySummary>((ref) {
  ref.watch(appRefreshProvider);
  final categories = ref.watch(categoriesProvider);
  final entries = ref.watch(categoryEntriesProvider);

  final now = DateTime.now();

  final rows = <WeeklyDayRow>[];
  final valuesByCategory = {
    for (final category in categories) category.id: <bool>[],
  };

  final entriesByDate = <String, List<CategoryEntry>>{};
  for (final entry in entries) {
    entriesByDate.putIfAbsent(entry.dateKey, () => []).add(entry);
  }

  for (int i = 0; i < 7; i++) {
    final dt = now.subtract(Duration(days: i));
    final key = dateKeyFromDate(dt);
    final dayEntries = entriesByDate[key] ?? const [];
    final completed = <String, bool>{
      for (final category in categories) category.id: false,
    };
    for (final entry in dayEntries) {
      if (entry.value > 0) {
        completed[entry.categoryId] = true;
      }
    }

    for (final category in categories) {
      valuesByCategory[category.id]!.add(completed[category.id] ?? false);
    }

    rows.add(WeeklyDayRow(dateKey: key, completedByCategoryId: completed));
  }

  final summaries = <WeeklyCategorySummary>[];
  for (final category in categories) {
    final valuesNewestToOldest = valuesByCategory[category.id] ?? const [];
    final valuesOldestToNewest = valuesNewestToOldest.reversed.toList();
    final count = valuesNewestToOldest.where((v) => v).length;
    final best = _bestStreak(valuesOldestToNewest);
    summaries.add(WeeklyCategorySummary(
      category: category,
      valuesNewestToOldest: valuesNewestToOldest,
      count: count,
      bestStreak: best,
    ));
  }

  summaries.sort((a, b) => a.category.title.compareTo(b.category.title));
  final weakest = summaries.isEmpty
      ? '—'
      : summaries.reduce((a, b) => a.count <= b.count ? a : b).category.title;

  return WeeklySummary(
    days: rows,
    categories: summaries,
    weakestLabel: weakest,
  );
});
