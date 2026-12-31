// L2-058 — clear entries that were asked about or lost, and payments that come
// back that were offered as one expense.
import 'package:flutter_test/flutter_test.dart';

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
    ('en', 'took a nap 30 min', 'sleep 0.5 h'),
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
    ('tr', 'Adobe yıllık üyelik yenilendi, 5.499 TL tek çekim'),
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
}
