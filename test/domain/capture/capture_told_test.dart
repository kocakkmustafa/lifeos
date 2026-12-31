// L2-058 — who paid, told by the whole text: sentences that were a sure entry
// although they can be read both ways, and clear income that was asked.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/compute/quick_capture_clear.dart';
import 'package:lifeos/domain/compute/quick_capture_others_pay.dart';

import '../../support/amount_measurement.dart';

const _readers = {
  'quick entry': amountsOfQuickEntry,
  'story card': amountsOnCard,
};

String _told(({List<String> records, List<String> asked}) r) =>
    '${r.records} asked ${r.asked}';

/// The reading without any sentence told as a whole.
String _untold(AmountReader read, String text, String lang) =>
    _told(captureReadWhole('', () => read(text, lang)));

// Sure on one side before, now asked.
const _asked = {
  'pt': [
    'renda 800 euros',
    'renda 800',
    '800 euros renda',
    'ontem renda 800 euros',
  ],
  'de': [
    'Der Mieter hat die Miete überwiesen 500 Euro',
    'Die Mieterin hat 500 Euro Miete überwiesen',
    'Mein Mieter hat mir die Miete bezahlt: 1.500 €',
    'Gestern hat der Mieter die Miete überwiesen 500 Euro',
  ],
  'es': [
    'el inquilino pagó el alquiler 500 euros',
    'mi inquilina me ha pagado 500 euros',
    'los inquilinos pagaron la renta 500 euros',
    'el inquilino transfirió 500 euros del alquiler',
  ],
  'fr': [
    'le locataire a payé le loyer 500 euros',
    "ma locataire m'a versé 500 €",
    'notre locataire a viré 500 € de loyer',
  ],
  'it': [
    "l'inquilino ha pagato l'affitto 500 euro",
    "il mio inquilino mi ha versato 500 euro per l'affitto",
    "l'affittuario ha bonificato il canone 500 euro",
  ],
  'en': [
    'my client, Maria, sent 400 dollars',
    'my client, Maria, sent four hundred dollars',
    'my tenant, Bob, sent the rent 400 dollars',
    'the buyer, a nice guy, wired 400 dollars',
    'my client called, sent the rent 400 dollars',
    r'my client called, wired $1,400',
    'my client called, deposited 600 dollars',
    'me and my client sent 80 dollars',
    'this summer paid my fee 300 dollars',
    'this semester paid my fee 300 dollars',
    'the dentist paid my invoice 300 dollars',
  ],
  'tr': [
    'kasabımdan et 400 lira geldi',
    'kasabımdan et dört yüz lira geldi',
    'doktorumdan ilaç 250 lira geldi',
    'terzimden elbise 400 lira geldi',
    'bankadan komisyon 40 lira geldi',
    'maaşım yattı ayakkabı aldım 400 lira',
    'maaşım yattı 400 lira ayakkabı aldım',
  ],
};

// Asked before, now the income it says.
const _income = {
  'en': [
    ('received child support 640 dollars', 'income 640 USD'),
    ('received child support six hundred dollars', 'income 600 USD'),
    ('my client Jean-Paul sent 300 dollars', 'income 300 USD'),
    ('the bride and groom paid my invoice 300 dollars', 'income 300 USD'),
    ('the company I work for paid my wages 900 dollars', 'income 900 USD'),
  ],
  'tr': [
    ('Ahmet bana 500 lira geldi', 'income 500 TRY'),
    ('Ayşe bana beş yüz lira geldi', 'income 500 TRY'),
    ('abla bana 500 lira geldi', 'income 500 TRY'),
  ],
};

// The same words about oneself, or about a thing: as before.
const _stays = [
  ('pt', 'renda 800 euros, paguei', null),
  ('pt', 'salário 800 euros', 'income 800 EUR'),
  ('pt', 'paguei o aluguel 500 euros', 'expense 500 EUR'),
  ('de', 'Ich habe die Miete überwiesen 500 Euro', 'expense 500 EUR'),
  ('de', 'Miete überwiesen 500 Euro', 'expense 500 EUR'),
  ('es', 'pagué el alquiler 500 euros', 'expense 500 EUR'),
  ('fr', "j'ai payé le loyer 500 euros", 'expense 500 EUR'),
  ('it', "ho pagato l'affitto 500 euro", 'expense 500 EUR'),
  ('en', 'saw my client, sent 400 dollars', 'expense 400 USD'),
  ('en', 'paid the rent 400 dollars', 'expense 400 USD'),
  ('en', 'my client Maria sent 400 dollars', 'income 400 USD'),
  ('en', 'my client, Maria, sent me 400 dollars', 'income 400 USD'),
  ('en', 'the client paid my invoice 300 dollars', 'income 300 USD'),
  ('en', 'paid child support 640 dollars', 'expense 640 USD'),
  ('tr', "Ahmet'ten 500 lira geldi", 'income 500 TRY'),
  ('tr', 'kiramı yatırdım 500 lira', 'expense 500 TRY'),
  ('tr', 'maaşım yattı, ayakkabı aldım 400 lira', 'expense 400 TRY'),
  ('tr', 'ayakkabı aldım 400 lira', 'expense 400 TRY'),
];

