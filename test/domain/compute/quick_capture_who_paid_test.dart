// L2-058 — who pays decides the direction of the money: another person who is
// only named in the sentence does not turn a payment of one's own into income;
// where the words leave it open, the app asks.
import 'package:flutter_test/flutter_test.dart';

import '../../support/amount_measurement.dart';

void main() {
  for (final (lang, text, want) in [
    // One's own payment.
    (
      'en',
      'took a client to lunch and paid the bill 80 dollars',
      'expense 80 USD',
    ),
    ('en', 'saw my tenant and sent the rent 500 dollars', 'expense 500 USD'),
    ('en', 'client dinner paid the bill 120 dollars', 'expense 120 USD'),
    ('en', 'told my tenant I paid the invoice 90 dollars', 'expense 90 USD'),
    (
      'en',
      'asked my employer and paid the invoice 60 dollars',
      'expense 60 USD',
    ),
    ('en', 'for my client sent flowers 50 dollars', 'expense 50 USD'),
    ('en', 'to my tenant sent 200 dollars', 'expense 200 USD'),
    ('en', 'lunch with a client paid the bill 80 dollars', 'expense 80 USD'),
    ('en', 'as a tenant I paid the rent 900 dollars', 'expense 900 USD'),
    ('en', 'my tenant left and I paid the bill 90 dollars', 'expense 90 USD'),
    ('en', 'the rent was paid 800 dollars', 'expense 800 USD'),
    ('en', 'the shop sold me a jacket for 80 dollars', 'expense 80 USD'),
    ('en', 'ticket sold by a stranger 90 dollars', 'expense 90 USD'),
    ('tr', 'kiracıya 500 lira gönderdim', 'expense 500 TRY'),
    ('tr', 'kiracım aradı kirayı yatırdım 5000 lira', 'expense 5000 TRY'),
    ('tr', 'müşteriye hediye gönderdik 400 lira', 'expense 400 TRY'),
    // The other person acts, or it is one's own pay.
    ('en', 'my tenant sent the rent, 900 dollars', 'income 900 USD'),
    ('tr', 'müşteri 850 euro gönderdi', 'income 850 EUR'),
    ('en', 'the client wired 400 dollars', 'income 400 USD'),
    ('en', 'a client from Berlin wired 2000 euros', 'income 2000 EUR'),
    ('en', 'new client just sent 450 euros', 'income 450 EUR'),
    ('en', 'yesterday my tenant deposited 900 dollars', 'income 900 USD'),
    (
      'en',
      'this morning my tenant sent the rent 900 dollars',
      'income 900 USD',
    ),
    ('en', 'my employer wired my salary 3000 dollars', 'income 3000 USD'),
    ('en', 'we finally got paid 300 dollars', 'income 300 USD'),
    ('en', 'my invoice got paid 300 dollars', 'income 300 USD'),
    ('en', 'on friday got paid 300 dollars', 'income 300 USD'),
    ('en', 'sold the couch to a neighbor for 300 dollars', 'income 300 USD'),
    ('en', 'grandma gave me 50 dollars', 'income 50 USD'),
    ('tr', 'kiracı 12 bin lira kirayı yatırdı', 'income 12000 TRY'),
    ('tr', 'kiracım nihayet kirayı yatırdı 9000 lira', 'income 9000 TRY'),
    ('tr', 'patrondan bugün maaş 30000 lira geldi', 'income 30000 TRY'),
    ('tr', 'babamdan bana 500 lira geldi', 'income 500 TRY'),
    ('tr', 'bana 500 lira geldi', 'income 500 TRY'),
  ]) {
    test('[$lang] $text', () {
      for (final read in [amountsOfQuickEntry, amountsOnCard]) {
        final got = read(text, lang);
        expect(got.records, [want]);
        expect(got.asked, isEmpty);
      }
    });
  }

  for (final (lang, text) in [
    ('en', 'my tenant called and sent the rent 900 dollars'),
    ('en', 'my client said she sent 300 dollars'),
    ('en', 'customer service sent a replacement 30 dollars'),
    ('en', 'my tenant sent the rent and I paid the plumber 90 dollars'),
    ('en', 'the plumber got paid 80 dollars'),
    ('en', 'got paid and spent 80 dollars on dinner'),
    ('en', 'my friend sent me 50 dollars for the tickets I bought'),
    ('en', 'paid the nanny her salary 500 dollars'),
    ('en', 'paid income tax 400 dollars'),
    ('en', 'got my cleaner a bonus 50 dollars'),
    ('tr', 'patron için çiçek yolladı 300 lira'),
    ('tr', 'müşteri hizmetleri 300 lira gönderdi'),
    ('tr', 'kiracı kirayı gönderdi ben de faturayı ödedim 300 lira'),
    ('tr', 'çalışana maaş verdim 20000 lira'),
    ('tr', 'eczaneden ilaç 300 lira geldi'),
    ('tr', 'yemek bana 500 lira geldi'),
  ]) {
    test('asked: [$lang] $text', () {
      for (final read in [amountsOfQuickEntry, amountsOnCard]) {
        final got = read(text, lang);
        expect(got.records, isEmpty);
        expect(got.asked, hasLength(1));
      }
    });
  }

  group('a payment that comes back', () {
    for (final (lang, text, want) in [
      ('en', 'paid the babysitter 50 dollars a week', 'expense 50 USD'),
      ('en', 'piano lessons cost me 50 dollars a week', 'expense 50 USD'),
      ('en', 'sent my mother 200 dollars a month', 'expense 200 USD'),
      ('tr', 'bakıcıya aylık 20000 lira ödedim', 'expense 20000 TRY'),
      ('tr', 'piyano dersi haftalık 500 lira ödedim', 'expense 500 TRY'),
      // Still a subscription.
      ('en', 'paid for spotify, 12 dollars a month', 'subscription 12 USD'),
      (
        'en',
        "paid for my son's spotify, 6 dollars a month",
        'subscription 6 USD',
      ),
      (
        'en',
        'swim lessons membership 50 dollars a month',
        'subscription 50 USD',
      ),
      ('tr', 'spotify aylık 99 lira ödedim', 'subscription 99 TRY'),
      ('tr', 'otopark aboneliği aylık 900 lira ödedim', 'subscription 900 TRY'),
    ]) {
      test('[$lang] $text', () {
        final got = amountsOnCard(text, lang);
        expect(got.records, [want]);
        expect(got.asked, isEmpty);
      });
    }
    for (final (lang, text) in [
      ('en', 'I spend 50 dollars a week on lunch'),
      ('tr', 'piyano dersine her hafta 500 lira veriyorum'),
    ]) {
      test('a habit is asked: [$lang] $text', () {
        final got = amountsOnCard(text, lang);
        expect(got.records, isEmpty);
        expect(got.asked, ['expense']);
      });
    }
  });
}
