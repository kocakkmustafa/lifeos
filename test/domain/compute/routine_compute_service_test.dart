// v2 L2.1 — rutin streak DOĞRULUK testleri.
//
// Eski hesap log-satırı üzerinde yürüdüğü için boş günleri göremiyordu:
// `flexible` toplam-tamamlama sayacıydı, `strict` boşlukta kırılmıyordu.
// Bu testler yeni programlı-gün-ekseni + grace-motoru davranışını kilitler
// ve eski hatayı regresyon olarak sabitler.
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/compute/routine_compute_service.dart';

Map<String, dynamic> _log(DateTime d, {bool completed = true}) => {
      'date':
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}',
      'completed': completed,
    };

void main() {
  const svc = RoutineComputeService();
  final today = DateTime(2026, 7, 18); // Cumartesi

  List<Map<String, dynamic>> logsFor(List<int> daysAgo) =>
      [for (final n in daysAgo) _log(today.subtract(Duration(days: n)))];

  group('strict (daily)', () {
    test('kesintisiz günler sayılır', () {
      final s = svc.getCurrentStreak(
        logs: logsFor([0, 1, 2]),
        streakType: 'strict',
        frequencyType: 'daily',
        specificDaysJson: '[]',
        today: today,
      );
      expect(s, 3);
    });

    test('REGRESYON: dağınık 10 tamamlama 10-gün seri DEĞİLDİR', () {
      // Eski hata: log satırı olmayan günler görünmediği için bu 10 olurdu.
      final s = svc.getCurrentStreak(
        logs: logsFor([0, 3, 6, 9, 12, 15, 18, 21, 24, 27]),
        streakType: 'strict',
        frequencyType: 'daily',
        specificDaysJson: '[]',
        today: today,
      );
      expect(s, 1); // yalnız bugün; dünkü boşluk seriyi kırar
    });

    test('boşluk seriyi kırar', () {
      final s = svc.getCurrentStreak(
        logs: logsFor([0, 1, 3, 4]),
        streakType: 'strict',
        frequencyType: 'daily',
        specificDaysJson: '[]',
        today: today,
      );
      expect(s, 2); // 2 gün önceki boşlukta durur
    });

    test('bugün bekliyorsa dünkü seri kırılmaz', () {
      final s = svc.getCurrentStreak(
        logs: logsFor([1, 2, 3]),
        streakType: 'strict',
        frequencyType: 'daily',
        specificDaysJson: '[]',
        today: today,
      );
      expect(s, 3);
    });
  });

  group('flexible (daily) — tek-gün köprü', () {
    test('tek kaçırılan gün köprülenir ve freezeActive işaretlenir', () {
      final r = svc.computeRoutineStreak(
        logs: logsFor([0, 2, 3]), // dün boş
        streakType: 'flexible',
        frequencyType: 'daily',
        specificDaysJson: '[]',
        today: today,
      );
      expect(r.current, 3); // işaretli günler sayılır, köprü günü sayılmaz
      expect(r.freezeActive, isTrue);
    });

    test('iki günlük boşluk flexible seriyi de kırar', () {
      final s = svc.getCurrentStreak(
        logs: logsFor([0, 3, 4]),
        streakType: 'flexible',
        frequencyType: 'daily',
        specificDaysJson: '[]',
        today: today,
      );
      expect(s, 1);
    });
  });

  group('weekly_specific_days — program ekseni', () {
    // Pzt(1)/Çar(3)/Cum(5) programı; today = Cumartesi 2026-07-18.
    const days = '[1,3,5]';
    final fri = DateTime(2026, 7, 17);
    final wed = DateTime(2026, 7, 15);
    final mon = DateTime(2026, 7, 13);
    final prevFri = DateTime(2026, 7, 10);

    test('program-dışı günler boşluk SAYILMAZ', () {
      final s = svc.getCurrentStreak(
        logs: [_log(fri), _log(wed), _log(mon)],
        streakType: 'strict',
        frequencyType: 'weekly_specific_days',
        specificDaysJson: days,
        today: today,
      );
      expect(s, 3); // Salı/Perşembe boşlukları eksen dışı
    });

    test('kaçırılan PROGRAMLI gün strict seriyi kırar', () {
      final s = svc.getCurrentStreak(
        logs: [_log(fri), _log(mon), _log(prevFri)], // Çarşamba kaçmış
        streakType: 'strict',
        frequencyType: 'weekly_specific_days',
        specificDaysJson: days,
        today: today,
      );
      expect(s, 1); // yalnız Cuma
    });

    test('flexible kaçırılan tek programlı günü köprüler', () {
      final s = svc.getCurrentStreak(
        logs: [_log(fri), _log(mon), _log(prevFri)],
        streakType: 'flexible',
        frequencyType: 'weekly_specific_days',
        specificDaysJson: days,
        today: today,
      );
      expect(s, 3); // Cuma + (Çarşamba köprü) + Pzt + önceki Cuma
    });

    test('program-dışı güne denk tamamlama seriyi uzatmaz ama bozmaz', () {
      final sat = DateTime(2026, 7, 11); // Cumartesi — programda yok
      final s = svc.getCurrentStreak(
        logs: [_log(fri), _log(wed), _log(mon), _log(sat)],
        streakType: 'strict',
        frequencyType: 'weekly_specific_days',
        specificDaysJson: days,
        today: today,
      );
      expect(s, 3);
    });
  });

  test('longest, grace kuralıyla tüm geçmişte en uzun diziyi bulur', () {
    final l = svc.getLongestStreak(
      logs: logsFor([0, 1, 10, 11, 12, 13]),
      streakType: 'strict',
      frequencyType: 'daily',
      specificDaysJson: '[]',
      today: today,
    );
    expect(l, 4);
  });

  test('boş log → 0', () {
    final s = svc.getCurrentStreak(
      logs: const [],
      streakType: 'strict',
      frequencyType: 'daily',
      specificDaysJson: '[]',
      today: today,
    );
    expect(s, 0);
  });
}