void main() {
  for (final MapEntry(key: name, value: read) in _readers.entries) {
    group('$name:', () {
      for (final MapEntry(key: lang, value: texts) in _asked.entries) {
        for (final text in texts) {
          test('[$lang] asked: $text', () {
            final got = read(text, lang);
            expect(got.records, isEmpty);
            expect(got.asked, isNotEmpty);
          });
        }
      }
      for (final MapEntry(key: lang, value: texts) in _income.entries) {
        for (final (text, record) in texts) {
          test('[$lang] income: $text', () {
            final got = read(text, lang);
            expect(got.records, [record]);
            expect(got.asked, isEmpty);
          });
        }
      }
      for (final (lang, text, record) in _stays) {
        test('[$lang] as before: $text', () {
          if (record != null) expect(read(text, lang).records, [record]);
          expect(_told(read(text, lang)), _untold(read, text, lang));
        });
      }
    });
  }

  group('one word more and nothing is told:', () {
    final all = {
      for (final lang in _asked.keys)
        lang: [
          ..._asked[lang]!,
          for (final (t, _) in _income[lang] ?? const <(String, String)>[]) t,
        ],
    };
    const more = {
      'pt': ['não', 'paguei', '20'],
      'de': ['nicht', 'ich', '20'],
      'es': ['no', 'yo', '20'],
      'fr': ['pas', 'moi', '20'],
      'it': ['non', 'io', '20'],
      'en': ['not', 'lunch', '20'],
      'tr': ['değil', 'borç', '20'],
    };
    const beside = {
      'pt': ['almoço 20 euros', 'não recebi'],
      'de': ['Kaffee 20 Euro', 'noch nicht da'],
      'es': ['comida 20 euros', 'no llegó'],
      'fr': ['repas 20 euros', 'pas encore'],
      'it': ['pranzo 20 euro', 'non ancora'],
      'en': ['paid 20 dollars', 'not received yet', 'slept 7 hours'],
      'tr': ['20 lira ödedim', 'parasını almadım', '7 saat uyudum'],
    };
    const joins = [', ', '. ', '; ', '\n', ' '];

    // Beside these sentences only one rule may still speak: somebody else paid
    // a rent or an invoice (capture_others_pay_test.dart). It takes the word
    // "sure" from an expense and does nothing else.
    void same(String text, String lang) {
      for (final MapEntry(key: name, value: read) in _readers.entries) {
        final got = read(text, lang);
        final before = captureReadWhole('', () => read(text, lang));
        if (_told(got) == _told(before)) continue;
        final left = [...before.records];
        for (final r in got.records) {
          expect(left.remove(r), isTrue, reason: '$name, new: $text');
        }
        expect(
          captureOthersPay(text) || captureOthersPayAcross(text),
          isTrue,
          reason: '$name: $text',
        );
        expect(
          left.where((r) => !r.startsWith('expense')),
          isEmpty,
          reason: '$name: $text',
        );
        expect(
          got.asked.length,
          before.asked.length + left.length,
          reason: '$name: $text',
        );
      }
    }

    for (final lang in all.keys) {
      test('[$lang] a word at every place', () {
        for (final text in all[lang]!) {
          final words = text.split(' ');
          for (final word in more[lang]!) {
            for (var i = 0; i <= words.length; i++) {
              // "500 euros 20" is one sum, not a word more.
              if (word == '20' && i == words.length) continue;
              same([...words.take(i), word, ...words.skip(i)].join(' '), lang);
            }
          }
        }
      });

      test('[$lang] another clause on either side', () {
        for (final text in all[lang]!) {
          for (final other in beside[lang]!) {
            for (final join in joins) {
              same('$text$join$other', lang);
              same('$other$join$text', lang);
            }
          }
        }
      });

      test('[$lang] a broken number', () {
        final number = RegExp(r'\d[\d.,]*');
        for (final text in all[lang]!.where(number.hasMatch)) {
          for (final n in ['5..00', '1,2,3', '5,', '-500', '50-60']) {
            same(text.replaceFirst(number, n), lang);
          }
        }
      });
    }
  });
}
