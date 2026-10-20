import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/finance/finance_input.dart';

void main() {
  for (final (locale, decimal, group) in [
    ('en', '.', ','),
    ('en-US', '.', ','),
    ('tr', ',', '.'),
    ('tr_TR', ',', '.'),
    ('es-419', '.', ','),
    ('pt-BR', ',', '.'),
    ('de', ',', '.'),
    ('fr', ',', '\u202f'),
    ('ja', '.', ','),
    ('ar', '.', ','),
    ('it', ',', '.'),
    ('ko', '.', ','),
    ('id', ',', '.'),
    ('pl', ',', '\u00a0'),
    ('hi', '.', ','),
    ('zh-Hans', '.', ','),
  ]) {
    test('$locale preserves decimals and validates grouping', () {
      expect(parseFinanceAmount('1${decimal}50', locale: locale), 1.5);
      expect(
        parseFinanceAmount('1${group}500${decimal}50', locale: locale),
        1500.5,
      );
      expect(parseFinanceAmount('1${group}500', locale: locale), 1500);
      expect(parseFinanceAmount('1500', locale: locale), 1500);
      expect(parseFinanceAmount('  +12${decimal}50  ', locale: locale), 12.5);
      expect(parseFinanceAmount('0${decimal}001', locale: locale), 0.001);
      expect(parseFinanceAmount('${decimal}50', locale: locale), 0.5);
      expect(parseFinanceAmount('-${decimal}50', locale: locale), -0.5);
      expect(parseFinanceAmount('-1${decimal}50', locale: locale), -1.5);
    });

    test('$locale never repairs invalid input into another amount', () {
      for (final input in [
        '',
        ' ',
        'NaN',
        'Infinity',
        '-Infinity',
        '1e3',
        r'$1.50',
        '1\t500',
        '1${group}50',
        '1234${group}567',
        '1${group}500${group}50',
        '1${decimal}',
        decimal,
        '1${decimal}2${decimal}3',
        '1${decimal}500${group}50',
        '9' * 400,
        '0$decimal${'0' * 400}1',
      ]) {
        expect(
          parseFinanceAmount(input, locale: locale),
          isNull,
          reason: input,
        );
      }
      if (locale != 'fr' && locale != 'pl') {
        expect(parseFinanceAmount('1 500', locale: locale), isNull);
      }
    });

    test('$locale edit text round-trips stored cents and precision', () {
      for (final amount in [0.0, 1.5, 1500.5, 1234.56789123, 1e-7, 1e21]) {
        final text = formatFinanceAmountInput(amount, locale: locale);
        expect(text.toLowerCase(), isNot(contains('e')));
        expect(parseFinanceAmount(text, locale: locale), amount, reason: text);
      }
      expect(
        formatFinanceAmountInput(1500.5, locale: locale),
        '1500${decimal}5',
      );
    });

    test('$locale field validation requires explicit finite amounts', () {
      String? error(String input, {bool allowZero = false}) =>
          financeAmountValidationError(
            input,
            locale: locale,
            invalidMessage: 'Invalid amount',
            allowZero: allowZero,
          );
      expect(error(''), 'Invalid amount');
      expect(error('NaN'), 'Invalid amount');
      expect(error('-1'), 'Invalid amount');
      expect(error('0'), 'Invalid amount');
      expect(error('0', allowZero: true), isNull);
      expect(error('', allowZero: true), 'Invalid amount');
      expect(error('-1', allowZero: true), 'Invalid amount');
      expect(error('1${decimal}50'), isNull);
    });
  }

  test('an unshipped language is not guessed', () {
    expect(parseFinanceAmount('1.50', locale: 'ru'), isNull);
    expect(
      () => formatFinanceAmountInput(1.5, locale: 'ru'),
      throwsArgumentError,
    );
  });

  test(
    'French and Polish permit defined grouping spaces but never remove arbitrary whitespace',
    () {
      for (final locale in ['fr', 'pl']) {
        for (final space in [' ', '\u00a0', '\u202f']) {
          expect(parseFinanceAmount('1${space}500,50', locale: locale), 1500.5);
          expect(parseFinanceAmount('1${space}50', locale: locale), isNull);
          expect(
            parseFinanceAmount('1$space${space}500,50', locale: locale),
            isNull,
          );
        }
        expect(parseFinanceAmount('1.500,50', locale: locale), isNull);
        expect(parseFinanceAmount('1,500.50', locale: locale), isNull);
      }
    },
  );

  test('Arabic native and Eastern digits use explicit separator systems', () {
    for (final input in ['١٬٥٠٠٫٥٠', '۱٬۵۰۰٫۵۰', '١,٥٠٠.٥٠', '۱۵۰۰.۵۰']) {
      expect(parseFinanceAmount(input, locale: 'ar'), 1500.5, reason: input);
    }
    expect(parseFinanceAmount('-١٫٥٠', locale: 'ar'), -1.5);
    for (final input in [
      '١٬٥٠',
      '١,٥٠٠٫٥٠',
      '١٬٥٠٠.٥٠',
      '1٢',
      '١۲',
      '\u061c-١٫٥',
    ]) {
      expect(parseFinanceAmount(input, locale: 'ar'), isNull, reason: input);
    }
    expect(parseFinanceAmount('١٫٥٠', locale: 'en'), isNull);
  });
}
