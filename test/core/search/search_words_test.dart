// L2-093: dates said in words inside a search become a day range; the rest
// stays the text that is searched. Today is Thursday 2026-12-24 in every case.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/search/search_words.dart';

final _now = DateTime(2026, 12, 24, 15, 30);

void expectWords(String raw, String text, int? from, int? to) {
  final w = readSearchWords(raw, now: _now);
  expect(w.text, text, reason: raw);
  expect(w.fromDay, from, reason: raw);
  expect(w.toDay, to, reason: raw);
}

void main() {
  group('days', () {
    test('today and yesterday in Turkish and English, any case', () {
      expectWords('bugün', '', 20261224, 20261224);
      expectWords('BUGÜN', '', 20261224, 20261224);
      expectWords('today', '', 20261224, 20261224);
      expectWords('dün kahve', 'kahve', 20261223, 20261223);
      expectWords('Yesterday coffee', 'coffee', 20261223, 20261223);
      expectWords('evvelsi gün', '', 20261222, 20261222);
    });

    test('a written date, day first or ISO', () {
      expectWords('2026-03-12 eczane', 'eczane', 20260312, 20260312);
      expectWords('12.03.2026', '', 20260312, 20260312);
      expectWords('12/03/2026', '', 20260312, 20260312);
      expectWords('12 mart 2026', '', 20260312, 20260312);
      expectWords('12 Mart', '', 20260312, 20260312);
      expectWords('march 12', '', 20260312, 20260312);
    });

    test('a date that does not exist stays text', () {
      expectWords('31 şubat', '31 subat', null, null);
      expectWords('2026-02-30', '2026 02 30'.replaceAll(' ', '-'), null, null);
    });
  });

  group('weeks, months, years', () {
    test('this and last week start on Monday', () {
      expectWords('bu hafta', '', 20261221, 20261224);
      expectWords('geçen hafta koşu', 'kosu', 20261214, 20261220);
      expectWords('last week', '', 20261214, 20261220);
    });

    test('this and last month, also over a year end', () {
      expectWords('bu ay', '', 20261201, 20261224);
      expectWords('geçen ay', '', 20261101, 20261130);
      final january = readSearchWords('geçen ay', now: DateTime(2027, 1, 5));
      expect(january.fromDay, 20261201);
      expect(january.toDay, 20261231);
    });

    test('this and last year', () {
      expectWords('bu yıl', '', 20260101, 20261224);
      expectWords('geçen sene', '', 20250101, 20251231);
      expectWords('last year', '', 20250101, 20251231);
    });

    test('the last n days, weeks and months end today', () {
      expectWords('son 3 gün', '', 20261222, 20261224);
      expectWords('last 7 days', '', 20261218, 20261224);
      expectWords('son 2 hafta', '', 20261211, 20261224);
      expectWords('last 1 month', '', 20261125, 20261224);
      expectWords('son 0 gün', 'son 0 gun', null, null);
    });

    test('a month with a mark is the last one that has begun', () {
      expectWords('martta ilaç', 'ilac', 20260301, 20260331);
      expectWords('in march', '', 20260301, 20260331);
      expectWords('aralıkta', '', 20261201, 20261231);
      expectWords('mart 2025', '', 20250301, 20250331);
      expectWords('geçen mart', '', 20250301, 20250331);
      final feb = readSearchWords('martta', now: DateTime(2027, 2, 1));
      expect(feb.fromDay, 20260301);
    });
  });

  group('weekdays', () {
    test('last tuesday is the one before; today a week back', () {
      expectWords('geçen salı', '', 20261222, 20261222);
      expectWords('last thursday', '', 20261217, 20261217);
    });

    test('a weekday with a mark is the last such day up to today', () {
      expectWords('salı günü', '', 20261222, 20261222);
      expectWords('perşembe', 'persembe', null, null);
      expectWords('perşembede', '', 20261224, 20261224);
      expectWords('on friday', '', 20261218, 20261218);
    });
  });

  group('ordinary words stay words', () {
    test('a stove, a market, a verb and a bare month are not dates', () {
      expectWords('ocakta yemek', 'ocakta yemek', null, null);
      expectWords('pazarda domates', 'pazarda domates', null, null);
      expectWords('may be', 'may be', null, null);
      expectWords('mart', 'mart', null, null);
      expectWords('dünya', 'dunya', null, null);
      expectWords('bugünkü', 'bugunku', null, null);
    });

    test('the name with an apostrophe or "günü" is a date again', () {
      expectWords("Ocak'ta", '', 20260101, 20260131);
      expectWords('pazar günü', '', 20261220, 20261220);
    });
  });

  test('two dates are intersected; none in common is impossible', () {
    expectWords('bu ay dün', '', 20261223, 20261223);
    final w = readSearchWords('bugün geçen ay', now: _now);
    expect(w.impossible, isTrue);
    expect(readSearchWords('dün', now: _now).impossible, isFalse);
  });
}
