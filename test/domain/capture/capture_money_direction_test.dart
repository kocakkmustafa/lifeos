// L2-058 — which way the money went, in everyday words of the 14 languages:
// 504 sentences of money that came in (sold, found, won, paid back, a wage, a
// deposit) and 504 of money spent, also with a word of coming in beside it.
//
// The first two parts were worked on. Part 3 was read blind once, before the
// last words were added: 92 sentences of money that came in were a sure expense
// before this list, 66 with the words known then, 16 and 19 of the spendings
// were asked. No number may get worse. No native speaker read the sentences.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../support/amount_measurement.dart';

typedef _Got = ({List<String> records, List<String> asked});

const _readers = {
  'quick entry': amountsOfQuickEntry,
  'story card': amountsOnCard,
};

const _limits = {
  'quick entry': (wrongWay: 8, asked: 40),
  'story card': (wrongWay: 7, asked: 67),
};

// Nobody can say from the words who got the money: a question.
const _asked = {
  'en': [
    'my client, maria, sent 400 dollars',
    'my client, Anne-Marie, sent 400 dollars',
    'my client Maria called, sent 400 dollars',
    'my client, Maria, sent 400 dollars for the logo',
    'my client, Maria, sent four hundred dollars for the logo',
    'Will paid my invoice 300 dollars',
    'Will sent 300 dollars',
    'Will just paid the rent, 300 dollars',
    // "the client paid" is the same sentence without the time.
    'the bride and groom paid 300 dollars',
    'an hour ago the client paid 300 dollars',
  ],
  'pt': [
    'renda 800',
    'renda 800 euros',
    'o inquilino pagou a renda 500 euros',
    'o inquilino pagou a renda de maio 500 euros',
    'a inquilina já me pagou a renda, 500 euros',
    'o inquilino acabou de pagar o aluguel 500 euros',
    'paguei a renda de maio 800 euros',
    'recebi a renda 800 euros',
  ],
  'es': [
    'pagué el alquiler el 5 de mayo quinientos euros',
    'el inquilino acaba de pagar el alquiler 500 euros',
  ],
  'fr': [
    'mon locataire vient de payer le loyer 500 euros',
    'le locataire vient juste de payer 500 euros de loyer',
  ],
  'de': ['Kaution ist wieder da, ganze 900 €'],
  'pl': ['premia na koncie, 900 zł'],
  'zh': ['客户付了账单 300元'],
};

// The counterpart: one's own payment, a name that gets the money, a plan.
const _sure = {
  'en': {
    'saw my client, sent 400 dollars': 'expense 400 USD',
    'my client, Maria, sent me 400 dollars': 'income 400 USD',
    'got my paycheck, \$2,140': 'income 2140 USD',
    'bought a book for 20 euros (got a gift)': 'expense 20 EUR',
  },
  'fr': {
    'je viens de payer le loyer 500 euros': 'expense 500 EUR',
    'on vient de payer le loyer 500 euros': 'expense 500 EUR',
    "le retour du colis m'a coûté 7 euros": 'expense 7 EUR',
    "pizza 20 euros, le reste jusqu'à la paie": 'expense 20 EUR',
    'acheté un livre 20 euros (reçu un cadeau)': 'expense 20 EUR',
  },
  'es': {
    'acabo de pagar el alquiler 500 euros': 'expense 500 EUR',
    'compré un libro por 20 euros (recibí un regalo)': 'expense 20 EUR',
    'me costó 20 euros': 'expense 20 EUR',
    'vendí la vieja y compré otra por 40 euros': 'expense 40 EUR',
  },
  'de': {
    'Buch gekauft 20 Euro (Geschenk bekommen)': 'expense 20 EUR',
    'Die Schuhe waren 50 Euro': 'expense 50 EUR',
    'Der Friseur hat mir 30 Euro berechnet': 'expense 30 EUR',
  },
  'tr': {'20 euroya bir kitap aldım (hediye geldi)': 'expense 20 EUR'},
  'zh': {'付了客户的账单 300元': 'expense 300 CNY'},
};

void main() {
  final all = [
    for (final j
        in jsonDecode(
              File(
                'test/fixtures/capture/money_direction.json',
              ).readAsStringSync(),
            )
            as List)
      (j as Map).cast<String, String>(),
  ];

  for (final MapEntry(key: name, value: read) in _readers.entries) {
    test('$name: everyday words of money that came in and that was spent', () {
      final wrongWay = <String>[];
      final asked = <String>[];
      final asIncome = <String>[];
      for (final e in all) {
        final _Got got = read(e['text']!, e['lang']!);
        final line = '${e['lang']} ${e['text']} $got';
        final spent = got.records.any((r) => r.startsWith('expense'));
        if (e['money'] == 'in') {
          if (spent) wrongWay.add(line);
        } else {
          if (got.records.any((r) => r.startsWith('income'))) {
            asIncome.add(line);
          }
          if (!spent && got.asked.isNotEmpty) asked.add(line);
        }
      }
      final limit = _limits[name]!;
      expect(asIncome, isEmpty);
      expect(
        wrongWay.length,
        lessThanOrEqualTo(limit.wrongWay),
        reason: wrongWay.join('\n'),
      );
      expect(
        asked.length,
        lessThanOrEqualTo(limit.asked),
        reason: asked.join('\n'),
      );
    });

    for (final MapEntry(key: lang, value: texts) in _asked.entries) {
      for (final t in texts) {
        test('$name asks: [$lang] $t', () {
          final _Got got = read(t, lang);
          expect(got.records, isEmpty);
          expect(got.asked, isNotEmpty);
        });
      }
    }

    for (final MapEntry(key: lang, value: texts) in _sure.entries) {
      for (final MapEntry(key: t, value: want) in texts.entries) {
        test('$name reads: [$lang] $t', () {
          final _Got got = read(t, lang);
          expect(got.records, [want], reason: '$got');
        });
      }
    }

    test('$name: a bare "renda" beside another sum is no sure income', () {
      for (final t in const [
        'renda 800, almoço 20 euros',
        'almoço 20 euros, renda 800',
        'renda 800 euros, almoço 20 euros',
      ]) {
        final _Got got = read(t, 'pt');
        expect(got.records, ['expense 20 EUR'], reason: t);
        expect(got.asked, hasLength(1), reason: t);
      }
    });
  }

  // No currency said: the number may be photos or files, so nothing is made
  // of it and nothing is asked, as for any other person who sends something.
  test('a number without a currency stays no record', () {
    for (final read in _readers.values) {
      final _Got got = read('my client Maria sent 300', 'en');
      expect(got.records, isEmpty);
    }
  });
}
