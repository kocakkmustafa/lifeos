// v2 esnek/af mekanizmalı hedefler (araştırma turu 2026-07-29).
//
// Kullanıcı araştırmasının EN SIK bırakma nedeni: hayat araya giriyor, bir
// gün kaçıyor, streak sıfırlanıyor, utanç → takibi tamamen bırakma.
// `HabitFrequency.flexible` hedefi güne değil HAFTAYA bağlar: "haftada X gün
// yeterli". Bu testler o vaadin davranışını kilitler — özellikle AF kısmını:
// gün kaçırmak seriyi BOZMAMALI.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import '../../helpers/test_box_cipher.dart';

import 'package:lifeos/features/life/data/repositories/habit_repository.dart';
import 'package:lifeos/features/life/domain/models/habit_models.dart';

void main() {
  late Directory tempDir;
  late HabitRepository repo;

  // Sabit bir "bugün" yerine gerçek haftaya göre kurgulanır: hesap
  // Pazartesi-başlangıçlı haftayı kendi türetiyor, test de aynı takvim
  // aritmetiğini kullanmalı (DST dersi: Duration yerine DateTime(y,m,d±n)).
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final weekStart = DateTime(
    today.year,
    today.month,
    today.day - (today.weekday - 1),
  );
  DateTime dayOfWeek(int index) =>
      DateTime(weekStart.year, weekStart.month, weekStart.day + index);
  DateTime weeksAgo(int n, int index) => DateTime(
    weekStart.year,
    weekStart.month,
    weekStart.day - (7 * n) + index,
  );

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_flex_');
    Hive.init(tempDir.path);
    useTestBoxCipher();
    repo = HabitRepository();
    await repo.ensureBoxOpen();
  });

  tearDown(() async {
    clearTestBoxCipher();
    await Hive.deleteFromDisk();
    await tempDir.delete(recursive: true);
  });

  Future<Habit> addFlexible({int target = 3, int createdWeeksAgo = 8}) async {
    final habit = Habit(
      name: 'Yürüyüş',
      frequency: HabitFrequency.flexible,
      weeklyTarget: target,
      createdAt: weeksAgo(createdWeeksAgo, 0),
    );
    return repo.addHabit(habit);
  }

  test('haftalık hedef modelde kalıcı — JSON roundtrip', () async {
    await addFlexible(target: 5);
    final loaded = (await repo.getHabits()).single;
    expect(loaded.frequency, HabitFrequency.flexible);
    expect(loaded.weeklyTarget, 5);
  });

  test('eski kayıtta weeklyTarget yoksa varsayılana düşer (geriye uyum)', () {
    final legacy = Habit.fromJson({
      'id': 'x',
      'name': 'Eski alışkanlık',
      'frequency': 'daily',
      'targetCount': 1,
      'isActive': true,
      'createdAt': DateTime(2026, 1, 1).toIso8601String(),
    });
    expect(legacy.weeklyTarget, 4);
    expect(legacy.frequency, HabitFrequency.daily);
  });

  test('bu haftanın tamamlamaları sayılır; aynı gün iki kez = 1 gün', () async {
    final habit = await addFlexible(target: 3);
    await repo.toggleHabit(habit.id, dayOfWeek(0));
    await repo.toggleHabit(habit.id, dayOfWeek(1));
    // Aynı güne ikinci kez dokunmak toggle'dır (siler) — üçüncüsü geri ekler.
    await repo.toggleHabit(habit.id, dayOfWeek(1));
    await repo.toggleHabit(habit.id, dayOfWeek(1));

    final stats = repo.getStats((await repo.getHabits()).single);
    expect(stats.weekCompletions, 2, reason: 'iki AYRI gün işaretlendi');
  });

  test('AF MEKANİZMASI: hafta içinde gün kaçırmak seriyi BOZMAZ', () async {
    // Hedef: haftada 3. Geçen üç haftanın her birinde 3'er gün — ama
    // ARDIŞIK DEĞİL (arada boş günler var). Katı günlük streak bunu
    // sıfırlardı; esnek hedef saymaya devam etmeli.
    final habit = await addFlexible(target: 3);
    for (final w in [1, 2, 3]) {
      await repo.toggleHabit(habit.id, weeksAgo(w, 0)); // Pazartesi
      await repo.toggleHabit(habit.id, weeksAgo(w, 3)); // Perşembe
      await repo.toggleHabit(habit.id, weeksAgo(w, 6)); // Pazar
    }
    // Bu hafta da hedef tutuldu.
    await repo.toggleHabit(habit.id, dayOfWeek(0));
    await repo.toggleHabit(habit.id, dayOfWeek(2));
    await repo.toggleHabit(habit.id, dayOfWeek(4));

    final stats = repo.getStats((await repo.getHabits()).single);
    expect(
      stats.weeklyStreak,
      4,
      reason: 'bu hafta + kesintisiz hedef tutan 3 hafta',
    );
    expect(
      stats.currentStreak,
      lessThan(4),
      reason:
          'günlük seri kırık olsa BİLE haftalık seri sağlam kalmalı '
          '— af mekanizmasının tam noktası bu',
    );
  });

  test('hedefi TUTMAYAN kapanmış hafta seriyi keser', () async {
    final habit = await addFlexible(target: 3);
    // 3 hafta önce: hedef tuttu. 2 hafta önce: yalnız 1 gün (TUTMADI).
    for (final i in [0, 2, 4]) {
      await repo.toggleHabit(habit.id, weeksAgo(3, i));
    }
    await repo.toggleHabit(habit.id, weeksAgo(2, 1));
    for (final i in [0, 2, 4]) {
      await repo.toggleHabit(habit.id, weeksAgo(1, i));
    }
    for (final i in [0, 2, 4]) {
      await repo.toggleHabit(habit.id, dayOfWeek(i));
    }

    final stats = repo.getStats((await repo.getHabits()).single);
    expect(
      stats.weeklyStreak,
      2,
      reason: 'bu hafta + geçen hafta; ondan öncesi hedefi tutmadı',
    );
  });

  test(
    'SÜREN hafta hedefi tutturmamışsa seri BOZULMAZ (henüz bitmedi)',
    () async {
      final habit = await addFlexible(target: 5);
      // Geçen iki hafta hedef tuttu.
      for (final w in [1, 2]) {
        for (final i in [0, 1, 2, 3, 4]) {
          await repo.toggleHabit(habit.id, weeksAgo(w, i));
        }
      }
      // Bu hafta henüz 1 gün — hafta SÜRÜYOR, ceza olmamalı.
      await repo.toggleHabit(habit.id, dayOfWeek(0));

      final stats = repo.getStats((await repo.getHabits()).single);
      expect(
        stats.weeklyStreak,
        2,
        reason:
            'süren hafta seriyi ne uzatır ne KESER — kullanıcı hafta '
            'ortasında cezalandırılmaz',
      );
      expect(stats.weekCompletions, 1);
    },
  );

  test('esnek OLMAYAN alışkanlıkta haftalık seri hesaplanmaz', () async {
    final habit = await repo.addHabit(
      Habit(
        name: 'Günlük',
        frequency: HabitFrequency.daily,
        createdAt: weeksAgo(4, 0),
      ),
    );
    await repo.toggleHabit(habit.id, dayOfWeek(0));
    final stats = repo.getStats((await repo.getHabits()).single);
    expect(
      stats.weeklyStreak,
      0,
      reason: 'haftalık seri yalnız flexible frekansta anlamlı',
    );
  });
}
