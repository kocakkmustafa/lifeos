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
      // The last March that is over: this year's in December, last year's
      // in January, February and March itself.
      expectWords('geçen mart', '', 20260301, 20260331);
      for (final now in [DateTime(2026, 2, 10), DateTime(2026, 3, 20)]) {
        final w = readSearchWords('geçen mart', now: now);
        expect(w.fromDay, 20250301, reason: '$now');
        expect(w.toDay, 20250331, reason: '$now');
      }
      expect(
        readSearchWords('geçen şubat', now: DateTime(2026, 3, 1)).fromDay,
        20260201,
      );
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

  group('round 1 repairs', () {
    test('the last month on the 31st starts on the 1st', () {
      final dec = readSearchWords('son 1 ay', now: DateTime(2026, 12, 31));
      expect(dec.fromDay, 20261201);
      final mar = readSearchWords('last 1 month', now: DateTime(2026, 3, 31));
      expect(mar.fromDay, 20260301);
      final may = readSearchWords('son 3 ay', now: DateTime(2026, 5, 31));
      expect(may.fromDay, 20260301);
    });

    test('an ending after an apostrophe goes with the date', () {
      expectWords("12 Mart 2026'da ilaç", 'ilac', 20260312, 20260312);
      expectWords("mart 12'de", '', 20260312, 20260312);
      expectWords("2026-03-12'de", '', 20260312, 20260312);
      expectWords("yesterday's run", 'run', 20261223, 20261223);
      expectWords("dün'kü", '', 20261223, 20261223);
    });

    test('endings after this or last week, month, year and weekday', () {
      expectWords('geçen haftaki toplantı', 'toplanti', 20261214, 20261220);
      expectWords('geçen ayki', '', 20261101, 20261130);
      expectWords('geçen yılki', '', 20250101, 20251231);
      expectWords('bu haftaki', '', 20261221, 20261224);
      expectWords('geçen salıdaki', '', 20261222, 20261222);
      expectWords('geçen salı günü', '', 20261222, 20261222);
      expectWords('geçen martta', '', 20260301, 20260331);
      expectWords('bu martta', '', 20260301, 20260331);
    });

    test('a day over a clock change is one calendar day', () {
      // Whatever the zone of the machine, the calendar is counted.
      final w = readSearchWords('dün', now: DateTime(2026, 3, 30, 0, 30));
      expect(w.fromDay, 20260329);
      final week = readSearchWords('geçen hafta', now: DateTime(2026, 11, 2));
      expect(week.fromDay, 20261026);
      expect(week.toDay, 20261101);
    });

    test('a date that does not exist is left whole, with its year', () {
      expectWords('31 şubat 2026', '31 subat 2026', null, null);
      expectWords('30.02.2026', '30.02.2026', null, null);
    });

    test('cumartesi and pazartesi are not cuma and pazar', () {
      expectWords('cumartesi günü', '', 20261219, 20261219);
      expectWords('pazartesiye', '', 20261221, 20261221);
      expectWords('cuma günü', '', 20261218, 20261218);
      expectWords('geçen pazartesi', '', 20261221, 20261221);
    });
  });

  group('round 2 repairs', () {
    test('a curly apostrophe from a phone is an apostrophe', () {
      expectWords('12 Mart\u2019ta ilaç', 'ilac', 20260312, 20260312);
      expectWords('Ocak\u2019ta', '', 20260101, 20260131);
      expectWords('yesterday\u2019s run', 'run', 20261223, 20261223);
    });

    test('bugünkü, dünkü, dünden are dates', () {
      expectWords('bugünkü toplantı', 'toplanti', 20261224, 20261224);
      expectWords('dünkü koşu', 'kosu', 20261223, 20261223);
      expectWords('dünden', '', 20261223, 20261223);
      expectWords('dünya', 'dunya', null, null);
    });

    test('nişanda is an engagement, Nisan\'da a month', () {
      expectWords('nişanda fotoğraf', 'nisanda fotograf', null, null);
      expectWords("Nisan'da", '', 20260401, 20260430);
      expectWords('nisan 2026', '', 20260401, 20260430);
    });
  });
}
