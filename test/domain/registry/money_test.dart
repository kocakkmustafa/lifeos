import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/registry/money.dart';

void main() {
  group('Money', () {
    test('aynı birimde toplar', () {
      final a = Money(amountMinor: 10, currency: 'TRY');
      final b = Money(amountMinor: 20, currency: 'TRY');
      expect((a + b).amountMinor, 30);
    });

    test('farklı birim toplanamaz', () {
      expect(
        () =>
            Money(amountMinor: 1, currency: 'TRY') +
            Money(amountMinor: 1, currency: 'USD'),
        throwsA(isA<MoneyException>()),
      );
    });

    test('taşma yakalanır (üst ve alt)', () {
      const max = 9223372036854775807;
      const min = -9223372036854775808;
      expect(
        () =>
            Money(amountMinor: max, currency: 'EUR') +
            Money(amountMinor: 1, currency: 'EUR'),
        throwsA(isA<MoneyException>()),
      );
      expect(
        () =>
            Money(amountMinor: min, currency: 'EUR') +
            Money(amountMinor: -1, currency: 'EUR'),
        throwsA(isA<MoneyException>()),
      );
      expect(
        (Money(amountMinor: max, currency: 'EUR') +
                Money(amountMinor: -1, currency: 'EUR'))
            .amountMinor,
        max - 1,
      );
    });

    test('para birimi ISO 4217 üç büyük harf', () {
      for (final bad in ['', 'try', 'TR', 'TRYY', 'T1Y', ' TR']) {
        expect(
          () => Money(amountMinor: 1, currency: bad),
          throwsA(isA<MoneyException>()),
          reason: bad,
        );
      }
    });

    test(
      'fromJson double tutarı reddeder; 0,1+0,2 tamsayı küçük birimle kesin',
      () {
        expect(
          () => Money.fromJson({'amountMinor': 0.1, 'currency': 'TRY'}),
          throwsA(isA<MoneyException>()),
        );
        // 0,10 + 0,20 = 0,30 (kuruş): 10 + 20 == 30, kayan nokta hatası yok.
        final sum =
            Money(amountMinor: 10, currency: 'TRY') +
            Money(amountMinor: 20, currency: 'TRY');
        expect(sum, Money(amountMinor: 30, currency: 'TRY'));
      },
    );

    test('tohumlu döngü: toplama değişmeli ve toJson gidiş-dönüş (500)', () {
      final r = Random(20261213);
      for (var i = 0; i < 500; i++) {
        final a = Money(
          amountMinor: r.nextInt(1 << 30) - (1 << 29),
          currency: 'USD',
        );
        final b = Money(
          amountMinor: r.nextInt(1 << 30) - (1 << 29),
          currency: 'USD',
        );
        expect(a + b, b + a);
        expect(Money.fromJson(a.toJson()), a);
      }
    });
  });
}
