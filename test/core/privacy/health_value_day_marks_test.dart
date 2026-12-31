// L2-173 — a sick or injured day, the stock of supplements and the lifestyle
// numbers of a day are health values too. Invented values only.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/streak_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/today/data/repositories/lifestyle_repository.dart';
import 'package:lifeos/features/today/domain/models/lifestyle_factor_model.dart';

import '../../helpers/health_value_gate_fake.dart';

void main() {
  late Directory dir;
  final refused = throwsA(isA<HealthValueNotAllowed>());

  setUp(() async {
    final cipher = HiveAesCipher(List<int>.generate(32, (i) => i));
    dir = await Directory.systemTemp.createTemp('lifeos_day_marks_');
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting(dir.path, cipher: cipher);
  });
  tearDown(() async {
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  for (final status in [UserStatus.sick, UserStatus.injured]) {
    test('${status.name}: asked, not kept after a no, taken off without the '
        'consent', () async {
      final gate = bindFakeHealthGate();
      await StreakService.markTodayStatus(status);
      expect(gate.asked, hasLength(1));
      expect(HiveService.readStreakDayStatuses(), isEmpty);
      expect(HiveService.readCurrentUserStatus(), isNull);
      gate.yes = true;
      await StreakService.markTodayStatus(status);
      expect(HiveService.readCurrentUserStatus(), status.name);
      expect(HiveService.readStreakDayStatuses().values, [status.name]);
      gate.open = false;
      await StreakService.clearTodayStatus();
      expect(HiveService.readStreakDayStatuses(), isEmpty);
      expect(HiveService.readCurrentUserStatus(), 'active');
      expect(gate.asked, hasLength(2));
    });
  }

  test('a planned rest is no health value', () async {
    final gate = bindFakeHealthGate();
    await StreakService.markTodayStatus(UserStatus.resting);
    expect(HiveService.readCurrentUserStatus(), 'resting');
    expect(gate.asked, isEmpty);
  });

  test('lifestyle numbers of a day: asked, not kept after a no', () async {
    final gate = bindFakeHealthGate();
    final repo = LifestyleRepository();
    final factor = LifestyleFactor(date: DateTime.now(), alcoholUnits: 1);
    await expectLater(repo.save(factor), refused);
    expect(repo.getToday(), isNull);
    expect(gate.asked, hasLength(1));
    gate.yes = true;
    await repo.save(factor);
    expect(repo.getToday()?.alcoholUnits, 1);
  });

  test('the stock of supplements refuses a writer that did not ask', () async {
    await HiveService.addSupplement({'name': 'A', 'currentServings': 5});
    bindFakeHealthGate();
    await expectLater(HiveService.addSupplement({'name': 'B'}), refused);
    await expectLater(HiveService.updateSupplementStock('A', -1), refused);
    expect(HiveService.readSupplementInventory(), [
      {'name': 'A', 'currentServings': 5},
    ]);
  });
}
