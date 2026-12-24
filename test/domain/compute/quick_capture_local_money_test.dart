// L2-059: yerel para kuralları. Hiçbir tutar sessizce yanlış birimle ya da
// yanlış büyüklükle yazılmaz: iki türlü okunan sorulur, tanınmayan kaydedilmez.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/features/finance/domain/services/currency_service.dart';

CapturedEntry _one(String raw, {String? languageCode}) {
  final r = parseQuickCapture(raw, languageCode: languageCode);
  expect(r, hasLength(1), reason: raw);
  return r.single;
}

void main() {
  group('harf önekli dolar ABD doları değildir', () {
    // Önce: "CL$ 5000" ABD doları 5000 okunuyor, USD profilinde kaydediliyordu.
    const cases = [
      r'CL$ 5000 almuerzo',
      r'AR$1500 lunch',
      r'AR$ 1.500 supermercado',
      r'COP$ 20000 almuerzo',
      r'NT$ 300 dinner',
      r'lunch 300 UY$',
    ];
    for (final raw in cases) {
      test(raw, () {
        final e = _one(raw);
        // Tanınmayan birim kayıt olmaz: hiçbir profilde kaydedilmez.
        expect(e.type, CaptureType.unknown);
        expect(captureExplicitCurrencyCode(raw), isNull);
        expect(
          captureExplicitCurrencyCode(raw, profileCurrency: 'USD'),
          isNull,
        );
      });
    }
  });

  group('ABD doları ve reali olduğu gibi kalır', () {
    const cases = {
      r'US$ 20 lunch': ('USD', 20.0),
      r'$20 lunch': ('USD', 20.0),
      r'lunch 20 USD': ('USD', 20.0),
      r'R$ 120 mercado': ('BRL', 120.0),
    };
    for (final MapEntry(key: raw, value: (code, amount)) in cases.entries) {
      test(raw, () {
        final e = _one(raw);
        expect(e.type, CaptureType.expense);
        expect(e.amount, amount);
        expect(captureExplicitCurrencyCode(raw), code);
        expect(captureCurrencyMatches(e, code), isTrue);
      });
    }
  });

  group('sterlin bir para birimidir', () {
    const cases = {
      '£12 lunch': 'en',
      'lunch 12£': 'en',
      '12 GBP lunch': 'en',
      'lunch 12 sterling': 'en',
      '12 quid on lunch': 'en',
      '12 sterlin yemek': 'tr',
      'öğle yemeği 12 sterlin': 'tr',
    };
    for (final MapEntry(key: raw, value: lang) in cases.entries) {
      test(raw, () {
        final e = _one(raw, languageCode: lang);
        expect(e.type, CaptureType.expense);
        expect(e.amount, 12);
        expect(e.confident, isTrue);
        expect(captureExplicitCurrencyCode(raw), 'GBP');
        expect(captureCurrencyMatches(e, 'GBP'), isTrue);
        expect(captureCurrencyMatches(e, 'TRY'), isFalse);
        expect(captureCurrencyMatches(e, 'USD'), isFalse);
      });
    }

    test('ağırlık sözü yoksa "pounds" sterlindir ve sorulmaz', () {
      for (final raw in [
        'spent 12 pounds on lunch',
        'Bus pass 45 pounds',
        'sent 35 pounds to Emma for the gift',
      ]) {
        final e = _one(raw, languageCode: 'en');
        expect(e.type, CaptureType.expense, reason: raw);
        expect(e.confident, isTrue, reason: raw);
        expect(captureExplicitCurrencyCode(e.raw), 'GBP', reason: raw);
      }
    });

    for (final raw in [
      'lost 2 pounds this week',
      'bought 2 pounds of apples',
      'I weigh 150 pounds',
      'deadlift 200 pounds',
      'benched 135 pounds for 5 reps',
      'carried 50 pounds of groceries',
    ]) {
      test('ağırlık para sayılmaz: $raw', () {
        final e = _one(raw, languageCode: 'en');
        expect(e.type, isNot(CaptureType.expense), reason: '$e');
        expect(e.type, isNot(CaptureType.income), reason: '$e');
      });
    }

    test('"£1,500 rent" binliktir', () {
      final e = _one('£1,500 rent', languageCode: 'en');
      expect(e.amount, 1500);
      expect(_one('£1,500 rent').amount, 1500);
    });
  });

  group('profilde seçilebilen her para birimi kodla yazılabilir', () {
    for (final code in CurrencyService.supportedCurrencies) {
      test(code, () {
        final raw = 'market 120 $code';
        final e = _one(raw);
        expect(e.type, CaptureType.expense);
        expect(e.amount, 120);
        expect(captureExplicitCurrencyCode(raw), code);
        expect(captureCurrencyMatches(e, code), isTrue);
        final other = code == 'TRY' ? 'USD' : 'TRY';
        expect(captureCurrencyMatches(e, other), isFalse);
      });
    }

    test('yeni kodlarda binlik görünümlü sayı sorulur, uydurulmaz', () {
      for (final raw in ['market 1.500 CHF', 'market 1,500 SEK']) {
        final e = _one(raw);
        expect(e.amount, isNull, reason: raw);
      }
    });
  });

  group('dolar işareti yerin dolarıdır', () {
    test(r'"$20" Kanada profilinde Kanada dolarıdır', () {
      final e = _one(r'$20 lunch');
      expect(captureExplicitCurrencyCode(e.raw, profileCurrency: 'CAD'), 'CAD');
      expect(captureCurrencyMatches(e, 'CAD'), isTrue);
      expect(captureCurrencyMatches(e, 'USD'), isTrue);
      expect(captureCurrencyMatches(e, 'TRY'), isFalse);
    });

    test(r'"C$ 20" ve "A$ 20" kendi dolarlarıdır', () {
      expect(captureExplicitCurrencyCode(r'C$ 20 lunch'), 'CAD');
      expect(captureExplicitCurrencyCode(r'A$ 20 lunch'), 'AUD');
      expect(captureCurrencyMatches(_one(r'C$ 20 lunch'), 'USD'), isFalse);
      expect(captureCurrencyMatches(_one(r'C$ 20 lunch'), 'CAD'), isTrue);
    });

    test('"USD" açıkça yazıldıysa Kanada profilinde kaydedilmez', () {
      final e = _one('lunch 20 USD');
      expect(captureCurrencyMatches(e, 'CAD'), isFalse);
      expect(captureExplicitCurrencyCode(e.raw, profileCurrency: 'CAD'), 'USD');
    });
  });

  group('k binlik çarpandır', () {
    // Önce: "$1.5k" 1,5 dolar okunuyordu.
    const thousands = {
      r'$1.5k lunch': 1500.0,
      r'1.5k lunch $': 1500.0,
      r'spent $2k on rent': 2000.0,
      '3K TL kira': 3000.0,
    };
    for (final MapEntry(key: raw, value: amount) in thousands.entries) {
      test(raw, () {
        final e = _one(raw);
        expect(e.type, CaptureType.expense);
        expect(e.amount, amount);
      });
    }

    test(r'"$1.2m" milyondur', () {
      expect(_one(r'$1.2m house').amount, 1200000);
    });
  });

  group('değişmeyenler', () {
    const cases = {
      ('1.500 TL market', 'tr'): 1500.0,
      ('1.500 TL market', null): 1500.0,
      ('1.500,50 TL kira', 'tr'): 1500.5,
      ('1,500.50 USD rent', 'en'): 1500.5,
      ('120元 午饭', 'zh'): 120.0,
      ('5 bin TL kira', 'tr'): 5000.0,
    };
    for (final MapEntry(key: (raw, lang), value: amount) in cases.entries) {
      test(raw, () {
        expect(_one(raw, languageCode: lang).amount, amount);
      });
    }

    test('"1,500 TL" ve dil bilinmeyen "1.500 EUR" sorulur', () {
      expect(_one('market 1,500 TL', languageCode: 'tr').amount, isNull);
      expect(_one('1.500 EUR').amount, isNull);
    });
  });

  group('L2-059: pension and a bare sterling amount after a comma', () {
    final now = DateTime(2026, 12, 14, 12);
    for (final (raw, amount) in <(String, double)>[
      ('My pension came in today, £640', 640),
      (r'My pension came in today, $640', 640),
      ('my pension came in, 1,320 pounds', 1320),
      ('emekli maaşım yattı, 18.000 TL', 18000),
    ]) {
      test(raw, () {
        final c = parseCaptureCandidates(raw, now: now, languageCode: 'en');
        expect(c.single.kind, CandidateKind.income, reason: '$c');
        expect(c.single.amount, amount);
        expect(c.single.needsReview, isFalse);
      });
    }
  });

  group('L2-059 reviews: dollars on a peso profile, K, weights, bills', () {
    test('MXN: a bare \$ is a peso, the word "dollars" stays USD', () {
      expect(
        captureExplicitCurrencyCode(r'tacos $120', profileCurrency: 'MXN'),
        'MXN',
      );
      for (final raw in ['paid 50 dollars for lunch', 'lunch 20 bucks']) {
        expect(
          captureExplicitCurrencyCode(raw, profileCurrency: 'MXN'),
          'USD',
          reason: raw,
        );
      }
      expect(
        captureExplicitCurrencyCode(
          'paid 50 dollars for lunch',
          profileCurrency: 'CAD',
        ),
        'CAD',
      );
    });

    test('"K-cups" and "K-pop" are no thousands', () {
      expect(_one(r'$12 K-cups', languageCode: 'en').amount, 12);
      expect(_one('£20 K-pop album', languageCode: 'en').amount, 20);
      expect(_one(r'laptop $1.5k', languageCode: 'en').amount, 1500);
    });

    for (final raw in [
      'leg press 100 pounds',
      'caught a 5 pound fish',
      'baby was 7 pounds 8 ounces',
      'curls with 30 pounds',
    ]) {
      test('weight, no money: $raw', () {
        final e = _one(raw, languageCode: 'en');
        expect(e.type, isNot(CaptureType.expense), reason: '$e');
        expect(e.type, isNot(CaptureType.income), reason: '$e');
      });
    }

    test('a bill or receipt reads K thousands', () {
      final now = DateTime(2026, 12, 14, 12);
      expect(
        parseCaptureCandidates(
          'elektrik faturası 3K TL',
          now: now,
        ).single.amount,
        3000,
      );
      expect(
        parseCaptureCandidates('dekont 1.5k TL', now: now).single.amount,
        1500,
      );
    });
  });
}
