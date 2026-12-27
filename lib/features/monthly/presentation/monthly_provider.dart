import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';

import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/utils/date_keys.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/services/streak_preferences.dart';

class MonthDay {
  final DateTime date;
  final String key;
  final bool hasData;
  final Map<String, bool> completedByCategoryId;

  const MonthDay({
    required this.date,
    required this.key,
    required this.hasData,
    required this.completedByCategoryId,
  });

  int get score => completedByCategoryId.values.where((v) => v).length;
}

class MonthState {
  final int year;
  final int month; // 1..12
  final List<MonthDay> days;

  final List<CategoryMonthlySummary> categories;

  const MonthState({
    required this.year,
    required this.month,
    required this.days,
    required this.categories,
  });
}

class MonthCursor extends Notifier<DateTime> {
  final _month = ChosenDay();

  static DateTime _first(DateTime d) => DateTime(d.year, d.month, 1);

  @override
  DateTime build() => _month.resolve(_first(ref.watch(appDayProvider)));

  void _show(DateTime month) {
    _month.choose(month, current: _first(ref.read(appDayProvider)));
    state = month;
  }

  void prev() => _show(DateTime(state.year, state.month - 1, 1));
  void next() => _show(DateTime(state.year, state.month + 1, 1));
}

final monthCursorProvider = NotifierProvider<MonthCursor, DateTime>(
  MonthCursor.new,
);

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

final monthlyProvider = Provider<MonthState>((ref) {
  // refresh bump olunca yeniden oku
  ref.watch(appRefreshProvider);
  final categories = ref.watch(categoriesProvider);
  final entries = ref.watch(categoryEntriesProvider);

  final cursor = ref.watch(monthCursorProvider);
  final year = cursor.year;
  final month = cursor.month;

  final firstDay = DateTime(year, month, 1);
  final nextMonthFirst = DateTime(year, month + 1, 1);
  final daysInMonth = nextMonthFirst.difference(firstDay).inDays;

  final days = <MonthDay>[];

  final entriesByDate = <String, List<CategoryEntry>>{};
  for (final entry in entries) {
    entriesByDate.putIfAbsent(entry.dateKey, () => []).add(entry);
  }

  // Seri ekseni: duraklatılmış günler (LIFE-128) buradan çıkarılır (nötr);
  // toplam sayım ayrı tutulur. Tercih yüklenirken/hatada null → duraklatma yok.
  final isPaused = ref
      .watch(streakPreferencesProvider)
      .value
      ?.pausedPredicate();
  final valuesByCategory = {
    for (final category in categories) category.id: <bool>[],
  };
  final countByCategory = {for (final category in categories) category.id: 0};

  for (int d = 1; d <= daysInMonth; d++) {
    final dt = DateTime(year, month, d);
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

    final dayPaused = isPaused != null && isPaused(dt);
    for (final category in categories) {
      final v = completed[category.id] ?? false;
      if (v) countByCategory[category.id] = countByCategory[category.id]! + 1;
      if (!dayPaused) valuesByCategory[category.id]!.add(v);
    }

    days.add(
      MonthDay(
        date: dt,
        key: key,
        hasData: dayEntries.isNotEmpty,
        completedByCategoryId: completed,
      ),
    );
  }

  final summaries = <CategoryMonthlySummary>[];
  for (final category in categories) {
    final valuesOldestToNewest = valuesByCategory[category.id] ?? const [];
    final count = countByCategory[category.id] ?? 0;
    final best = _bestStreak(valuesOldestToNewest);
    summaries.add(
      CategoryMonthlySummary(
        category: category,
        count: count,
        bestStreak: best,
      ),
    );
  }
  summaries.sort((a, b) => a.category.title.compareTo(b.category.title));

  return MonthState(
    year: year,
    month: month,
    days: days,
    categories: summaries,
  );
});

class CategoryMonthlySummary {
  final Category category;
  final int count;
  final int bestStreak;

  const CategoryMonthlySummary({
    required this.category,
    required this.count,
    required this.bestStreak,
  });
}
