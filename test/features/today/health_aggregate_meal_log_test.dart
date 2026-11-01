import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/data/repositories/health_repository_v2.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/data/repositories/daily_entry_repository.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final date = DateTime(now.year, now.month, now.day - 1);
  late Directory fixture;
  late DailyEntryRepository legacy;

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_meal_aggregate_');
    Hive.init(fixture.path);
    EncryptedBoxOpener.debugCipherProvider = () async =>
        HiveAesCipher(List.generate(32, (index) => (index * 9 + 7) % 256));
    legacy = DailyEntryRepository();
    await legacy.ensureBoxOpen();
  });

  tearDown(() async {
    await Hive.close();
    EncryptedBoxOpener.debugCipherProvider = null;
    await fixture.delete(recursive: true);
  });

  test(
    'historical Areas aggregate queries its day and refreshes after deletion',
    () async {
      await legacy.addEntry(
        DailyEntry(
          date: date,
          trackerType: TrackerTypes.dietKcal,
          value: 100,
          meta: {'protein': 5, 'carbs': 10, 'fat': 2},
        ),
      );
      final repo = _NutritionRepository([
        NutritionRecord(
          date: date,
          mealType: MealType.breakfast,
          calories: 420,
          proteinG: 20,
          carbsG: 58,
          fatG: 12,
        ),
        NutritionRecord(
          date: date.add(const Duration(days: 1)),
          mealType: MealType.lunch,
          calories: 900,
          proteinG: 30,
          carbsG: 90,
          fatG: 20,
        ),
      ]);
      final container = ProviderContainer(
        overrides: [
          dailyEntryRepositoryProvider.overrideWithValue(legacy),
          healthRepoV2Provider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);

      await container.read(nutritionRecordsProvider.future);
      container.read(healthAggregatesProvider(date));
      await container.read(nutritionRecordsForDateProvider(date).future);
      await container.pump();
      final aggregate = container.read(healthAggregatesProvider(date));
      expect(aggregate.dietKcal, 520);
      expect(aggregate.proteinG, 25);
      expect(aggregate.carbsG, 68);
      expect(aggregate.fatG, 14);

      // The meal writer invalidates this provider after a save or deletion.
      // The Home/Areas aggregate must respond to the same change without a
      // second write into the legacy DailyEntry store.
      await repo.deleteNutritionRecord(repo.records.first.id);
      container.invalidate(nutritionRecordsForDateProvider);
      container.invalidate(nutritionRecordsProvider);
      await container.read(nutritionRecordsProvider.future);
      await container.read(nutritionRecordsForDateProvider(date).future);
      await container.pump();
      final withoutMeal = container.read(healthAggregatesProvider(date));
      expect(withoutMeal.dietKcal, 100);
      expect(withoutMeal.proteinG, 5);
      expect(legacy.listEntriesByDate(date), hasLength(1));

      await repo.saveNutritionRecord(
        NutritionRecord(
          date: date,
          mealType: MealType.lunch,
          calories: 250,
          proteinG: 10,
          carbsG: 20,
          fatG: 5,
        ),
      );
      container.invalidate(nutritionRecordsForDateProvider);
      container.invalidate(nutritionRecordsProvider);
      await container.read(nutritionRecordsForDateProvider(date).future);
      await container.pump();
      expect(container.read(healthAggregatesProvider(date)).dietKcal, 350);
      expect(container.read(healthAggregatesProvider(date)).proteinG, 15);
      expect(legacy.listEntriesByDate(date), hasLength(1));
    },
  );
  test(
    'today and yesterday include midnight and late meals only on their day',
    () async {
      final repo = _NutritionRepository([
        for (final day in [date, today]) ...[
          NutritionRecord(
            date: day,
            mealType: MealType.breakfast,
            calories: 10,
            proteinG: 1,
            carbsG: 2,
            fatG: 3,
          ),
          NutritionRecord(
            date: DateTime(day.year, day.month, day.day, 23, 59, 59),
            mealType: MealType.dinner,
            calories: 20,
            proteinG: 2,
            carbsG: 3,
            fatG: 4,
          ),
        ],
      ]);
      final container = ProviderContainer(
        overrides: [
          dailyEntryRepositoryProvider.overrideWithValue(legacy),
          healthRepoV2Provider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);
      await container.read(nutritionRecordsProvider.future);
      for (final day in [date, today]) {
        final selected = DateTime(day.year, day.month, day.day, 12, 34);
        container.read(healthAggregatesProvider(selected));
        await container.read(nutritionRecordsForDateProvider(day).future);
        await container.pump();
        expect(container.read(healthAggregatesProvider(selected)).dietKcal, 30);
        expect(repo.queries, contains(day));
        expect(repo.queries.where((query) => query == day), hasLength(1));
      }
    },
  );
}

// Preserve the production repository's calendar-day query boundary rather than
// overriding the nutrition provider with records from every date.
class _NutritionRepository implements HealthRepositoryV2 {
  _NutritionRepository(this.records);
  final List<NutritionRecord> records;
  final List<DateTime> queries = [];

  @override
  Future<List<NutritionRecord>> getNutritionRecords(DateTime date) async {
    queries.add(date);
    final start = DateTime(date.year, date.month, date.day);
    final end = DateTime(date.year, date.month, date.day + 1);
    return records
        .where((r) => !r.date.isBefore(start) && r.date.isBefore(end))
        .toList();
  }

  @override
  Future<void> saveNutritionRecord(NutritionRecord record) async {
    records.removeWhere((r) => r.id == record.id);
    records.add(record);
  }

  @override
  Future<void> deleteNutritionRecord(String id) async {
    records.removeWhere((r) => r.id == id);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
