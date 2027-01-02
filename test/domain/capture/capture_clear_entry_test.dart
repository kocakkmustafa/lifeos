// L2-058 — clear entries that were asked about or lost, and payments that come
// back that were offered as one expense.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/compute/quick_capture_clear.dart';

import '../../support/amount_measurement.dart';

void main() {
  for (final (lang, text, record) in [
    // The clock time is not a second amount.
    ('en', 'drank a cappuccino at 3pm', 'caffeine 1 count'),
    ('tr', 'ofiste iki çay içtim saat 3 gibi', 'caffeine 2 count'),
    ('en', 'had two coffees at 10:30', 'caffeine 2 count'),
    ('en', 'took a 2 hour nap this afternoon', 'sleep 2 h'),
    ('en', 'took a nap for half an hour', 'sleep 0.5 h'),
    ('tr', 'bi bardak su', 'water 250 ml'),
    (
      'en',
      'the car repair ended up costing me 1.3k dollars',
      'expense 1300 USD',
    ),
    ('tr', 'arabaya 1,5k liralık benzin koydum', 'expense 1500 TRY'),
    ('tr', 'arabaya benzin koydum 500 lira', 'expense 500 TRY'),
    ('en', 'took a nap at 3pm for 2 hours', 'sleep 2 h'),
    ('tr', '3 elbise sattık toplam 720 lira', 'income 720 TRY'),
    // A nap without a length of its own takes nothing from the rest.
    ('en', 'took a nap and paid 600 dollars', 'expense 600 USD'),
    ('en', 'took a nap and paid six hundred dollars', 'expense 600 USD'),
    ('en', 'took a nap and drank 2 coffees', 'caffeine 2 count'),
    ('en', 'took a nap and walked for 2 hours', 'workout 120 min'),
    ('tr', '3 bi bardak su içtim', 'water 750 ml'),
  ]) {
    test('ready: $text', () {
      final got = amountsOfQuickEntry(text, lang);
      expect(got.records, [record]);
      expect(got.asked, isEmpty);
    });
  }

  // The quick entry has no subscription to offer, and money on an invoice does
  // not say which way it went: both are asked, never offered as ready.
  for (final (lang, text) in [
    ('en', 'my icloud plan renewed for 2.99 dollars'),
    ('en', 'renewed my gym membership, 40 dollars'),
    ('tr', 'icloud aboneliğine 39,99 ₺ gitti yine'),
    ('en', 'Freelance invoice finally cleared: \$1,675.50'),
    // A cost that goes on, money put aside, a fee named beside a sale.
    ('en', 'my gym membership is costing me 60 dollars'),
    ('en', 'the trip almost ended up costing me 300 dollars'),
    ('tr', 'benzin parası koydum 500 lira'),
    ('tr', 'evi sattım toplam aidat 720 lira'),
  ]) {
    test('asked: $text', () {
      final got = amountsOfQuickEntry(text, lang);
      expect(got.records, isEmpty);
      expect(got.asked, isNotEmpty);
    });
  }

  // Still one payment, or nothing: no word here names a membership.
  for (final (lang, text, record) in [
    ('en', 'renewed my passport, 130 dollars', 'expense 130 USD'),
    ('tr', 'telefonu yeniledim, 25000 lira ödedim', 'expense 25000 TRY'),
    ('en', 'paid 12 dollars for a meal plan', 'expense 12 USD'),
  ]) {
    test('one payment: $text', () {
      expect(amountsOfQuickEntry(text, lang).records, [record]);
    });
  }

  test('a clock time is never read as the count', () {
    final got = amountsOfQuickEntry("Dün saat 9'da bir latte içtim", 'tr');
    expect(got.records, isNot(contains('caffeine 9 count')));
  });

  test('a time after or before a nap is not its length', () {
    for (final text in [
      'took a nap after 2 hours',
      'took a nap before my 2 hour flight',
    ]) {
      expect(amountsOfQuickEntry(text, 'en').records, isEmpty, reason: text);
    }
  });

  test('a plan to nap is no record', () {
    expect(
      amountsOfQuickEntry('I will take a 2 hour nap', 'en').records,
      isEmpty,
    );
  });

  // One word more than the closed shape, and the shape does not count.
  group('no part of a sentence is taken for the whole:', () {
    void never(String lang, String text, String kind) {
      for (final (name, read) in [
        ('quick entry', amountsOfQuickEntry),
        ('story card', amountsOnCard),
      ]) {
        expect(
          read(text, lang).records.where((r) => r.startsWith(kind)),
          isEmpty,
          reason: '$name: $text',
        );
      }
    }

    test('a cost or a loss beside a sale is no income', () {
      for (final fee in ['komisyon', 'masraf', 'noter', 'vergi', 'zarar']) {
        for (final item in ['telefon', 'hisse']) {
          never('tr', '$item sattım $fee toplam 720 lira', 'income');
          never('tr', '$item sattım toplam $fee 720 lira', 'income');
          never('tr', '$item sattım toplam 720 lira $fee', 'income');
          never('tr', '$item sattım toplam 720 lira $fee ettim', 'income');
          never('tr', 'toplam 720 lira $fee verip $item sattım', 'income');
        }
      }
      never('tr', 'evi sattım toplam 5000 lira vergi çıktı', 'income');
    });

    test('a cost that did not come is no expense', () {
      for (final word in ['almost', 'nearly', 'practically', 'virtually']) {
        never('en', 'the repair $word ended up costing me 300 dollars', 'exp');
        never('en', '$word the repair ended up costing me 300 dollars', 'exp');
      }
    });

    test('petrol money put aside is no expense', () {
      never('tr', 'benzin fonuna koydum 500 lira', 'expense');
      never('tr', 'benzin zarfına koydum 500 lira', 'expense');
      never('tr', 'benzin hesabına 500 lira koydum', 'expense');
    });

    test('a nap takes no other length', () {
      for (final text in [
        'worked for 3 hours before I took a 30 minute nap',
        'worked 3 hours before a half hour nap',
        'studied 2 hours before I took a nap for 30 minutes',
        'took a nap 2 hours before work',
        'took a nap 30 minutes after lunch',
        'almost took a 2 hour nap',
        'my son took a 2 hour nap',
        'took a 2 hour nap. not really',
      ]) {
        never('en', text, 'sleep');
      }
    });

    test('a nap takes no other record away', () {
      for (final (text, record) in [
        ('paid 20 dollars before I took a 2 hour nap', 'expense 20 USD'),
        ('paid 20 dollars before a 2 hour nap', 'expense 20 USD'),
        (
          'bought lunch for 12 dollars after I took a 30 minute nap',
          'expense 12 USD',
        ),
        (
          'took a nap for 30 minutes after I got 600 dollars salary',
          'income 600 USD',
        ),
        (
          'walked 3000 steps before I took a nap for 30 minutes',
          'steps 3000 steps',
        ),
      ]) {
        expect(amountsOfQuickEntry(text, 'en').records, [record], reason: text);
        expect(amountsOnCard(text, 'en').records, [record], reason: text);
      }
    });

    test('another clause beside it: asked', () {
      never('en', 'had 2 coffees at 3pm and 5pm', 'caffeine');
      never('en', 'had 2 coffees at 3pm. not really', 'caffeine');
      never('en', 'yesterday took a 2 hour nap this afternoon', 'sleep');
      never('en', 'lunch ended up costing me 30 dollars. not really', 'exp');
      never('en', 'Emily said, lunch ended up costing me 30 dollars', 'exp');
      never('tr', 'telefon sattım, toplam 720 lira, vergi 20 lira', 'income');
      never('tr', 'arabaya 500 lira benzin koydum, şaka', 'expense');
    });

    test('a renewal that names its rhythm is the subscription', () {
      final got = amountsOfQuickEntry(
        'Adobe yıllık üyelik yenilendi, 5.499 TL tek çekim',
        'tr',
      );
      expect(got.records, ['subscription 5499 TRY']);
    });

    test('a thing named beside a renewal is one payment', () {
      final got = amountsOfQuickEntry(
        'gym membership renewed, lunch 20 dollars',
        'en',
      );
      expect(got.records, ['expense 20 USD']);
    });
  });

  // The shapes and every way another clause can stand beside them. Inside
  // `captureReadWhole('')` no shape counts: that is the reading without them.
  group('a shape counts only as the whole text:', () {
    const shapes = {
      'en': [
        'took a 2 hour nap',
        'took a nap for 30 minutes',
        'had two coffees at 3pm',
        'four coffees down since 7am',
        'the car repair ended up costing me 300 dollars',
        'my icloud plan renewed for 2.99 dollars',
        'renewed my gym plan for 40 dollars',
        'the invoice finally cleared 600 dollars',
        'rent finally cleared 900 dollars',
        'the payment has cleared 300 dollars',
      ],
      'tr': [
        'bi bardak su içtim',
        'bi fincan kahve',
        'ofiste iki çay içtim saat 3 gibi',
        "iki kahve içtim saat 9'da",
        'arabaya 500 lira benzin koydum',
        'benzin koydum 500 lira',
        'telefon sattım toplam 5000 lira',
        '3 elbise sattım toplam 720 lira',
        'icloud aboneliğine 39,99 ₺ gitti yine',
      ],
    };
    const beside = {
      'en': [
        'slept 7 hours',
        'had 3 teas',
        'paid 20 dollars',
        'I did not pay',
        'not received yet',
        'not really',
      ],
      'tr': [
        '7 saat uyudum',
        '3 çay içtim',
        '20 lira ödedim',
        'parasını almadım',
        'geri aldım',
        'değil',
      ],
    };
    const joins = {
      'en': [' then ', ', then ', ' and ', ' but ', ', ', '. ', '; ', ' so '],
      'tr': [' sonra ', ', sonra ', ' ve ', ' ama ', ', ', '. ', '; ', ' '],
    };
    String told(({List<String> records, List<String> asked}) r) =>
        '${r.records} asked ${r.asked}';
    const readers = {
      'quick entry': amountsOfQuickEntry,
      'story card': amountsOnCard,
    };

    for (final lang in shapes.keys) {
      test('[$lang] beside another clause it changes nothing', () {
        for (final shape in [
          ...shapes[lang]!,
          // Alone it is a subscription in both readers, shape or not.
          if (lang == 'tr') 'Adobe yıllık üyelik yenilendi, 5.499 TL tek çekim',
        ]) {
          for (final other in beside[lang]!) {
            for (final join in joins[lang]!) {
              for (final text in ['$shape$join$other', '$other$join$shape']) {
                for (final MapEntry(key: name, value: read)
                    in readers.entries) {
                  expect(
                    told(read(text, lang)),
                    told(captureReadWhole('', () => read(text, lang))),
                    reason: '$name: $text',
                  );
                }
              }
            }
          }
        }
      });

      test('[$lang] alone it does', () {
        for (final shape in shapes[lang]!) {
          expect(
            readers.values.any(
              (read) =>
                  told(read(shape, lang)) !=
                  told(captureReadWhole('', () => read(shape, lang))),
            ),
            isTrue,
            reason: shape,
          );
        }
      });
    }

    test('both records of two clauses stay', () {
      const text = 'slept 7 hours then rent finally cleared 900 dollars';
      for (final read in readers.values) {
        expect(read(text, 'en').records, ['sleep 7 h', 'expense 900 USD']);
      }
    });

    test('a clause that takes it back: no sure record', () {
      for (final (lang, text) in [
        ('tr', 'telefon sattım toplam 5000 lira ama parasını almadım'),
        ('tr', 'arabaya 500 lira benzin koydum ama henüz ödemedim'),
        (
          'en',
          'the car repair ended up costing me 300 dollars but my wife paid',
        ),
        ('en', 'took a 2 hour nap but not really'),
        ('en', 'had 2 coffees at 3pm but not really'),
      ]) {
        for (final read in readers.values) {
          expect(read(text, lang).records, isEmpty, reason: text);
        }
      }
    });
  });
}
