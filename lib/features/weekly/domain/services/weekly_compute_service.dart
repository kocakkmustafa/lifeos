import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/utils/date_keys.dart';

class WeeklyDayRow {
  final String dateKey;
  final Map<String, double> valueByCategoryId;
  final Map<String, bool> completedByCategoryId;

  const WeeklyDayRow({
    required this.dateKey,
    required this.valueByCategoryId,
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

class WeeklySummaryComputeService {
  static WeeklySummary compute({
    required DateTime now,
    required List<Category> categories,
    required List<CategoryEntry> entries,
  }) {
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
      final completed = <String, bool>{};
      final values = <String, double>{};
      final entriesByCategory = <String, List<CategoryEntry>>{};
      for (final entry in dayEntries) {
        entriesByCategory.putIfAbsent(entry.categoryId, () => []).add(entry);
      }
      for (final category in categories) {
        final list = entriesByCategory[category.id] ?? const [];
        completed[category.id] = list.isNotEmpty;
        switch (category.valueType) {
          case CategoryValueType.numeric:
            values[category.id] = list.fold<double>(
                0.0, (sum, e) => sum + (e.valueNum ?? e.value));
            break;
          case CategoryValueType.scale:
            if (list.isEmpty) {
              values[category.id] = 0.0;
            } else {
              final sum = list.fold<double>(
                  0.0, (s, e) => s + (e.valueNum ?? e.value));
              values[category.id] = sum / list.length;
            }
            break;
          case CategoryValueType.boolean:
            values[category.id] = list
                .where((e) => e.valueBool == true || e.value > 0)
                .length
                .toDouble();
            break;
          case CategoryValueType.text:
            values[category.id] = list
                .where((e) => (e.valueText ?? '').isNotEmpty)
                .length
                .toDouble();
            break;
        }
      }

      for (final category in categories) {
        valuesByCategory[category.id]!.add(completed[category.id] ?? false);
      }

      rows.add(WeeklyDayRow(
        dateKey: key,
        valueByCategoryId: values,
        completedByCategoryId: completed,
      ));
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
  }

  static int _bestStreak(List<bool> valuesOldestToNewest) {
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
}
