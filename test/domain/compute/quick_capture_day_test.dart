// L2-036-R1 — hızlı kayıt metnindeki gün: çözülen, açık kalan ve gün olmayan.
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';

const _exp = CaptureType.expense;
final _now = DateTime(2026, 12, 22, 14, 30); // salı

CaptureDay _day(String s, {String lang = 'tr', bool sleep = false}) =>
    captureDayOf(
      s,
      now: _now,
      dayFirst: lang != 'en',
      languageCode: lang,
      sleep: sleep,
    );

void main() {
  setUpAll(() => initializeDateFormatting('es'));
  group('çözülen gün', () {
    for (final (lang, text, date) in <(String, String, DateTime)>[
      ('tr', 'DÜN 50 lira', DateTime(2026, 12, 21)),
      ('tr', 'dünkü market 50 lira', DateTime(2026, 12, 21)),
      ('tr', 'dün akşam taksi 200 tl', DateTime(2026, 12, 21)),
      ('tr', 'dün gece taksi 200 tl', DateTime(2026, 12, 21)),
      ('tr', "Dün Migros'ta 120 TL", DateTime(2026, 12, 21)),
      ('tr', 'dün pazartesi 50 lira', DateTime(2026, 12, 21)),
      ('tr', 'evvelsi gün 50 lira', DateTime(2026, 12, 20)),
      ('tr', '2 hafta önce 50 lira', DateTime(2026, 12, 8)),
      ('tr', '28 Kasım 2025 50 TL', DateTime(2025, 11, 28)),
      ('tr', "ayın 25'inde 50 TL", DateTime(2026, 11, 25)),
      ('en', 'last night taxi 40 usd', DateTime(2026, 12, 21)),
      ('en', "yesterday's groceries 40 usd", DateTime(2026, 12, 21)),
      ('en', 'the day before yesterday 40 usd', DateTime(2026, 12, 20)),
      ('en', '3 days ago 40 usd', DateTime(2026, 12, 19)),
      ('en', 'on the 3rd 40 usd', DateTime(2026, 12, 3)),
      ('de', 'gestern 40 EUR', DateTime(2026, 12, 21)),
      ('es', 'ayer 40 EUR', DateTime(2026, 12, 21)),
      ('pt', 'ontem 40 EUR', DateTime(2026, 12, 21)),
      ('fr', 'hier 40 EUR', DateTime(2026, 12, 21)),
      ('it', 'ieri 40 EUR', DateTime(2026, 12, 21)),
      ('id', 'kemarin Rp 50000', DateTime(2026, 12, 21)),
      ('pl', 'wczoraj 40 zł', DateTime(2026, 12, 21)),
      ('ja', '昨日水500ml飲みました', DateTime(2026, 12, 21)),
      ('ko', '어제 물 500ml 마셨어요', DateTime(2026, 12, 21)),
      ('zh', '昨天喝了500毫升水', DateTime(2026, 12, 21)),
      ('zh', '12月3日 120元', DateTime(2026, 12, 3)),
      ('ar', 'شربت أمس 500 مل ماء', DateTime(2026, 12, 21)),
    ]) {
      test('[$lang] $text', () {
        final d = _day(text, lang: lang);
        expect(d.open, isFalse);
        expect(d.date, date);
        expect(d.elsewhere, isTrue);
      });
    }
  });

  group('açık kalan gün (sorulur)', () {
    for (final (lang, text) in [
      ('tr', 'geçen salı 50 lira'),
      ('tr', 'salı günü 50 lira'),
      ('tr', 'pazar günü 50 lira'),
      ('tr', 'geçen ay 50 lira'),
      ('tr', 'önceki gün 50 lira'),
      ('tr', 'dünden beri 50 lira'),
      ('tr', 'dün salı 50 lira'), // dün pazartesiydi
      ('tr', 'dün değil 3 Kasım 50 lira'),
      ('tr', "Kasım'da 50 lira"),
      ('tr', '31 Şubat 50 lira'),
      ('tr', '12.11.26 50 lira'),
      ('tr', "3.11'de 50 TL"), // saat de olabilir
      ('tr', '12.11 market 30 lira'),
      ('tr', '1/2 ekmek 30 TL'),
      ('tr', '25 Ocak 2027 50 lira'),
      ('tr', '120 TL Dün Kafe'),
      ('tr', 'yarın 50 lira'),
      ('en', 'last Tuesday 40 usd'),
      ('en', 'on Friday 40 usd'),
      ('en', 'a week ago 40 usd'),
      ('en', 'in November 40 usd'),
      ('de', 'vorgestern 40 EUR'),
      ('es', 'antes de ayer 40 EUR'),
      ('fr', 'avant-hier 40 EUR'),
      ('it', "l'altro ieri 40 EUR"),
      ('ja', '一昨日水500ml'),
      ('hi', 'कल 500 ml पानी'),
      ('ar', 'أول أمس 500 مل ماء'),
    ]) {
      test('[$lang] $text', () {
        final d = _day(text, lang: lang);
        expect(d.open, isTrue);
        expect(d.date, isNull);
      });
    }
  });

  group('gün değil / bugün', () {
    for (final (lang, text) in [
      ('tr', 'dünya turu 50 lira'),
      ('tr', 'Dündar Market 50 lira'),
      ('tr', 'pazar 50 lira'),
      ('tr', 'salı pazarı 50 lira'),
      ('tr', 'bugün 50 lira'),
      ('tr', 'bugün 120 TL Dün Kafe'),
      ('tr', "Kasım'a 50 lira verdim"),
      ('tr', '2 martini 300 TL'),
      ('tr', 'ruh halim 4/5'),
      ('tr', 'yarın için 50 liralık ekmek'),
      ('en', 'Dune ticket 40 usd'),
      ('en', 'mayonnaise 5 usd'),
      ('de', 'Kaffee hier 5 EUR'),
      ('zh', '水曜日'),
    ]) {
      test('[$lang] $text', () {
        final d = _day(text, lang: lang);
        expect(d.elsewhere, isFalse);
        expect(d.date, isNull);
      });
    }
  });

  test('"dün gece uyudum" uyanılan gün: bugün; "dün uyudum": dün', () {
    final today = DateTime(2026, 12, 22);
    for (final s in [
      'dün gece 7 saat uyudum',
      'slept 7 hours last night',
      'dün 23:30-07:00 uyudum',
      '昨夜は8時間寝ました',
      'gestern nacht 7 stunden geschlafen',
    ]) {
      expect(_day(s, sleep: true).date, today, reason: s);
      expect(_day(s, sleep: true).elsewhere, isFalse, reason: s);
    }
    expect(_day('dün 7 saat uyudum', sleep: true).date, DateTime(2026, 12, 21));
  });

  group('gün sayısı tutar/miktar olmaz', () {
    for (final (text, type, amount) in <(String, CaptureType, double)>[
      ("3 Kasım'da 450 TL harcadım", CaptureType.expense, 450),
      ('12.11.2026 450 TL', CaptureType.expense, 450),
      ("3'ünde 450 TL harcadım", CaptureType.expense, 450),
      ('11/3 450 usd', CaptureType.expense, 450),
      ('am 3. November 450 EUR', CaptureType.expense, 450),
      ('3 de noviembre 450 EUR', CaptureType.expense, 450),
      ("3 Kasım'da maaş 85000", CaptureType.income, 85000),
      ("3 Kasım'da 500 ml su içtim", CaptureType.water, 500),
      ("3 Kasım'da 7 saat uyudum", CaptureType.sleep, 7),
      ("3 Kasım'da ruh halim 4", CaptureType.mood, 4),
      ('3 gün önce ruh halim 4', CaptureType.mood, 4),
      ('ruh halim 4/5', CaptureType.mood, 4),
      ('2 ekmek 30 tl', CaptureType.expense, 30),
      (r'2 coffees $9', CaptureType.expense, 9),
    ]) {
      test(text, () {
        final e = parseQuickCapture(text).single;
        expect(e.type, type);
        expect(e.amount, amount);
        expect(e.raw, text, reason: 'ham metin değişmez');
      });
    }

    test('"Nov 3, 2026" virgülü bölmez, yıl tutar olmaz', () {
      expect(parseQuickCapture('Nov 3, 2026 spent 450 usd').single.amount, 450);
      expect(parseQuickCapture('su 500, 2000 adım'), hasLength(2));
    });
  });

  // Birinci inceleme (2026-12-22): önce miktar işaretlenir, gün kalanda aranır.
  group('bir sayı hem miktar hem gün olmaz', () {
    for (final (lang, text, type, amount, date)
        in <(String, String, CaptureType, double, DateTime?)>[
          ('en', r'Nov 3 $450 groceries', _exp, 450, DateTime(2026, 11, 3)),
          ('en', r'Nov 3, 2026 $450 rent', _exp, 450, DateTime(2026, 11, 3)),
          ('en', r'Nov 3 $ 450 rent', _exp, 450, DateTime(2026, 11, 3)),
          ('en', 'Nov 3 USD 450 rent', _exp, 450, DateTime(2026, 11, 3)),
          ('en', r'11/3 $450', _exp, 450, DateTime(2026, 11, 3)),
          ('tr', '3 Kasım 2026 ₺450 market', _exp, 450, DateTime(2026, 11, 3)),
          ('tr', '12.11.2026 ₺450', _exp, 450, DateTime(2026, 11, 12)),
          ('tr', '50 ₺ 3 Kasım', _exp, 50, DateTime(2026, 11, 3)),
          ('en', r'lunch $20 Nov 3', _exp, 20, DateTime(2026, 11, 3)),
          ('en', r'lunch 20$ 3 Nov', _exp, 20, DateTime(2026, 11, 3)),
          (
            'tr',
            "geçen ayın 15'inde 200 TL",
            _exp,
            200,
            DateTime(2026, 11, 15),
          ),
          ('tr', "Kasım'ın 3'ünde 450 TL", _exp, 450, DateTime(2026, 11, 3)),
          (
            'tr',
            "kasım ayının 3'ünde 450 TL",
            _exp,
            450,
            DateTime(2026, 11, 3),
          ),
          ('en', '15th of last month 40 usd', _exp, 40, DateTime(2026, 11, 15)),
          ('tr', '12.11 tarihinde 30 lira', _exp, 30, DateTime(2026, 11, 12)),
          ('tr', "saat 10.05'te 50 lira harcadım", _exp, 50, null),
          ('tr', "saat 12.30'da 50 lira", _exp, 50, null),
          ('en', 'at 10:05 spent 50 usd', _exp, 50, null),
          (
            'tr',
            "3 Kasım'da 2000 ml su içtim",
            CaptureType.water,
            2000,
            DateTime(2026, 11, 3),
          ),
          (
            'tr',
            "3 Kasım'da 2000 adım",
            CaptureType.steps,
            2000,
            DateTime(2026, 11, 3),
          ),
          (
            'tr',
            '3 Kasım 2000 adım',
            CaptureType.steps,
            2000,
            DateTime(2026, 11, 3),
          ),
          ('en', '3 Nov 2000 PLN', _exp, 2000, DateTime(2026, 11, 3)),
          ('zh', '11/3 120元', _exp, 120, DateTime(2026, 11, 3)),
          ('ja', '11/3 1200 JPY', _exp, 1200, DateTime(2026, 11, 3)),
          ('tr', '2 gün evvel 50 lira', _exp, 50, DateTime(2026, 12, 20)),
          ('fr', '2 cafés 9 EUR', _exp, 9, null),
          ('en', 'TGI Fridays 40 usd', _exp, 40, null),
          ('en', "TGI Friday's 40 usd", _exp, 40, null),
          ('tr', '24/7 Market 50 TL', _exp, 50, null),
          ('tr', '7/24 market 50 TL', _exp, 50, null),
          ('tr', '1.05 kg elma 30 lira', _exp, 30, null),
        ]) {
      test('[$lang] $text', () {
        final e = parseQuickCapture(text).single;
        expect((e.type, e.amount), (type, amount));
        final d = _day(text, lang: lang);
        expect((d.open, d.date), (false, date));
      });
    }
  });

  test('dili bilinen ay adı okunur, sayı kahve adediyle karışmaz', () {
    final months = DateFormat.MMMM('es').dateSymbols.MONTHS;
    CaptureDay es(String s) =>
        captureDayOf(s, now: _now, languageCode: 'es', monthNames: months);
    expect(es('3 de noviembre 40 EUR').date, DateTime(2026, 11, 3));
    expect(es('3 de noviembre de 2025 40 EUR').date, DateTime(2025, 11, 3));
    expect(es('2 cafés 9 EUR').mentioned, isFalse);
  });

  test('ikinci tutar sessizce kaybolmaz: miktar sorulur', () {
    for (final s in [
      'bugün 20 dün 30 lira',
      'dün 20 lira bugün 30 lira',
      'bugün ruh halim 3 dün 4',
      '1 250 TL market',
    ]) {
      expect(parseQuickCapture(s).single.amount, isNull, reason: s);
    }
  });

  test('günü okumayan yüzey için parça düşük güvenli gelir', () {
    expect(parseCaptureSegment('dün 50 lira').confident, isFalse);
    expect(parseCaptureSegment('geçen salı 50 lira').confident, isFalse);
    expect(parseCaptureSegment('bugün 50 lira').confident, isTrue);
    expect(parseCaptureSegment('dünya 50 lira').confident, isTrue);
  });
}
