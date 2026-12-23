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
}
