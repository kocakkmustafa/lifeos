// The promise about sums: a size or a second number beside the sum that the
// reading did not use makes it a question, in every language, in quick entry
// and on the chat card, wherever a text is cut into parts.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/compute/quick_capture_sizes.dart';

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

  group('what stands at the number is known, or the sum is asked', () {
    List<(String, double?)> read(String text, String lang) => [
      for (final (name, read) in [('quick', quickMoney), ('card', cardMoney)])
        for (final r in read(text, lang: lang)) (name, r.amount),
    ];
    // Every sure value of [texts] that [part] names: none is right.
    String wrong(List<String> texts, String lang, bool Function(double) part) {
      final out = [
        for (final (i, text) in texts.indexed)
          // A third in each language, all of them over the languages.
          if (_full || (i + lang.codeUnitAt(0) + lang.codeUnitAt(1)) % 3 == 0)
            for (final r in read(text, lang))
              if (r.$2 != null && part(r.$2!)) '$text: $r',
      ];
      return out.isEmpty ? '' : '${out.length}\n${out.take(20).join('\n')}';
    }

    const names = ['€', 'euro', 'zł', 'IDR'];
    for (final (lang, deed) in const [
      ('pt', 'gastei'),
      ('es', 'pagué'),
      ('it', 'ho speso'),
      ('fr', "j'ai payé"),
      ('de', 'bezahlt'),
      ('pl', 'wydałem'),
      ('id', 'bayar'),
      ('ja', '払った'),
      ('zh', '花了'),
      ('ko', '냈어요'),
      ('hi', 'खर्च'),
      ('ar', 'دفعت'),
      ('tr', 'ödedim'),
      ('en', 'paid'),
    ]) {
      // No list of sizes helps here: most of these words do not exist.
      test('[$lang] an unknown word before the currency', () {
        expect(
          wrong(
            [
              for (final word in const [
                'blork',
                'Xu',
                'vrem.',
                'wug de',
                "Q d'",
              ])
                for (final name in names) ...[
                  '$deed 25 $word $name',
                  '25$word $name $deed',
                  'abc 7 €, $deed 25 $word $name',
                ],
            ],
            lang,
            (v) => v != 7,
          ),
          isEmpty,
        );
      });
      test('[$lang] a letter at the number, a size further behind', () {
        expect(
          wrong(
            [
              for (final sign in const ['€', '₹', 'Rp '])
                for (final rest in const [
                  'B', 'L', 'jt500rb', 'blork', ' trillion', ' ratus ribu', //
                  ' ratus', ' jutaan', ' setengah juta', ' koma 5 juta',
                  ' trilhões', ' Hundert', ' सौ', ' مئة', '백', '십만', '十万',
                  ' e meio milhões',
                ]) ...['$deed ${sign}2$rest', '${sign}2$rest $deed'],
            ],
            lang,
            (v) => v == 2 || v == 5,
          ),
          isEmpty,
        );
      });
      test('[$lang] a number with a size, whatever joins it to the sum', () {
        expect(
          wrong(
            [
              for (final size in const [
                'mil', 'mila', 'mille', 'Tausend', 'tysiące', 'ribu', 'bin', //
                'thousand', 'ألف', 'हज़ार',
              ])
                for (final join in const [
                  'con',
                  'más',
                  'più',
                  'oraz',
                  'blork',
                ]) ...[
                  '$deed 2 $size $join 500 EUR',
                  '2 $size $join €500 $deed',
                ],
            ],
            lang,
            (v) => v == 500 || v == 2000,
          ),
          isEmpty,
        );
      });
    }
    for (final (lang, text) in const [
      ('ko', '3십만 KRW 냈어요'),
      ('zh', '花了3十万 CNY'),
      ('zh', '花了2万零500 CNY'),
      ('ar', 'دفعت ألفين و 500 EUR'),
      ('fr', "j'ai payé 3 cent 50 euros"),
      ('de', 'ich habe zweitausend 500 Euro bezahlt'),
      ('tr', '3 yüz bin lira ödedim'),
      ('hi', '₹25 hazar kharch'),
      ('id', 'bayar Rp 25 rbu'),
      // "mil" is a thousand only beside a Spanish or Portuguese deed.
      ('pl', 'wydałem 2 mil zł'),
      ('pl', 'otrzymałem 2 mil zł'),
      ('pl', 'samochód 2 mil zł'),
      ('it', 'ho pagato 2 mil di euro'),
      ('it', 'ho speso 2 mil euro'),
      ('it', 'ho comprato casa 2 mil euro'),
      ('fr', "j'ai payé 2 mil euros"),
      ('de', 'ich habe 2 mil Euro bezahlt'),
      // No size of another language is sure.
      ('es', 'pagué 2 tys. euros'),
      ('de', 'ich habe 2 rb Euro bezahlt'),
      ('pl', 'wydałem 2 mille zł'),
    ]) {
      test('[$lang] $text: asked', () {
        expect(read(text, lang).where((r) => r.$2 != null), isEmpty);
      });
    }
    for (final (lang, text, amount) in const [
      ('pt', 'paguei 25 mil PLN', 25000.0),
      ('es', 'pagué 2 mil euros', 2000.0),
      ('en', 'spent 20 Turkish lira', 20.0),
      ('en', 'paid 20 today in dollars', 20.0),
      ('en', r'$20 hot chocolate', 20.0),
      ('en', r'paid $5 for two hundred stickers', 5.0),
      ('en', r'spent $25 million and paid 20 euros', 20.0),
      ('it', 'cena €20 a Milano', 20.0),
      ('tr', '₺50ye kitap aldım', 50.0),
      ('hi', '₹200का पेट्रोल', 200.0),
      ('en', '£20 M&S', 20.0),
      ('ja', '€20のコーヒー', 20.0),
      ('ko', '커피 €20을 냈어요', 20.0),
      ('tr', '5 bin adım attım, 20 lira kahve', 20.0),
    ]) {
      test('[$lang] $text', () {
        expect(read(text, lang), contains(('card', amount)));
      });
    }
  });

  group('nothing unread stands between a number and its currency', () {
    for (final (lang, text) in const [
      // Two sides of a dash are never one number.
      ('es', 'pagué 25 mil - 500 euros'),
      ('tr', '2 bin - 500 lira ödedim'),
      ('de', '2 Tausend - 500 Euro bezahlt'),
      ('en', 'paid 2 thousand - 500 dollars'),
      // Nor is a word passed by what stands around it.
      ('en', 'paid 25-thousand dollars'),
      ('en', 'paid 25 (thousand) dollars'),
      ('en', 'paid 25 "thousand" dollars'),
      ('en', 'paid 25 thousands in euros'),
      ('en', 'paid 25 (blork) dollars'),
      ('fr', "j'ai payé 25 (milles) euros"),
      ('pl', 'zapłaciłem 2 "tyś" zł'),
      // A fraction is a part of it, a cent behind a front sign too.
      ('en', 'paid 2 1/2 million dollars'),
      ('tr', '2,5yüz bin lira ödedim'),
      ('es', 'pagué €2 miles y luego 50'),
      ('fr', "j'ai payé €2,5 cents"),
      ('fr', "EUR 2 cents j'ai payé"),
      ('en', 'paid €25 cents'),
      ('tr', '2yüz lira ödedim'),
    ]) {
      test('[$lang] $text: asked', () {
        for (final read in [quickMoney, cardMoney]) {
          for (final r in read(text, lang: lang)) {
            expect(r.amount, isNull);
          }
        }
      });
    }
    for (final (lang, text, amount) in const [
      ('tr', '20 lira verdim sen de ver', 20.0),
      ('tr', '50 lira harcadım bugün sen ne yaptın', 50.0),
      ('tr', '2 yüz havlusu 100 lira', 100.0),
      ('tr', '150 lira yüz kremi aldım', 150.0),
      ('it', 'pagato €20 al mio amico', 20.0),
      ('fr', 'payé €20 parking du lac', 20.0),
      ('en', r'paid $50USD', 50.0),
      ('en', r'paid $40 for a 2 thousand piece puzzle', 40.0),
      ('de', 'Pizza (2 Stück) 20 Euro bezahlt', 20.0),
      ('id', 'bayar Rp20000rupiah', 20000.0),
    ]) {
      test('[$lang] $text', () {
        for (final read in [quickMoney, cardMoney]) {
          expect(read(text, lang: lang).map((r) => r.amount), [amount]);
        }
      });
    }
  });

  for (final (lang, text) in const [
    ('tr', '₺25 bin geldi, 20 lira ödedim'),
    ('de', 'ich habe €25 Tsd. bekommen und 20 Euro ausgegeben'),
  ]) {
    test('[$lang] what came before leaves the price alone: $text', () {
      expect(cardMoney(text, lang: lang).map((r) => r.amount), contains(20));
    });
  }

  test('the numbers of a list are no thousands', () {
    for (final (lang, text) in const [
      ('tr', '1. 200 lira market\n2. 300 lira benzin'),
      ('en', '1. 200 dollars rent\n2. 300 dollars food'),
      ('de', '1. 200 Euro Miete\n2. 300 Euro Essen'),
    ]) {
      for (final read in [quickMoney, cardMoney]) {
        expect(read(text, lang: lang).map((r) => r.amount), [200, 300]);
      }
    }
  });

  test('a list keeps its other questions', () {
    for (final read in [quickMoney, cardMoney]) {
      expect(
        read(
          '1. 2 bin. 500 lira market\n2. 300 lira benzin',
          lang: 'tr',
        ).map((r) => r.amount),
        isNot(contains(500)),
      );
    }
  });

  group('a counted thing behind a short size with its point', () {
    for (final (lang, text, amount) in const [
      ('pl', 'puzzle 2 tys. elementów 50 zł', 50.0),
      ('pl', '8 tys. kroków, 20 zł obiad', 20.0),
      ('pl', 'Dzisiaj 5 tys. kroków. 20 zł obiad', 20.0),
      ('pl', '2 tys. kalorii, 20 zł obiad', 20.0),
      ('pl', 'otwarcie 2 tys. osób, 50 zł bilet', 50.0),
      ('id', '8 rb. langkah, Rp 20000 makan', 20000.0),
      ('de', 'Puzzle mit 2 Tausend Teilen 50 Euro', 50.0),
    ]) {
      test('[$lang] $text', () {
        for (final read in [quickMoney, cardMoney]) {
          expect(read(text, lang: lang).map((r) => r.amount).nonNulls, [
            amount,
          ]);
        }
      });
    }
    // With the currency in front the number is money, whatever follows.
    for (final (lang, text) in const [
      ('id', 'bayar Rp 2 rb. langkah'),
      ('pl', 'wydałem PLN 2 tys. kroków'),
      ('pl', 'wydałem 2 tys. 500 zł i 20 gr'),
    ]) {
      test('[$lang] $text: no 2', () {
        for (final read in [quickMoney, cardMoney]) {
          for (final r in read(text, lang: lang)) {
            expect(r.amount, isNot(anyOf(2, 500)));
          }
        }
      });
    }
  });

  test('twice the sums are twice the work, not four times', () {
    for (final part in const [
      'Kaffee 3 Euro, Brot 2 Euro, ',
      'Kaffee 3 Euro, Brot 2 Euro und 50 Cent, ',
      'gasté 25 mil euros en el coche. Café 3 euros. ',
      'kahve 45 lira 50 kuruş, ekmek 20 lira, ',
    ]) {
      // Letters looked through, so that no clock decides.
      int work(int times) {
        final text = part * times;
        captureSizeWork = 0;
        readSizeWords(text);
        final left = CaptureLeftOver(text);
        for (var v = 1; v <= times * 2; v++) {
          left.has(v.toDouble());
        }
        return captureSizeWork;
      }

      expect(work(20), greaterThan(0), reason: part);
      expect(work(20) / work(10), lessThan(2.5), reason: part);
      expect(work(40) / work(20), lessThan(2.5), reason: part);

      // And the whole text is looked through once for a reading, not for
      // every sum of it.
      captureSizeWork = 0;
      quickMoney(part * 10, lang: 'de');
      final ten = captureSizeWork;
      captureSizeWork = 0;
      quickMoney(part * 20, lang: 'de');
      expect(captureSizeWork / ten, lessThan(2.5), reason: part);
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
