// L2-036-R1 — hızlı kayıt metnindeki gün: çözülen, açık kalan ve gün olmayan.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';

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
      ('tr', "3.11'de 50 TL", DateTime(2026, 11, 3)),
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
      ('es', '3 de noviembre 40 EUR'),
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

  test('günü okumayan yüzey için parça düşük güvenli gelir', () {
    expect(parseCaptureSegment('dün 50 lira').confident, isFalse);
    expect(parseCaptureSegment('geçen salı 50 lira').confident, isFalse);
    expect(parseCaptureSegment('bugün 50 lira').confident, isTrue);
    expect(parseCaptureSegment('dünya 50 lira').confident, isTrue);
  });
}
