// LIFE-128 (Codex P2) — aylık "en iyi seri" duraklatılmış günü atlar
// (kırmaz, sayılmaz); toplam sayım (count) etkilenmez.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/services/streak_preferences.dart';
import 'package:lifeos/core/services/streak_service.dart';
import 'package:lifeos/features/monthly/presentation/monthly_provider.dart';

import '../../helpers/streak_prefs_fake.dart';

class _March extends MonthCursor {
  @override
  DateTime build() => DateTime(2026, 3, 1);
}

void main() {
  const tracker = Tracker(
    id: 't1',
    title: 'Okuma',
    icon: 'book',
    colorHex: '#FFFFFF',
    sortOrder: 0,
    isArchived: false,
    valueType: TrackerValueType.numeric,
    unit: '',
    createdAtEpochMs: 0,
    updatedAtEpochMs: 0,
  );

  TrackerEntry entry(int day) => TrackerEntry(
    id: 'e$day',
    trackerId: 't1',
    occurredAt: DateTime(2026, 3, day, 12),
    entryDate: DateTime(2026, 3, day),
    valueNum: 1,
    createdAtEpochMs: 0,
    updatedAtEpochMs: 0,
    isDeleted: false,
  );

  Future<CategoryMonthlySummary> summary(
    List<int> days, {
    List<StreakPauseRange> ranges = const [],
  }) async {
    final container = ProviderContainer(
      overrides: [
        monthCursorProvider.overrideWith(_March.new),
        trackersProvider.overrideWithValue([tracker]),
        trackerEntriesProvider.overrideWithValue([
          for (final d in days) entry(d),
        ]),
        streakPrefsOverride(enabled: true, pausedRanges: ranges),
      ],
    );
    addTearDown(container.dispose);
    await container.read(streakPreferencesProvider.future);
    return container.read(monthlyProvider).categories.single;
  }

  final range = [
    const StreakPauseRange(start: '2026-03-03', end: '2026-03-04'),
  ];

  test('duraklatma YOK: iki boş gün seriyi böler (en iyi 2)', () async {
    final s = await summary([1, 2, 5]);
    expect(s.bestStreak, 2);
  });

  test('duraklatma VAR: aynı veri seriyi birleştirir (3)', () async {
    final s = await summary([1, 2, 5], ranges: range);
    expect(s.bestStreak, 3);
  });

  test(
    'duraklatılmış günün etkinliği seriye sayılmaz, count korunur',
    () async {
      final s = await summary([1, 2, 3, 5], ranges: range);
      expect(s.bestStreak, 3);
      expect(s.count, 4);
    },
  );
}
