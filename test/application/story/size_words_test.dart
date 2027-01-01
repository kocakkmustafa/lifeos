// "25 mil euros", "25 Tsd. Euro", "Rp 2 juta": the word behind the number makes
// it a thousand or a million. Both readers give the whole sum, or they ask;
// neither ever gives the bare number.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/compute/quick_capture_sizes.dart';

import 'money_sentence_reader.dart';

/// All frames and endings for each sum (minutes), not one in turn.
const _full = bool.fromEnvironment('MONEY_WORDS_FULL');

void _reads(String lang, String text, double amount, String code) {
  final want = (income: false, amount: amount, code: code);
  expect(quickMoney(text, lang: lang, profile: code), [want], reason: 'quick');
  expect(cardMoney(text, lang: lang, profile: code), [want], reason: 'card');
}

void _asks(String lang, String text) {
  for (final (name, read) in [('quick', quickMoney), ('card', cardMoney)]) {
    expect(
      read(text, lang: lang).map((r) => r.amount),
      everyElement(isNull),
      reason: name,
    );
  }
}

const _languages =
    <
      (
        String lang,
        List<(String size, double times)>,
        List<(String, String)> frames,
        List<String> more,
      )
    >[
      (
        'pt',
        [(' mil', 1e3), (' milhões de', 1e6), (' milhões', 1e6), ('mil', 1e3)],
        [('gastei ', ''), ('paguei ', ' pelo carro'), ('mercado ', '')],
        [' ontem', ', almoço 20 euros', ' e gastei 20 euros'],
      ),
      (
        'es',
        [(' mil', 1e3), (' millones de', 1e6), (' millones', 1e6)],
        [('gasté ', ''), ('he pagado ', ' por el coche'), ('coche ', '')],
        [' ayer', ', comida 20 euros', ' y gasté 20 euros'],
      ),
      (
        'it',
        [(' mila', 1e3), ('mila', 1e3), (' milioni di', 1e6), (' mln', 1e6)],
        [('ho speso ', ''), ('ho pagato ', ' per la casa'), ('casa ', '')],
        [' ieri', ', pranzo 20 euro', ' e ho speso 20 euro'],
      ),
      (
        'fr',
        [(' mille', 1e3), (' millions d’', 1e6), (' millions de', 1e6)],
        [("j'ai payé ", ''), ("j'ai dépensé ", ''), ('voiture ', '')],
        [' hier', ', repas 20 euros', " et j'ai payé 20 euros"],
      ),
      (
        'de',
        [
          (' Tausend', 1e3),
          (' Tsd.', 1e3),
          (' Mio.', 1e6),
          (' Millionen', 1e6),
        ],
        [('ich habe ', ' bezahlt'), ('', ' ausgegeben'), ('Auto ', '')],
        [' gestern', ', Essen 20 Euro', ' und 20 Euro bezahlt'],
      ),
      (
        'pl',
        [(' tysięcy', 1e3), (' tys.', 1e3), (' miliony', 1e6), (' mln', 1e6)],
        [('wydałem ', ''), ('zapłaciłam ', ' za samochód'), ('samochód ', '')],
        [' wczoraj', ', obiad 20 euro', ' i wydałem 20 euro'],
      ),
      (
        'id',
        [(' ribu', 1e3), ('rb', 1e3), (' juta', 1e6), ('jt', 1e6)],
        [('bayar ', ''), ('saya bayar ', ' untuk mobil'), ('mobil ', '')],
        [' kemarin', ', makan 20 euro', ' dan bayar 20 euro'],
      ),
      (
        'ja',
        [('万', 1e4), ('千', 1e3)],
        [('', 'を払った'), ('車 ', '')],
        [' 昨日', '、昼ごはん 20 EUR'],
      ),
      (
        'ko',
        [('만', 1e4), ('천', 1e3)],
        [('', ' 냈어요'), ('차 ', '')],
        [' 어제', ', 점심 20 EUR'],
      ),
      (
        'zh',
        [('万', 1e4), ('千', 1e3)],
        [('花了', ''), ('车 ', '')],
        [' 昨天', '，午饭 20 EUR'],
      ),
      (
        'hi',
        [(' हज़ार', 1e3), (' लाख', 1e5), (' करोड़', 1e7)],
        [('मैंने ', ' दिए'), ('गाड़ी ', '')],
        [' आज', ', खाना 20 EUR'],
      ),
      (
        'ar',
        [(' ألف', 1e3), (' مليون', 1e6)],
        [('دفعت ', ''), ('سيارة ', '')],
        [' أمس', '، غداء 20 EUR'],
      ),
      (
        'en',
        [(' thousand', 1e3), (' million', 1e6), ('k', 1e3)],
        [('i paid ', ''), ('spent ', ' on the car'), ('car ', '')],
        [' yesterday', ', lunch 20 euros', ' and paid 20 euros'],
      ),
      (
        'tr',
        [(' bin', 1e3), (' milyon', 1e6), ('k', 1e3)],
        [('', ' ödedim'), ('arabaya ', ' harcadım'), ('araba ', '')],
        [' dün', ', yemek 20 euro', ' ve 20 euro harcadım'],
      ),
    ];

