// Portuguese sums as people in Brazil and Portugal write them: "25 reais",
// "R$ 1.250,75", "1.250,75 €". The quick entry and the chat card read the same
// amount and currency. What the words leave open stays a question or nothing.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';

final _now = DateTime(2026, 12, 14, 12);

List<ExpenseProposal> _cards(String text, {String lang = 'pt'}) => [
  for (final i in proposeStory(
    StoryInput(
      inputId: 'i',
      text: text,
      ownerRef: 'guest',
      writtenAt: _now,
      appLanguage: lang,
      profileCurrency: lang == 'pt' ? 'BRL' : 'EUR',
    ),
    allListedKinds(),
    now: _now,
  ))
    if (i.proposal case final ExpenseProposal p) p,
];

List<CapturedEntry> _quick(String text, {String? lang = 'pt'}) =>
    parseQuickCapture(text, languageCode: lang, now: _now);

void _reads(String text, double amount, String code, {String lang = 'pt'}) {
  final card = _cards(text, lang: lang).single;
  expect(card.money, Money(toMinor(amount, code)!, code), reason: 'card');
  expect(card.income, isFalse, reason: 'card');
  final entry = _quick(text, lang: lang).single;
  expect(entry.type, CaptureType.expense, reason: 'quick entry');
  expect(entry.amount, amount, reason: 'quick entry');
  expect(entry.confident, isTrue, reason: 'quick entry');
  expect(captureExplicitCurrencyCode(entry.raw), code);
}

/// Neither reader offers a sure money entry.
void _notSure(String text, {String? lang = 'pt'}) {
  expect(
    [for (final c in _cards(text, lang: lang ?? 'pt')) c.money],
    everyElement(isNull),
    reason: 'card',
  );
  expect(
    _quick(text, lang: lang).where(
      (e) =>
          e.confident &&
          e.amount != null &&
          (e.type == CaptureType.expense || e.type == CaptureType.income),
    ),
    isEmpty,
    reason: 'quick entry',
  );
}

/// Nothing at all is offered, as before these sums were read.
void _nothing(String text, {String? lang = 'pt'}) {
  expect(_cards(text, lang: lang ?? 'pt'), isEmpty, reason: 'card');
  expect(
    _quick(text, lang: lang).map((e) => e.type),
    everyElement(CaptureType.unknown),
    reason: 'quick entry',
  );
}

const _forms = <(String, double, String)>[
  (r'R$ 25', 25, 'BRL'),
  (r'R$25,90', 25.9, 'BRL'),
  (r'R$ 1.250', 1250, 'BRL'),
  (r'R$ 1.250,75', 1250.75, 'BRL'),
  (r'R$1.250,75', 1250.75, 'BRL'),
  (r'R$ 1250,75', 1250.75, 'BRL'),
  (r'R$ 1.234.567,89', 1234567.89, 'BRL'),
  ('1.250,75 BRL', 1250.75, 'BRL'),
  ('1 real', 1, 'BRL'),
  ('25 reais', 25, 'BRL'),
  ('25reais', 25, 'BRL'),
  ('25,90 reais', 25.9, 'BRL'),
  ('1.250 reais', 1250, 'BRL'),
  ('1.250,75 reais', 1250.75, 'BRL'),
  ('25 euros', 25, 'EUR'),
  ('25,90 €', 25.9, 'EUR'),
  ('1.250 €', 1250, 'EUR'),
  ('1.250,75 €', 1250.75, 'EUR'),
];

