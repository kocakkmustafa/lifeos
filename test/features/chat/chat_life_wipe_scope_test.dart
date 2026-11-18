// LIFE-UI-08c / DEL-02 — sohbetin yazdığı yeni veriler (ilaç planı, alışkanlık)
// hesap silme kapsamında: kutu adları doğrulanır, silme sonrası dosya kalmaz.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/gratitude_journal_store.dart';
import 'package:lifeos/features/life/data/repositories/quarterly_plan_repository.dart';
import 'package:lifeos/features/life/domain/models/quarterly_plan_models.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/health/data/models/med_management_model.dart';
import 'package:lifeos/features/health/data/repositories/meds_management_repository.dart';
import 'package:lifeos/features/life/data/repositories/habit_repository.dart';
import 'package:lifeos/features/life/domain/models/habit_models.dart';

void main() {
  late Directory support;
  final cipher = HiveAesCipher(List.generate(32, (i) => (i * 13 + 5) % 256));

  setUp(() async {
    support = await Directory.systemTemp.createTemp('lifeos_08c_wipe_');
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting(support.path, cipher: cipher);
  });
  tearDown(() async {
    await Hive.close();
    EncryptedBoxOpener.debugCipherProvider = null;
    await support.delete(recursive: true);
  });

  test(
    'kutu adları sabit; yazılan ilaç/alışkanlık silmeden sonra yok',
    () async {
      expect(HabitRepository.habitsBoxName, 'life_habits');
      expect(HabitRepository.logsBoxName, 'life_habit_logs');

      final habits = HabitRepository();
      await habits.ensureBoxOpen();
      await habits.addHabit(Habit(id: 'h1', name: 'Yürüyüş'));
      await habits.toggleHabit('h1', DateTime.now());
      final now = DateTime.now();
      await MedsManagementRepository().saveAll([
        MedManagementModel(
          id: 'm1',
          name: 'metformin',
          type: 'med',
          dose: '500 mg',
          createdAt: now,
          updatedAt: now,
        ),
      ]);
      expect(MedsManagementRepository().load(), hasLength(1));
      await Hive.box<Map>('life_habits').flush();
      await Hive.box<Map>('life_habit_logs').flush();

      String names() => support
          .listSync()
          .map((f) => f.uri.pathSegments.last)
          .where(
            (n) => n.contains('life_habit') || n.contains('health_v2_cache'),
          )
          .join(',');
      expect(names(), contains('life_habits'));
      expect(names(), contains('life_habit_logs'));
      expect(names(), contains('health_v2_cache'));

      await HiveService.wipeAllDeviceBoxes(supportDir: support);

      expect(names(), isEmpty);
    },
  );

  test('LIFE-UI-08c2: çeyrek planı kutusu silme kapsamında', () async {
    expect(QuarterlyPlanRepository.boxName, 'quarterly_plans');
    final repo = QuarterlyPlanRepository();
    await repo.ensureBoxOpen();
    final now = DateTime.now();
    await repo.savePlan(
      QuarterlyPlan(
        id: 'p1',
        title: '2026 Q4',
        startDate: now,
        endDate: now.add(const Duration(days: 30)),
        goals: [
          QuarterlyGoal(
            id: 'g1',
            title: 'kitap',
            module: 'life',
            targetValue: 12,
          ),
        ],
      ),
    );
    await Hive.box<Map>('quarterly_plans').flush();
    String names() => support
        .listSync()
        .map((f) => f.uri.pathSegments.last)
        .where((n) => n.contains('quarterly_plans'))
        .join(',');
    expect(names(), contains('quarterly_plans'));
    await HiveService.wipeAllDeviceBoxes(supportDir: support);
    expect(names(), isEmpty);
  });

  test('LIFE-UI-08c2: şükran günlüğü deleteAll kapsamında', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    const channel = MethodChannel(
      'plugins.it_nomads.com/flutter_secure_storage',
    );
    final secure = <String, String>{};
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          final a = (call.arguments as Map?) ?? const {};
          switch (call.method) {
            case 'write':
              secure[a['key'] as String] = a['value'] as String;
              return null;
            case 'read':
              return secure[a['key']];
            case 'readAll':
              return Map.of(secure);
            case 'delete':
              secure.remove(a['key']);
              return null;
            case 'containsKey':
              return secure.containsKey(a['key']);
            default:
              return null;
          }
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );
    SharedPreferences.setMockInitialValues({});
    const store = GratitudeJournalStore();
    await store.writeDay('2026-11-18', ['ailem', '', '']);
    expect(secure.keys.where((k) => k.startsWith('gratitude_')), isNotEmpty);
    await BackupLifecycle.wipe(() => store.deleteAll());
    expect(secure.keys.where((k) => k.startsWith('gratitude_')), isEmpty);
    expect(await store.readDay('2026-11-18'), ['', '', '']);
  });
}
