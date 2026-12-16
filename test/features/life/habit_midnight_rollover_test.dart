// #576 P3: gün dönümünde HabitNotifier todayStatus/stats'ı yeniden hesaplar.
// Saat enjekte edilir (habitClockProvider); gece yarısına 300 ms kala başlanır,
// gerçek Timer kısa sürede tetiklenir.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import '../../helpers/test_box_cipher.dart';
import 'package:lifeos/features/life/data/repositories/habit_repository.dart';
import 'package:lifeos/features/life/domain/models/habit_models.dart';
import 'package:lifeos/features/life/providers/habit_provider.dart';

void main() {
  late Directory tempDir;
  late HabitRepository repo;
  late ProviderContainer container;
  // 2026-05-17 Pazar, gece yarısına 300 ms kala.
  var fakeNow = DateTime(2026, 5, 17, 23, 59, 59, 700);

  setUp(() async {
    fakeNow = DateTime(2026, 5, 17, 23, 59, 59, 700);
    tempDir = await Directory.systemTemp.createTemp('lifeos_habit_mid_');
    Hive.init(tempDir.path);
    useTestBoxCipher();
    repo = HabitRepository();
    await repo.ensureBoxOpen();
    container = ProviderContainer(
      overrides: [
        habitRepositoryProvider.overrideWithValue(repo),
        habitClockProvider.overrideWithValue(() => fakeNow),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    clearTestBoxCipher();
    await Hive.deleteFromDisk();
    await tempDir.delete(recursive: true);
  });

  Future<void> wait(int ms) => Future<void>.delayed(Duration(milliseconds: ms));

  test(
    'gece yarısı geçince todayStatus false olur, stats yeniden hesaplanır',
    () async {
      final h = await repo.addHabit(Habit(name: 'Su iç'));
      await repo.toggleHabit(h.id, fakeNow);
      container.listen(habitProvider, (_, _) {});
      await wait(100);

      var s = container.read(habitProvider);
      expect(s.todayStatus[h.id], isTrue);
      expect(s.stats[h.id]!.weekCompletions, 1);

      // Saat gece yarısını geçti (Pazartesi, yeni hafta).
      fakeNow = DateTime(2026, 5, 18, 0, 0, 0, 100);
      await wait(500);

      s = container.read(habitProvider);
      expect(s.todayStatus[h.id], isFalse);
      expect(s.stats[h.id]!.weekCompletions, 0);
    },
  );

  test('dispose sonrası timer state\'e yazmaz ve hata atmaz', () async {
    final h = await repo.addHabit(Habit(name: 'Kitap'));
    await repo.toggleHabit(h.id, fakeNow);
    final c2 = ProviderContainer(
      overrides: [
        habitRepositoryProvider.overrideWithValue(repo),
        habitClockProvider.overrideWithValue(() => fakeNow),
      ],
    );
    c2.listen(habitProvider, (_, _) {});
    await wait(100);
    c2.dispose();
    fakeNow = DateTime(2026, 5, 18, 0, 0, 0, 100);
    await wait(500); // iptal edilmemiş timer olsaydı StateError/yazma olurdu
  });
}
