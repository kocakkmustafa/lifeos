import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/compute/cycle_sync.dart';

void main() {
  group('latestPeriodStart', () {
    test('boş liste → null', () {
      expect(latestPeriodStart(const <DateTime>[]), isNull);
    });

    test('tek gün → o gün', () {
      final DateTime day = DateTime(2026, 7, 10);
      expect(latestPeriodStart(<DateTime>[day]), day);
    });

    test('ardışık blok (3 gün) → bloğun ilk günü', () {
      final List<DateTime> days = <DateTime>[
        DateTime(2026, 7, 10),
        DateTime(2026, 7, 11),
        DateTime(2026, 7, 12),
      ];
      expect(latestPeriodStart(days), DateTime(2026, 7, 10));
    });

    test('aralıklı iki blok → yalnız SON bloğun ilk günü', () {
      final List<DateTime> days = <DateTime>[
        // önceki dönem (eski blok)
        DateTime(2026, 5, 1),
        DateTime(2026, 5, 2),
        DateTime(2026, 5, 3),
        // son dönem (yeni blok — aralarında boşluk var)
        DateTime(2026, 7, 10),
        DateTime(2026, 7, 11),
      ];
      expect(latestPeriodStart(days), DateTime(2026, 7, 10));
    });

    test('karışık sıra → sıralamadan bağımsız aynı sonuç', () {
      final List<DateTime> days = <DateTime>[
        DateTime(2026, 7, 12),
        DateTime(2026, 5, 1),
        DateTime(2026, 7, 10),
        DateTime(2026, 5, 3),
        DateTime(2026, 7, 11),
        DateTime(2026, 5, 2),
      ];
      expect(latestPeriodStart(days), DateTime(2026, 7, 10));
    });

    test('tekrarlanan + saatli günler → gün bazında tekilleştirilir', () {
      final List<DateTime> days = <DateTime>[
        DateTime(2026, 7, 10, 8, 30),
        DateTime(2026, 7, 10, 21, 0), // aynı gün, farklı saat
        DateTime(2026, 7, 11, 6, 0),
      ];
      expect(latestPeriodStart(days), DateTime(2026, 7, 10));
    });

    test('1 günlük boşluk toleranslı DEĞİL → boşluktan sonrası ayrı blok', () {
      final List<DateTime> days = <DateTime>[
        DateTime(2026, 7, 1),
        DateTime(2026, 7, 2),
        // 7/3 boş — bilinçli boşluk
        DateTime(2026, 7, 4),
      ];
      // Son blok yalnız 7/4'ten ibaret (7/2 ile bitişik değil).
      expect(latestPeriodStart(days), DateTime(2026, 7, 4));
    });

    // Mühür P1-1 regresyon kilidi: DST geçişi kapsayan bloklar. Bu tarihler
    // Europe/Berlin (29 Mart) ve America/New_York (8 Mart) 2026 ilkbahar
    // geçişlerini kapsar. `subtract(Duration(days:1))` MUTLAK-zaman
    // aritmetiğiyle bu TZ'lerde bloğu erken kopartıyordu (23 saatlik gün);
    // takvim aritmetiği (`DateTime(y,m,d-1)`) her TZ'de doğru sonucu verir.
    // Test Türkiye TZ'inde (DST'siz) her iki implementasyonla da geçer —
    // gerçek reprodüksiyon `TZ=Europe/Berlin flutter test` ile doğrulanır
    // (mühür denetiminde canlı kanıtlandı); kilit yine de burada dursun.
    test(
      'DST-pencereli blok: geçiş günü bloğu koparmaz (takvim aritmetiği)',
      () {
        final List<DateTime> berlin = <DateTime>[
          for (int d = 27; d <= 31; d++) DateTime(2026, 3, d),
        ];
        expect(latestPeriodStart(berlin), DateTime(2026, 3, 27));

        final List<DateTime> newYork = <DateTime>[
          for (int d = 6; d <= 10; d++) DateTime(2026, 3, d),
        ];
        expect(latestPeriodStart(newYork), DateTime(2026, 3, 6));
      },
    );

    test('ay sınırı üzerinden blok (takvim gün-taşması doğru çözülür)', () {
      final List<DateTime> days = <DateTime>[
        DateTime(2026, 2, 27),
        DateTime(2026, 2, 28),
        DateTime(2026, 3, 1),
        DateTime(2026, 3, 2),
      ];
      expect(latestPeriodStart(days), DateTime(2026, 2, 27));
    });
  });
}
