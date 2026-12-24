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
  setUpAll(initializeDateFormatting);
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
      ('tr', 'birkaç gün önce 50 lira'),
      ('tr', 'salı günü 50 lira'),
      ('tr', 'salı günü 50 lira ödeyeceğim'),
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
      ('en', 'a few days ago 40 usd'),
      ('en', 'on Friday 40 usd'),
      ('en', 'I will pay 40 usd on Friday'),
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

  // Geçmiş zamanla ya da "geçen" sözüyle söylenen hafta günü son geçen o
  // gündür (bugün salı: "geçen salı" bir hafta öncesidir).
  group('geçmiş hafta günü doldurulur', () {
    for (final (lang, text, date) in <(String, String, DateTime)>[
      ('tr', 'geçen salı 50 lira', DateTime(2026, 12, 15)),
      ('en', 'last Tuesday 40 usd', DateTime(2026, 12, 15)),
      ('de', 'letzten Montag 40 EUR', DateTime(2026, 12, 21)),
      ('fr', 'lundi dernier 40 EUR', DateTime(2026, 12, 21)),
      ('it', 'lunedì scorso 40 EUR', DateTime(2026, 12, 21)),
    ]) {
      test('[$lang] $text', () {
        final d = _day(text, lang: lang);
        expect((d.open, d.date), (false, date));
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

  // İkinci incelemeler (2026-12-22). Kuşkuda soru, yanlış gün/tutardan iyidir.
  CaptureDay ui(String s, String lang) {
    final d = DateFormat.MMMM(lang).dateSymbols;
    return captureDayOf(
      s,
      now: _now,
      dayFirst: lang != 'en',
      languageCode: lang,
      monthNames: [...d.MONTHS, ...d.STANDALONEMONTHS, ...d.SHORTMONTHS],
    );
  }

  group('para işaretinden önceki ondalık sayı tutardır', () {
    for (final (lang, text, amount, date)
        in <(String, String, double, DateTime?)>[
          ('tr', '12.50 lira 2 kahve', 12.5, null),
          ('tr', '12,50 lira 2 kahve', 12.5, null),
          ('tr', "85.50 TL 3 Kasım'da harcadım", 85.5, DateTime(2026, 11, 3)),
          ('tr', "85,50 TL 3 Kasım'da harcadım", 85.5, DateTime(2026, 11, 3)),
          ('de', '3.50 EUR 2 Kaffee', 3.5, null),
          ('de', '3.10 EUR 2 Kaffee', 3.1, null),
          ('tr', "12.10 USD 15 Kasım'da", 12.1, DateTime(2026, 11, 15)),
          ('tr', '12.50 ₺ 2 kahve', 12.5, null),
          ('en', r'11/3 $4.50', 4.5, DateTime(2026, 11, 3)),
          ('en', r'Nov 3 $12.50 lunch', 12.5, DateTime(2026, 11, 3)),
          ('en', r'the 5th $40', 40, DateTime(2026, 12, 5)),
          ('en', r'the 5th $4.50', 4.5, DateTime(2026, 12, 5)),
          ('tr', "geçtiğimiz ayın 15'inde 200 TL", 200, DateTime(2026, 11, 15)),
          (
            'tr',
            "geçtiğimiz ayın 15'inde 85.50 TL",
            85.5,
            DateTime(2026, 11, 15),
          ),
          ('tr', '1.250 TL 3 Kasım', 1250, DateTime(2026, 11, 3)),
          ('tr', '1.250 TL 3 gün önce harcadım', 1250, DateTime(2026, 12, 19)),
          ('tr', '1.250,50 TL 3 Kasım', 1250.5, DateTime(2026, 11, 3)),
          ('tr', '2.000 TL 3 taksit', 2000, null),
          ('tr', '9.30-10.30 kurs 300 TL', 300, null),
          ('tr', 'kamış 300 TL', 300, null),
          ('ja', '12日 1200 JPY', 1200, DateTime(2026, 12, 12)),
          ('zh', '25日 120元', 120, DateTime(2026, 11, 25)),
          ('ja', '12日に 1200 JPY', 1200, DateTime(2026, 12, 12)),
          ('ja', '12日1200 JPY', 1200, DateTime(2026, 12, 12)),
          ('zh', '12号 120元', 120, DateTime(2026, 12, 12)),
          ('ko', '12일에 ₩5000', 5000, DateTime(2026, 12, 12)),
          ('tr', '2 ara sıcak 300 TL', 300, null),
          ('tr', '2 ara sıcak 85.50 TL', 85.5, null),
          ('tr', "3 Ara'da 450 TL", 450, DateTime(2026, 12, 3)),
          ('tr', '3 Ara. 450 TL', 450, DateTime(2026, 12, 3)),
          ('tr', '3 Ara 450 TL', 450, DateTime(2026, 12, 3)),
        ]) {
      test('[$lang] $text', () {
        expect(parseQuickCapture(text).single.amount, amount);
        final d = ui(text, lang);
        expect((d.open, d.date), (false, date));
      });
    }

    test('"3.11 USD 450": iki okuma da olası, tutar sorulur', () {
      expect(parseQuickCapture('3.11 USD 450').single.amount, isNull);
    });
  });

  group('gün sorulur, tutar doğru kalır', () {
    for (final (lang, text, amount) in <(String, String, double)>[
      ('de', 'am 12.11. 40 EUR', 40),
      ('de', 'am 12.11. 40.50 EUR', 40.5),
      ('tr', 'market 12.11 30 lira', 30),
      ('tr', 'market 12.11 30.50 lira', 30.5),
      ('tr', '12.11 market 30.50 lira', 30.5),
      ('tr', '12.11-14.11 otel 900 TL', 900),
      ('tr', '3-5 Kasım otel 900.50 TL', 900.5),
      ('tr', "önceki ayın 15'inde 200 TL", 200),
      ('en', r'the 2nd coffee $4', 4),
      ('tr', '3 ara 450 TL', 450),
    ]) {
      test('[$lang] $text', () {
        final d = ui(text, lang);
        expect((d.open, d.date), (true, null));
        expect(parseQuickCapture(text).single.amount, amount);
      });
    }
  });

  group('14 dil: gün sayısı yazılıysa çözülür', () {
    for (final (lang, text, back) in [
      ('de', 'vor 2 Tagen 40 EUR', 2),
      ('de', 'vor 2 Tagen 40.50 EUR', 2),
      ('es', 'hace 3 días 40 EUR', 3),
      ('fr', 'il y a 3 jours 40 EUR', 3),
      ('it', '3 giorni fa 40 EUR', 3),
      ('pt', 'há 3 dias 40 EUR', 3),
      ('pt', '3 dias atrás 40 EUR', 3),
      ('id', '3 hari yang lalu Rp 50000', 3),
      ('pl', '3 dni temu 40 zł', 3),
      ('hi', '3 दिन पहले ₹500', 3),
      ('ar', 'قبل 3 أيام 40 EUR', 3),
      ('ja', '3日前 1200 JPY', 3),
      ('zh', '3天前 120元', 3),
      ('ko', '3일 전 ₩5000', 3),
    ]) {
      test('[$lang] $text', () {
        final d = ui(text, lang);
        expect((d.open, d.date), (false, DateTime(2026, 12, 22 - back)));
      });
    }
  });

  group('14 dil: geçmiş/gelecek sözcüğü en az sorulur', () {
    for (final (lang, text) in [
      ('tr', 'geçtiğimiz hafta 50 lira'),
      ('tr', 'geçenlerde 50 lira'),
      ('tr', 'haftaya 50 lira'),
      ('en', 'next week 40 usd'),
      ('de', 'Montag 40 EUR'),
      ('de', 'am Montag 40 EUR'),
      ('de', 'vor ein paar Tagen 40 EUR'),
      ('de', 'Samstagabend 40 EUR'),
      ('de', 'vorletzte Woche 40 EUR'),
      ('de', 'am Wochenende 40 EUR'),
      ('es', 'hace un par de días 40 EUR'),
      ('es', 'antier 40 EUR'),
      ('es', 'el fin de semana 40 EUR'),
      ('fr', 'il y a une dizaine de jours 40 EUR'),
      ('fr', 'ce week-end 40 EUR'),
      ('it', 'un paio di giorni fa 40 EUR'),
      ('it', 'nel weekend 40 EUR'),
      ('pt', 'há mais de dois dias 40 EUR'),
      ('pt', 'no fim de semana 40 EUR'),
      ('id', 'akhir pekan Rp 50000'),
      ('id', 'kamis Rp 50000'),
      ('pl', 'w weekend 40 zł'),
      ('hi', 'वीकेंड ₹500'),
      ('ar', 'قبل بضعة أيام 40 EUR'),
      ('ar', 'نهاية الأسبوع 40 EUR'),
      ('ja', '週末 1200 JPY'),
      ('zh', '周末 120元'),
      ('ko', '주말 ₩5000'),
      ('tr', 'hafta sonu 300 TL'),
      ('en', 'on the weekend 40 usd'),
      ('de', 'vor zwei Wochen 40 EUR'),
      ('de', 'letzte Woche 40 EUR'),
      ('de', 'morgen 40 EUR'),
      ('es', 'el lunes 40 EUR'),
      ('es', 'la semana pasada 40 EUR'),
      ('es', 'mañana 40 EUR'),
      ('fr', 'lundi 40 EUR'),
      ('fr', 'la semaine dernière 40 EUR'),
      ('fr', 'demain 40 EUR'),
      ('it', 'lunedì 40 EUR'),
      ('it', 'due giorni fa 40 EUR'),
      ('it', 'domani 40 EUR'),
      ('pt', 'segunda-feira 40 EUR'),
      ('pt', 'semana passada 40 EUR'),
      ('pt', 'amanhã 40 EUR'),
      ('id', 'minggu lalu Rp 50000'),
      ('id', 'senin Rp 50000'),
      ('id', 'besok Rp 50000'),
      ('pl', 'w poniedziałek 40 zł'),
      ('pl', 'w zeszłym tygodniu 40 zł'),
      ('pl', 'tydzień temu 40 zł'),
      ('pl', 'jutro 40 zł'),
      ('hi', 'पिछले हफ्ते ₹500'),
      ('hi', 'सोमवार ₹500'),
      ('hi', 'परसों ₹500'),
      ('ar', 'قبل يومين 40 EUR'),
      ('ar', 'الأسبوع الماضي 40 EUR'),
      ('ar', 'يوم الاثنين 40 EUR'),
      ('ar', 'غدًا 40 EUR'),
      ('ja', '先週 1200 JPY'),
      ('ja', '月曜日 1200 JPY'),
      ('ja', '明日 1200 JPY'),
      ('ja', '12日ランチ 1200 JPY'),
      ('zh', '上周 120元'),
      ('zh', '前天 120元'),
      ('zh', '星期一 120元'),
      ('zh', '两天前 120元'),
      ('ko', '지난주 ₩5000'),
      ('ko', '월요일 ₩5000'),
      ('ko', '그저께 ₩5000'),
      ('ko', '내일 ₩5000'),
    ]) {
      test('[$lang] $text', () {
        final d = ui(text, lang);
        expect((d.open, d.date), (true, null));
      });
    }
  });

  group('yeni sözcükler günsüz cümleye gün eklemez', () {
    for (final (lang, text) in [
      ('tr', 'senin için 50 lira harcadım'),
      ('tr', 'önceki ayakkabı 300 TL'),
      ('tr', 'su 1.5 litre'),
      ('tr', 'market 85.50 TL'),
      ('tr', 'kamış 300 TL'),
      ('tr', 'domingo cafe 300 TL'),
      ('ja', '3日間 1200 JPY'),
      ('ja', '1日乗車券 800 JPY'),
      ('ja', '2日分 1200 JPY'),
      ('zh', '地铁3号线 5元'),
      ('zh', '5号店 120元'),
      ('ko', '3일 동안 ₩5000'),
      ('de', 'heute Morgen 40 EUR'),
      ('de', 'am Morgen 40 EUR'),
      ('es', 'esta mañana 40 EUR'),
      ('es', 'por la mañana 40 EUR'),
      ('ko', '오전 커피 ₩5000'),
      ('en', 'maybe 2 coffees 9 usd'),
    ]) {
      test('[$lang] $text', () {
        expect(ui(text, lang).elsewhere, isFalse);
      });
    }
  });
}
