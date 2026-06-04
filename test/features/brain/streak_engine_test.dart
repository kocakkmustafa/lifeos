import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/domain/streak_engine.dart';

/// Belirtilen [base] gününden [daysAgo] kadar geri bir tarih üretir.
/// Saat bileşeni kasten eklenir; motorun güne normalize ettiğini doğrular.
DateTime _day(DateTime base, int daysAgo) {
  final DateTime d = base.subtract(Duration(days: daysAgo));
  return DateTime(d.year, d.month, d.day, 13, 37); // gün-içi gürültü
}

void main() {
  // Sabit bir "bugün" — testler deterministik kalsın.
  final DateTime today = DateTime(2026, 5, 31);

  group('computeStreak', () {
    test('boş küme → 0/0/false', () {
      final StreakResult r = computeStreak(<DateTime>{}, today: today);
      expect(r.current, 0);
      expect(r.longest, 0);
      expect(r.freezeActive, isFalse);
    });

    test('bugün dahil 3 ardışık gün → current 3', () {
      final Set<DateTime> dates = {
        _day(today, 0), // bugün
        _day(today, 1),
        _day(today, 2),
      };
      final StreakResult r = computeStreak(dates, today: today);
      expect(r.current, 3);
      expect(r.longest, 3);
      expect(r.freezeActive, isFalse);
    });

    test('bugün işaretsiz ama dün işaretli → seri devam sayılır', () {
      final Set<DateTime> dates = {
        _day(today, 1), // dün
        _day(today, 2),
        _day(today, 3),
      };
      // graceDays 0 olsa bile dün biten seri "devam" kabul edilir.
      final StreakResult r = computeStreak(dates, today: today);
      expect(r.current, 3);
      expect(r.longest, 3);
      // Bugün işaretsiz ama çıpa dün → bugün–dün boşluğu köprüleniyor.
      expect(r.freezeActive, isTrue);
    });

    test('graceDays 1 ile tek-gün boşluk köprülenir → freezeActive', () {
      // Bugün ve önceki gün var; aralarında 1 günlük boşluk (dün işaretsiz).
      final Set<DateTime> dates = {
        _day(today, 0), // bugün
        _day(today, 2), // 2 gün önce (dün boş → 1 günlük boşluk)
        _day(today, 3),
      };
      final StreakResult r = computeStreak(dates, today: today, graceDays: 1);
      // bugün + 2günönce + 3günönce, dün köprülendi → 3.
      expect(r.current, 3);
      expect(r.longest, 3);
      expect(r.freezeActive, isTrue);
    });

    test('graceDays 0 ile boşluk seriyi koparır', () {
      final Set<DateTime> dates = {
        _day(today, 0), // bugün
        _day(today, 2), // dün boş → grace 0 ile köprülenmez
        _day(today, 3),
      };
      final StreakResult r = computeStreak(dates, today: today, graceDays: 0);
      expect(r.current, 1); // yalnız bugün
      expect(r.freezeActive, isFalse);
      // Geçmişteki 2 ardışık gün (2 & 3 gün önce) en uzun diziyi verir.
      expect(r.longest, 2);
    });

    test('longest geçmişteki uzun diziyi bulur (mevcut seriden bağımsız)', () {
      final Set<DateTime> dates = {
        // Mevcut seri: yalnız bugün (1).
        _day(today, 0),
        // Geçmişte 5 ardışık günlük blok (10..14 gün önce).
        _day(today, 10),
        _day(today, 11),
        _day(today, 12),
        _day(today, 13),
        _day(today, 14),
      };
      final StreakResult r = computeStreak(dates, today: today, graceDays: 0);
      expect(r.current, 1);
      expect(r.longest, 5);
      expect(r.freezeActive, isFalse);
    });

    test('aynı günün tekrarlı/saatli kayıtları tek gün sayılır', () {
      final Set<DateTime> dates = {
        DateTime(today.year, today.month, today.day, 6, 0),
        DateTime(today.year, today.month, today.day, 18, 30),
        DateTime(today.year, today.month, today.day, 23, 59),
        _day(today, 1),
      };
      final StreakResult r = computeStreak(dates, today: today);
      expect(r.current, 2); // bugün (3 kayıt → 1) + dün
      expect(r.longest, 2);
    });

    test('graceDays 2 ile iki-günlük boşluk köprülenir, üç-günlük koparır', () {
      // Köprü: bugün ↔ 3 gün önce (arada 2 boş gün) → grace 2 ile bağlı.
      // Kopuş: 3 gün önce ↔ 7 gün önce (arada 3 boş gün) → grace 2 ile bağsız.
      final Set<DateTime> dates = {
        _day(today, 0),
        _day(today, 3),
        _day(today, 7),
        _day(today, 8),
      };
      final StreakResult r = computeStreak(dates, today: today, graceDays: 2);
      expect(r.current, 2); // bugün + 3günönce
      expect(r.freezeActive, isTrue);
      // En uzun: {7,8 gün önce} bloğu 3günönce'ye köprülenir mi?
      // 3 ile 7 arası 3 boşluk > 2 → bağsız. Yani 3günönce+bugün dizisi 2,
      // 7&8 günönce dizisi 2 → longest 2.
      expect(r.longest, 2);
    });
  });
}
