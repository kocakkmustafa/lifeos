// LIFE-251: servisler kişisel meta kutusuna yalnız kendi anahtarlarını yazar.
// Pencere: servis `PersonalMetaBox.read()` ile anlık görüntüyü eşzamanlı alır,
// `write` içindeki kutu açılışı `await`lerinden sonra yazar. Başka bir yazım
// (`other`) servisten ÖNCE başlatılırsa aynı `await` adımlarıyla servisten önce
// `put` eder; anlık görüntü eskidir. Eski kod `...meta` ile bu değeri geri
// yazıyordu.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/features/life/domain/services/habit_science_service.dart';
import 'package:lifeos/features/life/domain/services/okr_service.dart';
import 'package:lifeos/features/life/domain/services/perma_service.dart';
import 'package:lifeos/features/life/domain/services/swls_service.dart';

void main() {
  late Directory tempDir;
  final testKey = List<int>.generate(32, (i) => (i * 7 + 3) % 256);
  const oldRem = [
    {'id': 'r1', 'title': 'eski'},
  ];
  const newRem = [
    {'id': 'r1', 'title': 'yeni'},
  ];

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_life251_');
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(testKey);
    await HiveService.initForTesting(
      tempDir.path,
      cipher: HiveAesCipher(testKey),
    );
    await PersonalMetaBox.write({'reminders': oldRem});
    expect(PersonalMetaBox.read()['reminders'], oldRem, reason: 'ön koşul');
  });

  tearDown(() async {
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  /// [other] servisten önce başlar; sonuçta `reminders` yeni değerde kalmalı.
  Future<void> race(Future<void> Function() serviceCall, String ownKey) async {
    final other = PersonalMetaBox.write({'reminders': newRem});
    final svc = serviceCall();
    await Future.wait([other, svc]);
    final meta = PersonalMetaBox.read();
    expect(meta['reminders'], newRem, reason: 'başka anahtar ezilmemeli');
    expect(meta[ownKey], isNotNull, reason: 'kendi anahtarı yazılmalı');
  }

  test('okr: createOKRCycle başka kişisel anahtarı ezmez', () async {
    await race(
      () => const OKRService().createOKRCycle(
        OKRCycle(
          id: 'c1',
          name: 'Q1',
          startDate: DateTime(2026, 1, 1),
          endDate: DateTime(2026, 3, 31),
        ),
      ),
      'okrCycles',
    );
    expect(
      (PersonalMetaBox.read()['okrCycles'] as Map).containsKey('c1'),
      true,
    );
  });

  test('okr: addObjective başka kişisel anahtarı ezmez', () async {
    await race(
      () => const OKRService().addObjective(
        Objective(id: 'o1', cycleId: 'c1', title: 'Hedef'),
      ),
      'okrObjectives',
    );
  });

  test('swls: saveWeeklyAssessment başka kişisel anahtarı ezmez', () async {
    await race(
      () => const SWLSService().saveWeeklyAssessment(
        SWLSAssessment(
          week: DateTime(2026, 12, 7),
          responses: const {'q1': 4, 'q2': 4, 'q3': 4, 'q4': 4, 'q5': 4},
          score: 20,
        ),
      ),
      'swlsAssessments',
    );
  });

  test('perma: saveDailyScores başka kişisel anahtarı ezmez', () async {
    await race(
      () => const PERMAService().saveDailyScores(
        PERMADailyEntry(date: DateTime(2026, 12, 7), scores: const {'p': 5}),
      ),
      'permaScores',
    );
  });

  test('habit_science: logCompletion başka kişisel anahtarı ezmez', () async {
    await race(
      () => const HabitScienceService().logCompletion('h1'),
      'habitLogs',
    );
  });

  test(
    'habit_science: createHabitStack başka kişisel anahtarı ezmez',
    () async {
      await race(
        () => const HabitScienceService().createHabitStack(
          parentHabitId: 'a',
          childHabitId: 'b',
        ),
        'habitStacks',
      );
    },
  );
}
