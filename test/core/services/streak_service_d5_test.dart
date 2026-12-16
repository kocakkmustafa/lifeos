import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/streak_preferences.dart';
import 'package:lifeos/core/services/streak_service.dart';
import 'package:lifeos/core/utils/date_keys.dart';

// D5 (LIFE-128): varsayılan kapalı, yumuşak boşluk, duraklatma.
final _now = DateTime(2026, 12, 14, 15); // Pzt

/// [daysAgo]: bugünden kaç gün önce aktif (0 = bugün).
List<DayActivity> _active(Iterable<int> daysAgo) => [
  for (final n in daysAgo)
    DayActivity(
      dateKey: dateKeyFromDate(DateTime(2026, 12, 14 - n)),
      hasActivity: true,
    ),
];

String _key(int daysAgo) => dateKeyFromDate(DateTime(2026, 12, 14 - daysAgo));

StreakResult _calc(
  Iterable<int> active, {
  bool softGap = true,
  String? pausedSince,
  List<StreakPauseRange> ranges = const [],
}) => StreakService.calculateStreak(
  activities: _active(active),
  dayStatuses: const {},
  currentStatus: UserStatus.active,
  maxDaysBack: 60,
  now: _now,
  softGap: softGap,
  pausedSince: pausedSince,
  pausedRanges: ranges,
);

void main() {
  group('tercih varsayılanı', () {
    test('kayıtlı tercih yokken enabled=false, duraklatma yok', () async {
      SharedPreferences.setMockInitialValues({});
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final prefs = await c.read(streakPreferencesProvider.future);
      expect(prefs.enabled, isFalse);
      expect(prefs.pausedSince, isNull);
      expect(prefs.pausedRanges, isEmpty);
    });

    test('setEnabled yazar ve geri okunur', () async {
      SharedPreferences.setMockInitialValues({});
      final c = ProviderContainer();
      addTearDown(c.dispose);
      await c.read(streakPreferencesProvider.future);
      await c.read(streakPreferencesProvider.notifier).setEnabled(true);
      expect(c.read(streakPreferencesProvider).value!.enabled, isTrue);
      final raw = await SharedPreferences.getInstance();
      expect(raw.getBool(StreakPreferencesNotifier.enabledKey), isTrue);
    });

    test('duraklat sonra sürdür: kapanmış aralık dünü içerir', () async {
      SharedPreferences.setMockInitialValues({});
      final c = ProviderContainer();
      addTearDown(c.dispose);
      await c.read(streakPreferencesProvider.future);
      final n = c.read(streakPreferencesProvider.notifier);
      await n.pause(now: DateTime(2026, 12, 10));
      expect(
        c.read(streakPreferencesProvider).value!.pausedSince,
        '2026-12-10',
      );
      await n.resume(now: DateTime(2026, 12, 14));
      final p = c.read(streakPreferencesProvider).value!;
      expect(p.pausedSince, isNull);
      expect(p.pausedRanges.single.start, '2026-12-10');
      expect(p.pausedRanges.single.end, '2026-12-13');
    });

    test('sürdürme ay sınırında dünü takvim günüyle bulur', () async {
      SharedPreferences.setMockInitialValues({});
      final c = ProviderContainer();
      addTearDown(c.dispose);
      await c.read(streakPreferencesProvider.future);
      final n = c.read(streakPreferencesProvider.notifier);
      await n.pause(now: DateTime(2026, 2, 20));
      await n.resume(now: DateTime(2026, 3, 1));
      final p = c.read(streakPreferencesProvider).value!;
      expect(p.pausedRanges.single.end, '2026-02-28');
    });
  });

  group('yumuşak boşluk', () {
    test('tek kaçırma seriyi korur ve sayılmaz', () {
      // bugün, dün aktif; 2 gün önce kaçırıldı; 3,4 aktif.
      final r = _calc([0, 1, 3, 4]);
      expect(r.currentStreak, 4);
      expect(r.longestStreak, 4);
    });

    test('kapalıyken (legacy) aynı veri seriyi böler', () {
      final r = _calc([0, 1, 3, 4], softGap: false);
      expect(r.currentStreak, 2);
    });

    test('iki ardışık kaçırma seriyi kırar', () {
      final r = _calc([0, 1, 4, 5]);
      expect(r.currentStreak, 2);
      expect(r.longestStreak, 2);
    });

    test('aynı 7 günlük pencerede ikinci affedilen kaçırma kırar', () {
      // 0,1 aktif; 2 kaçırma; 3,4 aktif; 5 kaçırma (2 ile 3 gün arayla);
      // 6,7 aktif. Ikinci kaçırma (2) kırar -> güncel seri yalnız 0,1 = 2;
      // ilk affedilen kaçırmadan sonraki 6,7 + 3,4 dizisi en uzun = 4.
      final r = _calc([0, 1, 3, 4, 6, 7]);
      expect(r.currentStreak, 2);
      expect(r.longestStreak, 4);
    });

    test('7 gün sonraki ikinci kaçırma yeniden affedilir', () {
      // kaçırmalar 2 ve 9 gün önce (7 gün fark).
      final r = _calc([0, 1, 3, 4, 5, 6, 7, 8, 10, 11]);
      expect(r.currentStreak, 10);
    });

    test('bugün henüz yapılmadıysa kırmaz (bekleyen gün)', () {
      final r = _calc([1, 2, 3]);
      expect(r.currentStreak, 3);
    });
  });

  group('duraklatma', () {
    test('duraklatılan günler kırmaz ve sayılmaz', () {
      // 3 gün önce duraklatıldı (3,2,1,0 nötr); 4,5,6 aktif.
      final r = _calc([4, 5, 6], pausedSince: _key(3));
      expect(r.currentStreak, 3);
      expect(
        r.recentDays.where((d) => d.type == StreakDayType.paused).length,
        4,
      );
    });

    test('duraklatılan gündeki etkinlik de sayılmaz (nötr)', () {
      // 0..3 duraklatıldı ama 0 ve 2'de etkinlik var; 4,5,6 aktif.
      final r = _calc([0, 2, 4, 5, 6], pausedSince: _key(3));
      expect(r.currentStreak, 3);
      expect(r.longestStreak, 3);
    });

    test('duraklatılan gündeki dinlenme beyanı da sayılmaz', () {
      final r = StreakService.calculateStreak(
        activities: _active([4, 5]),
        dayStatuses: {_key(1): UserStatus.resting},
        currentStatus: UserStatus.active,
        maxDaysBack: 60,
        now: _now,
        softGap: true,
        pausedSince: _key(2),
      );
      expect(r.currentStreak, 2);
    });

    test('duraklatma yokken aynı veri kırılır', () {
      final r = _calc([4, 5, 6], softGap: false);
      expect(r.currentStreak, 0);
    });

    test('sürdürünce duraklatma öncesi seri devam eder', () {
      // 5..3 duraklatıldı (kapanmış aralık); 6,7 aktif; sürdürdükten sonra
      // dün ve bugün aktif.
      final r = _calc(
        [0, 1, 6, 7],
        ranges: [StreakPauseRange(start: _key(5), end: _key(2))],
      );
      expect(r.currentStreak, 4);
    });

    test('aralık dışındaki kaçırma yine kırar', () {
      final r = _calc(
        [0, 1, 7, 8],
        ranges: [StreakPauseRange(start: _key(5), end: _key(3))],
        softGap: false,
      );
      // 2 ve 6 kaçırma (aralık dışı): legacy kırar.
      expect(r.currentStreak, 2);
    });
  });
}
