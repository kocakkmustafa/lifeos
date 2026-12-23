// Package 8: money from the words is read as written or asked, never
// guessed (requests/L2-062.md section 12 point 13). Synthetic values only.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/finance_story_words.dart';
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/story/story_types.dart';

void main() {
  test('a written number is read in the language of its words', () {
    expect(readWrittenNumber('1.500', 'tr'), 1500);
    expect(readWrittenNumber('1,500', 'en'), 1500);
    expect(readWrittenNumber('10.99', 'en'), 10.99);
    expect(readWrittenNumber('1.234,56', 'tr'), 1234.56);
    expect(readWrittenNumber('1,234.56', 'en'), 1234.56);
    expect(readWrittenNumber('12', 'en'), 12);
    expect(readWrittenNumber('149,90', 'tr'), 149.9);
  });

  test('an unclear separator is asked', () {
    expect(readWrittenNumber('10.99', 'tr'), isNull);
    expect(readWrittenNumber('1,5,0', 'en'), isNull);
    expect(readWrittenNumber('1234.5', 'tr'), isNull);
    expect(readWrittenNumber('1234,567.5', 'en'), isNull);
    expect(readWrittenNumber('1,', 'en'), isNull);
  });

  test('minor units keep what the currency keeps, never rounded away', () {
    expect(minorOf(149, 'TRY'), 14900);
    expect(minorOf(10.99, 'USD'), 1099);
    expect(minorOf(1500, 'JPY'), 1500);
    expect(minorDigitsOf('jpy'), 0);
    expect(minorOf(10.999, 'USD'), isNull);
    expect(minorOf(1.5, 'JPY'), isNull);
    expect(minorOf(0, 'TRY'), isNull);
    expect(minorOf(-5, 'TRY'), isNull);
    expect(minorOf(double.nan, 'TRY'), isNull);
  });

  group('findMoney', () {
    MoneyWords one(String t, {String lang = 'en', String? profile = 'TRY'}) {
      final m = findMoney(
        t,
        offset: 3,
        language: lang,
        profileCurrency: profile,
      );
      expect(m, hasLength(1), reason: t);
      return m.single;
    }

    test('a marked amount: value, currency and the exact words', () {
      const t = 'Netflix her ayın 15inde 149 TL';
      final m = one(t, lang: 'tr');
      expect(m.money, const Money(14900, 'TRY'));
      expect(m.marked, isTrue);
      expect(m.conversion, SourceConversion.asWritten);
      expect(t.substring(m.span.start - 3, m.span.end - 3), '149 TL');
    });

    test('a mark before the number', () {
      const t = 'Spotify \$10.99 a month';
      final m = one(t);
      expect(m.money, const Money(1099, 'USD'));
      expect(t.substring(m.span.start - 3, m.span.end - 3), '\$10.99');
      expect(one('budget €400').money, const Money(40000, 'EUR'));
    });

    test('a plain number takes the profile currency by name', () {
      final m = one('aylık 3000 bütçe', lang: 'tr');
      expect(m.money, const Money(300000, 'TRY'));
      expect(m.marked, isFalse);
      expect(m.conversion, SourceConversion.profileCurrency);
    });

    test('two plain numbers, no profile, or an unknown mark: asked', () {
      final two = findMoney('3 kere 3000', offset: 0, language: 'tr');
      expect(two, hasLength(2));
      expect(two.every((m) => m.money == null), isTrue);
      expect(one('budget 400', profile: null).money, isNull);
      expect(one('paid 50 rub').money, isNull);
      expect(one('paid 50 rub').currency, isNull);
      expect(one('10.99 TL', lang: 'tr').money, isNull);
    });

    test('never a wrong amount or currency: asked instead', () {
      final rent = findMoney(
        'kira 2000 verdim 2 ay',
        offset: 0,
        language: 'tr',
        profileCurrency: 'TRY',
      );
      expect(rent.every((m) => m.money == null), isTrue);
      expect(
        findMoney(
          "kira her ayın 5'inde",
          offset: 0,
          language: 'tr',
          profileCurrency: 'TRY',
        ),
        isEmpty,
      );
      expect(
        findMoney(
          "A101'de ekmek",
          offset: 0,
          language: 'tr',
          profileCurrency: 'TRY',
        ),
        isEmpty,
      );
      expect(one('paid 50 pesos', profile: 'USD').money, isNull);
      expect(one('paid 50 widgets', profile: 'USD').money, isNull);
      // A word of time or frequency makes the number a count.
      expect(one('kira 2 ay önce ödedim', lang: 'tr').money, isNull);
      expect(one('paid 2 a month').money, isNull);
      expect(one('2 per week').money, isNull);
      expect(one('2 aylık abonelik', lang: 'tr').money, isNull);
      expect(one('2 por semana', lang: 'es').money, isNull);
      expect(
        findMoney(
          'kira her ayın 5’inde',
          offset: 0,
          language: 'tr',
          profileCurrency: 'TRY',
        ),
        isEmpty,
      );
      expect(one('50  TL', lang: 'tr').money, const Money(5000, 'TRY'));
      expect(one('TL 50', lang: 'tr').money, const Money(5000, 'TRY'));
      expect(one('₩15.000 lunch').money, isNull);
      expect(one('10.9999999999 USD').money, isNull);
      expect(one('149,999 TL', lang: 'tr').money, isNull);
    });

    test('a day of the month or an ordinal is no amount', () {
      for (final (t, lang) in [
        ('kira her ayın 5. günü', 'tr'),
        ('kira her ayın 5', 'tr'),
        ('rent on the 3', 'en'),
        ('Miete am 3', 'de'),
        ('el 5 pago el alquiler', 'es'),
      ]) {
        expect(
          findMoney(t, offset: 0, language: lang, profileCurrency: 'TRY'),
          isEmpty,
          reason: t,
        );
      }
      // A sentence end is no ordinal: both numbers stay, both asked.
      final two = findMoney(
        'budget 400. I spent 120',
        offset: 0,
        language: 'en',
        profileCurrency: 'TRY',
      );
      expect(two, hasLength(2));
      expect(two.every((m) => m.money == null), isTrue);
      // A marked amount beside a day stays money.
      expect(
        findMoney(
          'kira her ayın 5. günü 9000 TL',
          offset: 0,
          language: 'tr',
          profileCurrency: 'TRY',
        ).single.money,
        const Money(900000, 'TRY'),
      );
    });

    test("a kind's own frame keeps a plain amount money", () {
      final period = RegExp(r'^\s*a month');
      expect(one('budget 400 a month').money, isNull);
      expect(
        findMoney(
          'budget 400 a month',
          offset: 0,
          language: 'en',
          profileCurrency: 'TRY',
          frame: period,
        ).single.money,
        const Money(40000, 'TRY'),
      );
    });

    test('a year or a number glued to letters is no amount', () {
      expect(
        findMoney('warranty until 2028', offset: 0, language: 'en'),
        isEmpty,
      );
      expect(findMoney('on the 3rd', offset: 0, language: 'en'), isEmpty);
    });
  });

  test('a money field is sourced or asked; its check values', () {
    final w = findMoney('149 TL', offset: 0, language: 'tr').single;
    final f = moneyField('amount', w);
    expect(f.value, const Money(14900, 'TRY'));
    expect(f.span, const SourceSpan(0, 6));
    expect(f.checkFields, {SourceField.amount, SourceField.currency});
    final c = moneyCheck(f);
    expect(c.values.single.value, 149);
    expect(c.values.single.unit, ValueUnit.money);
    expect(c.currency, 'TRY');
    final plain = moneyField(
      'amount',
      findMoney(
        '3000',
        offset: 0,
        language: 'tr',
        profileCurrency: 'TRY',
      ).single,
    );
    expect(moneyCheck(plain).currency, isNull);
    final asked = moneyField('amount', null);
    expect(asked.asked, isTrue);
    expect(asked.hasSource, isTrue);
    expect(moneyCheck(asked).values, isEmpty);
    final jpy = moneyCheck(
      const SourcedField(
        key: 'amount',
        spec: MoneySpec(),
        value: Money(1500, 'JPY'),
        span: SourceSpan(0, 1),
      ),
    );
    expect(jpy.values.single.value, 1500);
  });
}
