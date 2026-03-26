import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/category_providers.dart';

class HomeTodaySummary {
  final int entriesCount;
  final int trackersUpdated;
  final DateTime? lastEntryAt;

  const HomeTodaySummary({
    required this.entriesCount,
    required this.trackersUpdated,
    required this.lastEntryAt,
  });
}

final homeTodaySummaryProvider = Provider<HomeTodaySummary>((ref) {
  ref.watch(appRefreshProvider);
  final entries = ref.watch(trackerEntriesProvider);
  final now = DateTime.now();
  final start = DateTime(now.year, now.month, now.day);
  final end = start.add(const Duration(days: 1));

  final todayEntries = entries
      .where(
        (e) => !e.occurredAt.isBefore(start) && e.occurredAt.isBefore(end),
      )
      .toList();

  final trackersUpdated = todayEntries.map((e) => e.trackerId).toSet().length;
  final lastEntryAt = todayEntries.isEmpty
      ? null
      : todayEntries
          .map((e) => e.occurredAt)
          .reduce((a, b) => a.isAfter(b) ? a : b);

  return HomeTodaySummary(
    entriesCount: todayEntries.length,
    trackersUpdated: trackersUpdated,
    lastEntryAt: lastEntryAt,
  );
});