void main() {
  group('the sum as it is written, in both readers', () {
    for (final (lang, text, amount, code) in const [
      ('pt', r'paguei R$ 25 mil', 25000.0, 'BRL'),
      ('pt', 'gastei 25 mil euros', 25000.0, 'EUR'),
      ('pt', 'gastei 2 milhões de euros', 2000000.0, 'EUR'),
      ('pt', 'gastei 1,5 mil euros', 1500.0, 'EUR'),
      ('pt', 'gastei 2 mil e 500 euros', 2500.0, 'EUR'),
      ('pt', r'paguei R$ 2 mil e 500', 2500.0, 'BRL'),
      ('pt', 'gastei 2 milhões e 300 mil euros', 2300000.0, 'EUR'),
      ('pt', 'paguei mil euros', 1000.0, 'EUR'),
      ('pt', 'gastei 25 mil euros ontem', 25000.0, 'EUR'),
      ('es', 'gasté 25 mil euros', 25000.0, 'EUR'),
      ('es', 'pagué 2 millones de euros', 2000000.0, 'EUR'),
      ('es', r'gasté $25 mil', 25000.0, 'USD'),
      ('es', 'gasté mil euros', 1000.0, 'EUR'),
      ('it', 'ho speso 25 mila euro', 25000.0, 'EUR'),
      ('it', 'ho speso mille euro', 1000.0, 'EUR'),
      ('fr', "j'ai payé 25 mille euros", 25000.0, 'EUR'),
      ('fr', "j'ai payé 2 millions d'euros", 2000000.0, 'EUR'),
      ('fr', 'j’ai payé 2 millions d’euros', 2000000.0, 'EUR'),
      ('de', 'ich habe 25 Tausend Euro bezahlt', 25000.0, 'EUR'),
      ('de', 'ich habe eine Million Euro bezahlt', 1000000.0, 'EUR'),
      ('pl', 'wydałem 25 tysięcy zł', 25000.0, 'PLN'),
      ('pl', 'zapłaciłem 2,5 tysiąca zł za samochód', 2500.0, 'PLN'),
      ('id', 'bayar Rp 25 ribu', 25000.0, 'IDR'),
      ('id', 'bayar Rp25rb', 25000.0, 'IDR'),
      ('id', 'bayar Rp 2 juta', 2000000.0, 'IDR'),
      ('id', 'bayar Rp 1 juta 500 ribu', 1500000.0, 'IDR'),
      // As before.
      ('en', 'paid 2 million euros', 2000000.0, 'EUR'),
      ('en', 'spent 25k dollars', 25000.0, 'USD'),
      ('pt', 'gastei 25k euros', 25000.0, 'EUR'),
    ]) {
      test('[$lang] $text', () => _reads(lang, text, amount, code));
    }

    // The point of the short word is no end of the sentence.
    for (final (lang, text, amount, code) in const [
      ('de', '25 Tsd. Euro bezahlt', 25000.0, 'EUR'),
      ('de', '1,5 Mio. Euro bezahlt', 1500000.0, 'EUR'),
      ('pl', 'wydałem 25 tys. zł', 25000.0, 'PLN'),
    ]) {
      test('[$lang] $text', () => _reads(lang, text, amount, code));
    }
  });

  group('asked: no closed sentence, or the size is not understood', () {
    for (final (lang, text) in const [
      ('pl', '25 tys. zł'),
      ('it', '25 mila euro'),
      ('pt', 'comprei um carro por 25 mil euros'),
      ('pt', 'gastei mil e 500 euros'),
      ('pt', 'gastei 2 mil e quinhentos euros'),
      ('pt', r'paguei R$ 2 mil e quinhentos'),
      ('pt', r'paguei R$ 2 mil e meio'),
      ('pt', 'em 3 dias gastei mil euros'),
      ('pt', 'em 3 dias gastei cem mil euros'),
      ('pt', 'paguei 25 mil em euros'),
      ('pt', 'gastei 25 a 30 mil euros'),
      ('pt', 'gastei entre 25 e 30 mil euros'),
      ('pt', 'gastei quase 25 mil euros'),
      ('pt', 'gastei mais de 25 mil euros'),
      ('pt', 'gastei 1.250 mil euros'),
      ('pt', 'gastei 25 mil reais'),
      ('pt', r'paguei R$ 2 mi'),
      ('pt', 'gastei 3 bilhões de euros'),
      ('pt', 'gastei 25 mil euros, não, 30 mil euros'),
      ('pt', 'gastei 25 mil euros; era do João'),
      ('pt', 'gastei 25 mil euros em 2026'),
      ('es', 'pagué 2 mil millones de euros'),
      ('es', 'pagué 25 mil euros por mes'),
      ('fr', "j'ai payé 5 M€"),
      ('fr', "j'ai payé 3 milliards d'euros"),
      ('de', '25 T€ bezahlt'),
      ('de', '3 Mrd. Euro bezahlt'),
      ('en', 'paid 25 mil euros'),
      ('en', r'paid $2 mil'),
      ('en', 'paid ₹2 lakh'),
      ('hi', '₹25 हज़ार'),
      ('ja', '¥2万'),
      ('ja', '¥2万5千'),
      ('zh', '2万元'),
      ('ko', '₩2만 냈어요'),
      ('ar', '25 ألف ريال'),
    ]) {
      test('[$lang] $text', () => _asks(lang, text));
    }
  });

  group('no record: somebody else, a plan, a denial, no money', () {
    for (final (lang, text) in const [
      ('pt', 'não gastei 25 mil euros'),
      ('pt', 'vou gastar 25 mil euros'),
      ('pt', 'andei 25 mil passos'),
      ('pt', 'corri 5 km'),
      ('es', 'no gasté 25 mil euros'),
      ('es', 'hay 25 mil personas'),
      ('it', 'sono 25 mila passi'),
      ('de', '25 Tausend Schritte'),
      ('id', 'ada 25 ribu orang'),
    ]) {
      test('[$lang] $text', () {
        expect(quickMoney(text, lang: lang), isEmpty);
        expect(cardMoney(text, lang: lang), isEmpty);
      });
    }
  });

  group('a word that only looks like a size, or stands elsewhere', () {
    for (final (lang, text, amount) in const [
      ('pt', 'paguei ao Emil 25 euros', 25.0),
      ('pt', 'corri 5 km e gastei 20 euros', 20.0),
      ('pt', 'gastei 25 mil passos e 20 euros', 20.0),
      ('pt', 'mil-folhas 5 euros', 5.0),
      ('de', 'Milch 3 Euro', 3.0),
      ('it', 'ho speso 20 euro da Camilla', 20.0),
      ('fr', "j'ai payé 20 euros à Camille", 20.0),
    ]) {
      test('[$lang] $text', () => _reads(lang, text, amount, 'EUR'));
    }

    test('a text without a size beside a sum is left alone', () {
      for (final text in const [
        '25 mil',
        'Emil 25 euros',
        'um telefone 912 345 678',
        'Rp 300 terima kasih',
        '5 km, 20 €',
      ]) {
        expect(readSizeWords(text), (text: text, unclear: false));
      }
    });
  });

  group('"on" behind a sum with its sign is the English word, not ten', () {
    for (final (text, amount, code) in const [
      ('spent 25 € on lunch', 25.0, 'EUR'),
      ('spent 25 € on the car', 25.0, 'EUR'),
    ]) {
      test('[en] $text', () => _reads('en', text, amount, code));
    }
    test('a size before the sign is asked', () {
      _asks('en', 'spent 25 million€ on the car yesterday');
      _asks('en', 'spent 25 thousand ₺ on the car yesterday');
    });
  });

  group('a shortened size with its point and a rest is one sum', () {
    for (final (lang, text, amount, code, income) in const [
      ('pl', 'wydałem 2 tys. 500 zł', 2500.0, 'PLN', false),
      ('pl', 'wydałem 2 tys. i 500 zł', 2500.0, 'PLN', false),
      ('pl', 'zapłaciłam 12 tys. 300 zł za samochód', 12300.0, 'PLN', false),
      ('pl', 'otrzymałem 2 tys. 500 zł', 2500.0, 'PLN', true),
      ('de', '2 Tsd. 500 Euro bezahlt', 2500.0, 'EUR', false),
      ('de', 'ich habe 2 Tsd. und 500 Euro bezahlt', 2500.0, 'EUR', false),
      ('de', 'ich habe 3 Tsd. 200 Euro erhalten', 3200.0, 'EUR', true),
      ('id', 'bayar Rp 2 jt. 500 rb', 2500000.0, 'IDR', false),
      ('id', 'terima Rp 2 jt. 500 rb', 2500000.0, 'IDR', true),
      ('it', 'ho pagato 2 mln. 300 mila euro', 2300000.0, 'EUR', false),
    ]) {
      test('[$lang] $text', () {
        final want = (income: income, amount: amount, code: code);
        expect(quickMoney(text, lang: lang, profile: code), [want]);
        expect(cardMoney(text, lang: lang, profile: code), [want]);
      });
    }
    for (final (lang, text) in const [
      ('pl', 'samochód 2 tys. 500 zł'),
      ('pl', '500 zł kawa i 2 tys. 500 zł samochód'),
      ('pl', 'wydałem 2 tys, 500 zł'),
      ('de', '1 Mio. 300 Euro bezahlt'),
      ('de', '2. 500 Euro bezahlt'),
      ('tr', '2 bin. 500 lira ödedim'),
      ('en', 'paid 2 thousand. 500 dollars'),
      ('zh', '花了2万，5000元'),
      ('ja', '2万。5000 JPY 払った'),
    ]) {
      test('[$lang] $text', () => _asks(lang, text));
    }
    test('a day, another sum or a weight beside it changes nothing', () {
      _reads('de', 'am 12. 200 Euro Miete bezahlt', 200, 'EUR');
      _reads('pt', 'gastei 20 euros, 300 g de queijo', 20, 'EUR');
      _reads('pl', 'kosztowało 2 tys. Potem kawa 20 zł', 20, 'PLN');
    });
  });

  // Each language, its sizes and every currency, in front and behind, alone,
  // with a day and with a second clause: the whole sum or a question.
  for (final (lang, sizes, frames, more) in _languages) {
    test('[$lang] every size with every currency', () {
      final wrong = <String>[];
      var sure = 0;
      var turn = 0;
      for (final (i, (size, times)) in sizes.indexed) {
        for (final (code, before, behind) in moneySigns) {
          final glue = size.endsWith('’') || size.endsWith('k');
          final sums = [
            if (!size.endsWith('de') &&
                !size.endsWith('di') &&
                !size.endsWith('’'))
              for (final b in before) '$b${25}$size',
            for (final a in behind) '25$size${glue ? a.trim() : a}',
          ];
          // The first size in every way, the others in one way of a currency.
          final some = _full || i == 0 ? sums : [sums[turn % sums.length]];
          for (final sum in some) {
            final ways = [
              for (final end in ['', ...more])
                for (final (head, tail) in frames) '$head$sum$tail$end',
            ];
            for (final text in _full ? ways : [ways[turn++ % ways.length]]) {
              for (final (name, read) in [
                ('quick', quickMoney),
                ('card', cardMoney),
              ]) {
                for (final r in read(text, lang: lang, profile: code)) {
                  if (r.amount == null) continue;
                  final right =
                      !r.income &&
                      (r.amount == 25 * times && (r.code ?? code) == code ||
                          r.amount == 20 && text.contains('20'));
                  if (right) {
                    sure++;
                  } else {
                    wrong.add('$name "$text": $r');
                  }
                }
              }
            }
          }
        }
      }
      expect(wrong.take(30).join('\n'), isEmpty, reason: '${wrong.length}');
      expect(sure, greaterThan(0));
    });
  }
}
