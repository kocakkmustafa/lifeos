// L2-058 — everyday sentences where a rule could offer a wrong record as
// ready, or lose a clear one. Read the way the quick entry of the app does.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';

import '../../support/capture_base_measurement.dart';

const _today = '2026-12-14';

void main() {
  group('the record is the one that was said', () {
    for (final (lang, text, want) in [
      ('en', r'my tenant sent the rent, $900', 'income 900 USD $_today'),
      ('tr', 'kiracı 12000 lira gönderdi', 'income 12000 TRY $_today'),
      ('en', r'saw a movie for $15', 'expense 15 USD $_today'),
      ('en', 'spent 20 pounds on lunch', 'expense 20 GBP $_today'),
      ('tr', '1.250 lira 50 kuruş ödedim', 'expense 1250.5 TRY $_today'),
      ('en', r'Made a payment of $200', 'expense 200 USD $_today'),
      ('en', r'Made a donation of $50', 'expense 50 USD $_today'),
      ('en', r'Made $200 today', 'income 200 USD $_today'),
      ('en', r'Left a $5 tip in the jar', 'expense 5 USD $_today'),
      ('en', r'Got a $5 tip', 'income 5 USD $_today'),
      ('tr', 'İçecek 45 TL', 'expense 45 TRY $_today'),
      ('tr', 'yiyecek 300 TL', 'expense 300 TRY $_today'),
      ('tr', 'kıymalı pide 220 TL', 'expense 220 TRY $_today'),
      ('tr', 'elmalı turta 90 TL', 'expense 90 TRY $_today'),
      ('tr', 'sarımsak 40 TL', 'expense 40 TRY $_today'),
      ('tr', "Başak'a 100 TL verdim", 'expense 100 TRY $_today'),
      ('en', r'Target $45', 'expense 45 USD $_today'),
      ('tr', 'bebek bezi 250 TL', 'expense 250 TRY $_today'),
      ('tr', 'çocuk bezi 250 TL', 'expense 250 TRY $_today'),
      ('en', r'Bought a $120 jacket', 'expense 120 USD $_today'),
      ('tr', 'gümüş kolye 900 TL', 'expense 900 TRY $_today'),
      ('tr', 'yetmiş lira verdim', 'expense 70 TRY $_today'),
      ('tr', '2 saat önce kahve içtim', 'caffeine 1 $_today'),
      ('en', 'had coffee 2 hours ago', 'caffeine 1 $_today'),
      ('tr', 'az önce 30 dk koştum', 'workout 30 $_today'),
      ('en', r'Made a $200 payment', 'expense 200 USD $_today'),
      ('en', r'Made a $50 donation', 'expense 50 USD $_today'),
      ('en', r'Got a haircut and left a $10 tip', 'expense 10 USD $_today'),
      ('tr', 'kahve aldım 20 TL bahşiş verdim', 'expense 20 TRY $_today'),
      ('en', r'Got to the airport by taxi for $40', 'expense 40 USD $_today'),
      ('en', r'Dinner for two $80', 'expense 80 USD $_today'),
      ('tr', "internetten 300 TL'lik sipariş geldi", 'expense 300 TRY $_today'),
      ('tr', "Ahmet'ten 500 lira geldi", 'income 500 TRY $_today'),
      ('tr', 'kuruyemiş 120 TL', 'expense 120 TRY $_today'),
      ('tr', 'bacak epilasyonu 500 TL', 'expense 500 TRY $_today'),
      ('tr', 'bebek mama 250 TL', 'expense 250 TRY $_today'),
      ('tr', 'çocuk ayakkabı 600 TL', 'expense 600 TRY $_today'),
      ('tr', 'arabayla parka gidip 30 dk koştum', 'workout 30 $_today'),
      ('tr', 'çocuk doktoru randevusu 25 Aralık', 'appointment 2026-12-25'),
      ('tr', 'bebek aşı randevusu yarın', 'appointment 2026-12-15'),
      ('tr', 'bağırsak ilacı 150 TL', 'expense 150 TRY $_today'),
      ('tr', 'dirsek kremi 120 TL', 'expense 120 TRY $_today'),
      ('en', 'coffee beans, twelve dollars fifty', 'expense 12.5 USD $_today'),
      ('en', r'lunch $12, should have cooked', 'expense 12 USD $_today'),
      ('tr', 'market 850 TL, çok yoruldum', 'expense 850 TRY $_today'),
      ('tr', 'kahve 120 TL, çok pahalı', 'expense 120 TRY $_today'),
      ('tr', 'yemek 400 TL, çok güzel olmuş', 'expense 400 TRY $_today'),
      (
        'tr',
        'market 850 TL, akşam arkadaşlarla buluşacağım',
        'expense 850 TRY $_today',
      ),
      ('tr', 'market 850 TL, eve gitmem lazım', 'expense 850 TRY $_today'),
      ('en', r'lunch $18, so expensive', 'expense 18 USD $_today'),
      ('en', r'lunch $12, going to the gym later', 'expense 12 USD $_today'),
      ('tr', '10 dk ip atladım', 'workout 10 $_today'),
      ('en', 'new gloves 25 dollars, yesterday', 'expense 25 USD 2026-12-13'),
      ('tr', 'dün balık aldım, 420 lira tuttu', 'expense 420 TRY 2026-12-13'),
      (
        'en',
        'took a taxi home yesterday, 18 dollars',
        'expense 18 USD 2026-12-13',
      ),
      ('en', 'slept from 10:30pm to 6am', 'sleep 7.5 $_today'),
      ('tr', '1 litre suyu bitirdim', 'water 1000 $_today'),
      ('en', 'boxing class 45 minutes', 'workout 45 $_today'),
    ]) {
      test(text, () => expect(readAsApp(text, lang).records, [want]));
    }
  });

  group('two records joined by hem … hem (de) are both read', () {
    for (final (text, want) in [
      (
        'hem 20 dk yoga yaptım hem 3 bardak su içtim',
        ['workout 20 $_today', 'water 750 $_today'],
      ),
      (
        'hem 20 dk yoga yaptım hem de 3 bardak su içtim',
        ['workout 20 $_today', 'water 750 $_today'],
      ),
      (
        'hem kahveye 90 TL verdim hem de 2 bardak su içtim',
        ['expense 90 TRY $_today', 'water 500 $_today'],
      ),
      (
        'bugün hem 5000 adım attım hem de 30 dk yüzdüm',
        ['steps 5000 $_today', 'workout 30 $_today'],
      ),
    ]) {
      test(text, () => expect(readAsApp(text, 'tr').records, want));
    }
    test('"hem de" without a second number stays one record', () {
      expect(readAsApp('kahve 120 TL, hem de çok pahalı', 'tr').records, [
        'expense 120 TRY $_today',
      ]);
    });
  });

  group('a day said before a bare amount is the day of that amount', () {
    for (final (lang, text, want) in [
      (
        'en',
        r'went to the store yesterday, spent $45',
        'expense 45 USD 2026-12-13',
      ),
      (
        'tr',
        'dün pazara gittim, 300 TL harcadım',
        'expense 300 TRY 2026-12-13',
      ),
    ]) {
      test(text, () => expect(readAsApp(text, lang).records, [want]));
    }
  });

  test('a weekend appointment does not open the day of a purchase', () {
    for (final (lang, text, want) in [
      ('tr', 'kahve 90 TL, hafta sonu diş randevusu', 'expense 90 TRY $_today'),
      (
        'en',
        r'lunch $12, dentist appointment this weekend',
        'expense 12 USD $_today',
      ),
      (
        'en',
        r'lunch $12, doctor appointment on the weekend',
        'expense 12 USD $_today',
      ),
      (
        'en',
        r'haircut appointment on the weekend, coffee $5',
        'expense 5 USD $_today',
      ),
    ]) {
      expect(readAsApp(text, lang).records, [want], reason: text);
    }
  });

  // A price right after a plan to buy may be that plan's price: it is neither
  // dropped nor offered as ready, it is asked. Said as paid, it is ready.
  group('a plan before a purchase does not delete it, it asks', () {
    for (final (lang, text, want) in [
      ('en', r'need to get some sleep, coffee $4', 'expense 4 USD $_today'),
      ('en', r'I have to get up early, taxi $18', 'expense 18 USD $_today'),
      ('en', 'need to buy milk\nlunch \$12', 'expense 12 USD $_today'),
      ('en', r'going to book a flight, dinner $30', 'expense 30 USD $_today'),
      (
        'tr',
        'çocuğu okuldan almam lazım, taksi 200 TL',
        'expense 200 TRY $_today',
      ),
      ('tr', 'süt almam lazım, öğle yemeği 180 TL', 'expense 180 TRY $_today'),
      ('tr', 'ekmek alacağım, kahve 90 TL', 'expense 90 TRY $_today'),
    ]) {
      test(text, () {
        final got = readAsApp(text, lang);
        expect(got.records, isEmpty, reason: 'not ready');
        expect(got.asked, [want.split(' ').first], reason: 'not dropped');
      });
    }
    for (final (lang, text, want) in [
      ('en', r'need to buy milk, paid $12 for lunch', 'expense 12 USD $_today'),
      (
        'tr',
        'süt almam lazım, öğle yemeğine 180 TL verdim',
        'expense 180 TRY $_today',
      ),
    ]) {
      test(text, () => expect(readAsApp(text, lang).records, [want]));
    }
  });

  group('nothing is offered as ready', () {
    for (final (lang, text) in [
      ('en', 'Mood a bit low'),
      ('tr', 'Moralim bir hayli iyi'),
      ('tr', 'moralim iki gündür bozuk'),
      ('en', r'Electric bill has to be paid, $96'),
      ('en', r'Electricity bill not paid yet $50'),
      ('tr', 'yedi sekiz saat uyudum'),
      ('tr', 'bir iki saat uyudum'),
      ('en', 'I slept six or seven hours'),
      ('en', 'drank two or three glasses of water'),
      ('tr', '2 saat önce koştum'),
      ('tr', 'bir saat önce yürüdüm'),
      ('en', 'went for a run 2 hours ago'),
      ('en', 'Drove 30 minutes to the gym'),
      ('es', 'Gym 18:30 h'),
      ('tr', 'yüz 50 lira ödedim'),
      ('en', 'Dentist appointment was moved'),
      ('en', r'bought two $50 shirts'),
      ('en', r'Made 20 cupcakes for $15'),
      ('en', 'mood one of those days'),
      ('en', 'I slept between six and seven hours'),
      ('tr', 'altı ile yedi saat arası uyudum'),
      ('tr', 'yedi buçuk sekiz saat uyudum'),
      ('tr', '2 saat 15 dakika önce koştum'),
      ('en', 'It took me 30 minutes to get to the gym'),
      ('tr', 'Spor salonuna arabayla 30 dk gittim'),
      ('es', 'Yoga 10:00 hrs'),
      ('tr', '30 dk koşarsam yeter'),
      ('tr', '30 dk yürürsem iyi gelir'),
      ('tr', 'arabayı satarsam 700 bin lira eder'),
      ('tr', 'çocuk iki saat yüzdü'),
      ('tr', 'Marketten alışveriş 600 TL geldi'),
      ('tr', 'Elektrikten 800 TL geldi'),
      ('tr', 'Süpermarketten 600 TL geldi'),
      ('en', 'Took the car for a spin for 30 minutes'),
      ('en', 'Talked to the gym manager for 20 minutes'),
      ('en', 'chatted with my trainer at the gym for 15 minutes'),
      ('en', 'relaxed in the gym sauna for 20 minutes'),
      ('en', 'we want to paint the house, about 900 dollars'),
      ('tr', 'yeni araba almamız lazım, 900 bin TL'),
      ('en', 'we need to get a new fridge, probably 800 dollars'),
      ('tr', 'yeni buzdolabı almamız lazım, herhalde 40 bin TL'),
      ('en', 'we need to replace the tires, new tires 600 dollars'),
      ('en', 'I want to buy a bike, a decent one is 700 dollars'),
      ('tr', 'koltuk almamız lazım, iyisi 30 bin TL'),
      ('en', 'some time ago I paid 60 dollars for shoes'),
      ('tr', 'geçenlerde 400 TL kitap aldım'),
      ('en', 'over the weekend I ran 40 minutes'),
      ('en', 'ran 30 minutes, paid 20 dollars, yesterday'),
      ('tr', 'çocuk 50 TL harcadı'),
    ]) {
      test(text, () => expect(readAsApp(text, lang).records, isEmpty));
    }
  });

  group('an unpaid bill stays a bill that asks', () {
    for (final text in [
      r'Electric bill has to be paid, $96',
      r'Electricity bill not paid yet $50',
    ]) {
      test(text, () => expect(readAsApp(text, 'en').asked, ['bill']));
    }
  });

  test('a bill keeps its day and amount next to a slash date', () {
    final c = parseCaptureCandidates(
      r'Rent due 3/5 $900',
      now: baseNow,
      dayFirst: false,
      languageCode: 'en',
    ).single;
    expect((c.kind.name, c.amount), ('bill', 900));
    // The year is inferred, so the app asks before it writes.
    expect(c.date, DateTime(2027, 3, 5));
    expect(readAsApp(c.raw, 'en').asked, ['bill']);
  });

  test('a moved appointment is still an appointment', () {
    final got = readAsApp('Dentist appointment was moved to December 20', 'en');
    expect(got.records, ['appointment 2026-12-20']);
  });

  // The kinds of fault the seventh set showed, in other sentences.
  group('the day, the money and the person that were said', () {
    for (final (lang, text, want) in [
      (
        'en',
        'paid 60 Australian dollars for the reef tour',
        'expense 60 AUD $_today',
      ),
      ('en', 'eleven Canadian dollars for poutine', 'expense 11 CAD $_today'),
      ('en', 'four pounds eighty for a sandwich', 'expense 4.8 GBP $_today'),
      ('tr', 'magnete 9 İsviçre frangı verdim', 'expense 9 CHF $_today'),
      ('tr', '20 Avustralya doları harcadım', 'expense 20 AUD $_today'),
      ('en', "Friday's pizza cost 24 dollars", 'expense 24 USD 2026-12-11'),
      ('tr', 'cumanın kahvesi 95 TL tuttu', 'expense 95 TRY 2026-12-11'),
      ('tr', 'işten 2.000 TL avans aldım', 'income 2000 TRY $_today'),
      (
        'en',
        'my client paid my invoice, 700 dollars',
        'income 700 USD $_today',
      ),
      ('tr', 'patron 1.500 TL ikramiye verdi', 'income 1500 TRY $_today'),
      ('tr', 'dedem bana 200 lira harçlık verdi', 'income 200 TRY $_today'),
      (
        'tr',
        'araba taksiti 4.000 TL ayın 22\'sine kadar',
        'bill 4000 TRY 2026-12-22',
      ),
      ('en', 'mortgage 900 dollars due December 30', 'bill 900 USD 2026-12-30'),
      ('en', 'swam for three quarters of an hour', 'workout 45 $_today'),
      ('en', 'three lattes before noon', 'caffeine 3 $_today'),
      ('en', 'optician tomorrow at 11', 'appointment 2026-12-15'),
      ('en', 'played badminton for 50 minutes', 'workout 50 $_today'),
      ('en', 'drank an espresso before the meeting', 'caffeine 1 $_today'),
      ('tr', 'mod 4', 'mood 4 $_today'),
      // The eighth set: a day of the month said in words.
      ('tr', 'ayın üçünde 300 lira verdim', 'expense 300 TRY 2026-12-03'),
      ('tr', 'ayın on birinde 40 dk koştum', 'workout 40 2026-12-11'),
      ('tr', 'ayın onunda maaş yattı 30 bin TL', 'income 30000 TRY 2026-12-10'),
      ('en', 'spent 40 dollars on the fifth', 'expense 40 USD 2026-12-05'),
    ]) {
      test(text, () => expect(readAsApp(text, lang).records, [want]));
    }

    test('two deeds without a mark between them are two records', () {
      expect(readAsApp('40 dk koştum sonra 3 bardak su içtim', 'tr').records, [
        'workout 40 $_today',
        'water 750 $_today',
      ]);
      // A day said once would be lost for the second part.
      expect(
        readAsApp('dün 40 dk koştum sonra 3 bardak su içtim', 'tr').records,
        isEmpty,
      );
    });
  });

  group('open: never a ready record', () {
    for (final (lang, text) in [
      ('en', '90 Jamaican dollars for lunch'),
      ('en', 'daycare averages 1200 dollars'),
      ('tr', 'kira ortalama 15.000 TL'),
      ('en', 'zelle 60 dollars Mark'),
      ('tr', 'dolar hesabı 300 TL işlem'),
      ('tr', 'birkaç çay içtim'),
      ('en', 'a couple of lattes today'),
      ('en', "my cousin's kid did 9,000 steps"),
      ('en', 'the board meeting ran 3 hours'),
      ('en', 'the yoga class lasts 60 minutes'),
      ('tr', 'usta 900 istedi 700 lira ödedim galiba'),
      ('en', 'paid somewhere between 20 and 30 dollars'),
      ('en', 'Thurs 45 minutes of yoga'),
      ('tr', '6,400 adım'),
      ('en', r'sticker said $15, cashier said $18'),
      ('tr', 'etiketi 200 lira, kasada 240 dediler, aldım'),
      ('en', 'left 20 dollars on the second shelf'),
      ('en', '6.400 steps'),
    ]) {
      test(text, () => expect(readAsApp(text, lang).records, isEmpty));
    }
  });

  group('Turkish and English words do not judge other languages', () {
    for (final (lang, text, kind) in [
      ('es', 'Mi salario 1200 €', 'income'),
      ('pt', 'Almoço no restaurante 25 €', 'expense'),
      ('it', 'Cena per due 40 €', 'expense'),
      ('de', 'Ich habe im Supermarkt 45 € ausgegeben', 'expense'),
      ('fr', "J'ai payé 45 € au supermarché", 'expense'),
    ]) {
      test(text, () {
        final e = parseQuickCapture(text, languageCode: lang).single;
        expect((e.type.name, e.confident), (kind, true));
      });
    }
  });

  group('a second look: everyday words that only sound like a record', () {
    for (final (lang, text, want) in [
      (
        'tr',
        'Kendi paramla aldım 500 lira kulaklık',
        'expense 500 TRY $_today',
      ),
      ('tr', 'Paraşüt aldım 900 TL', 'expense 900 TRY $_today'),
      (
        'tr',
        'Kapıda ödemeyle aldım 350 lira tişört',
        'expense 350 TRY $_today',
      ),
      ('tr', 'Kargo bana ulaştı, 75 lira ödedim', 'expense 75 TRY $_today'),
      ('tr', 'Siparişim bana geldi 320 TL', 'expense 320 TRY $_today'),
      ('tr', 'pizza bana 250 liraya geldi', 'expense 250 TRY $_today'),
      (
        'tr',
        'piyango bileti aldım 100 lira boş çıktı',
        'expense 100 TRY $_today',
      ),
      ('tr', 'eve gelirken 50 liralık ekmek aldım', 'expense 50 TRY $_today'),
      ('tr', 'dedem bana 500 lira harçlık verdi', 'income 500 TRY $_today'),
      ('tr', 'patron 2000 lira prim verdi', 'income 2000 TRY $_today'),
      ('en', r'my dad sent me $200', 'income 200 USD $_today'),
      ('en', 'client paid my invoice 300 dollars', 'income 300 USD $_today'),
      ('en', 'i paid my fee 50 dollars', 'expense 50 USD $_today'),
      ('en', 'taxi brought me home for 20 dollars', 'expense 20 USD $_today'),
      ('en', r'paycheck landed $2000', 'income 2000 USD $_today'),
      ('en', r"McDonald's kids meal $8", 'expense 8 USD $_today'),
      ('en', r"Joe's cat food $12", 'expense 12 USD $_today'),
      ('en', r"Sam's mom paid me $40", 'income 40 USD $_today'),
      ('en', r'Mexican dollar store $5', 'expense 5 USD $_today'),
      ('en', 'fifty Hong Kong dollars for dinner', 'expense 50 HKD $_today'),
      ('en', r'Groceries paid $90', 'expense 90 USD $_today'),
      ('en', 'new shoes bought for 80 dollars', 'expense 80 USD $_today'),
      (
        'en',
        r'I said yes and bought a jacket for $80',
        'expense 80 USD $_today',
      ),
      ('en', r'Sticker pack $5', 'expense 5 USD $_today'),
      ('en', r'One day pass $30', 'expense 30 USD $_today'),
      ('en', r"Ruby Tuesday's dinner $40", 'expense 40 USD $_today'),
      ('en', 'lunch, 5 quid', 'expense 5 GBP $_today'),
      ('en', 'two pounds fifty for apples', 'expense 2.5 GBP $_today'),
      ('en', r'Paid $15 for parking until 6pm', 'expense 15 USD $_today'),
      ('en', r'paid rent this month $900', 'expense 900 USD $_today'),
      ('tr', 'Eve kadar taksi 180 lira ödedim', 'expense 180 TRY $_today'),
      ('tr', '2 kilo kadar kiraz aldım 150 lira', 'expense 150 TRY $_today'),
      ('tr', 'Lazer işlemine 1200 lira verdim', 'expense 1200 TRY $_today'),
      (
        'tr',
        'Bu ayın on bin lira kirasını ödedim',
        'expense 10000 TRY $_today',
      ),
      ('tr', 'bu ayın ikinci kahvesi 90 TL', 'expense 90 TRY $_today'),
      ('tr', 'ayın dördünde 300 lira verdim', 'expense 300 TRY 2026-12-04'),
      (
        'tr',
        'geçen ayın yirmi dördünde 300 lira verdim',
        'expense 300 TRY 2026-11-24',
      ),
      ('tr', 'koltukta 40 dakika kestirdim', 'sleep 0.67 $_today'),
      ('en', 'fell asleep at 11, slept 7 hours', 'sleep 7 $_today'),
      ('en', 'surfed 90 minutes', 'workout 90 $_today'),
      ('en', 'squash 40 minutes', 'workout 40 $_today'),
      ('en', 'Quickly walked 20 minutes', 'workout 20 $_today'),
      ('en', 'Ran a half marathon in 120 minutes', 'workout 120 $_today'),
      ('en', 'Walked 30 minutes at quarter past five', 'workout 30 $_today'),
      ('tr', '12500 adım attım 450 kalori yaktım', 'steps 12500 $_today'),
      ('en', '8000 steps at 6.30 pm', 'steps 8000 $_today'),
      ('tr', 'telefon 2.940 adım saymış', 'steps 2940 $_today'),
      ('tr', 'İki şekerli çay içtim', 'caffeine 1 $_today'),
      ('tr', 'On numara kahve içtim', 'caffeine 1 $_today'),
      ('en', 'had coffee on the balcony', 'caffeine 1 $_today'),
      ('en', 'had coffee with a few friends', 'caffeine 1 $_today'),
      ('en', '2 coffees before the meeting', 'caffeine 2 $_today'),
      ('en', "I'm in a meeting tomorrow at 10", 'appointment 2026-12-15'),
      (
        'en',
        'Meeting on the 3rd floor tomorrow at 10',
        'appointment 2026-12-15',
      ),
      ('tr', "Randevu saat 3'ünde yarın", 'appointment 2026-12-15'),
      ('en', 'doctor on January 1', 'appointment 2027-01-01'),
      (
        'tr',
        "önümüzdeki ayın 25'inde dişçi randevusu",
        'appointment 2027-01-25',
      ),
      ('en', 'appointment on the 20th of next month', 'appointment 2027-01-20'),
      ('en', 'appointment on the 23rd of January', 'appointment 2027-01-23'),
      ('tr', 'Eğitim faturası 5000 TL 20 Aralık', 'bill 5000 TRY 2026-12-20'),
      (
        'en',
        r'United Healthcare bill $200 due December 20',
        'bill 200 USD 2026-12-20',
      ),
    ]) {
      test(text, () => expect(readAsApp(text, lang).records, [want]));
    }

    for (final (lang, text, kind) in [
      ('tr', 'Bana 500 liraya verdi telefonu', 'expense'),
      ('tr', 'Elektrik bana 800 lira geldi', 'expense'),
      ('tr', 'Garson bana 450 liralık hesap verdi', 'expense'),
      ('tr', 'Şirket 5000 lira vergi ödedi', 'expense'),
      ('tr', "patron Ali'ye 500 TL prim verdi", 'expense'),
      ('tr', 'İade kargosu geldi 60 lira ödedim', 'expense'),
      ('tr', 'Genelde gittiğim kafede 90 TL', 'expense'),
      ('tr', 'Bu ay toplam 5000 lira harcadım', 'expense'),
      ('tr', 'her ayın beşinde 500 lira aidat ödedim', 'expense'),
      ('tr', 'elektrik süpürgesi 3000 lira kadar tuttu', 'expense'),
      ('en', r'My car payment cleared $400', 'expense'),
      ('en', 'got reimbursed for lunch 30 dollars', 'expense'),
      ('en', r'put $200 in the bank', 'expense'),
      ('en', r'spent $300 this month', 'expense'),
      ('en', r'This month I spent $2000', 'expense'),
      ('en', r'Average burger $9', 'expense'),
      ('en', 'made 3 pounds of jam for 20 dollars', 'expense'),
      ('en', 'Paid 20 dollars 30 for lunch', 'expense'),
      ('en', '60 rupees for tea', 'expense'),
      ('en', r'client finally paid $300', 'expense'),
      ('en', "Tom's phone counted 9,000 steps", 'steps'),
      ('tr', 'kardeşimin telefonu 9.000 adım saymış', 'steps'),
      ('tr', 'çok kahve içtim', 'caffeine'),
      ('en', 'a third of an hour of yoga', 'workout'),
      ('tr', "annemin kirası 20 Aralık'a kadar 5000 TL", 'bill'),
      ('en', "my brother's rent 500 dollars due December 20", 'bill'),
    ]) {
      test('asked: $text', () {
        final got = readAsApp(text, lang);
        expect(got.records, isEmpty);
        expect(got.asked, [kind]);
      });
    }

    for (final (lang, text) in [
      ('tr', 'Sınav için 3 saat çalıştım'),
      ('tr', 'Saçımı kestirdim, 30 dakika'),
      ('tr', 'Fidana 2 litre su diktim'),
      ('tr', 'Doktor Strange yarın sinemada'),
      ('tr', 'Yarın kuaförüm kapalı'),
      ('tr', 'yarın görüşmek üzere'),
      ('tr', 'yarın doktora dersi var'),
      ('en', 'Surfed the web 2 hours'),
      ('en', 'Roast squash 40 minutes'),
      ('en', 'Lifting the couch took 20 minutes'),
      ('en', 'Took 20 minutes to fall asleep'),
      ('en', 'Baby asleep 2 hours'),
      ('en', 'Emptied 3 liters of water from the tank'),
      ('en', r'average rent here is $2000'),
      ('en', r"Tom's sister paid $40"),
      ('en', 'slept seven and three quarter hours'),
      ('en', 'Exam results tomorrow'),
      ('en', "My sister's interview is tomorrow"),
      ('en', 'eye exam January 5 2020'),
      ('en', 'Tax return deadline is Friday'),
    ]) {
      test('no record: $text', () {
        final got = readAsApp(text, lang);
        expect(got.records, isEmpty);
        expect(got.asked, isEmpty);
      });
    }

    test('only the candidate parser cuts between two deeds', () {
      const text = 'ran 40 minutes then had a coffee';
      expect(splitCaptureSegments(text, englishAnd: true), [text]);
      expect(
        splitCaptureSegments(text, englishAnd: true, twoDeeds: true),
        hasLength(2),
      );
      // A long text without marks is not read again at every verb.
      final long = List.filled(60, 'walked 5 minutes then').join(' ');
      expect(splitCaptureSegments(long, englishAnd: true, twoDeeds: true), [
        long,
      ]);
    });
  });
}
