// The Sleep row of Health also shows a night that stands only as the day's
// logged hours. Invented values only.
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/providers/clock_provider.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/core/clock.dart';
import 'package:lifeos/features/health/providers/health_detail_providers.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/providers/ai_sleep_provider.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';

import '../ui04/ui04_harness.dart';

void main() {
  final now = DateTime(2026, 11, 18, 10);
  DateTime day(int back) => DateTime(now.year, now.month, now.day - back);

  DailyEntry night(int back, double minutes, {int savedMinute = 0}) =>
      DailyEntry(
        date: day(back),
        trackerType: TrackerTypes.sleepTstMin,
        value: minutes,
        unit: 'min',
        createdAt: day(back).add(Duration(minutes: savedMinute)),
      );

  Future<(List<DailyEntry>, MemoryEntries)> row({
    List<DailyEntry> entries = const [],
    Map<DateTime, double> logged = const {},
  }) async {
    final repo = MemoryEntries()..records.addAll(entries);
    final box = ProviderContainer(
      overrides: [
        dailyEntryRepositoryProvider.overrideWithValue(repo),
        clockProvider.overrideWithValue(FixedClock(now)),
        aiSleepMinutesProvider.overrideWith((ref) async => logged),
      ],
    );
    addTearDown(box.dispose);
    final keep = box.listen(sleepEntriesProvider, (_, _) {});
    addTearDown(keep.close);
    await box.read(aiSleepMinutesProvider.future);
    return (box.read(sleepEntriesProvider), repo);
  }

  test(
    'a night that stands only as logged hours is shown, not saved',
    () async {
      final (nights, repo) = await row(logged: {day(0): 480});
      expect(nights.map((e) => (e.dateBucket, e.value)), [(day(0), 480.0)]);
      expect(repo.records, isEmpty);
    },
  );

  test('a day with an entry is counted once, by the last saved', () async {
    final (nights, _) = await row(
      entries: [night(0, 420, savedMinute: 1), night(0, 360, savedMinute: 2)],
      logged: {day(0): 480},
    );
    expect(nights.map((e) => e.value), [360, 420]);
  });

  test('a later logged night stands before an older entry', () async {
    final (nights, _) = await row(
      entries: [night(2, 420)],
      logged: {day(0): 480, day(2): 300},
    );
    expect(nights.map((e) => (e.dateBucket, e.value)), [
      (day(0), 480.0),
      (day(2), 420.0),
    ]);
  });

  test('logged hours outside the fourteen days are left out', () async {
    final (nights, _) = await row(
      logged: {day(14): 480, day(-1): 420, day(13): 360},
    );
    expect(nights.map((e) => e.value), [360]);
  });

  test('the hours logged in the database are read, and read again', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final box = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        dailyEntryRepositoryProvider.overrideWithValue(MemoryEntries()),
        clockProvider.overrideWithValue(FixedClock(now)),
      ],
    );
    addTearDown(box.dispose);
    await db
        .into(db.healthDailyLogs)
        .insert(
          HealthDailyLogsCompanion.insert(
            id: 'log-1',
            date: '2026-11-18',
            caloriesConsumed: 0,
            protein: 0,
            carbs: 0,
            fats: 0,
            waterMl: 0,
            sleepHours: 7.5,
            workoutCompleted: false,
            cardioMinutes: 0,
            stretchCompleted: false,
            createdAt: now,
            updatedAt: now,
          ),
        );
    final keep = box.listen(sleepEntriesProvider, (_, _) {});
    addTearDown(keep.close);
    await box.read(aiSleepMinutesProvider.future);
    expect(box.read(sleepEntriesProvider).map((e) => e.value), [450]);

    await (db.update(
      db.healthDailyLogs,
    )).write(const HealthDailyLogsCompanion(sleepHours: Value(0)));
    box.read(appRefreshProvider.notifier).bump();
    await box.read(aiSleepMinutesProvider.future);
    expect(box.read(sleepEntriesProvider), isEmpty);
  });
}
