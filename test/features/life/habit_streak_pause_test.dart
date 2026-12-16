// LIFE-128 (Codex P2) — "Serileri duraklat" alışkanlık serisine de uygulanır.
// Günlük: duraklatılmış gün atlanır (kırmaz, sayılmaz). Esnek (haftalık):
// içinde duraklatılmış gün olan hafta NÖTR.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import '../../helpers/test_box_cipher.dart';

import 'package:lifeos/core/services/streak_preferences.dart';
import 'package:lifeos/core/services/streak_service.dart';
import 'package:lifeos/features/life/data/repositories/habit_repository.dart';
import 'package:lifeos/features/life/domain/models/habit_models.dart';

String _k(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

void main() {
  late Directory tempDir;
  late HabitRepository repo;

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  DateTime ago(int n) => DateTime(today.year, today.month, today.day - n);
  final weekStart = DateTime(
    today.year,
    today.month,
    today.day - (today.weekday - 1),
  );
  DateTime weeksAgo(int n, int index) => DateTime(
    weekStart.year,
    weekStart.month,
    weekStart.day - (7 * n) + index,
  );

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_habit_pause_');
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

  bool Function(DateTime) pausedRange(DateTime start, DateTime end) =>
      StreakPreferences(
        pausedRanges: [StreakPauseRange(start: _k(start), end: _k(end))],
      ).pausedPredicate(now: today);

  test('günlük: duraklatma YOK iki boş gün kırar, VAR korur', () async {
    final habit = await repo.addHabit(Habit(name: 'Su', createdAt: ago(20)));
    for (final n in [5, 4, 1, 0]) {
      await repo.toggleHabit(habit.id, ago(n));
    }
    final h = (await repo.getHabits()).single;

    final plain = repo.getStats(h, now: today);
    expect(plain.currentStreak, 2);
    expect(plain.longestStreak, 2);

    final paused = repo.getStats(
      h,
      isPaused: pausedRange(ago(3), ago(2)),
      now: today,
    );
    expect(paused.currentStreak, 4);
    expect(paused.longestStreak, 4);
  });

  test(
    'açık duraklatma (bugün dahil): bugün işaretsiz olsa da seri sürer',
    () async {
      final habit = await repo.addHabit(Habit(name: 'Su', createdAt: ago(20)));
      // YENİ-64 sonrası: bugün tek başına kırmaz; dünü de boş bırakıp
      // duraklatmanın gerçekten fark yarattığı veri kullanılır.
      for (final n in [3, 4]) {
        await repo.toggleHabit(habit.id, ago(n));
      }
      final h = (await repo.getHabits()).single;
      expect(repo.getStats(h, now: today).currentStreak, 0);
      final open = StreakPreferences(
        pausedSince: _k(ago(2)),
      ).pausedPredicate(now: today);
      expect(repo.getStats(h, isPaused: open, now: today).currentStreak, 2);
    },
  );

  group('YENİ-64: bugün işaretsizken dünkü seri korunur', () {
    Future<Habit> seed(List<int> days) async {
      final habit = await repo.addHabit(Habit(name: 'Su', createdAt: ago(20)));
      for (final n in days) {
        await repo.toggleHabit(habit.id, ago(n));
      }
      return (await repo.getHabits()).single;
    }

    test('bugün işaretsiz, dün + önceki gün işaretli → 2', () async {
      final h = await seed([1, 2]);
      expect(repo.getStats(h, now: today).currentStreak, 2);
    });

    test('bugün de işaretli → 3', () async {
      final h = await seed([0, 1, 2]);
      expect(repo.getStats(h, now: today).currentStreak, 3);
    });

    test(
      'bugün ve dün işaretsiz, önceki gün işaretli → 1 (yumuşak boşluk)',
      () async {
        // YENİ-67: ana ekranla aynı D5 kuralı; tek kaçan gün affedilir.
        final h = await seed([2]);
        expect(repo.getStats(h, now: today).currentStreak, 1);
      },
    );
  });

  test('günlük: duraklatılmış günün logu sayılmaz', () async {
    final habit = await repo.addHabit(Habit(name: 'Su', createdAt: ago(20)));
    for (final n in [5, 4, 3, 1, 0]) {
      await repo.toggleHabit(habit.id, ago(n));
    }
    final h = (await repo.getHabits()).single;
    final paused = repo.getStats(
      h,
      isPaused: pausedRange(ago(3), ago(2)),
      now: today,
    );
    expect(paused.currentStreak, 4, reason: '3. gün logu duraklatılmış');
    expect(paused.longestStreak, 4);
  });

  test('esnek: duraklatılmış hafta nötr — haftalık seri kopmaz', () async {
    final habit = await repo.addHabit(
      Habit(
        name: 'Yürüyüş',
        frequency: HabitFrequency.flexible,
        weeklyTarget: 2,
        createdAt: weeksAgo(8, 0),
      ),
    );
    // Bu hafta, 1. ve 3. hafta önce hedef tutuldu; 2. hafta önce boş.
    for (final (w, i) in [(0, 0), (0, 1), (1, 0), (1, 1), (3, 0), (3, 1)]) {
      await repo.toggleHabit(habit.id, weeksAgo(w, i));
    }
    final h = (await repo.getHabits()).single;

    expect(
      repo.getStats(h, now: today).weeklyStreak,
      2,
      reason: '2. hafta kırar',
    );

    final pausedWeek = pausedRange(weeksAgo(2, 3), weeksAgo(2, 3));
    expect(
      repo.getStats(h, isPaused: pausedWeek, now: today).weeklyStreak,
      3,
      reason: '2. hafta nötr: bu + 1. + 3. hafta',
    );
  });
}
