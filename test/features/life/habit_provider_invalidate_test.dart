// Sim turu kusuru: sohbet `invalidate(habitProvider)` çağırınca
// "HabitNotifier._repo has already been initialized" hatası (late final).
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

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_habit_inv_');
    Hive.init(tempDir.path);
    useTestBoxCipher();
    repo = HabitRepository();
    await repo.ensureBoxOpen();
    container = ProviderContainer(
      overrides: [habitRepositoryProvider.overrideWithValue(repo)],
    );
  });

  tearDown(() async {
    container.dispose();
    clearTestBoxCipher();
    await Hive.deleteFromDisk();
    await tempDir.delete(recursive: true);
  });

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 50));

  test(
    'invalidate art arda iki kez hata atmaz, yeni kayıt state\'e yansır',
    () async {
      container.listen(habitProvider, (_, _) {});
      await settle();
      expect(container.read(habitProvider).habits, isEmpty);

      await repo.addHabit(Habit(name: 'Su iç'));
      container.invalidate(habitProvider);
      container.invalidate(habitProvider);
      expect(() => container.read(habitProvider), returnsNormally);
      await settle();

      final s = container.read(habitProvider);
      expect(s.isLoading, isFalse);
      expect(s.habits.map((h) => h.name), ['Su iç']);
    },
  );

  test(
    'sohbet kartı sonrası: kayıt + invalidate Bugün/Keşfet değerinde görünür',
    () async {
      container.listen(habitProvider, (_, _) {});
      await settle();
      await repo.addHabit(Habit(name: 'Yürüyüş'));
      container.invalidate(habitProvider);
      await settle();
      expect(container.read(habitProvider).totalActive, 1);
      await repo.addHabit(Habit(name: 'Kitap'));
      container.invalidate(habitProvider);
      await settle();
      expect(container.read(habitProvider).totalActive, 2);
    },
  );

  test('yükleme sürerken invalidate + toggle hata atmaz', () async {
    final h = await repo.addHabit(Habit(name: 'Su iç'));
    container.listen(habitProvider, (_, _) {});
    container.invalidate(habitProvider);
    // Liste henüz yüklenmedi: toggle eksik kayıtta atmamalı.
    await container.read(habitProvider.notifier).toggleHabit(h.id);
    container.invalidate(habitProvider);
    await settle();
    expect(container.read(habitProvider).habits, hasLength(1));
  });

  test('container dispose sonrası biten yükleme StateError atmaz', () async {
    final c2 = ProviderContainer(
      overrides: [habitRepositoryProvider.overrideWithValue(repo)],
    );
    c2.listen(habitProvider, (_, _) {});
    final n = c2.read(habitProvider.notifier);
    final f = n.addHabit(Habit(name: 'Kitap'));
    c2.dispose();
    await expectLater(f, completes);
  });
}
