// LOOP 7 WP1 (L7.1) — bloodwork trend motoru (saf) sözleşmesi.
// KESİNLİKLE non-diagnostic: consultFlag hiçbir hastalık/tanı adı üretmez.
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/compute/bloodwork_trend.dart';

Map<String, dynamic> _entry(
  String markerId,
  double value,
  DateTime date, {
  DateTime? savedAt,
}) => {
  'markerId': markerId,
  'value': value,
  'date': date.toIso8601String(),
  if (savedAt != null) 'savedAt': savedAt.toIso8601String(),
};

void main() {
  group('markerSeries', () {
    test('karışık sırayla verilen kayıtlar tarihe göre ARTAN sıralanır', () {
      final rows = [
        _entry('glucose', 95, DateTime(2026, 6, 1)),
        _entry('glucose', 90, DateTime(2026, 3, 1)),
        _entry('glucose', 100, DateTime(2026, 5, 1)),
      ];
      final series = markerSeries(rows, markerId: 'glucose');
      expect(series.map((p) => p.date.month).toList(), [3, 5, 6]);
      expect(series.map((p) => p.value).toList(), [90, 100, 95]);
    });

    test('aynı gün + savedAt farklı → en yeni savedAt kazanır', () {
      final day = DateTime(2026, 6, 1);
      final rows = [
        _entry('glucose', 90, day, savedAt: DateTime(2026, 6, 1, 8)),
        _entry('glucose', 105, day, savedAt: DateTime(2026, 6, 1, 20)),
      ];
      final series = markerSeries(rows, markerId: 'glucose');
      expect(series.length, 1);
      expect(series.single.value, 105);
    });

    test('aynı gün + savedAt yok → listede SONRA gelen kazanır', () {
      final day = DateTime(2026, 6, 1);
      final rows = [_entry('glucose', 90, day), _entry('glucose', 105, day)];
      final series = markerSeries(rows, markerId: 'glucose');
      expect(series.length, 1);
      expect(series.single.value, 105);
    });

    test('farklı markerId karışık → yalnız hedef markerId süzülür', () {
      final rows = [
        _entry('glucose', 95, DateTime(2026, 1, 1)),
        _entry('hba1c', 5.4, DateTime(2026, 1, 2)),
        _entry('glucose', 100, DateTime(2026, 1, 3)),
      ];
      final series = markerSeries(rows, markerId: 'glucose');
      expect(series.length, 2);
      expect(series.every((p) => p.value == 95 || p.value == 100), isTrue);
    });

    test('eksik/geçersiz alanlar sessizce atlanır (uydurma veri YOK)', () {
      final rows = [
        {
          'markerId': 'glucose',
          'value': 'not-a-number',
          'date': DateTime(2026, 1, 1).toIso8601String(),
        },
        {'markerId': 'glucose', 'value': 95, 'date': 'not-a-date'},
        {'value': 95, 'date': DateTime(2026, 1, 1).toIso8601String()},
        _entry('glucose', 95, DateTime(2026, 1, 1)),
      ];
      final series = markerSeries(rows, markerId: 'glucose');
      expect(series.length, 1);
      expect(series.single.value, 95);
    });
  });

  group('consultFlag', () {
    test('boş seri → none', () {
      expect(
        consultFlag(series: const [], refLow: 70, refHigh: 100),
        ConsultFlag.none,
      );
    });

    test('refLow null → none', () {
      final series = [MarkerPoint(date: DateTime(2026, 1, 1), value: 200)];
      expect(
        consultFlag(series: series, refLow: null, refHigh: 100),
        ConsultFlag.none,
      );
    });

    test('refHigh null → none', () {
      final series = [MarkerPoint(date: DateTime(2026, 1, 1), value: 200)];
      expect(
        consultFlag(series: series, refLow: 70, refHigh: null),
        ConsultFlag.none,
      );
    });

    test('sağlıklı (referans içinde) tek nokta → none', () {
      final series = [MarkerPoint(date: DateTime(2026, 1, 1), value: 85)];
      expect(
        consultFlag(series: series, refLow: 70, refHigh: 100),
        ConsultFlag.none,
      );
    });

    test('tek testte üst sınırın dışında ama %50 eşiğinin ALTINDA → none', () {
      // refLow=70, refHigh=100 → genişlik=30, %50=15 → eşik değer 115.
      // 110, üst sınırdan yalnız 10 uzakta (< 15) → none.
      final series = [MarkerPoint(date: DateTime(2026, 1, 1), value: 110)];
      expect(
        consultFlag(series: series, refLow: 70, refHigh: 100),
        ConsultFlag.none,
      );
    });

    test('tek testte %50 sınırında (dahil) → severeOutOfRange', () {
      // Eşik tam 115 (110 + 15) → sınır DAHİL severe.
      final series = [MarkerPoint(date: DateTime(2026, 1, 1), value: 115)];
      expect(
        consultFlag(series: series, refLow: 70, refHigh: 100),
        ConsultFlag.severeOutOfRange,
      );
    });

    test('tek testte %50den fazla aşan düşük değer → severeOutOfRange', () {
      // refLow=70 → 15 birim altı = 55.
      final series = [MarkerPoint(date: DateTime(2026, 1, 1), value: 50)];
      expect(
        consultFlag(series: series, refLow: 70, refHigh: 100),
        ConsultFlag.severeOutOfRange,
      );
    });

    test(
      'son iki test AYNI YÖNDE (ikisi de yüksek) → persistentOutOfRange',
      () {
        final series = [
          MarkerPoint(date: DateTime(2026, 1, 1), value: 105),
          MarkerPoint(date: DateTime(2026, 2, 1), value: 108),
        ];
        expect(
          consultFlag(series: series, refLow: 70, refHigh: 100),
          ConsultFlag.persistentOutOfRange,
        );
      },
    );

    test('yüksek → normale döndü (son değer içeride) → none', () {
      final series = [
        MarkerPoint(date: DateTime(2026, 1, 1), value: 108),
        MarkerPoint(date: DateTime(2026, 2, 1), value: 90),
      ];
      expect(
        consultFlag(series: series, refLow: 70, refHigh: 100),
        ConsultFlag.none,
      );
    });

    test('ikisi de dışarıda ama ZIT yönde (düşük→yüksek) → none', () {
      final series = [
        MarkerPoint(date: DateTime(2026, 1, 1), value: 60),
        MarkerPoint(date: DateTime(2026, 2, 1), value: 108),
      ];
      expect(
        consultFlag(series: series, refLow: 70, refHigh: 100),
        ConsultFlag.none,
      );
    });
  });

  group('trendDirection', () {
    test('0 nokta → stable', () {
      expect(
        trendDirection(series: const [], refLow: 70, refHigh: 100),
        TrendDirection.stable,
      );
    });

    test('1 nokta → stable', () {
      final series = [MarkerPoint(date: DateTime(2026, 1, 1), value: 85)];
      expect(
        trendDirection(series: series, refLow: 70, refHigh: 100),
        TrendDirection.stable,
      );
    });

    test('2 nokta → stable (3-noktalı eğim kuralı için yetersiz veri)', () {
      final series = [
        MarkerPoint(date: DateTime(2026, 1, 1), value: 80),
        MarkerPoint(date: DateTime(2026, 2, 1), value: 95),
      ];
      expect(
        trendDirection(series: series, refLow: 70, refHigh: 100),
        TrendDirection.stable,
      );
    });

    test('3 nokta net yükseliş (eşik üstü) → rising', () {
      // genişlik=30, eşik=%5=1.5. delta=80->92=12 > 1.5.
      final series = [
        MarkerPoint(date: DateTime(2026, 1, 1), value: 80),
        MarkerPoint(date: DateTime(2026, 2, 1), value: 86),
        MarkerPoint(date: DateTime(2026, 3, 1), value: 92),
      ];
      expect(
        trendDirection(series: series, refLow: 70, refHigh: 100),
        TrendDirection.rising,
      );
    });

    test('3 nokta net düşüş (eşik altı) → falling', () {
      final series = [
        MarkerPoint(date: DateTime(2026, 1, 1), value: 95),
        MarkerPoint(date: DateTime(2026, 2, 1), value: 88),
        MarkerPoint(date: DateTime(2026, 3, 1), value: 80),
      ];
      expect(
        trendDirection(series: series, refLow: 70, refHigh: 100),
        TrendDirection.falling,
      );
    });

    test('küçük değişim (eşik altı gürültü) → stable', () {
      // genişlik=30, eşik=1.5. delta=90->91=1 < 1.5.
      final series = [
        MarkerPoint(date: DateTime(2026, 1, 1), value: 90),
        MarkerPoint(date: DateTime(2026, 2, 1), value: 90.5),
        MarkerPoint(date: DateTime(2026, 3, 1), value: 91),
      ];
      expect(
        trendDirection(series: series, refLow: 70, refHigh: 100),
        TrendDirection.stable,
      );
    });

    test('refLow/refHigh null → stable (yön iddia edilmez)', () {
      final series = [
        MarkerPoint(date: DateTime(2026, 1, 1), value: 80),
        MarkerPoint(date: DateTime(2026, 2, 1), value: 86),
        MarkerPoint(date: DateTime(2026, 3, 1), value: 92),
      ];
      expect(
        trendDirection(series: series, refLow: null, refHigh: 100),
        TrendDirection.stable,
      );
    });
  });
}
