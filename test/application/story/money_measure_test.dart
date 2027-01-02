// The measure of the promise about sums (docs in quick_capture_beside.dart):
// forms of a number x sizes x what joins them x where the currency stands, in
// every language. No sum may be sure and wrong; asked is always allowed.
//
// The usual run takes a part in turn. MONEY_WORDS_FULL runs all of them;
// MONEY_MEASURE_OUT (a file, from the environment) writes each reading, so that
// two versions of the code can be compared.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'money_sentence_reader.dart';

const _full = bool.fromEnvironment('MONEY_WORDS_FULL');

typedef _Language = ({
  List<(String, double)> sizes,
  String deed,
  bool behind,
  String currency,
  String sign,
  List<String> of,
  String and,
  String plus,
  String then,
});

const _k = 1e3, _m = 1e6;
const _languages = <String, _Language>{
  'pt': (
    sizes: [('mil', _k), ('milhões', _m), ('bilhões', 1e9), ('trilhões', 1e12)],
    deed: 'paguei',
    behind: false,
    currency: 'euros',
    sign: '€',
    of: ['de', 'em'],
    and: 'e',
    plus: 'mais',
    then: 'e depois',
  ),
  'es': (
    sizes: [
      ('mil', _k),
      ('millones', _m),
      ('miles', _k),
      ('millardos', 1e9),
      ('cientos', 100),
    ],
    deed: 'pagué',
    behind: false,
    currency: 'euros',
    sign: '€',
    of: ['de', 'en'],
    and: 'y',
    plus: 'con',
    then: 'y luego',
  ),
  'it': (
    sizes: [
      ('mila', _k),
      ('milioni', _m),
      ('mln', _m),
      ('migliaia', _k),
      ('cento', 100),
    ],
    deed: 'ho speso',
    behind: false,
    currency: 'euro',
    sign: '€',
    of: ['di', 'in'],
    and: 'e',
    plus: 'più',
    then: 'e poi',
  ),
  'fr': (
    sizes: [
      ('mille', _k),
      ('millions', _m),
      ('milliers', _k),
      ('milliards', 1e9),
      ('cents', 100),
    ],
    deed: "j'ai payé",
    behind: false,
    currency: 'euros',
    sign: '€',
    of: ["d'", 'en'],
    and: 'et',
    plus: 'plus',
    then: 'et puis',
  ),
  'de': (
    sizes: [
      ('Tausend', _k),
      ('Tsd.', _k),
      ('Mio.', _m),
      ('Millionen', _m),
      ('Hundert', 100),
      ('Milliarden', 1e9),
    ],
    deed: 'bezahlt',
    behind: true,
    currency: 'Euro',
    sign: '€',
    of: ['an', 'in'],
    and: 'und',
    plus: 'plus',
    then: 'und dann',
  ),
  'pl': (
    sizes: [
      ('tysiące', _k),
      ('tys.', _k),
      ('mln', _m),
      ('setki', 100),
      ('miliardy', 1e9),
    ],
    deed: 'wydałem',
    behind: false,
    currency: 'zł',
    sign: 'PLN ',
    of: ['od', 'w'],
    and: 'i',
    plus: 'oraz',
    then: 'a potem',
  ),
  'id': (
    sizes: [
      ('ribu', _k),
      ('rb', _k),
      ('juta', _m),
      ('ratus', 100),
      ('miliar', 1e9),
    ],
    deed: 'bayar',
    behind: false,
    currency: 'IDR',
    sign: 'Rp ',
    of: ['dari', 'dalam'],
    and: 'dan',
    plus: 'tambah',
    then: 'dan lagi',
  ),
  'ja': (
    sizes: [('万', 1e4), ('千', _k), ('百', 100), ('億', 1e8)],
    deed: '払った',
    behind: true,
    currency: 'JPY',
    sign: '€',
    of: ['の'],
    and: 'と',
    plus: 'と',
    then: 'と',
  ),
  'zh': (
    sizes: [('万', 1e4), ('千', _k), ('百', 100), ('亿', 1e8), ('十万', 1e5)],
    deed: '花了',
    behind: false,
    currency: 'CNY',
    sign: '€',
    of: ['的'],
    and: '和',
    plus: '加',
    then: '又',
  ),
  'ko': (
    sizes: [('만', 1e4), ('천', _k), ('백', 100), ('억', 1e8), ('십만', 1e5)],
    deed: '냈어요',
    behind: true,
    currency: 'KRW',
    sign: '₩',
    of: ['의'],
    and: '와',
    plus: '하고',
    then: '하고',
  ),
  'hi': (
    sizes: [('हज़ार', _k), ('लाख', 1e5), ('करोड़', 1e7), ('सौ', 100)],
    deed: 'खर्च',
    behind: true,
    currency: 'INR',
    sign: '₹',
    of: ['के'],
    and: 'और',
    plus: 'और',
    then: 'और फिर',
  ),
  'ar': (
    sizes: [('ألف', _k), ('مليون', _m), ('مئة', 100), ('مليار', 1e9)],
    deed: 'دفعت',
    behind: false,
    currency: 'EUR',
    sign: '€',
    of: ['من'],
    and: 'و',
    plus: 'زائد',
    then: 'و ثم',
  ),
  'tr': (
    sizes: [
      ('bin', _k),
      ('milyon', _m),
      ('milyar', 1e9),
      ('yüz', 100),
      ('yüz bin', 1e5),
    ],
    deed: 'ödedim',
    behind: true,
    currency: 'lira',
    sign: '₺',
    of: ['tane'],
    and: 've',
    plus: 'artı',
    then: 've sonra',
  ),
  'en': (
    sizes: [
      ('thousand', _k),
      ('million', _m),
      ('billion', 1e9),
      ('trillion', 1e12),
      ('hundred', 100),
      ('grand', _k),
    ],
    deed: 'paid',
    behind: false,
    currency: 'dollars',
    sign: r'$',
    of: ['of', 'in'],
    and: 'and',
    plus: 'plus',
    then: 'and then',
  ),
};
// No language has this one: the rule and not a table has to see it.
const _unknown = ('blork', 0.0);
const _numbers = <(String, double)>[
  ('2', 2),
  ('25', 25),
  ('2,5', 2.5),
  ('2.5', 2.5),
  ('2 1/2', 2.5),
  ('2½', 2.5),
];
const _around = <(String, String)>[
  (' ', ''),
  ('', ''),
  ('-', ''),
  (' - ', ''),
  ('/', ''),
  (' (', ')'),
  (' "', '"'),
  (' „', '“'),
  (' [', ']'),
  (' *', '*'),
  ('+', ''),
];

