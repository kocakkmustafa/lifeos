// The promise about sums: a size or a second number beside the sum that the
// reading did not use makes it a question, in every language, in quick entry
// and on the chat card, wherever a text is cut into parts.
import 'package:flutter_test/flutter_test.dart';

import 'money_sentence_reader.dart';

/// Every frame for every sum (minutes), not one in turn.
const _full = bool.fromEnvironment('MONEY_WORDS_FULL');

void main() {
  group('the small unit behind the sum is not lost', () {
    for (final (lang, text) in const [
      ('tr', '25 ₺ on kuruş verdim'),
      ('tr', '25 ₺ elli kuruş ekmek, çay 5 lira'),
      ('tr', '250 ₺ yirmi beş kuruş ödedim'),
      ('en', r'paid 25 $ ten cents'),
      ('en', 'paid 25 € 50 cents'),
      ('de', '25 € 50 Cent bezahlt'),
      ('es', 'pagué 25 € 50 céntimos'),
      ('pt', 'paguei 25 € e 50 cêntimos'),
      ('zh', '花了25元5角'),
      ('hi', '₹25 50 पैसे खर्च'),
      ('ar', 'دفعت 25 EUR 50 سنت'),
    ]) {
      test('[$lang] $text: asked', () {
        for (final read in [quickMoney, cardMoney]) {
          for (final r in read(text, lang: lang)) {
            // The tea is a sum of its own, but its value is also what the cents
            // give when they are read alone.
            expect(r.amount, isNull);
          }
        }
      });
    }
    for (final (lang, text, amount) in const [
      ('tr', '25 lira 50 kuruş verdim', 25.5),
      ('tr', '₺25 on kuruş verdim', 25.1),
      ('tr', '1.250 lira 50 kuruş verdim', 1250.5),
      ('en', 'paid 25 dollars ten cents', 25.1),
      ('zh', '花了25元 等了5分钟', 25.0),
      ('de', 'Miete 980€ überwiesen', 980.0),
      ('en', r'paid $20. 500 grams of meat', 20.0),
      ('tr', 'kahve ₺45. 300 gram kıyma', 45.0),
      ('de', 'Kaffee €3. 200 Schritte gegangen', 3.0),
    ]) {
      test('[$lang] $text', () {
        for (final read in [quickMoney, cardMoney]) {
          expect(read(text, lang: lang).map((r) => r.amount), [amount]);
        }
      });
    }
  });

  // A number beside the sum that the reading did not
  // use makes it a question, wherever a text is cut. Every size word, every
  // mark between, the currency in front or behind, a clause before or after.
  for (final (lang, sizes, deed, currency) in const [
    ('pt', ['mil', 'milhões', 'bilhões'], 'gastei', 'euros'),
    ('es', ['mil', 'millones', 'billones'], 'gasté', 'euros'),
    ('it', ['mila', 'mln.', 'milioni', 'miliardi'], 'ho speso', 'euro'),
    ('fr', ['mille', 'millions', 'mds'], "j'ai payé", 'euros'),
    ('de', ['Tsd.', 'Tausend', 'Mio.', 'Mrd.'], 'bezahlt', 'Euro'),
    ('pl', ['tys.', 'tysiące', 'mln', 'mld'], 'wydałem', 'zł'),
    ('id', ['rb.', 'ribu', 'jt.', 'juta', 'miliar'], 'bayar', 'rupiah'),
    ('ja', ['千', '万', '億'], '払った', 'JPY'),
    ('zh', ['千', '万', '亿'], '花了', '元'),
    ('ko', ['천', '만', '억'], '냈어요', 'KRW'),
    ('hi', ['हज़ार', 'लाख', 'करोड़'], 'खर्च', 'INR'),
    ('ar', ['ألف', 'مليون'], 'دفعت', 'EUR'),
    ('tr', ['bin', 'milyon', 'bin.'], 'harcadım', 'lira'),
    ('en', ['thousand', 'million', 'thousand.'], 'spent', 'dollars'),
  ]) {
    test('[$lang] three digits behind the sum are not lost', () {
      final wrong = <String>[];
      for (final front in const ['€', r'$', '₺', 'Rp', '₹']) {
        for (final mark in const ['. ', ' . ', '。', ', ']) {
          for (final text in [
            '$front 2${mark}500 $deed',
            '${front}12${mark}500 $deed abc',
            '$deed ${front}2${mark}500',
          ]) {
            for (final read in [quickMoney, cardMoney]) {
              for (final r in read(text, lang: lang)) {
                if (const [2, 12, 500].contains(r.amount)) {
                  wrong.add('$text: $r');
                }
              }
            }
          }
        }
      }
      expect(wrong.take(40).join('\n'), isEmpty, reason: '${wrong.length}');
    });

    test('[$lang] a number left over beside the sum is never sure', () {
      final wrong = <String>[];
      var turn = 0;
      for (final size in ['', ...sizes]) {
        for (final mark in const [' ', '. ', ', ', '; ', '\n', '.\n', '。']) {
          if (size.isEmpty && mark.contains('\n')) continue;
          {
            const rest = '500';
            for (final sum in [
              '2 $size$mark$rest $currency',
              '€ 2 $size$mark$rest',
            ]) {
              final ways = ['$deed $sum', '$sum $deed', 'abc 20 €, $deed $sum'];
              for (final text in _full ? ways : [ways[turn++ % 3]]) {
                for (final (name, read) in [
                  ('quick', quickMoney),
                  ('card', cardMoney),
                ]) {
                  for (final r in read(text, lang: lang)) {
                    final a = r.amount;
                    // The whole, or the other clause's sum.
                    if (a == null || a == 20) continue;
                    final part = {'2', rest}.contains('${a.toInt()}');
                    final head =
                        size.isNotEmpty &&
                        a >= 1000 &&
                        '${a.toInt()}'.contains(RegExp(r'^20*$'));
                    if (part || head) wrong.add('$name "$text": $r');
                  }
                }
              }
            }
          }
        }
      }
      expect(wrong.take(40).join('\n'), isEmpty, reason: '${wrong.length}');
    });
  }
}
