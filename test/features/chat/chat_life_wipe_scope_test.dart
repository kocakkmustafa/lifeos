// LIFE-UI-08c / DEL-02 — sohbetin yazdığı yeni veriler (ilaç planı, alışkanlık)
// hesap silme kapsamında: kutu adları doğrulanır, silme sonrası dosya kalmaz.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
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
}
