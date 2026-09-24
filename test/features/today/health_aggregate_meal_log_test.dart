import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/data/repositories/daily_entry_repository.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final date = DateTime(2026, 9, 23);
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
    'Areas aggregate counts a saved V2 meal once alongside legacy food',
    () async {
      await legacy.addEntry(
        DailyEntry(
          date: date,
          trackerType: TrackerTypes.dietKcal,
          value: 100,
          meta: {'protein': 5, 'carbs': 10, 'fat': 2},
        ),
      );
      var meals = [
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
      ];
      final container = ProviderContainer(
        overrides: [
          dailyEntryRepositoryProvider.overrideWithValue(legacy),
          nutritionRecordsProvider.overrideWith((ref) async => meals),
        ],
      );
      addTearDown(container.dispose);

      await container.read(nutritionRecordsProvider.future);
      final aggregate = container.read(healthAggregatesProvider(date));
      expect(aggregate.dietKcal, 520);
      expect(aggregate.proteinG, 25);
      expect(aggregate.carbsG, 68);
      expect(aggregate.fatG, 14);

      // The meal writer invalidates this provider after a save or deletion.
      // The Home/Areas aggregate must respond to the same change without a
      // second write into the legacy DailyEntry store.
      meals = [];
      container.invalidate(nutritionRecordsProvider);
      await container.read(nutritionRecordsProvider.future);
      final withoutMeal = container.read(healthAggregatesProvider(date));
      expect(withoutMeal.dietKcal, 100);
      expect(withoutMeal.proteinG, 5);
      expect(legacy.listEntriesByDate(date), hasLength(1));
    },
  );
}
