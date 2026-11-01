import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/onboarding/domain/onboarding_v2_seeder.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late AppDatabase db;
  late BrainDatabase brain;
  late ProviderContainer container;
  final cipher = HiveAesCipher(List.generate(32, (i) => (i * 5 + 7) % 256));

  Future<void> open() async {
    await HiveService.initForTesting('${fixture.path}/hive', cipher: cipher);
    db = AppDatabase.forTesting(
      NativeDatabase(File('${fixture.path}/app.sqlite')),
    );
    brain = BrainDatabase(NativeDatabase(File('${fixture.path}/brain.sqlite')));
    container = ProviderContainer(
      overrides: [
        ...persistentBrainOverrides(brain),
        appDatabaseProvider.overrideWithValue(db),
      ],
    );
  }

  Future<void> close() async {
    container.dispose();
    await db.close();
    await brain.close();
    await Hive.close();
  }

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_water_storage_');
    await Directory('${fixture.path}/hive').create();
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    await open();
  });
  tearDown(() async {
    await close();
    await fixture.delete(recursive: true);
  });

  test(
    'actual provider SQL/Hive/Brain all sum once, reopen, and accept more water',
    () async {
      final now = DateTime.now();
      final day = DateTime(now.year, now.month, now.day);
      final date = day.toIso8601String().substring(0, 10);
      Future<void> readback(int expected, int count) async {
        expect(
          (await db.select(db.healthDailyLogs).get()).single.waterMl,
          expected,
        );
        await container.read(dailyEntryRepositoryProvider).ensureBoxOpen();
        final entries = container.read(healthEntriesProvider(day));
        final water = entries
            .where((e) => e.trackerType == TrackerTypes.hydrationMl)
            .toList();
        expect(water, hasLength(count));
        expect(
          water.fold<double>(0, (sum, entry) => sum + entry.value),
          expected,
        );
        expect(water.map((entry) => entry.id).toSet(), hasLength(count));
        expect(water.every((entry) => entry.source == 'onboarding_v2'), isTrue);
        final cell = await container
            .read(brainServiceProvider)
            .repo
            .cellById('water:$date');
        expect(cell?.data['value'], expected);
      }

      final seeder = container.read(onboardingV2SeederProvider);
      await Future.wait([
        seeder.logFirstWater(cups: 2),
        seeder.logFirstWater(cups: 3),
      ]);
      await readback(1250, 2);
      await close();
      await open();
      await readback(1250, 2);
      await container.read(onboardingV2SeederProvider).logFirstWater(cups: 1);
      await readback(1500, 3);
    },
  );

  test(
    'real provider SQL failure leaves actual Hive and Brain empty',
    () async {
      await db.customStatement('''
      CREATE TRIGGER deny_water BEFORE INSERT ON health_daily_logs
      BEGIN SELECT RAISE(ABORT, 'fixture'); END
    ''');
      await expectLater(
        container.read(onboardingV2SeederProvider).logFirstWater(cups: 2),
        throwsA(isA<Exception>()),
      );
      expect(await db.select(db.healthDailyLogs).get(), isEmpty);
      expect(await brain.select(brain.cells).get(), isEmpty);
      final now = DateTime.now();
      final day = DateTime(now.year, now.month, now.day);
      await container.read(dailyEntryRepositoryProvider).ensureBoxOpen();
      expect(container.read(healthEntriesProvider(day)), isEmpty);
    },
  );
}
