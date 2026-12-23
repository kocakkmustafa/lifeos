// L2-060: yerel kurallar öbür dil ailelerinde. Yerel para yazılışları kendi
// birimiyle okunur, birden çok birimi adlandıran yazılış profille çözülür ya
// da sorulur; Çincede gün sırasını yer seçer; her dil ailesinde birim,
// olumsuzluk ve saat: desteklenmeyen açıkça sorulur, tahmin edilmez.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/features/chat/local_chat_intent.dart';

final _now = DateTime(2026, 12, 22, 14, 30);

CapturedEntry _one(String raw, {String? languageCode}) {
  final r = parseQuickCapture(raw, languageCode: languageCode);
  expect(r, hasLength(1), reason: raw);
  return r.single;
}

bool _money(CapturedEntry e) =>
    e.type == CaptureType.expense || e.type == CaptureType.income;

void main() {
  group('yerel para yazılışı tek birimi adlandırır', () {
    // Önce: hepsi "anlaşılmadı" kalıyordu, tutar okunmuyordu.
    const cases = <(String, String?, double, String)>[
      ('lunch 120 kronor', 'en', 120, 'SEK'),
      ('lunch 200 Kč', 'en', 200, 'CZK'),
      ('lunch 200 korun', 'en', 200, 'CZK'),
      ('lunch 1500 Ft', 'en', 1500, 'HUF'),
      ('lunch 1500 forint', 'en', 1500, 'HUF'),
      ('lunch 150 rand', 'en', 150, 'ZAR'),
      ('Mittagessen 20 Franken', 'de', 20, 'CHF'),
    ];
    for (final (raw, lang, amount, code) in cases) {
      test(raw, () {
        final e = _one(raw, languageCode: lang);
        expect(e.type, CaptureType.expense);
        expect(e.amount, amount);
        expect(captureExplicitCurrencyCode(raw), code);
        expect(captureCurrencyMatches(e, code), isTrue);
        // Başka profilde gösterilir ama profilin birimi diye kaydedilmez.
        expect(captureCurrencyMatches(e, 'EUR'), isFalse);
        expect(captureCurrencyMatches(e, 'TRY'), isFalse);
      });
    }
  });

  group(
    'birden çok birimi adlandıran yazılış profille çözülür, yoksa sorulur',
    () {
      const cases = <(String, String?, double, List<String>)>[
        ('lunch 50 kr', 'en', 50, ['SEK', 'NOK', 'DKK']),
        ('kr. 50 lunch', 'en', 50, ['SEK', 'NOK', 'DKK']),
        ('lunch 90 kroner', 'en', 90, ['NOK', 'DKK']),
        ('lunch 50 de lei', 'en', 50, ['RON']),
        ('lunch 20 Fr.', 'en', 20, ['CHF']),
        ('déjeuner 20 francs', 'fr', 20, ['CHF']),
        ('lunch 40 dirham', 'en', 40, ['AED']),
        ('lunch 40 Dhs', 'en', 40, ['AED']),
        ('almuerzo 200 pesos', 'es', 200, ['MXN']),
      ];
      for (final (raw, lang, amount, profiles) in cases) {
        test(raw, () {
          final e = _one(raw, languageCode: lang);
          expect(e.type, CaptureType.expense);
          expect(e.amount, amount);
          for (final p in profiles) {
            expect(captureExplicitCurrencyCode(raw, profileCurrency: p), p);
            expect(captureCurrencyMatches(e, p), isTrue, reason: p);
          }
          // Profil seçemiyorsa birim uydurulmaz: gösterimde yok, kayıtta ret.
          expect(captureExplicitCurrencyCode(raw), isNull);
          for (final p in ['EUR', 'USD', 'TRY', 'GBP']) {
            expect(
              captureExplicitCurrencyCode(raw, profileCurrency: p),
              isNull,
              reason: p,
            );
            expect(captureCurrencyMatches(e, p), isFalse, reason: p);
          }
        });
      }

      test('"kronor" İsveç kronudur; Norveç profilinde kaydedilmez', () {
        final e = _one('lunch 120 kronor', languageCode: 'en');
        expect(captureCurrencyMatches(e, 'NOK'), isFalse);
        expect(captureCurrencyMatches(e, 'SEK'), isTrue);
      });

      test('"50 de lei" tutarı lei\'ye bitişik sayıdır, ilk sayı değil', () {
        // İnceleme: önce "2 cafele 50 de lei" RON profilinde 2 yazıyordu.
        for (final raw in ['2 cafele 50 de lei', 'taxi 3 km, 40 de lei']) {
          for (final e in parseQuickCapture(raw, languageCode: 'en')) {
            if (!_money(e)) continue;
            // Ya bitişik tutar ya da sorulur; ilk sayı (2, 3) asla.
            expect(e.amount, anyOf(50, 40, isNull), reason: raw);
          }
        }
      });

      test('binlik görünümlü yerel tutar sorulur, uydurulmaz', () {
        for (final raw in [
          'lunch 1.500 Ft',
          'lunch 1.500 kr',
          'lunch 1,500 lei',
        ]) {
          final e = _one(raw, languageCode: 'en');
          expect(e.amount, isNull, reason: raw);
        }
      });
    },
  );

  group('inceleme: gerçek tutar bozulmaz, Arapça ekli biçim okunur', () {
    for (final (raw, lang, amount) in <(String, String, double)>[
      ('Il 12 lei compie gli anni, regalo 40 euro', 'it', 40),
      ('Zahnarzt 1 Krone 650 €', 'de', 650),
    ]) {
      test(raw, () {
        expect(captureExplicitCurrencyCode(raw.split(', ').last), 'EUR');
        final money = parseQuickCapture(raw, languageCode: lang).where(_money);
        expect(money.map((e) => e.amount), everyElement(amount), reason: raw);
      });
    }

    test('cümle ortasındaki "lei" hiçbir profilde kaydedilmez', () {
      for (final raw in [
        'am dat 15 lei pe cafea',
        '2 cafele 15 lei azi',
        '2 cafele 15 lei și un covrig',
        '2 cafele 15 lei (cash)',
        '2 cafele 15 lei 2 persoane',
        'cafea 2 buc 15 LEI azi',
      ]) {
        final e = _one(raw, languageCode: 'en');
        for (final p in ['RON', 'EUR', 'USD']) {
          expect(captureCurrencyMatches(e, p) && _money(e), isFalse);
        }
      }
      // Yapıştırılmış bölünmez boşluk USD'ye düşmez, RON profilinde okunur.
      const nbsp = 'lunch 50\u00A0de\u00A0lei';
      expect(captureExplicitCurrencyCode(nbsp, profileCurrency: 'USD'), isNull);
      expect(captureExplicitCurrencyCode(nbsp, profileCurrency: 'RON'), 'RON');
    });

    // Son inceleme: çıplak "lei" her yazılışta sorulur; okunan tek biçim
    // "<sayı> de lei"dir (her boşluk, her harf büyüklüğü) ya da "RON".
    test('çıplak "lei" hiçbir yazılışta tutar yazmaz', () {
      for (final raw in [
        'lunch 30 lei',
        'cafea 15 lei.',
        'cafea 15 LEI',
        'cafea 15 Lei',
        'cafea 15lei',
        'cafea 15  lei',
        'cafea 15 \t lei',
        'cafea 15\u00A0 lei',
        'cafea 15 lEi',
        'cafea 15\u200Blei',
        'cafea 50 de\u200Blei',
        'cafea 50de lei',
        'Ne ha pagati 30 lei.',
        'Compie gli anni il 12 lei',
      ]) {
        for (final e in parseQuickCapture(raw, languageCode: 'en')) {
          for (final p in ['RON', 'MDL', 'EUR', 'USD', 'TRY']) {
            expect(
              _money(e) && captureCurrencyMatches(e, p),
              isFalse,
              reason: '$raw · $p',
            );
          }
        }
        for (final p in [null, 'RON', 'EUR']) {
          expect(
            captureExplicitCurrencyCode(raw, profileCurrency: p),
            isNull,
            reason: '$raw · $p',
          );
        }
      }
    });

    test('"<sayı> de lei" her boşluk ve harf büyüklüğüyle okunur', () {
      for (final raw in [
        'paid 50 de lei',
        'paid 50 de  lei',
        'paid 50  de lei',
        'paid 50 de\u00A0 lei',
        'paid 50 DE LEI',
        'paid 50 de LEI',
        'paid 50 De Lei',
        'cafea 50 de lei azi',
      ]) {
        final e = _one(raw, languageCode: 'en');
        expect(e.type, CaptureType.expense, reason: raw);
        expect(e.amount, 50, reason: raw);
        expect(captureCurrencyMatches(e, 'RON'), isTrue, reason: raw);
        expect(captureCurrencyMatches(e, 'MDL'), isTrue, reason: raw);
        for (final p in ['EUR', 'USD', 'TRY']) {
          expect(captureCurrencyMatches(e, p), isFalse, reason: '$raw · $p');
        }
        expect(captureExplicitCurrencyCode(raw, profileCurrency: 'RON'), 'RON');
      }
      // "RON" yazılırsa okunur.
      final ron = _one('cafea 15 RON', languageCode: 'en');
      expect(ron.amount, 15);
      expect(captureCurrencyMatches(ron, 'RON'), isTrue);
    });

    test('درهم ve ريال ekli biçimleriyle profille çözülür', () {
      for (final (raw, code) in [
        ('غداء 40 درهم', 'AED'),
        ('غداء 30 درهماً', 'AED'),
        ('غداء 50 ريالاً', 'SAR'),
      ]) {
        expect(captureExplicitCurrencyCode(raw, profileCurrency: code), code);
        expect(captureExplicitCurrencyCode(raw, profileCurrency: 'EUR'), null);
      }
    });
  });

  group('"dólares" dolardır: yerin doları ya da ABD doları', () {
    test('peso, avro ve ABD profilinde', () {
      for (final raw in ['almuerzo 20 dólares', 'gasté 20 dólares']) {
        final e = _one(raw, languageCode: 'es');
        expect(e.type, CaptureType.expense, reason: raw);
        expect(e.amount, 20, reason: raw);
        expect(captureExplicitCurrencyCode(raw), 'USD');
        expect(captureCurrencyMatches(e, 'USD'), isTrue);
        // Meksika'da "dólares" ABD dolarıdır, peso değil.
        expect(captureCurrencyMatches(e, 'MXN'), isFalse);
        expect(captureCurrencyMatches(e, 'EUR'), isFalse);
      }
    });

    test('Kanada profilinde Kanada dolarıdır, "USD" yazıldıysa değil', () {
      final e = _one('almuerzo 20 dólares', languageCode: 'es');
      expect(captureCurrencyMatches(e, 'CAD'), isTrue);
      final usd = _one('almuerzo 20 dólares USD', languageCode: 'es');
      expect(captureCurrencyMatches(usd, 'CAD'), isFalse);
    });
  });

  group('sözcük olan işaret para sayılmaz (gündelik ad karşı örnekleri)', () {
    const cases = <(String, String)>[
      ('walked 500 ft', 'en'),
      ('climbed 3000 ft today', 'en'),
      ('the wall is 6 ft', 'en'),
      ('alle 5 lei è uscita', 'it'),
      ('dalle 9 lei lavora', 'it'),
      ('con lei 2 caffè', 'it'),
      ('Termin Fr. 14 Uhr', 'de'),
      ('Fr 3 Stunden Sport', 'de'),
      ('am Rand 5 km gelaufen', 'de'),
      ('mi peso 70 kg', 'es'),
      ('Kreis 3 Kr', 'de'),
      // İnceleme karşı örnekleri: zamir, saat, cuma, kulüp.
      ('Alle 5 lei è uscita', 'it'),
      ('alle 17:30 lei arriva', 'it'),
      ('Gym Mo-Do 8-18 Fr 8-14', 'de'),
      ('برشلونة 2 ريال مدريد 1', 'ar'),
      ('برشلونة 3 ريال سوسيداد 1', 'ar'),
      ('Gym Mo-Do 8-18 Fr. 8-14', 'de'),
      // Cümle ortasındaki "lei" sorulur: ne ilk sayı ne profilin birimi.
      ('am dat 15 lei pe cafea', 'en'),
      ('2 cafele 15 lei azi', 'en'),
      ('Il 12 lei compie gli anni', 'it'),
    ];
    for (final (raw, lang) in cases) {
      test(raw, () {
        for (final e in parseQuickCapture(raw, languageCode: lang)) {
          expect(_money(e), isFalse, reason: '$raw → ${e.type}');
        }
        for (final c in parseCaptureCandidates(
          raw,
          now: _now,
          languageCode: lang,
        )) {
          expect(
            c.kind == CandidateKind.expense || c.kind == CandidateKind.income,
            isFalse,
            reason: '$raw → ${c.kind}',
          );
        }
      });
    }
  });

  group('gün sırası: yer bilinir ama sıra bilinmezse sorulur', () {
    test('ABD İspanyolcası ve Singapur Çincesi', () {
      expect(captureDayFirst(languageCode: 'es', countryCode: 'US'), isNull);
      expect(captureDayFirst(languageCode: 'zh', countryCode: 'SG'), isNull);
      expect(captureDayFirst(languageCode: 'es', countryCode: 'ES'), isTrue);
      expect(captureDayFirst(languageCode: 'es', countryCode: 'MX'), isTrue);
    });

    test('Çincede gün sırasını yer seçer (sohbet ve Nehir yolu)', () {
      CaptureDay day(String? country, {bool? dayFirst = true}) => captureDayOf(
        '10/11 120元',
        now: _now,
        dayFirst: dayFirst,
        languageCode: 'zh',
        countryCode: country,
      );
      expect(day('HK').date, DateTime(2026, 11, 10));
      expect(day('MO').date, DateTime(2026, 11, 10));
      expect(day('CN').date, DateTime(2026, 10, 11));
      expect(day('TW').date, DateTime(2026, 10, 11));
      // Yer yoksa Çince ay önce kalır (eski davranış).
      expect(day(null).date, DateTime(2026, 10, 11));
      expect((day('SG').open, day('SG').date), (true, null));
      // Tek okuması olan tarih Singapur'da da çözülür.
      final one = captureDayOf(
        '13/11 120元',
        now: _now,
        languageCode: 'zh',
        countryCode: 'SG',
      );
      expect((one.open, one.date), (false, DateTime(2026, 11, 13)));
    });

    test('Japonca ve Korece yerden bağımsız ay önce', () {
      for (final lang in ['ja', 'ko']) {
        for (final country in [null, 'JP', 'KR', 'US']) {
          final d = captureDayOf(
            '10/11 2000円',
            now: _now,
            dayFirst: true,
            languageCode: lang,
            countryCode: country,
          );
          expect(d.date, DateTime(2026, 10, 11), reason: '$lang-$country');
        }
      }
    });

    test('saidDays yerin gün sırasını taşır', () {
      final hk = saidDays(
        '10/11 120元',
        now: _now,
        languageCode: 'zh',
        countryCode: 'HK',
      );
      expect(hk.days.keys, [DateTime(2026, 11, 10)]);
      final cn = saidDays(
        '10/11 120元',
        now: _now,
        languageCode: 'zh',
        countryCode: 'CN',
      );
      expect(cn.days.keys, [DateTime(2026, 10, 11)]);
    });

    test('ABD İspanyolcasında iki okuması olan tarih sorulur', () {
      final d = captureDayOf(
        '05/06 almuerzo 20 dólares',
        now: _now,
        dayFirst: captureDayFirst(languageCode: 'es', countryCode: 'US'),
        languageCode: 'es',
      );
      expect((d.open, d.date), (true, null));
    });
  });

  // Her dil ailesinden bir dil: birim kendi birimiyle okunur, olumsuz cümle
  // kayıt olmaz, saat söylenen cümlede saat asla miktar olmaz.
  const families =
      <
        String,
        ({
          List<(String, CaptureType, double, String)> unit,
          List<String> negation,
          List<String> clock,
        })
      >{
        // Cermen
        'de': (
          unit: [
            ('500 ml Wasser getrunken', CaptureType.water, 500, 'ml'),
            ('7 Stunden geschlafen', CaptureType.sleep, 7, 'saat'),
          ],
          negation: [
            'Heute keinen Kaffee getrunken',
            'habe nicht 8 Stunden geschlafen',
            'kein Wasser getrunken 2 Liter',
          ],
          clock: ['um 14 Uhr 2 Kaffee', 'um 14:30 500 ml Wasser'],
        ),
        // Roman
        'es': (
          unit: [
            ('bebí 2 vasos de agua', CaptureType.water, 500, 'ml'),
            ('dormí 7 horas', CaptureType.sleep, 7, 'saat'),
          ],
          negation: [
            'no dormí 7 horas',
            'no bebí 2 vasos de agua',
            'nunca duermo 7 horas',
          ],
          clock: ['a las 3 bebí 2 vasos de agua'],
        ),
        'fr': (
          unit: [('dormi 8 heures', CaptureType.sleep, 8, 'saat')],
          negation: ["je n'ai pas dormi 8 heures", "pas bu 2 litres d'eau"],
          clock: ["à 14h30 bu 2 litres d'eau"],
        ),
        'it': (
          unit: [('dormito 7 ore', CaptureType.sleep, 7, 'saat')],
          negation: ['non ho dormito 7 ore'],
          clock: ["alle 14 bevuto 2 bicchieri d'acqua"],
        ),
        'pt': (
          unit: [('dormi 8 horas', CaptureType.sleep, 8, 'saat')],
          negation: ['não dormi 8 horas'],
          clock: ['às 15h bebi 2 copos de água'],
        ),
        // Slav
        'pl': (
          unit: [('spałem 7 godzin', CaptureType.sleep, 7, 'saat')],
          negation: ['nie spałem 7 godzin'],
          clock: ['o 14:00 wypiłem 2 litry wody'],
        ),
        // Avustronezya
        'id': (
          unit: [('tidur 7 jam', CaptureType.sleep, 7, 'saat')],
          negation: ['tidak tidur 7 jam', 'belum minum 2 gelas air'],
          clock: ['jam 3 minum 2 gelas air'],
        ),
        // Hint-Ari
        'hi': (
          unit: [('7 घंटे सोया', CaptureType.sleep, 7, 'saat')],
          negation: ['7 घंटे नहीं सोया'],
          clock: ['शाम 5 बजे 2 गिलास पानी पिया'],
        ),
        // Sami
        'ar': (
          unit: [('نمت 7 ساعات', CaptureType.sleep, 7, 'saat')],
          negation: ['لم أنم 7 ساعات', 'ما نمت 7 ساعات'],
          clock: ['الساعة 3 شربت 2 لتر ماء'],
        ),
        // Japon, Kore, Çin
        'ja': (
          unit: [('7時間寝た', CaptureType.sleep, 7, 'saat')],
          negation: ['7時間寝なかった'],
          clock: ['午後3時に水を500ml飲んだ'],
        ),
        'ko': (
          unit: [('7시간 잤다', CaptureType.sleep, 7, 'saat')],
          negation: ['7시간 안 잤다', '7시간 못 잤다'],
          clock: ['오후 3시에 물 500ml 마셨다'],
        ),
        'zh': (
          unit: [
            ('睡了7小时', CaptureType.sleep, 7, 'saat'),
            ('喝了500毫升水', CaptureType.water, 500, 'ml'),
          ],
          negation: ['没睡7小时', '没有喝500毫升水'],
          clock: ['下午3点喝了500毫升水'],
        ),
      };

  group('dil aileleri: birim, olumsuzluk, saat', () {
    for (final MapEntry(key: lang, value: f) in families.entries) {
      for (final (raw, type, amount, unit) in f.unit) {
        test('$lang birim: $raw', () {
          final e = _one(raw, languageCode: lang);
          expect((e.type, e.amount, e.unit), (type, amount, unit));
        });
      }
      for (final raw in f.negation) {
        test('$lang olumsuz kayıt değildir: $raw', () {
          final e = _one(raw, languageCode: lang);
          expect(e.type, CaptureType.unknown);
          for (final c in parseCaptureCandidates(
            raw,
            now: _now,
            languageCode: lang,
          )) {
            expect(c.canPersist, isFalse, reason: '${c.kind} ${c.amount}');
          }
        });
      }
      for (final raw in f.clock) {
        // Bu dillerde saat ifadesi henüz okunmaz: tahmin edilmez, sorulur.
        test('$lang saat miktar olmaz, sorulur: $raw', () {
          final e = _one(raw, languageCode: lang);
          expect(e.type, CaptureType.unknown);
          for (final c in parseCaptureCandidates(
            raw,
            now: _now,
            languageCode: lang,
          )) {
            expect(c.canPersist, isFalse, reason: '${c.kind} ${c.amount}');
          }
        });
      }
    }
  });
}