void main() {
  group('each written form, with the exact amount and currency', () {
    for (final verb in ['gastei', 'paguei']) {
      for (final (form, amount, code) in _forms) {
        for (final text in [
          '$verb $form',
          '$verb $form no mercado',
          '$verb $form em café',
        ]) {
          test(text, () => _reads(text, amount, code));
        }
      }
    }
  });

  group('the words around the sum', () {
    for (final (text, amount) in const [
      ('Gastei 45 reais no mercado', 45.0),
      ('GASTEI 25 REAIS', 25.0),
      ('eu gastei 25 reais hoje', 25.0),
      ('gastei 25 reais ontem no supermercado', 25.0),
      ('ontem paguei 1.250 reais de aluguel', 1250.0),
      ('Ontem à noite paguei 20 reais pro motorista do táxi', 20.0),
      (r'hoje paguei R$ 1.250,75 pelo conserto do carro.', 1250.75),
      ('mercado 25 reais', 25.0),
      (r'uber R$ 25 reais', 25.0),
      (r'gastei R$ 1.250 reais no mercado', 1250.0),
      ('almoço 32,50 reais', 32.5),
      ('25 reais no mercado', 25.0),
    ]) {
      test(text, () => _reads(text, amount, 'BRL'));
    }

    test('the thing before the comma belongs to the sum on the card', () {
      final card = _cards('almoço, 32,50 reais').single;
      expect(card.money, const Money(3250, 'BRL'));
    });

    test('the day stays the day', () {
      expect(_cards('gastei 25 reais ontem').single.dayValue, '2026-12-13');
      expect(
        _cards('paguei 1.250 reais em 3/12').single.money,
        anyOf(isNull, const Money(125000, 'BRL')),
      );
    });
  });

  group('not sure: who paid, how often or how much is open', () {
    for (final text in const [
      'paguei 3 vezes 25 reais',
      'paguei 2 x 25 reais',
      'paguei 25 reais por dia',
      'paguei 25 reais cada',
      'paguei 25 reais de volta',
      'gastei entre 20 e 30 reais',
      'gastei 25 reais ou 30 reais',
      'gastei quase 25 reais',
      'gastei menos de 25 reais',
      'gastei 25 reais com 10 reais de desconto',
      'gastei 25 reais e 50 centavos',
      'gastei 25 mil reais',
      'gastei 2 mil e 500 reais',
      'gastei 2 milhões de reais',
      r'gastei R$ 1.250 mil',
      'paguei 25 reais e minha irmã devolveu',
      'gastei 25 reais que não paguei',
      'paguei o aluguel 1.250 reais',
      '25 reais',
      'recebi, 300 reais',
      'salário, 300 reais',
      'gastei 1,250 reais',
      r'gastei R$ 1,250',
      'gastei 1 250,75 reais',
      'paguei 1.250 reais do salário',
    ]) {
      test(text, () => _notSure(text));
    }
  });

  group('the whole text is one sum received: a sure income', () {
    for (final (text, amount) in const [
      ('recebi 1.250 reais', 1250.0),
      (r'recebi R$ 1.250,75', 1250.75),
    ]) {
      test(text, () {
        final card = _cards(text).single;
        expect(card.money, Money(toMinor(amount, 'BRL')!, 'BRL'));
        expect(card.income, isTrue);
        final entry = _quick(text).single;
        expect(entry.type, CaptureType.income);
        expect(entry.amount, amount);
        expect(entry.confident, isTrue);
        expect(captureExplicitCurrencyCode(entry.raw), 'BRL');
      });
    }
  });

  group('nothing: money that came, somebody else, a plan, a denial', () {
    for (final text in const [
      'devolveram 25 reais',
      'vendi a bicicleta por 300 reais',
      'minha irmã gastou 25 reais',
      'Meu amigo pagou 20 reais no táxi',
      'Sonhei que o Pedro me emprestava 300 reais',
      'Se eu comprasse um celular de 3.000 reais seria exagero',
      'não gastei 25 reais',
      'nunca paguei 25 reais',
      'vou gastar 25 reais',
      'salário 1.250,75 reais',
    ]) {
      test(text, () => _nothing(text));
    }
  });

  group('a number that is no sum', () {
    for (final text in const [
      'em 2026 gastei muito',
      'paguei a conta 2026',
      'comprei 3 livros',
      'gastei 2 horas no mercado',
      'gastei 1.250 calorias',
      'liguei para 11 91234-5678',
      'meu telefone é 912.345.678',
      '25 pessoas reais',
      'números reais 1.250',
      'o quarto 25 real',
      'fui ver o real 1 vez',
    ]) {
      test(text, () => _nothing(text));
    }

    test('a year beside the sum is not the sum', () {
      final cards = _cards('gastei 1.250 reais em 2026');
      expect(
        cards.map((c) => c.money),
        everyElement(anyOf(isNull, const Money(125000, 'BRL'))),
      );
    });
  });

  group('other languages read as before', () {
    for (final (lang, text, amount) in const [
      ('es', 'gasté 25 euros en el mercado', 25.0),
      ('es', 'gasté 25,90 € en el mercado', 25.9),
      ('es', 'pagué 1.250 € en el mercado', 1250.0),
      ('es', 'pagué 1.250,75 € en el mercado', 1250.75),
      ('it', 'ho speso 25 euro al mercato', 25.0),
      ('it', 'ho speso 25,90 € al mercato', 25.9),
      ('it', 'ho pagato 1.250 € al mercato', 1250.0),
      ('it', 'ho pagato 1.250,75 € al mercato', 1250.75),
    ]) {
      test('[$lang] $text', () => _reads(text, amount, 'EUR', lang: lang));
    }

    test('a point before three digits stays open where it is a decimal', () {
      _notSure(r'spent R$ 1.250', lang: 'en');
      _notSure('spent 1.250 reais', lang: 'en');
      for (final text in ['gastei 1.250 reais', r'R$ 1.234 mercado']) {
        expect(
          _quick(text, lang: null).single.type,
          CaptureType.unknown,
          reason: text,
        );
      }
    });
    for (final text in const [
      '1 real friend',
      '5 real estate books',
      'fui al Real Madrid 25',
      'gasté 25 reales',
    ]) {
      test(text, () => _nothing(text, lang: 'es'));
    }
  });
}
