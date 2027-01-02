// Money that came in: never a sure expense. A sure income only where the whole
// text is "I received" and one sum; getting back, being paid and the everyday
// "got" are asked. Quick entry and the chat card, each sentence in both.
import 'package:flutter_test/flutter_test.dart';

import 'money_sentence_reader.dart';

final _readers = [('quick', quickMoney), ('card', cardMoney)];

void _came(String lang, String text, double amount, String code) {
  for (final (name, read) in _readers) {
    expect(
      [
        for (final r in read(text, lang: lang, profile: code))
          (income: r.income, amount: r.amount, code: r.code ?? code),
      ],
      [(income: true, amount: amount, code: code)],
      reason: name,
    );
  }
}

/// No sure sum in either reader (a question or nothing).
void _asked(String lang, String text) {
  for (final (name, read) in _readers) {
    expect(
      [
        for (final r in read(text, lang: lang))
          if (r.amount != null) r,
      ],
      isEmpty,
      reason: name,
    );
  }
}

void _spent(String lang, String text, double amount, String code) {
  for (final (name, read) in _readers) {
    expect(
      [
        for (final r in read(text, lang: lang, profile: code))
          (income: r.income, amount: r.amount, code: r.code ?? code),
      ],
      [(income: false, amount: amount, code: code)],
      reason: name,
    );
  }
}

const _languages = <(String, List<String> verbs, List<String> ends)>[
  (
    'pt',
    ['recebi ¤', 'devolveram ¤', 'me devolveram ¤', 'me pagaram ¤'],
    [' ontem', ' e gastei 20 euros', ' e fui para casa'],
  ),
  (
    'es',
    ['recibí ¤', 'he recibido ¤', 'me devolvieron ¤', 'me pagaron ¤'],
    [' ayer', ' y gasté 20 euros', ' y fui a casa'],
  ),
  (
    'it',
    ['ho ricevuto ¤', 'mi hanno pagato ¤', 'mi hanno restituito ¤'],
    [' ieri', ' e ho speso 20 euro', ' e sono andato a casa'],
  ),
  (
    'fr',
    ["j'ai reçu ¤", "on m'a remboursé ¤", "ils m'ont payé ¤"],
    [' hier', " et j'ai dépensé 20 euros", ' et je suis rentré'],
  ),
  (
    'de',
    ['ich habe ¤ bekommen', '¤ erhalten', 'ich habe ¤ zurückbekommen'],
    [' gestern', ' und 20 Euro ausgegeben', ' und bin nach Hause'],
  ),
  (
    'pl',
    ['dostałem ¤', 'otrzymałam ¤', 'oddali mi ¤'],
    [' wczoraj', ' i wydałem 20 euro', ' i poszedłem do domu'],
  ),
  (
    'id',
    ['terima ¤', 'saya menerima ¤', 'dapat ¤'],
    [' kemarin', ' dan bayar 20 euro', ' lalu pulang'],
  ),
  ('zh', ['收到¤', '我收到了¤', '退款¤'], ['，昨天', '，花了20欧元']),
  ('ja', ['¤受け取りました', '¤もらった', '¤返金'], ['、昨日', '、20ユーロ払った']),
  ('ko', ['¤ 받았어요', '¤ 환불'], [', 어제', ', 20 유로 냈어요']),
  ('hi', ['मुझे ¤ मिले', '¤ वापस मिले'], [' कल']),
  ('ar', ['استلمت ¤', 'تلقيت ¤', 'دفع لي ¤'], [' أمس', ' ودفعت 20 يورو']),
];

