// L2-058 — everyday sentences where a rule could offer a wrong record as
// ready, or lose a clear one. Read the way the quick entry of the app does.
import 'package:flutter_test/flutter_test.dart';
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
    final got = readAsApp(r'Rent due 3/5 $900', 'en');
    expect([...got.records, ...got.asked].single, startsWith('bill'));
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
    ]) {
      test(text, () {
        final e = parseQuickCapture(text, languageCode: lang).single;
        expect((e.type.name, e.confident), (kind, true));
      });
    }
  });
}
