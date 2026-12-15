// LIFE-128 (Codex P2) — "Serileri duraklat" rutin serisine de uygulanır:
// duraklatılmış gün NÖTR (ne kırar ne sayılır), programlı-gün ekseninden
// çıkar; varsayılan (isPaused yok) davranış eskisiyle aynıdır.
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/services/streak_preferences.dart';
import 'package:lifeos/core/services/streak_service.dart';
import 'package:lifeos/domain/compute/routine_compute_service.dart';

String _k(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

void main() {
  const svc = RoutineComputeService();
  final today = DateTime(2026, 7, 18);
  DateTime ago(int n) => DateTime(today.year, today.month, today.day - n);

  List<Map<String, dynamic>> logs(List<int> daysAgo) => [
    for (final n in daysAgo) {'date': _k(ago(n)), 'completed': true},
  ];

  // 3. ve 2. gün önce duraklatılmış (kapalı aralık).
  final prefs = StreakPreferences(
    pausedRanges: [StreakPauseRange(start: _k(ago(3)), end: _k(ago(2)))],
  );
  final isPaused = prefs.pausedPredicate(now: today);

  int current(List<int> days, {bool paused = false, String type = 'strict'}) =>
      svc.getCurrentStreak(
        logs: logs(days),
        streakType: type,
        frequencyType: 'daily',
        specificDaysJson: '[]',
        today: today,
        isPaused: paused ? isPaused : null,
      );

  test('duraklatma YOK: iki kaçırılan gün seriyi kırar (1)', () {
    expect(current([5, 4, 1]), 1);
  });

  test('duraklatma VAR: aynı veri seriyi korur (3)', () {
    expect(current([5, 4, 1], paused: true), 3);
  });

  test('duraklatılmış günün tamamlaması sayılmaz', () {
    // 3. gün önce tamamlanmış ama duraklatılmış: seri yine 3.
    expect(current([5, 4, 3, 1], paused: true), 3);
  });

  test('longest da duraklatmayı uygular', () {
    int longest({required bool paused}) => svc.getLongestStreak(
      logs: logs([5, 4, 1]),
      streakType: 'strict',
      frequencyType: 'daily',
      specificDaysJson: '[]',
      today: today,
      isPaused: paused ? isPaused : null,
    );
    expect(longest(paused: false), 2);
    expect(longest(paused: true), 3);
  });

  test('flexible tip de duraklatmayı uygular', () {
    expect(current([5, 4, 1], type: 'flexible'), 1);
    expect(current([5, 4, 1], paused: true, type: 'flexible'), 3);
  });

  group('açık duraklatma (pausedSince, bugün dahil)', () {
    int open(
      List<int> days, {
      required int pausedDaysAgo,
      required String type,
      bool paused = true,
    }) {
      final p = StreakPreferences(pausedSince: _k(ago(pausedDaysAgo)));
      return svc.getCurrentStreak(
        logs: logs(days),
        streakType: type,
        frequencyType: 'daily',
        specificDaysJson: '[]',
        today: today,
        isPaused: paused ? p.pausedPredicate(now: today) : null,
      );
    }

    test('strict: duraklatmadan ÖNCE kaçırılan gün affedilmez', () {
      // 2 gün önce tamam, dün kaçırıldı, duraklatma bugün başladı.
      expect(open([2, 3], pausedDaysAgo: 0, type: 'strict', paused: false), 0);
      expect(open([2, 3], pausedDaysAgo: 0, type: 'strict'), 0);
    });

    test('flexible: duraklatmadan önceki kaçırma duraklatmasızla aynı', () {
      final plain = open(
        [2, 3],
        pausedDaysAgo: 0,
        type: 'flexible',
        paused: false,
      );
      expect(open([2, 3], pausedDaysAgo: 0, type: 'flexible'), plain);
    });

    test('bugün+dün duraklatılmış: seri öncesinden devam eder', () {
      expect(open([2, 3], pausedDaysAgo: 1, type: 'strict'), 2);
      expect(open([2, 3], pausedDaysAgo: 1, type: 'strict', paused: false), 0);
    });
  });

  test('isPaused verilmezse davranış eskisiyle aynı', () {
    final a = svc.computeRoutineStreak(
      logs: logs([0, 1, 2, 5]),
      streakType: 'strict',
      frequencyType: 'daily',
      specificDaysJson: '[]',
      today: today,
    );
    final b = svc.computeRoutineStreak(
      logs: logs([0, 1, 2, 5]),
      streakType: 'strict',
      frequencyType: 'daily',
      specificDaysJson: '[]',
      today: today,
      isPaused: (_) => false,
    );
    expect(a.current, b.current);
    expect(a.longest, b.longest);
    expect(a.current, 3);
  });
}