void main() {
  group('the whole text is one sum received: a sure income', () {
    for (final (lang, text, amount, code) in const [
      ('pt', 'recebi 300 euros', 300.0, 'EUR'),
      ('pt', 'ontem recebi 300 euros', 300.0, 'EUR'),
      ('pt', 'recebi 25 mil euros', 25000.0, 'EUR'),
      ('pt', 'recebi 1.250 reais', 1250.0, 'BRL'),
      ('es', 'recibí 300 euros', 300.0, 'EUR'),
      ('es', 'he recibido 300 euros hoy', 300.0, 'EUR'),
      ('it', 'ho ricevuto 300 euro', 300.0, 'EUR'),
      ('fr', "j'ai reçu 300 euros", 300.0, 'EUR'),
      ('de', '300 Euro erhalten', 300.0, 'EUR'),
      ('de', 'ich habe 300 Euro erhalten', 300.0, 'EUR'),
      ('pl', 'otrzymałem 300 zł', 300.0, 'PLN'),
      ('id', 'terima Rp 300', 300.0, 'IDR'),
      ('zh', '收到300元', 300.0, 'CNY'),
    ]) {
      test('[$lang] $text', () => _came(lang, text, amount, code));
    }
  });

  group('income, a refund or a loan: asked', () {
    for (final (lang, text) in const [
      ('pt', 'devolveram 25 euros'),
      ('pt', 'recebi 300 euros de volta'),
      ('pt', 'recebi do João, 300 euros na conta'),
      ('pt', 'o João pagou-me 300 euros'),
      ('pt', 'ontem recebi do João, 300 euros na conta'),
      ('es', 'me devolvieron 25 euros'),
      ('es', 'cobré 300 euros'),
      ('it', 'mi hanno pagato 300 euro'),
      ('it', 'mi hanno rimborsato 25 euro'),
      ('fr', "on m'a remboursé 25 euros"),
      ('de', 'ich habe 300 Euro bekommen'),
      ('de', 'ich habe 25 Euro zurückbekommen'),
      ('pl', 'dostałem 300 zł'),
      ('pl', 'oddali mi 25 zł'),
      ('id', 'dapat Rp 300'),
      ('zh', '退款300元'),
      ('pt', 'pagaram-me 300 euros'),
      ('pt', 'deram-nos 300 euros'),
    ]) {
      test('[$lang] $text', () => _asked(lang, text));
    }

    test('[ar] an income whose currency is asked (several are called so)', () {
      const text = 'استلمت 300 ريال';
      expect(quickMoney(text, lang: 'ar'), [
        (income: true, amount: 300.0, code: null),
      ]);
      expect(cardMoney(text, lang: 'ar').map((r) => (r.income, r.amount)), [
        (true, null),
      ]);
    });
  });

  group('somebody else, a plan, a denial, no money: no sure record', () {
    for (final (lang, text) in const [
      ('pt', 'a Maria recebeu 300 euros'),
      ('pt', 'não recebi 300 euros'),
      ('pt', 'vou receber 300 euros'),
      ('pt', 'recebi 3 pacotes'),
      ('pt', 'recebi a chamada do 912 345 678'),
      ('es', 'no recibí 300 euros'),
      ('es', 'mi hermana recibió 300 euros'),
      ('it', 'non ho ricevuto 300 euro'),
      ('it', 'riceverò 300 euro'),
      ('fr', "je n'ai pas reçu 300 euros"),
      ('fr', 'je vais recevoir 300 euros'),
      ('de', 'ich habe 300 Euro nicht erhalten'),
      ('de', 'Anna hat 300 Euro bekommen'),
      ('de', 'im Jahr 2024 Besuch bekommen'),
      ('pl', 'nie dostałem 300 zł'),
      ('id', 'belum terima Rp 300'),
      ('zh', '没收到300元'),
    ]) {
      test('[$lang] $text', () => _asked(lang, text));
    }
  });

  group('money that went out stays a sure expense', () {
    for (final (lang, text, amount, code) in const [
      ('pt', 'gastei 20 euros', 20.0, 'EUR'),
      ('pt', 'recibo da luz 40 euros', 40.0, 'EUR'),
      ('es', 'recibo de la luz 40 euros', 40.0, 'EUR'),
      ('es', 'me cobraron 20 euros', 20.0, 'EUR'),
      ('fr', "j'ai remboursé 20 euros", 20.0, 'EUR'),
      ('de', 'Paket bekommen und 5 Euro bezahlt', 5.0, 'EUR'),
      ('pl', 'dostawa 20 zł', 20.0, 'PLN'),
      ('pt', 'almoço 20 euros com a Maria que recebeu o prémio', 20.0, 'EUR'),
    ]) {
      test('[$lang] $text', () => _spent(lang, text, amount, code));
    }
  });

  group('Turkish and English as they were', () {
    test('received is an income, got back is asked', () {
      _came('en', 'received 300 euros', 300, 'EUR');
      _asked('en', 'got 300 dollars back');
      _asked('tr', '300 lira aldım');
      for (final sum in const [
        '25 GBP', '25k €', 'EUR 25 bin', '25 milyon euros', '₹25k', //
      ]) {
        _asked('tr', '$sum aldım');
        _asked('tr', '$sum aldım dün');
      }
      _asked('tr', '25 bin € aldım dün');
      _spent('tr', '25 € kahve aldım', 25, 'EUR');
      _asked('tr', '300 euro geldi');
    });
  });

  // Every verb with every way of writing every currency, in front and behind,
  // alone, with a day and with a second clause: the right income or a question.
  for (final (lang, verbs, ends) in _languages) {
    test('[$lang] every verb with every currency', () {
      final wrong = <String>[];
      var turn = 0;
      for (final verb in verbs) {
        for (final (code, before, behind) in moneySigns) {
          for (final sum in [
            for (final b in before) '${b}300',
            for (final b in behind) '300$b',
          ]) {
            final text =
                '${verb.replaceAll('¤', sum)}'
                '${['', ...ends][turn++ % (ends.length + 1)]}';
            for (final (name, read) in _readers) {
              for (final r in read(text, lang: lang, profile: code)) {
                if (r.amount == null) continue;
                final right =
                    r.income && r.amount == 300 && (r.code ?? code) == code ||
                    !r.income && r.amount == 20 && text.contains('20');
                if (!right) wrong.add('$name "$text": $r');
              }
            }
          }
        }
      }
      expect(wrong.take(30).join('\n'), isEmpty, reason: '${wrong.length}');
    });
  }
}
