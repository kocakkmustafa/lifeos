import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/domain/unit_normalizer.dart';

void main() {
  group('normalizeQuantity — sıvı (L)', () {
    test('"2 bardak su" → 0.5 L (2 × 0.25)', () {
      expect(
        normalizeQuantity('2 bardak su'),
        const NormalizedQuantity(0.5, 'L'),
      );
    });

    test('"yarım bardak" → 0.125 L', () {
      expect(
        normalizeQuantity('yarım bardak'),
        const NormalizedQuantity(0.125, 'L'),
      );
    });

    test('"yarım litre" → 0.5 L (özel kalıp, çarpan değil)', () {
      expect(
        normalizeQuantity('yarım litre'),
        const NormalizedQuantity(0.5, 'L'),
      );
    });

    test('"500 ml" → 0.5 L', () {
      expect(normalizeQuantity('500 ml'), const NormalizedQuantity(0.5, 'L'));
    });

    test('"2,5 litre" → 2.5 L (virgül ondalık)', () {
      expect(
        normalizeQuantity('2,5 litre'),
        const NormalizedQuantity(2.5, 'L'),
      );
    });

    test('"3 litre su" → 3.0 L (nokta/düz sayı)', () {
      expect(
        normalizeQuantity('3 litre su'),
        const NormalizedQuantity(3.0, 'L'),
      );
    });

    test('"şişe su" → 0.5 L (sayısız varsayılan)', () {
      expect(normalizeQuantity('şişe su'), const NormalizedQuantity(0.5, 'L'));
    });

    test('"bardak" → 0.25 L (sayısız varsayılan)', () {
      expect(normalizeQuantity('bardak'), const NormalizedQuantity(0.25, 'L'));
    });
  });

  group('normalizeQuantity — süre (min)', () {
    test('"30 dakika" → 30 min', () {
      expect(
        normalizeQuantity('30 dakika'),
        const NormalizedQuantity(30, 'min'),
      );
    });

    test('"yarım saat" → 30 min (özel kalıp)', () {
      expect(
        normalizeQuantity('yarım saat'),
        const NormalizedQuantity(30, 'min'),
      );
    });

    test('"1.5 saat" → 90 min (nokta ondalık × 60)', () {
      expect(
        normalizeQuantity('1.5 saat'),
        const NormalizedQuantity(90, 'min'),
      );
    });

    test('"çeyrek saat" → 15 min (özel kalıp)', () {
      expect(
        normalizeQuantity('çeyrek saat'),
        const NormalizedQuantity(15, 'min'),
      );
    });

    test('"45 dk" → 45 min (kısaltma)', () {
      expect(normalizeQuantity('45 dk'), const NormalizedQuantity(45, 'min'));
    });

    test('"2 saat" → 120 min', () {
      expect(normalizeQuantity('2 saat'), const NormalizedQuantity(120, 'min'));
    });
  });

  group('normalizeQuantity — adım (steps)', () {
    test('"10 bin adım" → 10000 steps', () {
      expect(
        normalizeQuantity('10 bin adım'),
        const NormalizedQuantity(10000, 'steps'),
      );
    });

    test('"10000 adım" → 10000 steps', () {
      expect(
        normalizeQuantity('10000 adım'),
        const NormalizedQuantity(10000, 'steps'),
      );
    });

    test('"on bin adım" → 10000 steps (kelime ölçek)', () {
      expect(
        normalizeQuantity('on bin adım'),
        const NormalizedQuantity(10000, 'steps'),
      );
    });
  });

  group('normalizeQuantity — egzersiz / diğer', () {
    test('"3 set" → 3 set', () {
      expect(normalizeQuantity('3 set'), const NormalizedQuantity(3, 'set'));
    });

    test('"12 tekrar" → 12 rep', () {
      expect(
        normalizeQuantity('12 tekrar'),
        const NormalizedQuantity(12, 'rep'),
      );
    });

    test('"500 kalori" → 500 kcal', () {
      expect(
        normalizeQuantity('500 kalori'),
        const NormalizedQuantity(500, 'kcal'),
      );
    });

    test('"82 kg" → 82 kg', () {
      expect(normalizeQuantity('82 kg'), const NormalizedQuantity(82, 'kg'));
    });
  });

  group('normalizeQuantity — kelime sayıları & ölçek', () {
    test('"iki bardak" → 0.5 L (kelime sayı)', () {
      expect(
        normalizeQuantity('iki bardak'),
        const NormalizedQuantity(0.5, 'L'),
      );
    });

    test('"bin adım" → 1000 steps (yalın bin)', () {
      expect(
        normalizeQuantity('bin adım'),
        const NormalizedQuantity(1000, 'steps'),
      );
    });

    test('"2 bin kalori" → 2000 kcal', () {
      expect(
        normalizeQuantity('2 bin kalori'),
        const NormalizedQuantity(2000, 'kcal'),
      );
    });
  });

  group('normalizeQuantity — büyük/küçük harf & boşluk', () {
    test('"30 DAKİKA" → 30 min (Türkçe büyük harf normalize)', () {
      expect(
        normalizeQuantity('30 DAKİKA'),
        const NormalizedQuantity(30, 'min'),
      );
    });

    test('baş/son ve iç boşluklar normalize edilir', () {
      expect(
        normalizeQuantity('   2   bardak   su  '),
        const NormalizedQuantity(0.5, 'L'),
      );
    });
  });

  group('normalizeQuantity — çözülemeyen girdi → null', () {
    test('"asdf" → null', () {
      expect(normalizeQuantity('asdf'), isNull);
    });

    test('boş string → null', () {
      expect(normalizeQuantity(''), isNull);
    });

    test('sadece boşluk → null', () {
      expect(normalizeQuantity('   '), isNull);
    });

    test('tanınmayan birim "5 fersah" → null', () {
      expect(normalizeQuantity('5 fersah'), isNull);
    });
  });

  group('NormalizedQuantity — değer eşitliği', () {
    test('== ve hashCode değere dayalı', () {
      const a = NormalizedQuantity(0.5, 'L');
      const b = NormalizedQuantity(0.5, 'L');
      const c = NormalizedQuantity(0.5, 'min');
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
    });
  });
}
