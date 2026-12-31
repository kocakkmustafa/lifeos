// L2-058 — who pays decides the direction of the money: another person who is
// only named in the sentence does not turn a payment of one's own into income;
// where the words leave it open, the app asks.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/compute/quick_capture_claim.dart';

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
    ('en', 'to my tenant sent 200 dollars', 'expense 200 USD'),
    ('en', 'lunch with a client paid the bill 80 dollars', 'expense 80 USD'),
    ('en', 'as a tenant I paid the rent 900 dollars', 'expense 900 USD'),
    ('en', 'my tenant left and I paid the bill 90 dollars', 'expense 90 USD'),
    ('en', 'the rent was paid 800 dollars', 'expense 800 USD'),
    ('en', 'the shop sold me a jacket for 80 dollars', 'expense 80 USD'),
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

  group('who acts and what is given:', () {
    for (final (lang, text, want) in [
      // Money that came in.
      ('tr', 'kiracı kirayı gönderdi ve kahve 80 lira', 'expense 80 TRY'),
      ('en', 'salary for november 2900 dollars', 'income 2900 USD'),
      ('en', 'wages for the night shift 90 dollars', 'income 90 USD'),
      ('tr', 'kasım için maaş 9000 lira', 'income 9000 TRY'),
      ('tr', 'hesabıma maaş 9000 lira yattı', 'income 9000 TRY'),
      ('tr', 'bankaya maaş 9000 lira yattı', 'income 9000 TRY'),
      ('en', 'my wedding client sent 400 dollars', 'income 400 USD'),
      ('en', 'my consulting client wired 400 dollars', 'income 400 USD'),
      ('en', 'returning customer wired 400 dollars', 'income 400 USD'),
      ('en', 'my existing client wired 400 dollars', 'income 400 USD'),
      ('en', 'good evening my client wired 500 dollars', 'income 500 USD'),
      ('en', 'one of my clients sent 300 dollars', 'income 300 USD'),
      ('en', 'one of my tenants sent the rent 900 dollars', 'income 900 USD'),
      ('tr', 'devletten emekli maaşı 15000 lira geldi', 'income 15000 TRY'),
      ('tr', 'şirketten yılbaşı ikramiyesi 3000 lira geldi', 'income 3000 TRY'),
      ('tr', 'babamdan cep harçlığı 500 lira geldi', 'income 500 TRY'),
      ('tr', 'kardeşim bana 500 lira geldi', 'income 500 TRY'),
      ('tr', 'bankadan faiz 500 lira geldi', 'income 500 TRY'),
      ('en', 'my client Maria sent 300 dollars', 'income 300 USD'),
      ('en', 'my tenant John sent the rent 900 dollars', 'income 900 USD'),
      (
        'en',
        'finished the project and the client wired 400 dollars',
        'income 400 USD',
      ),
      ('en', 'salary got paid 2000', 'income 2000 USD'),
      ('en', 'salary got paid 2000 dollars', 'income 2000 USD'),
      ('en', 'client invoice was paid 200 dollars', 'income 200 USD'),
      ('en', 'a client of mine wired 500 dollars', 'income 500 USD'),
      ('en', 'at work got paid 300 dollars', 'income 300 USD'),
      ('tr', 'işten mesai ücreti 500 lira geldi', 'income 500 TRY'),
      ('tr', 'annemden sürpriz 500 lira geldi', 'income 500 TRY'),
      ('tr', 'kardeşimden doğum günü parası 500 lira geldi', 'income 500 TRY'),
      ('en', 'told me the client sent 700 dollars', 'income 700 USD'),
      ('en', 'a longtime customer deposited 120 dollars', 'income 120 USD'),
      (
        'en',
        'both of my tenants sent the rent 1800 dollars',
        'income 1800 USD',
      ),
      ('en', 'my client in New York wired 640 dollars', 'income 640 USD'),
      ('en', 'my client Anna Smith wired 640 dollars', 'income 640 USD'),
      ('en', 'the client from the bakery sent 90 dollars', 'income 90 USD'),
      ('en', 'after dinner my client wired 500 dollars', 'income 500 USD'),
      ('en', 'today client wired 300 dollars', 'income 300 USD'),
      ('en', 'my client wired 500 dollars and I am happy', 'income 500 USD'),
      ('en', 'my last gig got paid 200 dollars', 'income 200 USD'),
      ('en', 'our invoices were paid 200 dollars', 'income 200 USD'),
      ('en', 'my bonus was paid 200 dollars', 'income 200 USD'),
      ('en', 'for tutoring I got paid 200 dollars', 'income 200 USD'),
      ('en', 'commission got paid 200 dollars', 'income 200 USD'),
      ('en', 'received a tax refund 200 dollars', 'income 200 USD'),
      ('en', 'received my salary 2000 dollars', 'income 2000 USD'),
      ('en', 'received a payment from a client 200 dollars', 'income 200 USD'),
      ('en', 'received 200 dollars from a client', 'income 200 USD'),
      ('en', 'received a rent check 200 dollars', 'income 200 USD'),
      ('en', 'the lottery made me 60 dollars', 'income 60 USD'),
      ('en', 'salary for december 3000 dollars', 'income 3000 USD'),
      ('en', 'salary for my new job 3000 dollars', 'income 3000 USD'),
      ('en', 'paycheck for 2 weeks 300 dollars', 'income 300 USD'),
      ('en', 'client finally paid my invoice 60 dollars', 'income 60 USD'),
      ('en', 'company paid my wages 60 dollars', 'income 60 USD'),
      ('en', 'on friday the agency paid my fee 60 dollars', 'income 60 USD'),
      ('tr', 'kiracım dün kirayı gönderdi 9000 lira', 'income 9000 TRY'),
      ('tr', 'müşteri parayı yolladı 1200 lira', 'income 1200 TRY'),
      ('tr', 'müşteri nihayet ödemeyi yatırdı 1200 lira', 'income 1200 TRY'),
      ('tr', 'patron ikramiye verdi 3000 lira', 'income 3000 TRY'),
      ('tr', 'patron 3000 lira ikramiye verdi', 'income 3000 TRY'),
      ('tr', 'patron bize 500 lira verdi', 'income 500 TRY'),
      ('tr', 'işveren maaşı yatırdı 32000 lira', 'income 32000 TRY'),
      ('tr', 'alıcı kaporayı gönderdi 5000 lira', 'income 5000 TRY'),
      ('tr', 'müşterim hesabıma 700 dolar yolladı', 'income 700 USD'),
      ('tr', 'kiracı depozitoyu yatırdı 12000 lira', 'income 12000 TRY'),
      ('tr', 'şirket yol parası verdi 1500 lira', 'income 1500 TRY'),
      ('tr', 'müşteri çek gönderdi 5000 lira', 'income 5000 TRY'),
      ('tr', 'işveren tazminat yatırdı 50000 lira', 'income 50000 TRY'),
      ('tr', 'işten prim 4000 lira geldi', 'income 4000 TRY'),
      ('tr', 'halamdan bayram parası 1000 lira geldi', 'income 1000 TRY'),
      ('tr', 'sigortadan tazminat 1000 lira geldi', 'income 1000 TRY'),
      ('tr', 'arkadaşımdan hediye 1000 lira geldi', 'income 1000 TRY'),
      ('tr', 'banka faizinden 1000 lira geldi', 'income 1000 TRY'),
      ('tr', "YouTube'dan reklam geliri 1000 lira geldi", 'income 1000 TRY'),
      ('tr', 'devletten doğum yardımı 1000 lira geldi', 'income 1000 TRY'),
      ('tr', "SGK'dan rapor parası 1000 lira geldi", 'income 1000 TRY'),
      ('tr', 'annem bana 700 lira geldi', 'income 700 TRY'),
      ('tr', 'ödeme bana 700 lira geldi', 'income 700 TRY'),
      ('tr', 'babamdan bana 700 lira geldi', 'income 700 TRY'),
      ('tr', 'bugün bana 700 lira geldi', 'income 700 TRY'),
      ('en', 'the rent was paid by my tenant 900 dollars', 'income 900 USD'),
      ('en', 'invoice was paid by the client 900 dollars', 'income 900 USD'),
      ('en', 'I was paid by the client 90 dollars', 'income 90 USD'),
      ('en', 'got paid by Etsy 90 dollars', 'income 90 USD'),
      ('en', 'saw my tenant and the client sent 900 dollars', 'income 900 USD'),
      ('en', 'great client wired 400 dollars', 'income 400 USD'),
      ('en', 'my interior design client deposited 80 dollars', 'income 80 USD'),
      ('en', 'a very happy customer sent 80 dollars', 'income 80 USD'),
      (
        'en',
        'this month both tenants sent rent 1800 dollars',
        'income 1800 USD',
      ),
      ('en', 'every client sent 80 dollars', 'income 80 USD'),
      ('en', 'my first ever customer sent 80 dollars', 'income 80 USD'),
      ('en', 'another client just wired 80 dollars', 'income 80 USD'),
      ('en', 'to celebrate my client sent 80 dollars', 'income 80 USD'),
      ('en', 'for the logo my client sent 80 dollars', 'income 80 USD'),
      (
        'en',
        'to my surprise the tenant sent the rent 80 dollars',
        'income 80 USD',
      ),
      ('en', 'on the way home my client wired 80 dollars', 'income 80 USD'),
      (
        'en',
        'my employer finally deposited my bonus 800 dollars',
        'income 800 USD',
      ),
      ('en', 'my client sent his payment 80 dollars', 'income 80 USD'),
      ('tr', 'kiracı aidatı yatırdı 300 lira', 'income 300 TRY'),
      ('tr', 'kiracıdan aidat 300 lira geldi', 'income 300 TRY'),
      ('tr', 'patron yevmiyemi verdi 900 lira', 'income 900 TRY'),
      ('tr', 'müşteri kalanını yatırdı 900 lira', 'income 900 TRY'),
      ('tr', 'müşteri peşinatı yatırdı 900 lira', 'income 900 TRY'),
      ('tr', 'kiracı üç aylık kirayı gönderdi 27000 lira', 'income 27000 TRY'),
      ('tr', 'dedem bana 200 lira verdi', 'income 200 TRY'),
      ('tr', 'babam bana para gönderdi 900 lira', 'income 900 TRY'),
      ('tr', 'babam hesabıma 900 lira yatırdı', 'income 900 TRY'),
      ('tr', 'elime 900 lira geçti', 'income 900 TRY'),
      ('tr', 'babam bana harçlık verdi 200 lira', 'income 200 TRY'),
      ('tr', 'babam bana doğum günü parası verdi 200 lira', 'income 200 TRY'),
      ('tr', 'babam bana bugün 200 lira verdi', 'income 200 TRY'),
      ('tr', 'babam bana bisiklet için 200 lira verdi', 'income 200 TRY'),
      ('tr', 'amcam bana yardım gönderdi 2000 lira', 'income 2000 TRY'),
      ('en', 'my client sent half 80 dollars', 'income 80 USD'),
      ('en', 'my client sent me 80 dollars', 'income 80 USD'),
      ('en', 'my client wired me the money 80 dollars', 'income 80 USD'),
      ('en', 'client sent payment for the logo 80 dollars', 'income 80 USD'),
      ('en', 'my client sent today 80 dollars', 'income 80 USD'),
      ('en', 'my client sent through paypal 80 dollars', 'income 80 USD'),
      ('en', 'my client sent another 80 dollars', 'income 80 USD'),
      ('en', 'my tenant sent the rent early 900 dollars', 'income 900 USD'),
      ('en', 'my tenant sent the rent money 900 dollars', 'income 900 USD'),
      (
        'en',
        'my tenant sent the rent for december 900 dollars',
        'income 900 USD',
      ),
      // One's own payment.
      (
        'en',
        'visited my tenant and paid the bill 45 dollars',
        'expense 45 USD',
      ),
      ('en', 'called the buyer and wired 300 dollars', 'expense 300 USD'),
      (
        'en',
        'met a customer for coffee and paid the bill 12 dollars',
        'expense 12 USD',
      ),
      ('en', 'drove to the client and deposited 60 dollars', 'expense 60 USD'),
      ('en', 'my client and I paid the bill 70 dollars', 'expense 70 USD'),
      ('en', 'told my client that I sent 500 dollars', 'expense 500 USD'),
      ('en', 'for my tenant paid the bill 30 dollars', 'expense 30 USD'),
      (
        'en',
        'picked up my client from the airport and paid the bill 30 dollars',
        'expense 30 USD',
      ),
      ('en', 'saw client and wired 300 dollars', 'expense 300 USD'),
      (
        'en',
        'dinner with two clients, paid the bill 130 dollars',
        'expense 130 USD',
      ),
      (
        'en',
        'dinner with two clients paid the bill 130 dollars',
        'expense 130 USD',
      ),
      (
        'en',
        'lunch with the new client paid the bill 130 dollars',
        'expense 130 USD',
      ),
      ('en', 'the electricity bill got paid 200 dollars', 'expense 200 USD'),
      ('en', 'car insurance was paid 200 dollars', 'expense 200 USD'),
      ('en', 'today paid my invoice 60 dollars', 'expense 60 USD'),
      ('en', 'just paid our invoice 60 dollars', 'expense 60 USD'),
      ('tr', 'kargo bana 100 lira geldi', 'expense 100 TRY'),
      ('en', 'heard from my client and wired 400 dollars', 'expense 400 USD'),
      (
        'en',
        'my tenant sent photos of the leak, plumber 80 dollars',
        'expense 80 USD',
      ),
    ]) {
      test('[$lang] $text', () {
        for (final read in [amountsOfQuickEntry, amountsOnCard]) {
          final got = read(text, lang);
          expect(got.records, [want]);
          expect(got.asked, isEmpty);
        }
      });
    }

    // The words leave it open, or name a thing instead of money.
    for (final (lang, text) in [
      ('en', 'my client sent the money and dinner cost 40 dollars'),
      ('en', 'got paid then the bus was 4 dollars'),
      ('en', 'my buyer paid the deposit and then gas was 40 dollars'),
      ('en', 'the customer paid the bill but parking cost 8 dollars'),
      ('en', 'my employer sent my salary so lunch was 25 dollars'),
      ('tr', 'müşteri parayı yatırdı sonra taksi 150 lira'),
      ('tr', 'patron maaşı yatırdı ama elektrikçi 600 lira'),
      ('en', 'salary for the driver 700 dollars'),
      ('en', 'wages for our babysitter 90 dollars'),
      ('en', 'salary to my assistant 700 dollars'),
      ('tr', 'bakıcıya maaş 9000 lira'),
      ('tr', 'bakıcı için maaş 9000 lira'),
      ('tr', 'şoförün maaşı 9000 lira'),
      ('tr', 'kasım maaşı 30000 lira'),
      ('tr', 'dadıya maaş 9000 lira'),
      ('tr', 'bahçıvan için maaş 4000 lira'),
      ('en', 'just saw my tenant sent the rent 900 dollars'),
      ('en', 'I saw my client wired 500 dollars'),
      ('en', 'noticed my client wired 500 dollars'),
      ('en', 'project finished my client sent 400 dollars'),
      ('en', 'as promised my client sent 200 dollars'),
      ('en', 'bank confirmed my employer deposited 3000 dollars'),
      ('en', 'a friend of a client wired 400 dollars'),
      ('tr', 'patron beni bankaya gönderdi taksi 200 lira'),
      ('tr', 'patron arabayı servise yolladı masraf 2000 lira'),
      ('tr', 'patron izin verdi tatile 5000 lira'),
      ('en', 'my tenant sent the rent and lunch was 90 dollars'),
      ('en', 'my tenant sent the rent and then the plumber cost 90 dollars'),
      ('en', 'received a parking fine 80 dollars'),
      ('en', 'received groceries 80 dollars'),
      ('en', 'the dentist gave me a filling 200 dollars'),
      ('en', 'the barber gave me a haircut 30 dollars'),
      ('en', 'the mechanic made me cough up 90 dollars'),
      ('en', 'salary for the nanny 500 dollars'),
      ('en', 'heard my customer wired 250 dollars'),
      ('en', 'my photography client transferred 350 dollars'),
      ('en', 'hello my tenant paid the rent 750 dollars'),
      ('en', 'spoke to my client sent 400 dollars'),
      ('en', 'went out with my client wired 500 dollars'),
      ('en', 'thanks to my client sent 400 dollars'),
      ('en', 'two of our customers paid the invoice 640 dollars'),
      ('en', 'my tenant and his wife sent the rent 900 dollars'),
      ('en', 'the new client my boss found sent 500 dollars'),
      ('en', "my client's lawyer wired 500 dollars"),
      ('en', 'brought my tenant a plant and paid the bill 30 dollars'),
      ('en', 'my old customer finally paid the bill 30 dollars'),
      ('en', 'saw client wired 300 dollars'),
      ('en', 'bought a gift for a client sent it 30 dollars'),
      ('en', 'took clients to dinner paid the bill 130 dollars'),
      ('en', 'client paid the invoice then parking was 20 dollars'),
      ('en', 'got paid and lunch was 20 dollars'),
      ('en', 'got paid but the taxi cost 20 dollars'),
      ('en', 'my tenant sent the rent but the repair was 200 dollars'),
      ('en', 'my nanny got paid 200 dollars'),
      ('en', 'the contractor finally got paid 200 dollars'),
      ('en', "the painter's invoice got paid 200 dollars"),
      ('en', 'after lunch the painter got paid 200 dollars'),
      ('en', 'my cleaner was paid 200 dollars'),
      ('en', 'Maria got paid 200 dollars'),
      ('en', "my son's salary got paid 200 dollars"),
      ('en', 'the invoice was paid 200 dollars'),
      ('en', 'received new shoes 200 dollars'),
      ('en', 'received the couch today 200 dollars'),
      ('en', 'received a call from the bank 200 dollars'),
      ('en', 'received help from my dad 200 dollars'),
      ('en', 'the vet gave me medicine for the cat 60 dollars'),
      ('en', 'the shop gave me a refund 60 dollars'),
      ('en', 'the shop gave me new tires 60 dollars'),
      ('en', 'the florist sent me roses 60 dollars'),
      ('en', 'the florist sent me 60 dollars worth of roses'),
      ('en', 'the salon gave me a massage 60 dollars'),
      ('en', 'the car made me spend 60 dollars'),
      ('en', 'the repair made me 60 dollars poorer'),
      ('en', 'grandpa slipped me a crisp 60 dollars'),
      ('en', 'salary for the gardener 300 dollars'),
      ('en', 'wages for the cleaner 300 dollars'),
      ('tr', "Almanya'daki müşteri ödemeyi havale etti 900 euro"),
      ('tr', 'müşteri numune gönderdi kargo 90 lira'),
      ('tr', 'kiracı mesaj gönderdi tamirci 800 lira'),
      ('tr', 'patron çiçek gönderdi 400 lira'),
      ('tr', 'müşteri ürünü geri yolladı 250 lira'),
      ('tr', "şirket beni İzmir'e gönderdi otel 2500 lira"),
      ('tr', 'kiracı kirayı gönderdi market 500 lira'),
      ('tr', 'patron söz verdi öğle yemeği 250 lira'),
      ('tr', 'müşteri adres verdi taksiyle gittim 180 lira'),
      ('tr', 'patron kuryeye 200 lira gönderdi'),
      ('tr', 'müşteri garsona 100 lira verdi'),
      ('tr', 'kiracı anahtarı verdi 500 lira'),
      ('tr', 'patron zam verdi 2000 lira'),
      ('tr', "Ayşe'den borç 1000 lira geldi"),
      ('tr', 'kiracıdan depozito 1000 lira geldi'),
      ('tr', 'marketten poşetler 1000 lira geldi'),
      ('tr', 'tamirciden araba 1000 lira geldi'),
      ('tr', "Hepsiburada'dan kulaklık 1000 lira geldi"),
      ('tr', 'manavdan karpuz 100 lira geldi'),
      ('tr', 'lokantadan yemek 1000 lira geldi'),
      ('tr', 'terziden pantolon 300 lira geldi'),
      ('tr', 'apartmandan aidat 300 lira geldi'),
      ('tr', 'avukattan masraf 300 lira geldi'),
      ('tr', 'bankadan kart borcu 300 lira geldi'),
      ('tr', 'kasaptan et 300 lira geldi'),
      ('tr', 'akşam yemeği bana 700 lira geldi'),
      ('tr', 'muayene bana 700 lira geldi'),
      ('en', 'the bill was paid by my dad 90 dollars'),
      ('en', "the tenant's rent was paid 900 dollars"),
      ('en', 'saw my tenant and she sent the rent 900 dollars'),
      ('en', 'my dentist client paid the bill 80 dollars'),
      ('en', 'I think my client sent 80 dollars'),
      ('en', 'with my client wired 80 dollars'),
      ('en', 'for the logo the client paid the invoice 80 dollars'),
      ('en', 'my employer sent me to a course 800 dollars'),
      ('en', 'my client sent a gift card 80 dollars'),
      ('en', 'my client sent chocolates 80 dollars'),
      ('en', 'my tenant sent the plumber 80 dollars'),
      ('en', 'the buyer wired the full price 800 dollars'),
      ('en', 'the buyer sent the car back 800 dollars'),
      ('en', 'customer support sent a new charger 20 dollars'),
      ('en', 'my employer sent flowers 80 dollars'),
      ('tr', 'müşteri yarısını gönderdi 900 lira'),
      ('tr', 'patron hediye çeki verdi 500 lira'),
      ('tr', 'müşteri iban gönderdi 700 lira yatırdım'),
      ('tr', 'kiracı telefonu bozuldu yenisini gönderdi 700 lira'),
      ('tr', 'ablam bana kazak gönderdi 200 lira'),
      ('tr', 'garson bana içecek verdi 90 lira'),
      ('tr', 'berber bana krem verdi 90 lira'),
      ('tr', 'market bana poşet verdi 5 lira'),
      ('tr', 'doktor bana ilaç verdi 150 lira'),
      ('tr', 'arkadaşım bana borcunu verdi 900 lira'),
      ('en', 'my client sent about 80 dollars'),
      ('en', 'my client transferred for the logo 80 dollars'),
    ]) {
      test('asked: [$lang] $text', () {
        for (final read in [amountsOfQuickEntry, amountsOnCard]) {
          final got = read(text, lang);
          expect(got.records, isEmpty);
          expect(got.asked, hasLength(1));
        }
      });
    }
  });

  // Whatever stands in front of the person: money they send is never a sure
  // expense, and one's own payment after "and" is never a sure income.
  test('every opening with every payer', () {
    const openings = [
      '',
      'my',
      'the',
      'our new',
      'my wedding',
      'saw my',
      'I noticed my',
      'as agreed the',
      'work finished my',
      'one of my',
      'good morning my',
      'yesterday the',
      'a friend of my',
      'talked to my',
      'my boss said the',
    ];
    for (final who in ['tenant', 'client', 'customer', 'employer', 'buyer']) {
      for (final o in openings) {
        for (final did in ['sent', 'wired', 'just sent', 'in Rome wired']) {
          final text = '$o $who $did 300 dollars'.trim();
          for (final read in [amountsOfQuickEntry, amountsOnCard]) {
            expect(
              read(text, 'en').records.where((r) => r.startsWith('expense')),
              isEmpty,
              reason: text,
            );
          }
        }
      }
      for (final o in ['met my', 'called the', 'had lunch with a', 'saw the']) {
        for (final did in ['sent', 'wired', 'then sent', 'paid the bill']) {
          final text = '$o $who and $did 300 dollars';
          for (final read in [amountsOfQuickEntry, amountsOnCard]) {
            expect(
              read(text, 'en').records.where((r) => r.startsWith('income')),
              isEmpty,
              reason: text,
            );
          }
        }
      }
    }
  });

  group('the subject of one\'s own payment:', () {
    for (final (lang, text, want) in [
      ('en', 'I have paid my invoice 60 dollars', 'expense 60 USD'),
      ('en', 'I have just paid my fee 60 dollars', 'expense 60 USD'),
      ('en', 'we have paid our fee 60 dollars', 'expense 60 USD'),
      ('en', 'have paid my invoice 60 dollars', 'expense 60 USD'),
      ('en', 'already paid my invoice 60 dollars', 'expense 60 USD'),
      ('en', 'today already paid my fee 60 dollars', 'expense 60 USD'),
      ('en', 'I today paid my fee 60 dollars', 'expense 60 USD'),
      ('en', 'I had paid my fee 60 dollars', 'expense 60 USD'),
      ('en', 'I now paid my fee 60 dollars', 'expense 60 USD'),
      ('en', 'I still paid my fee 60 dollars', 'expense 60 USD'),
      ('en', 'I even paid my fee 60 dollars', 'expense 60 USD'),
      ('en', 'we both paid our fee 60 dollars', 'expense 60 USD'),
      ('en', 'me and Tom paid our fee 60 dollars', 'expense 60 USD'),
      ('en', 'Tom and me paid our fee 60 dollars', 'expense 60 USD'),
      ('en', 'my team and I have paid our fee 60 dollars', 'expense 60 USD'),
      (
        'en',
        'On Friday I finally paid my invoice 60 dollars',
        'expense 60 USD',
      ),
      ('en', 'I also with my card paid my fee 60 dollars', 'expense 60 USD'),
      ('en', 'both of us paid our fee 60 dollars', 'expense 60 USD'),
      ('en', 'went to the gym and paid my fee 60 dollars', 'expense 60 USD'),
      ('en', 'my client said I paid my fee 60 dollars', 'expense 60 USD'),
      (
        'en',
        'coffee with new client paid the bill 60 dollars',
        'expense 60 USD',
      ),
      ('en', 'lunch with client and sent 60 dollars', 'expense 60 USD'),
      (
        'en',
        'after lunch with client paid the bill 60 dollars',
        'expense 60 USD',
      ),
      ('en', 'I met Tom and paid my fee 60 dollars', 'expense 60 USD'),
      ('en', 'on April 3 paid my fee 60 dollars', 'expense 60 USD'),
      ('en', 'lunch w client sent 60 dollars', 'expense 60 USD'),
      ('en', 'lunch w/ client sent 60 dollars', 'expense 60 USD'),
      ('tr', 'bugün faturamı çoktan ödedim 60 lira', 'expense 60 TRY'),
      ('tr', 'spor salonunda ücretimi ödedim 60 lira', 'expense 60 TRY'),
      ('tr', 'kartımla ücretimi ödedim 60 lira', 'expense 60 TRY'),
      ('tr', 'Tolga ile ücretimizi ödedik 60 lira', 'expense 60 TRY'),
      ('tr', 'öğleden önce aidatımı ödedim 60 lira', 'expense 60 TRY'),
      ('tr', 'müşteriyle yemek hesabı ödedim 60 lira', 'expense 60 TRY'),
      (
        'tr',
        'müşteriyle görüştükten sonra anneme 60 lira gönderdim',
        'expense 60 TRY',
      ),
      (
        'tr',
        'kiracımı gördükten sonra kirayı gönderdim 60 lira',
        'expense 60 TRY',
      ),
      ('tr', 'müşteri için çiçek gönderdim 60 lira', 'expense 60 TRY'),
      ('tr', 'kiracıyla karşılaştım 60 lira gönderdim', 'expense 60 TRY'),
      ('en', 'the agency has paid our invoice 300 dollars', 'income 300 USD'),
      ('en', 'insurance paid my wages 300 dollars', 'income 300 USD'),
      ('en', 'client finally paid my invoice 300 dollars', 'income 300 USD'),
      ('en', 'today Acme paid my invoice 300 dollars', 'income 300 USD'),
      (
        'en',
        'Acme Studios has now paid our invoice 300 dollars',
        'income 300 USD',
      ),
      ('en', 'the studio paid my fee 300 dollars', 'income 300 USD'),
      ('en', 'today Beverly paid my invoice 300 dollars', 'income 300 USD'),
      ('en', 'the homeowner paid my invoice 300 dollars', 'income 300 USD'),
      ('en', 'the show promoter paid my fee 300 dollars', 'income 300 USD'),
      (
        'en',
        'in the end the homeowner paid my invoice 300 dollars',
        'income 300 USD',
      ),
      (
        'en',
        'after the show the promoter paid my fee 300 dollars',
        'income 300 USD',
      ),
      (
        'en',
        'yesterday the bride paid my invoice 300 dollars',
        'income 300 USD',
      ),
      ('en', 'John Smith paid my invoice 300 dollars', 'income 300 USD'),
      (
        'en',
        'the client from Berlin paid my invoice 300 dollars',
        'income 300 USD',
      ),
      ('en', 'one of my clients paid my invoice 300 dollars', 'income 300 USD'),
      (
        'en',
        'after lunch my client paid my invoice 300 dollars',
        'income 300 USD',
      ),
      (
        'en',
        'this morning my new client paid my invoice 300 dollars',
        'income 300 USD',
      ),
      (
        'en',
        'after the meeting the company paid our invoice 300 dollars',
        'income 300 USD',
      ),
      (
        'en',
        'finished the job and the client paid my invoice 300 dollars',
        'income 300 USD',
      ),
      (
        'en',
        'my client yesterday paid my invoice 300 dollars',
        'income 300 USD',
      ),
      ('en', 'my client in Rome paid my invoice 300 dollars', 'income 300 USD'),
      ('en', 'my client Maria paid my invoice 300 dollars', 'income 300 USD'),
      ('en', 'a magazine paid my fee 300 dollars', 'income 300 USD'),
      (
        'en',
        'at last the client paid my invoice 300 dollars',
        'income 300 USD',
      ),
      (
        'en',
        'before noon the agency paid my invoice 300 dollars',
        'income 300 USD',
      ),
      (
        'en',
        'heard that the client paid my invoice 300 dollars',
        'income 300 USD',
      ),
      (
        'en',
        'as agreed the client paid my invoice 300 dollars',
        'income 300 USD',
      ),
      ('en', 'after the call my client wired 300 dollars', 'income 300 USD'),
      (
        'en',
        'after the visit the agency paid my invoice 300 dollars',
        'income 300 USD',
      ),
      (
        'en',
        'returning customer paid my invoice 300 dollars',
        'income 300 USD',
      ),
      ('en', 'after the meeting my client wired 300 dollars', 'income 300 USD'),
      ('en', 'after lunch client wired 300 dollars', 'income 300 USD'),
      ('en', 'good morning client wired 300 dollars', 'income 300 USD'),
      ('en', 'german client sent 300 dollars', 'income 300 USD'),
      ('en', 'satisfied customer sent 300 dollars', 'income 300 USD'),
      ('en', 'today new buyer deposited 300 dollars', 'income 300 USD'),
    ]) {
      test('[$lang] $text', () {
        for (final read in [amountsOfQuickEntry, amountsOnCard]) {
          final got = read(text, lang);
          expect(got.records, [want]);
          expect(got.asked, isEmpty);
        }
      });
    }

    for (final text in [
      'went to the gym paid my fee 60 dollars',
      'Gym paid my fee 60 dollars',
      'my card paid my fee 60 dollars',
      'call with client paid my invoice 60 dollars',
      'lunch with my client paid my invoice 60 dollars',
      'after seeing my boss paid my fee 60 dollars',
      'called my client paid my invoice 60 dollars',
      'my client called and paid my invoice 60 dollars',
      'saw Tom paid my invoice 60 dollars',
      'after Acme paid my invoice 60 dollars',
      'call with client paid the bill 80 dollars',
      'after call with client paid the bill 80 dollars',
      'gift for client sent 40 dollars',
      'after seeing my tenant sent the rent 500 dollars',
      'ran into my client sent 40 dollars',
      'bumped into client sent 40 dollars',
      'before visiting my tenant sent the rent 500 dollars',
      'flowers for tenant sent 30 dollars',
      'package to client sent 25 dollars',
      'on the phone with my client sent 40 dollars',
      'dinner at client sent 40 dollars',
      'helping my client sent 40 dollars',
      'next to client sent 50 dollars',
      'worked with client sent 50 dollars',
      'emailing client sent 50 dollars',
      'drove to client paid the bill 50 dollars',
      'a call with client sent 50 dollars',
      'drinks w my friend and my client sent 50 dollars',
      'at last bank paid my fee 50 dollars',
      'for the wedding hotel paid my fee 50 dollars',
      'at the post office client paid my invoice 50 dollars',
      'at the training company paid my fee 50 dollars',
      'phew me and Tom paid my fee 50 dollars',
      'after the show promoter paid my fee 70 dollars',
      'for the gig venue paid my fee 70 dollars',
      'at the festival organisers paid my fee 70 dollars',
      'after the job homeowner paid my invoice 70 dollars',
      'for the article editor paid my fee 70 dollars',
      'for the wedding bride paid my invoice 70 dollars',
      'in the end homeowner paid my invoice 70 dollars',
      'on my birthday dad paid my fee 70 dollars',
      'Shelly paid my invoice 70 dollars',
      'April paid my invoice 70 dollars',
      'today shelly paid my invoice 70 dollars',
      'today April paid my invoice 70 dollars',
      'Emily paid my invoice 70 dollars',
      'Acme paid my invoice 70 dollars',
      'both paid my invoice 70 dollars',
      'the homeowner called and finally paid my invoice 70 dollars',
      'Phew paid my invoice 70 dollars',
      'Payday paid my salary 70 dollars',
      'call w client sent 70 dollars',
      'on client sent 70 dollars',
      'phone client sent 70 dollars',
      'zoom client sent 70 dollars',
      'invite client sent 70 dollars',
      'waiting on client sent 70 dollars',
      'waiting on my client sent 70 dollars',
      'called on my client sent 70 dollars',
      'zoom with client paid my fee 70 dollars',
      'lunch w client paid my invoice 70 dollars',
      'for the gig client sent 70 dollars',
      'Shelly got paid 70 dollars',
      'April got paid 70 dollars',
      'after the homeowner paid my invoice 70 dollars',
      'at the time homeowner paid my invoice 70 dollars',
      'at last homeowner paid my invoice 70 dollars',
      'on the train conductor paid my invoice 70 dollars',
      'before meeting my client sent 70 dollars',
      'in the studio producer paid my fee 70 dollars',
      'with the band singer paid my fee 70 dollars',
      'by the weekend promoter paid my fee 70 dollars',
      'during the match organiser paid my fee 70 dollars',
      'last night promoter paid my fee 70 dollars',
      'this week homeowner paid my invoice 70 dollars',
      'a call with Tom paid my invoice 50 dollars',
    ]) {
      test('asked: $text', () {
        for (final read in [amountsOfQuickEntry, amountsOnCard]) {
          final got = read(text, 'en');
          expect(got.records, isEmpty);
          expect(got.asked, hasLength(1));
        }
      });
    }

    // Quick entry leaves a sentence that starts with "they" or "my boss" to the
    // conversation; the meaning of the money is one's own all the same.
    for (final text in [
      'they already paid my invoice 300 dollars',
      'my boss already paid my commission 300 dollars',
      'they have paid our invoice 300 dollars',
    ]) {
      test('meaning: $text', () {
        expect(captureClaimOf(text), CaptureClaim.made);
        expect(
          captureMoneyMeaning(text, incomeWord: false),
          MoneyMeaning.income,
        );
      });
    }

    test('without another person it is never a sure income', () {
      for (final who in ['', 'I', 'we', 'I have', 'we had', 'have', 'I just']) {
        for (final how in [
          '',
          'already',
          'now',
          'finally',
          'online',
          'today',
          'at the bank',
          'with my card',
          'before lunch',
          'after the meeting',
          'in Rome',
          'this time',
        ]) {
          for (final what in ['my fee', 'our fee', 'my invoice']) {
            for (final text in [
              '$who $how paid $what 60 dollars'.trim(),
              '$how $who paid $what 60 dollars'.trim(),
            ]) {
              expect(
                captureMoneyMeaning(text, incomeWord: false),
                isNot(MoneyMeaning.income),
                reason: text,
              );
            }
          }
        }
      }
    });

    test('another person as the subject is never a sure expense', () {
      for (final who in [
        'client',
        'my boss',
        'the agency',
        'Acme',
        'Studio North',
        'a client of mine',
        'one of my clients',
        'the client in Rome',
        'my client Maria',
      ]) {
        for (final o in [
          '',
          'at last',
          'before noon',
          'after lunch',
          'after the call',
          'at work',
          'I saw that',
          'finished work and',
          'for the logo',
          'when I was away',
        ]) {
          for (final did in ['', 'already', 'has now', 'just', 'by card']) {
            final text = '$o $who $did paid my invoice 60 dollars'.trim();
            expect(
              captureMoneyMeaning(text, incomeWord: false),
              isNot(MoneyMeaning.out),
              reason: text,
            );
          }
        }
      }
    });

    test('a payer who is not known is never a sure expense', () {
      for (final who in [
        'homeowner',
        'promoter',
        'Shelly',
        'the bride',
        'dad',
        'organisers',
        'June',
        'bank',
        'hotel',
        'tom',
        'someone',
      ]) {
        for (final o in [
          '',
          'yesterday',
          'after lunch',
          'after the show',
          'for the gig',
          'at the festival',
          'in the end',
          'on my birthday',
          'at last',
          'by the weekend',
          'called and',
          'with the band',
          'for the wedding',
          'on the train',
          'at the bank',
          'after a long wait',
        ]) {
          for (final did in ['', 'finally', 'has already', 'last week']) {
            final text = '$o $who $did paid my invoice 60 dollars'.trim();
            expect(
              captureMoneyMeaning(text, incomeWord: false),
              isNot(MoneyMeaning.out),
              reason: text,
            );
          }
        }
      }
    });

    test('a time between the payer and the verb', () {
      const text = 'the client last week paid my invoice 600 dollars';
      expect(amountsOnCard(text, 'en').records, ['income 600 USD']);
      // Quick entry asks for the day.
      expect(amountsOfQuickEntry(text, 'en').records, isEmpty);
      expect(amountsOfQuickEntry(text, 'en').asked, ['income']);
    });

    test('a very long sentence is read at once', () {
      for (final part in [
        'with the new app ',
        'after the long day at the bank ',
        'my client and ',
        'on the way home last week ',
        'april shelly ',
      ]) {
        final text = '${part * (3500 ~/ part.length)}paid my fee 60 dollars';
        final sent = '${part * (3500 ~/ part.length)}client sent 60 dollars';
        final watch = Stopwatch()..start();
        captureMoneyMeaning(text, incomeWord: false);
        captureMoneyMeaning(sent, incomeWord: false);
        expect(watch.elapsedMilliseconds, lessThan(2000), reason: part);
      }
    });

    test('a person who is only the object never makes a sure income', () {
      for (final who in ['tenant', 'client', 'my customer', 'the buyer']) {
        for (final o in [
          'lunch with',
          'call with',
          'after a call with',
          'gift for',
          'flowers for',
          'after seeing',
          'before meeting',
          'while helping',
          'ran into',
          'bumped into',
          'visited',
          'drove to',
          'met',
          'thinking of',
          'dinner at',
        ]) {
          for (final did in ['sent', 'wired', 'paid the bill', 'then sent']) {
            final text = '$o $who $did 60 dollars';
            expect(
              captureMoneyMeaning(text, incomeWord: false),
              isNot(MoneyMeaning.income),
              reason: text,
            );
          }
        }
      }
    });
  });

  group('money that came in is never a sure expense:', () {
    void neverSpent(String text, [String lang = 'en']) {
      for (final read in [amountsOfQuickEntry, amountsOnCard]) {
        expect(
          read(text, lang).records.where((r) => !r.startsWith('income')),
          isEmpty,
          reason: text,
        );
      }
    }

    // "for the first time" is a time, "for the wedding" may be a job: neither
    // says that the money went to the client.
    for (final text in [
      'for the first time tenant sent the rent 900 dollars',
      'for the first time new client wired 400 dollars',
      'for the second time client wired 400 dollars',
      'for the last time tenant sent the rent 900 dollars',
      'for the third time customer sent 40 dollars',
      'for a long time client sent 400 dollars',
      'for the wedding client wired 400 dollars',
      'for the training client wired 400 dollars',
      'for the catering client paid the invoice 400 dollars',
      'for wedding client wired 400 dollars',
      'for first time client sent 400 dollars',
      'for paying client sent 400 dollars',
      'for good client sent 400 dollars',
      'for the best client sent 400 dollars',
      'for this client sent 400 dollars',
      'for both client wired 400 dollars',
      'to the third client wired 400 dollars',
      'after lunch with the marketing client sent 400 dollars',
      'dinner with both client wired 400 dollars',
      'dinner with two client wired 400 dollars',
      'after dinner with my client wired 400 dollars',
      'during lunch with the old client deposited 400 dollars',
      'consulting fee got paid 900 dollars',
      'speaking fee was paid 900 dollars',
      'the fee got paid 900 dollars',
      'finally the fees were paid 900 dollars',
      'insurance was paid out 900 dollars',
      'the insurance got paid 900 dollars',
      'life insurance got paid 900 dollars',
      'car insurance was paid out 900 dollars',
      'the loan was paid back 900 dollars',
      'the rent was paid to me 900 dollars',
      'the rent was paid into my account 900 dollars',
      'rent got paid to us 900 dollars',
      'the rent was paid straight to me 900 dollars',
      'the rent was paid in 900 dollars',
      'the show sold out 900 dollars',
      'for the mural the app paid our invoice 900 dollars',
      'coffee with the buyer wired 900 dollars',
      'lunch with a tenant paid the rent 900 dollars',
      'the lamp was sold by my brother 900 dollars',
      'over the weekend Payday has paid my invoice 900 dollars',
      'on behalf of the bride paid my fee 900 dollars',
    ]) {
      test(text, () => neverSpent(text));
    }

    // Where the money went is said by a word that is not known: open.
    test('a passive payment to any place', () {
      for (final what in [
        'the rent',
        'my rent',
        'the electricity bill',
        'car insurance',
        'the mortgage',
        'tuition',
        'taxes',
        'the tickets',
        'the dues',
      ]) {
        for (final did in ['was paid', 'got paid', 'has been paid']) {
          for (final where in [
            'to my paypal',
            'into my bank',
            'to my wallet',
            'to our bank',
            'to my venmo',
            'to my company',
            'to my husband and me',
            'to my landlord and me',
            'to my iban',
            'onto my card',
            'to mine',
            'on my paypal',
            'in my zorblat',
            'to the account',
            'to paypal',
            'via my zorblat',
            'towards my savings',
            'straight into our joint account',
            'and I was happy',
          ]) {
            neverSpent('$what $did $where 900 dollars');
            neverSpent('$what $did 900 dollars $where');
          }
        }
      }
    });

    test('a passive payment of what is not known as a bill', () {
      for (final what in [
        'consulting bill',
        'the catering bill',
        'their rent',
        "Anna's rent",
        'the upstairs rent',
        'the loan',
        'the tickets',
        'the dues',
        'tuition',
      ]) {
        for (final did in ['was paid', 'finally got paid']) {
          neverSpent('$what $did 900 dollars');
        }
      }
    });

    test('an open direction with a period is no ready subscription', () {
      for (final text in [
        'consulting fee got paid monthly 900 dollars',
        'the fee got paid for the month 900 dollars',
        'weekly fee got paid 900 dollars',
        'monthly fee was paid 900 dollars',
        'membership fee got paid monthly 900 dollars',
        'a friend of a client wired monthly 900 dollars',
        'bank confirmed my employer deposited monthly 900 dollars',
        'project finished every month my client sent 900 dollars',
        'for the month tenant wired 900 dollars',
        'for the month new client sent 900 dollars',
        'Shelly paid my invoice monthly 900 dollars',
        'the plumber got paid monthly 900 dollars',
        'the band sold out every month 900 dollars',
        'coffee with the customer sent 900 dollars a week',
        'for the month Payday paid our invoice 900 dollars',
      ]) {
        neverSpent(text);
      }
    });

    for (final text in [
      'kira bankama ödendi 900 lira',
      'kira cüzdanıma ödendi 900 lira',
      'kira şirketime ödendi 900 lira',
      'kira bana ödendi 900 lira',
      'kira 900 lira hesabıma ödendi',
      'aylık danışmanlık ücreti bankama ödendi 900 lira',
    ]) {
      test(text, () => neverSpent(text, 'tr'));
    }

    for (final (text, want) in [
      ('kiracı bankama yolladı 900 lira', 'income 900 TRY'),
      ('müşterim cüzdanıma gönderdi 900 lira', 'income 900 TRY'),
      ('maaş bankama aktarıldı 900 lira', 'income 900 TRY'),
      ('maaş kartıma yatırıldı 900 lira', 'income 900 TRY'),
    ]) {
      test('$text: $want', () {
        for (final read in [amountsOfQuickEntry, amountsOnCard]) {
          expect(read(text, 'tr').records, [want]);
        }
      });
    }

    test('a bill that somebody sends is no record', () {
      for (final who in ['kiracı', 'dün müşterim', 'bugün işveren']) {
        for (final read in [amountsOfQuickEntry, amountsOnCard]) {
          final text = '$who faturayı 900 lira gönderdi';
          expect(read(text, 'tr').records, isEmpty, reason: text);
        }
      }
    });

    // "I" is left out for sure only when every word is known: "for that" may
    // end before the one who paid.
    test('any opening before a payer who is not known', () {
      for (final o in [
        'on top of that',
        'on top of this',
        'in addition to that',
        'for that',
        'for this',
        'for the other',
        'for the same',
        'for some',
        'with that',
        'at that',
        'by this',
        'of that',
        'from then on',
        'from now on',
        'just in',
        'in short',
        'in total',
        'as for that',
        'apart from that',
        'besides that',
        'because of this',
        'despite that',
        'in the meantime',
        'all in all',
        'thanks to that',
        'for once',
        'to my delight',
        'more than that',
      ]) {
        for (final who in [
          'dad',
          'my uncle',
          'promoter',
          'Shelly',
          'Acme',
          'neighbour',
          'homeowner',
          'the choir',
        ]) {
          for (final did in ['paid my invoice', 'finally paid our fee']) {
            final text = '$o $who $did 600 dollars';
            expect(
              captureMoneyMeaning(text, incomeWord: false),
              isNot(MoneyMeaning.out),
              reason: text,
            );
          }
        }
      }
    });

    for (final text in [
      'on top of that dad paid my invoice 600 dollars',
      'for that Shelly paid my fee 600 dollars',
      'from then on my uncle paid my fee 600 dollars',
      'just in Acme paid my invoice 600 dollars',
      'approved and paid my invoice 600 dollars',
      'for my client Maria sent 600 dollars',
      'lunch with a client Lena wired 600 dollars',
      'lunch with a client Lena sent 600 dollars',
      'after lunch has paid my invoice 600 dollars',
      'in return paid my invoice 600 dollars',
      'just in the school paid my invoice 600 dollars',
      'on the same hotel paid my fee 600 dollars',
      'for sure class paid my fee 600 dollars',
      'the client I met called and paid my invoice 600 dollars',
      'I sent the work and dad came and paid my invoice 600 dollars',
      'the firm I had last year paid my fee 600 dollars',
    ]) {
      test(text, () => neverSpent(text));
    }

    // "the client I had" describes the client; "Emily" is no adverb.
    for (final text in [
      'the client I had earlier paid my invoice 600 dollars',
      'the company we have now paid my invoice 600 dollars',
      'the tenant I have now paid my invoice 600 dollars',
      'the client we had here finally paid our fee 600 dollars',
      'a customer I had once finally paid our fee 600 dollars',
      'the agency I now have finally paid our fee 600 dollars',
      'the client that I had paid my commission 600 dollars',
      'people who I had earlier finally paid our fee 600 dollars',
      'the client I had earlier paid my invoice 600 dollars monthly',
      'the clients Tom and I had finally paid our fee 600 dollars',
      'met the client who called and finally paid my fee 600 dollars',
      'the client who likes Tom and me paid my fee 600 dollars',
      'yesterday paid my salary 600 dollars',
      'from work paid my invoice 600 dollars',
      'for my client Kelly sent 600 dollars',
      'for my client Emily wired 600 dollars',
      'for the client Sally paid the invoice 600 dollars',
      'lunch with my client Emily sent 600 dollars',
      'coffee with client Kelly sent 600 dollars',
      'for my client Emily sent the rent 600 dollars every month',
      'for my client has sent 600 dollars',
      'my boss met my client and sent 600 dollars',
      'dad at the client dinner paid the bill 600 dollars',
      'the couch was sold by an agent 600 dollars',
      'the man who sold me a car wired 600 dollars',
      'my boss handed me a 50 dollar bill',
      'my boss paid my invoice 600 dollars each month',
      'my boss paid my fee each month 600 dollars',
      'they paid my invoice 600 dollars each month',
      'they already paid my invoice 600 dollars each month',
    ]) {
      test(text, () => neverSpent(text));
    }

    // The words alone say income; only a sentence known to its last word turns
    // that into a payment, and a word of period never makes a subscription.
    void neverSure(Iterable<String> parts) {
      final text = parts.where((w) => w.isNotEmpty).join(' ');
      expect(
        captureMoneyMeaning(text, incomeWord: false),
        isNot(MoneyMeaning.out),
        reason: text,
      );
      expect(captureIsNoSubscription(text), isTrue, reason: text);
    }

    // Without "I" the one who pays may stand in the sentence before ("Emily
    // called, finally paid my invoice"): asked, never written by itself.
    for (final text in [
      '2 days ago paid my invoice 60 dollars',
      'Happily paid my invoice 60 dollars',
      'In Berlin paid my fee 60 dollars',
      'after the meeting paid my invoice 60 dollars',
      'after the yoga class paid my fee 60 dollars',
      'at that gym paid my fee 60 dollars',
      'at the end of the month paid my fee 60 dollars',
      'at the gym paid my fee 60 dollars',
      'before lunch paid my fee 60 dollars',
      'by credit card paid my fee 60 dollars',
      'finally paid my invoice 60 dollars',
      'in the end paid my fee 60 dollars',
      'on the way to work paid my fee 60 dollars',
      'online paid my fee 60 dollars',
      'quickly paid my fee 60 dollars',
      'then finally paid my fee 60 dollars',
      'this morning paid my fee 60 dollars',
      'this time paid my fee 60 dollars',
      'via paypal paid my invoice 60 dollars',
      'with my card paid my fee 60 dollars',
      'with the company card paid my fee 60 dollars',
      'with this card paid my invoice 60 dollars',
      'worried but paid my fee 60 dollars',
      'yesterday paid my invoice 60 dollars',
      'went to the gym and finally paid my fee 60 dollars',
      'for my client sent flowers 50 dollars',
      'for new client sent flowers 60 dollars',
      'for the new client sent flowers 60 dollars',
      'for my old tenant sent flowers 60 dollars',
      'the rent got paid today 800 dollars',
      'the rent was paid 800 dollars to the landlord',
      'the rent was paid for december 800 dollars',
      'the rent was paid in cash 800 dollars',
      'the rent was paid to my landlord 800 dollars',
      'yesterday my rent was paid in full 800 dollars',
      'lunch with client sent 60 dollars to mom',
      'thanked my client and sent flowers 60 dollars',
      'met Emily and finally paid my fee 60 dollars',
    ]) {
      test('asked: $text', () {
        for (final read in [amountsOfQuickEntry, amountsOnCard]) {
          final got = read(text, 'en');
          expect(got.records, isEmpty);
          expect(got.asked, ['expense']);
        }
      });
    }

    // Up to three clauses in front of the payment, joined in every way: an
    // expense is sure only where "I" or "we" stands as the one who pays.
    test('clauses in front of the payment', () {
      const deeds = [
        'saw dad',
        'met Emily',
        'got home',
        'told mom',
        'found out',
        'waited',
        'went to the gym',
        'worked for the studio',
      ];
      const others = [
        'dad came',
        'the homeowner called',
        'Emily agreed',
        'the client wrote',
      ];
      const joins = [
        ' and',
        ' then',
        ' but',
        ' so',
        ' that',
        ' who',
        ' because',
        ' until',
        ' after',
        ',',
        '.',
      ];
      const asides = [
        'finally',
        'and finally',
        'then at last',
        'yesterday',
        'in cash',
        'also',
      ];
      var n = 0;
      for (final deed in deeds) {
        for (final a in joins) {
          for (final aside in asides) {
            neverSpent('$deed$a $aside paid my invoice 600 dollars');
            final other = others[n++ % others.length];
            neverSpent('$deed$a $other $aside paid our fee 600 dollars');
            final b = joins[n % joins.length];
            neverSpent(
              '$deed$a $other$b ${deeds[n % deeds.length]} $aside '
              'paid my commission 600 dollars',
            );
          }
        }
      }
      for (final pays in [
        'finally wired',
        'then sent the rent',
        'deposited',
        'paid the bill',
      ]) {
        // Behind a comma the payment is read as a sentence of its own.
        for (final join in joins.where((j) => j != ',')) {
          neverSpent('my client called$join $pays 600 dollars');
          neverSpent('dad came$join the tenant agreed$join $pays 600 dollars');
        }
      }
    });

    // A sign ends a clause: what stands before it does not pay, and it does
    // not hide a payer either.
    test('signs between the clauses, in both directions', () {
      const signs = [
        ' - ',
        ' — ',
        ' (',
        ') ',
        ' [',
        ' / ',
        ' ✅ ',
        ' • ',
        ' + ',
        ' & ',
        ' … ',
        ': ',
        '; ',
        '\n',
      ];
      void never(String kind, String text, String lang) {
        for (final read in [amountsOfQuickEntry, amountsOnCard]) {
          expect(
            read(text, lang).records.where((r) => r.startsWith(kind)),
            isEmpty,
            reason: text,
          );
        }
      }

      for (final sign in signs) {
        for (final before in [
          'the gym is open',
          'the exam is booked',
          'my license came',
          'the lesson was great',
          'the kids are registered',
        ]) {
          for (final what in ['my fee', 'our invoice']) {
            never('income', '$before${sign}paid $what 600 dollars', 'en');
          }
          never('income', '$before${sign}I paid my fee 600 dollars', 'en');
        }
        for (final before in ['dad came', 'Emily agreed', 'my client called']) {
          never(
            'expense',
            '$before${sign}finally paid my invoice 600 dollars',
            'en',
          );
        }
        for (final (before, spent) in [
          ('spor salonu açık', 'ücretimi ödedim'),
          ('kurs harikaydı', 'faturamı ödedim'),
          ('müşteri aradı', 'kahve aldım'),
        ]) {
          never('income', '$before$sign$spent 600 lira', 'tr');
        }
        for (final before in ['babam geldi', 'müşteri aradı']) {
          never('expense', '$before${sign}bana 600 lira gönderdi', 'tr');
        }
      }
    });

    for (final text in [
      'agency representing Tom and me paid my invoice 600 dollars',
      'people hiring Tom and me paid our fee 600 dollars',
      'label signing Tom and me paid my invoice 600 dollars',
      'tenant above Tom and me paid my invoice 600 dollars',
      'promoter thanked Tom and me paid my invoice 600 dollars',
      'me and Tom met Emily paid my invoice 600 dollars',
      'the client that booked Emily and I also paid the invoice 600 dollars',
    ]) {
      test(text, () => neverSpent(text));
    }

    // What follows the payment may own the sum: only a sentence that ends
    // with its sum turns what the words alone say.
    test('the sum behind another clause or another word', () {
      for (final who in [
        'the client already',
        'my client has already',
        'the studio just',
        'the company just',
        'they have',
        'my boss already',
      ]) {
        for (final what in ['my invoice', 'our fee', 'my commission']) {
          for (final rest in [
            ', dinner was 60 dollars',
            ' so dinner was 60 dollars',
            ' then groceries 60 dollars',
            ' (dinner 60 dollars)',
            '. coffee 60 dollars',
            ' but I groceries 60 dollars',
            ' to the gym 600 dollars',
            ' and charged me 60 dollars',
            ' and taxi 60 dollars',
            ' - lunch 60 dollars',
          ]) {
            final text = '$who paid $what$rest';
            for (final read in [amountsOfQuickEntry, amountsOnCard]) {
              expect(
                read(text, 'en').records.where((r) => r.startsWith('income')),
                isEmpty,
                reason: text,
              );
            }
          }
        }
      }
      for (final what in ['our invoices', 'my fees', 'our fees']) {
        for (final how in [
          'to the plumber',
          'in cash to the plumber',
          'with my card',
          'to the school',
          'from my account',
          'out of my pocket',
          'off by us',
        ]) {
          for (final read in [amountsOfQuickEntry, amountsOnCard]) {
            final text = '$what were paid $how 600 dollars';
            expect(
              read(text, 'en').records.where((r) => r.startsWith('income')),
              isEmpty,
              reason: text,
            );
          }
        }
      }
      for (final who in ['I finally', 'yesterday I', 'me and Tom', 'we both']) {
        for (final rest in [
          ', dad sent 600 dollars',
          ' and Emily paid me 600 dollars',
          ' (my client sent 600 dollars)',
        ]) {
          neverSpent('$who paid my invoice$rest');
        }
      }
    });

    // A sentence that holds only by its shape holds alone: words beside it, in
    // front or behind a sign, may say who really paid.
    test('a clause beside the sum', () {
      const rests = [
        ', to the plumber',
        '; plumber',
        '. by our tenant',
        ', dinner',
        ', plumber 40 dollars',
        '! coffee 5 dollars',
      ];
      for (final (said, kind) in [
        ('our invoices were paid 600 dollars', 'income'),
        ('the client already paid my invoice 600 dollars', 'income'),
        ('they have just paid our invoice 600 dollars', 'income'),
        ('the rent was paid 600 dollars', 'expense'),
        ('I finally paid my fee 600 dollars', 'expense'),
        ('saw my tenant and sent the rent 600 dollars', 'expense'),
      ]) {
        for (final read in [amountsOfQuickEntry, amountsOnCard]) {
          expect(read(said, 'en').records, ['$kind 600 USD'], reason: said);
          for (final text in [
            for (final r in rests) '$said$r',
            'our plumber: hello, $said',
          ]) {
            expect(
              read(text, 'en').records,
              isNot(contains('$kind 600 USD')),
              reason: text,
            );
          }
        }
      }
    });

    test('Turkish: the sum in a clause of its own', () {
      for (final text in [
        for (final who in ['alıcı', 'müşteri', 'kiracım'])
          for (final link in ['. ', ' - ', ' ('])
            '$who kirayı yatırdı${link}kira 600 lira',
        'alıcı para gönderdi. ödeme 600 lira',
        'alıcı kirayı yatırdı kira 600 lira',
        'alıcı kaporayı gönderdi 600 lira babama',
        'alıcı 600 lira para gönderdi babama',
        'alıcı kirayı yatırdı 600 lira, babama',
        'alıcı para gönderdi 600 lira ve market',
        'alıcı kirayı yatırdı 600 lira. babama',
      ]) {
        for (final read in [amountsOfQuickEntry, amountsOnCard]) {
          expect(read(text, 'tr').records, isEmpty, reason: text);
        }
      }
      for (final text in [
        'alıcı kaporayı gönderdi 600 lira',
        'alıcı bugün hesabıma 600 lira yatırdı',
        'müşteri parayı yolladı, 600 lira',
        'kiracım kirayı yatırdı 600 lira',
      ]) {
        for (final read in [amountsOfQuickEntry, amountsOnCard]) {
          expect(read(text, 'tr').records, ['income 600 TRY'], reason: text);
        }
      }
    });

    test('a sum in words is read as the same sum in digits', () {
      for (final (lang, digits, words, texts) in [
        (
          'en',
          '600 dollars',
          'six hundred dollars',
          [
            'the rent was paid #',
            'the rent was paid #, by my tenant',
            'the rent was paid #, to me',
            'the rent was paid #. my tenant did it',
            'my tenant called, the rent was paid #',
            'the rent got paid #, finally my tenant did it',
            'coffee 5 dollars, I finally paid my fee #',
            'I finally paid my fee #',
            'me and Tom paid our fee #, by my tenant',
            'our fees were paid #, to the plumber',
            'our fees were paid to the plumber #',
            'the studio already paid our fee #',
            'the studio already paid our fee, dinner was #',
            'saw my tenant and sent the rent #',
            'my client sent #',
          ],
        ),
        (
          'tr',
          '600 lira',
          'altı yüz lira',
          [
            'müşteri # gönderdi',
            'kiracı # yatırdı',
            'şirket # yatırdı',
            'patron # prim verdi',
            'müşteri # kargo gönderdi',
            'alıcı # kapora gönderdi',
            'alıcı # gönderdi ama hesabıma geçmedi',
            'alıcı kirayı yatırdı. kira #',
            'müşteri para gönderdi, market #',
            'bugün alıcı #lık hasar verdi',
          ],
        ),
      ]) {
        for (final text in texts) {
          for (final read in [amountsOfQuickEntry, amountsOnCard]) {
            expect(
              read(text.replaceAll('#', words), lang).records,
              read(text.replaceAll('#', digits), lang).records,
              reason: text,
            );
          }
        }
      }
      for (final text in [
        'müşteri altı yüz lira gönderdi',
        'kiracı beş bin lira yatırdı',
        'şirket altı yüz lira yatırdı',
      ]) {
        for (final read in [amountsOfQuickEntry, amountsOnCard]) {
          expect(
            read(text, 'tr').records.single,
            startsWith('income'),
            reason: text,
          );
        }
      }
      neverSpent('the rent was paid six hundred dollars, by my tenant');
      // The bill reader asks here, with the sum in words.
      neverSpent('our invoices were paid six hundred dollars');
      neverSpent('my tenant called, the rent was paid six hundred dollars');
    });

    // Where the words alone are asked, who acts makes nothing sure.
    test('Turkish: a thing worth the sum is no money that came in', () {
      for (final text in [
        'bugün alıcı 600 liralık hasar verdi',
        'bugün alıcı 600 liralık kazak verdi',
        for (final who in ['müşteri', 'kiracı', 'patron'])
          'bugün $who 600 liralık sipariş verdi',
        for (final who in ['müşteri', 'kiracı', 'patron', 'alıcı'])
          '$who 600 lira kargo gönderdi',
        'alıcı 600 liralık bozuk telefon gönderdi',
        'alıcı 600 lira beni taksiyle gönderdi',
        'alıcı 600 lira ürünü gönderdi',
        'alıcı çiçek 600 lira gönderdi',
        'banka söyledi alıcı 600 lira gönderdi',
        'alıcı 600 lira gönderdi ama hesabıma geçmedi',
      ]) {
        for (final read in [amountsOfQuickEntry, amountsOnCard]) {
          expect(read(text, 'tr').records, isEmpty, reason: text);
        }
      }
    });

    test('nothing but a sign stands before the amount', () {
      for (final text in [
        'received (600 dollars)',
        'my client sent me ✅ 600 dollars',
        'the homeowner paid my salary (600 dollars monthly',
      ]) {
        for (final read in [amountsOfQuickEntry, amountsOnCard]) {
          expect(
            read(text, 'en').records.where((r) => r.startsWith('expense')),
            isEmpty,
            reason: text,
          );
        }
      }
    });

    test('Turkish clauses in front of the payment', () {
      for (final who in ['babam', 'müşteri', 'kiracım', 'patron', 'Elif']) {
        for (final did in ['aradı', 'geldi', 'söz verdi']) {
          for (final join in [' ve', ' sonra', ' ama', ' çünkü', ',', '.']) {
            for (final gave in [
              'müşteri 600 lira gönderdi',
              'kiracı kirayı 600 lira yatırdı',
              'patron bana 600 lira verdi',
              'nihayet hesabıma 600 lira yatırdı',
            ]) {
              neverSpent('$who $did$join $gave', 'tr');
            }
          }
        }
      }
    });

    for (final text in [
      'I finally paid my invoice 60 dollars',
      'yesterday I still paid my invoice 60 dollars',
      'my client said I paid my invoice 60 dollars',
      'me and Tom finally paid our fee 60 dollars',
      'at the gym we both paid our fee 60 dollars',
    ]) {
      test('one says that one pays: $text', () {
        for (final read in [amountsOfQuickEntry, amountsOnCard]) {
          expect(read(text, 'en').records, ['expense 60 USD']);
        }
      });
    }

    test('a clause with "I" or "we" that describes the payer', () {
      for (final who in [
        'the client',
        'my old tenant',
        'the company',
        'an agency',
        'people',
        'dad',
        'Acme',
        'the clients Tom and',
      ]) {
        for (final link in ['', 'that', 'who', 'whom']) {
          for (final had in ['I had', 'we have', 'I now have', 'we did']) {
            for (final when in [
              'now',
              'here',
              'once',
              'still finally',
              'earlier quickly',
              'today at work finally',
              'last year',
            ]) {
              for (final what in ['my invoice', 'our fee', 'my salary']) {
                neverSure([who, link, had, when, 'paid', what, '600 dollars']);
              }
            }
          }
        }
      }
    });

    test('"that" right before the payment', () {
      for (final deed in [
        'met',
        'I met',
        'found',
        'saw',
        'worked for',
        'spoke to',
        'went to see',
        'ran into',
        'called',
        'had lunch with',
      ]) {
        for (final who in [
          'the client',
          'a sponsor',
          'my boss',
          'the studio',
          'that agency',
          'dad',
          'the gym',
          'Acme',
        ]) {
          for (final link in ['that', 'who', 'which', 'that finally']) {
            for (final what in ['my invoice', 'our fee', 'my commission']) {
              neverSure([deed, who, link, 'paid', what, '600 dollars']);
            }
          }
        }
      }
      for (final text in [
        'found out that paid my invoice 600 dollars',
        'saw that paid my fee 600 dollars',
        'I heard that paid our fee 600 dollars',
        'met the client that paid my invoice 600 dollars',
        'saw my boss that paid my commission 600 dollars',
        'met the client but paid my invoice 600 dollars',
        'thanked Acme because paid my invoice 600 dollars',
      ]) {
        neverSpent(text);
      }
    });

    test('a name that ends like an adverb', () {
      for (final before in [
        'for my client',
        'for the client',
        'to my tenant',
        'lunch with my client',
        'coffee with client',
        'dinner with our customers',
        'met my client',
        'saw my tenant and',
      ]) {
        for (final name in [
          'Kelly',
          'Emily',
          'Sally',
          'Lily',
          'Holly',
          'Molly',
          'Billy',
          'Beverly',
          'Shelly',
          'Carly',
          'Kimberly',
          'Polly',
        ]) {
          for (final one in [name, name.toLowerCase(), 'just $name']) {
            for (final did in [
              'sent',
              'finally wired',
              'paid the invoice',
              'deposited',
            ]) {
              neverSure([before, one, did, '600 dollars']);
            }
          }
        }
      }
    });

    test('a payment read as income is no subscription', () {
      for (final who in ['my boss', 'they', 'she already', 'the client']) {
        for (final what in ['my invoice', 'my fee', 'our commission']) {
          for (final often in ['each month', 'every month', 'monthly']) {
            neverSpent('$who paid $what 600 dollars $often');
            neverSpent('$who paid $what $often 600 dollars');
          }
        }
      }
    });

    test('a word that can stand alone before the payer', () {
      for (final prep in ['for', 'to', 'lunch with', 'after dinner with']) {
        for (final det in ['', 'the', 'a', 'my']) {
          for (final word in [
            'first time',
            'second',
            'last time',
            'long time',
            'wedding',
            'training',
            'coaching',
            'catering',
            'cleaning',
            'marketing',
            'consulting',
            'german',
            'local',
            'regular',
          ]) {
            for (final who in ['client', 'new client', 'tenant']) {
              for (final did in ['sent', 'wired', 'paid the invoice']) {
                neverSpent(
                  [
                    prep,
                    det,
                    word,
                    who,
                    did,
                    '400 dollars',
                  ].where((w) => w.isNotEmpty).join(' '),
                );
              }
            }
          }
        }
      }
    });

    for (final (text, want) in [
      ('to my tenant sent 200 dollars', 'expense 200 USD'),
      ('car insurance was paid 200 dollars', 'expense 200 USD'),
      ('the electricity bill got paid 80 dollars', 'expense 80 USD'),
      ('my fee got paid 900 dollars', 'income 900 USD'),
      ('met the client and paid my invoice 60 dollars', 'expense 60 USD'),
      ('my fee had been paid 900 dollars', 'income 900 USD'),
      (
        'for the first time my tenant sent the rent 900 dollars',
        'income 900 USD',
      ),
      ('for the first time the client wired 400 dollars', 'income 400 USD'),
    ]) {
      test('$text: $want', () {
        for (final read in [amountsOfQuickEntry, amountsOnCard]) {
          final got = read(text, 'en');
          expect(got.records, [want]);
          expect(got.asked, isEmpty);
        }
      });
    }
  });

  group('a payment that comes back', () {
    for (final (lang, text, want) in [
      ('en', 'paid the babysitter 50 dollars a week', 'expense 50 USD'),
      ('en', 'piano lessons cost me 50 dollars a week', 'expense 50 USD'),
      ('en', 'sent my mother 200 dollars a month', 'expense 200 USD'),
      ('tr', 'bakıcıya aylık 20000 lira ödedim', 'expense 20000 TRY'),
      ('tr', 'piyano dersi haftalık 500 lira ödedim', 'expense 500 TRY'),
      ('en', 'duolingo lessons 10 dollars a month', 'subscription 10 USD'),
      ('en', 'donation to wikipedia 3 dollars monthly', 'subscription 3 USD'),
      ('en', 'I spend 12 dollars a month on netflix', 'subscription 12 USD'),
      ('tr', 'netflix aylık 200 lira harcıyorum', 'subscription 200 TRY'),
      ('en', 'paid the tutor 40 dollars a week', 'expense 40 USD'),
      ('en', 'gave my daughter 20 dollars a week', 'expense 20 USD'),
      ('en', 'spend 15 dollars a month on icloud', 'subscription 15 USD'),
      ('en', 'yousician lessons 20 dollars monthly', 'subscription 20 USD'),
      ('en', 'charity box 25 dollars a month', 'subscription 25 USD'),
      ('en', 'donated 10 dollars a month to unicef', 'expense 10 USD'),
      ('tr', 'şoföre aylık 5000 lira ödedim', 'expense 5000 TRY'),
      ('tr', "spotify'a ayda 60 lira harcıyorum", 'subscription 60 TRY'),
      ('tr', 'cambly dersleri aylık 900 lira', 'subscription 900 TRY'),
      ('tr', 'öğretmene haftalık 900 lira ödedim', 'expense 900 TRY'),
      ('tr', 'unicef bağış aylık 100 lira', 'subscription 100 TRY'),
      ('tr', 'matematik dersi haftalık 700 lira ödedim', 'expense 700 TRY'),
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
      ('en', 'I pay my driver 200 dollars a month'),
      ('en', 'spent 30 dollars a week on food'),
      ('tr', 'babama her ay 3000 lira veriyorum'),
      ('tr', 'kahveye haftada 400 lira harcıyorum'),
      ('tr', 'benzine ayda 3000 lira harcadım'),
    ]) {
      test('a habit is asked: [$lang] $text', () {
        final got = amountsOnCard(text, lang);
        expect(got.records, isEmpty);
        expect(got.asked, ['expense']);
      });
    }
  });
}