/// A text and the values a sure sum of it may have.
typedef MoneyCase = ({String lang, String text, Set<double> right, bool open});

Iterable<MoneyCase> moneyCases() sync* {
  for (final MapEntry(key: lang, value: l) in _languages.entries) {
    var turn = 0;
    MoneyCase say(String sum, Set<double> right, {bool open = false}) {
      final said = l.behind ? '$sum ${l.deed}' : '${l.deed} $sum';
      final text = switch (turn++ % 4) {
        0 || 1 => said,
        2 => 'abc 7 EUR, $said',
        _ => l.behind ? '${l.deed} $sum' : '$sum ${l.deed}',
      };
      return (lang: lang, text: text, right: {...right, 7}, open: open);
    }

    for (final (size, times) in [...l.sizes, _unknown]) {
      final known = times > 0;
      for (final (number, value) in _numbers) {
        final whole = {if (known) value * times};
        for (final (a, b) in _around) {
          final sum = '$number$a$size$b';
          for (final of in ['', ...l.of.map((w) => '$w ')]) {
            yield say('$sum $of${l.currency}', whole);
            yield say('$sum $of€', whole);
          }
          // An unknown word behind "€20" cannot be told from a thing bought.
          yield say('${l.sign}$sum', whole, open: !known);
          yield say('EUR $sum', whole, open: !known);
        }
        if (!known || number.contains('/')) continue;
        for (final rest in const [500, 50]) {
          final both = {value * times + rest};
          for (final (join, end, right) in [
            (' ', '', both),
            (', ', '', both),
            ('. ', '', both),
            (' ${l.and} ', '', both),
            (' ${l.plus} ', '', both),
            (' ${l.then} ', '', both),
            (' + ', '', both),
            (' & ', '', both),
            (' (', ')', both),
            // A range, a minus or a part: nobody can tell.
            (' - ', '', const <double>{}),
            ('-', '', const <double>{}),
            (' – ', '', const <double>{}),
            (' / ', '', const <double>{}),
          ]) {
            yield say('$number $size$join$rest$end ${l.currency}', right);
            yield say('$number $size$join$rest ${l.currency}$end', right);
            yield say('${l.sign}$number $size$join$rest$end', right);
          }
        }
      }
    }
  }
}

void main() {
  final out = Platform.environment['MONEY_MEASURE_OUT'];
  final part = int.parse(Platform.environment['MONEY_MEASURE_PART'] ?? '-1');
  for (final lang in _languages.keys) {
    test('[$lang] no sum is sure and wrong', () {
      final wrong = <String>[];
      final lines = StringBuffer();
      for (final (i, c) in moneyCases().indexed) {
        if (c.lang != lang) continue;
        if (part >= 0 ? i % 4 != part : !_full && i % 37 != 0) continue;
        for (final (name, read) in [
          ('quick', quickMoney),
          ('card', cardMoney),
        ]) {
          final got = read(c.text, lang: lang);
          final bad = got.any(
            (r) =>
                r.amount != null &&
                !c.right.any((v) => (v - r.amount!).abs() < .005),
          );
          if (bad && !c.open) wrong.add('$name "${c.text}": $got');
          if (out != null) {
            final state = bad
                ? 'WRONG'
                : got.isEmpty
                ? 'nothing'
                : got.any((r) => r.amount == null)
                ? 'asked'
                : 'right';
            lines.writeln(
              [
                lang,
                name,
                c.open ? 'open' : 'closed',
                state,
                c.text,
              ].join('\t'),
            );
          }
        }
      }
      if (out != null) {
        File('$out.$lang').writeAsStringSync('$lines');
        return;
      }
      expect(wrong.take(30).join('\n'), isEmpty, reason: '${wrong.length}');
    }, timeout: Timeout.none);
  }
}
