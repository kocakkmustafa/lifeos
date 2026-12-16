// YENİ-67 — seri sayısı TEK kuraldan gelir: seri motoru
// (StreakService.calculateStreak, D5; yumuşak boşluk + duraklatma) ile
// alışkanlık ekranı (HabitRepository.getStats) aynı etkinlik günleriyle aynı
// sayıyı vermeli. Kapsam: AYNI GİRDİYLE aynı kural. Yaşam ekranı kartındaki
// seri (computeOverallStreak) alışkanlık loglarını değil sağlık/eğitim/finans/
// günlük kayıtlarını ve gün durumlarını okur; o kart burada sınanmaz ve
// alışkanlık serisiyle aynı sayıyı vermesi beklenmez (ayrı ürün kararı).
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

  // Sabit saat; geriye 12 gün içinde yaz saati geçişi yok (Kasım ortası).
  final now = DateTime(2026, 11, 18, 12);
  final today = DateTime(2026, 11, 18);
  DateTime ago(int n) => DateTime(today.year, today.month, today.day - n);

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_single_rule_');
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

  /// Aynı günlerle iki hesap; ikisi de [expected] olmalı.
  Future<void> check(
    List<int> doneDaysAgo,
    int expected, {
    int? expectedLongest,
    String? pausedSince,
    List<StreakPauseRange> ranges = const [],
  }) async {
    final dashboardResult = StreakService.calculateStreak(
      activities: [
        for (final n in doneDaysAgo)
          DayActivity(dateKey: _k(ago(n)), hasActivity: true),
      ],
      dayStatuses: const {},
      currentStatus: UserStatus.active,
      now: now,
      softGap: true,
      pausedSince: pausedSince,
      pausedRanges: ranges,
    );
    final dashboard = dashboardResult.currentStreak;

    final habit = await repo.addHabit(Habit(name: 'Su', createdAt: ago(40)));
    for (final n in doneDaysAgo) {
      await repo.toggleHabit(habit.id, ago(n));
    }
    final h = (await repo.getHabits()).single;
    final stats = repo.getStats(
      h,
      isPaused: StreakPreferences(
        pausedSince: pausedSince,
        pausedRanges: ranges,
      ).pausedPredicate(now: now),
      now: now,
    );
    final screen = stats.currentStreak;

    expect(dashboard, expected, reason: 'seri motoru (calculateStreak)');
    expect(screen, expected, reason: 'alışkanlık ekranı');
    expect(screen, dashboard);
    expect(stats.longestStreak, dashboardResult.longestStreak);
    expect(stats.longestStreak, greaterThanOrEqualTo(stats.currentStreak));
    if (expectedLongest != null) {
      expect(stats.longestStreak, expectedLongest);
    }
  }

  test('(i) bugün işaretsiz, dünden 3 gün', () => check([1, 2, 3], 3));

  test('(ii) yumuşak boşluk: dün kaçmış, öncesi 3 gün, bugün işaretsiz', () {
    return check([2, 3, 4], 3);
  });

  test('(iii) yumuşak boşluk, bugün işaretli', () => check([0, 2, 3, 4], 4));

  test('(iv) iki gün kaçmış: bugün işaretsizse 0', () => check([3, 4, 5], 0));

  test('(iv) iki gün kaçmış: bugün işaretliyse 1', () {
    return check([0, 3, 4, 5], 1);
  });

  test('(v) kapalı duraklatma aralığı seriyi birleştirir', () {
    return check(
      [5, 4, 1, 0],
      4,
      ranges: [StreakPauseRange(start: _k(ago(3)), end: _k(ago(2)))],
    );
  });

  test('(vi) açık duraklatma bugünü kapsar: nötr, önceki seri sürer', () {
    // Duraklatma yoksa dün+önceki gün iki kaçan gün olup seriyi kırardı.
    return check([5, 4, 3], 3, pausedSince: _k(ago(2)));
  });

  test('(vi) açık duraklatma bugünden başlar', () {
    return check([3, 2, 1], 3, pausedSince: _k(today));
  });

  test('(vii) 7 gün içinde ikinci af seriyi kırar (yeni kaçan gün kırar)', () {
    return check([0, 1, 3, 5, 6], 2);
  });

  test('(vii) iki af arası 7 gün ya da fazlaysa ikisi de affedilir', () {
    // Kaçan günler: 1 ve 8 (7 takvim günü arayla) -> ikisi de köprülenir.
    return check([0, 2, 3, 4, 5, 6, 7, 9, 10], 9);
  });

  test('(viii) köprülenen seri sonradan kırılınca en uzun düşmez', () {
    // 3..12 (10 gün) + 13 boş (affedilir, SAYILMAZ) + 14..23 (10 gün) = 20;
    // 1-2 kaçan -> güncel 0, en uzun 20 (motor kuralı: af günü sayıya girmez).
    return check(
      [for (var n = 3; n <= 12; n++) n, for (var n = 14; n <= 23; n++) n],
      0,
      expectedLongest: 20,
    );
  });

  test('(ix) bugün duraklatılmış ve kayıtlı: bugün nötr', () {
    // Bugün nötr sayılmaz/kırmaz; 1. ve 2. gün sayılır -> 2 (motordan elle).
    return check([0, 1, 2], 2, pausedSince: _k(today), expectedLongest: 2);
  });

  test('(x) yalnız bugün kayıtlı -> 1', () {
    return check([0], 1, expectedLongest: 1);
  });
}
