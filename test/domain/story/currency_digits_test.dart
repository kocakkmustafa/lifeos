// LIFEOS-M16 — one list says how many small units a story's money has.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/finance_story_words.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show captureListedCurrencyCodes;
import 'package:lifeos/domain/story/currency_digits.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/finance/domain/services/currency_service.dart';

const _whole = {'JPY', 'KRW', 'IDR', 'CLP', 'VND', 'HUF', 'ISK'};
const _thousandth = {'BHD', 'IQD', 'JOD', 'KWD', 'LYD', 'OMR', 'TND'};

void main() {
  test('every currency the app offers is in exactly one group', () {
    final offered = {
      ...CurrencyService.supportedCurrencies,
      ...CurrencyService.defaultRatesToUSD.keys,
      ...captureListedCurrencyCodes,
    };
    final without = {
      for (final c in offered)
        if (currencyDigits(c) == 0) c,
    };
    final withTwo = {
      for (final c in offered)
        if (currencyDigits(c) == 2) c,
    };
    expect(without, {'JPY', 'HUF', 'KRW'});
    expect(without.union(withTwo), offered);
    expect(without.intersection(withTwo), isEmpty);
  });

  test('both sides of the story read the same digits', () {
    for (final c in [..._whole, ..._thousandth, 'USD', 'TRY', currencyAsked]) {
      final want = _whole.contains(c)
          ? 0
          : _thousandth.contains(c)
          ? 3
          : 2;
      expect(currencyDigits(c), want, reason: c);
      expect(currencyDigits(c.toLowerCase()), want, reason: c);
      expect(minorDigitsOf(c), want, reason: c);
      final minor = toMinor(1500, c)!;
      expect(minorOf(1500, c), minor, reason: c);
      expect(fromMinor(minor, c), 1500, reason: c);
    }
    expect(toMinor(1500.5, 'HUF'), isNull, reason: 'asked, never rounded');
    expect(plainMoney(1500, 'HUF'), '1500');
    expect(plainMoney(150000, 'USD'), '1500.00');
    expect(plainMoney(1500000, 'KWD'), '1500.000');
  });

  test(
    'a saved fraction is read to the whole unit only without small units',
    () {
      expect(savedMinor(1500.4, 'JPY'), 1500);
      expect(savedMinor(10.005, 'USD'), toMinor(10.005, 'USD'));
      expect(savedMinor(double.nan, 'JPY'), isNull);
      expect(savedMinor(0.2, 'JPY'), isNull);
    },
  );

  test('three figures after the only mark are asked in every currency', () {
    for (final c in ['KWD', 'USD', 'HUF']) {
      for (final (text, lang) in [('1.500', 'en'), ('1,500', 'tr')]) {
        final found = findMoney(
          text,
          offset: 0,
          language: lang,
          profileCurrency: c,
        ).single;
        expect(found.money, isNull, reason: '$text $c');
      }
    }
    final whole = findMoney(
      '1500',
      offset: 0,
      language: 'en',
      profileCurrency: 'KWD',
    ).single;
    expect(whole.money, const Money(1500000, 'KWD'));
  });

  test('no second list stands in the story', () {
    final set = RegExp(r"'(?:HUF|KRW|JPY)'\s*(?:,|\|\|)\s*'[A-Z]{3}'");
    for (final dir in [
      'lib/application/story',
      'lib/application/sources',
      'lib/data/story',
      'lib/data/sources',
      'lib/domain/story',
      'lib/features/story',
      'lib/features/sources',
      'lib/shared/widgets',
    ]) {
      for (final f in Directory(dir).listSync(recursive: true)) {
        if (f is! File || !f.path.endsWith('.dart')) continue;
        if (f.path.endsWith('currency_digits.dart')) continue;
        expect(set.hasMatch(f.readAsStringSync()), isFalse, reason: f.path);
      }
    }
  });
}
