// L2-080 — what the words of a correction say about one saved record. A value
// is given only when the words say it in one way; everything else gives
// nothing. Invented records, no storage.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/subscription_kind.dart';
import 'package:lifeos/application/story/kinds/workout_kind.dart';
import 'package:lifeos/application/story/story_correction_words.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';

final _now = DateTime(2026, 12, 24, 12);
const _body = 'body';

StoryKind _kind(String id) => allListedKinds().firstWhere((k) => k.id == id);

Proposal _saved(String kindId, String text, String currency) {
  final ctx = storyContextOf(
    StoryInput(
      inputId: 'i',
      text: text,
      ownerRef: 'guest',
      writtenAt: _now,
      appLanguage: 'en',
      profileCurrency: currency,
    ),
    _now,
  );
  return _kind(kindId).propose(ctx.parts.single, ctx).single;
}

Map<String, Object?> _read(
  String words,
  Proposal saved, {
  String app = 'en',
  Set<String>? editable,
}) => CorrectionWords(
  words,
  ownerRef: 'guest',
  now: _now,
  appLanguage: app,
).valuesFor(saved, _kind(saved.kindId), editable: editable);

void main() {
  final coffee = _saved(ExpenseKind.kindId, 'coffee 5 dollars', 'USD');
  final lira = _saved(ExpenseKind.kindId, 'coffee 5 TRY', 'TRY');
  const amount = {'amount'};

  test('a new amount as each language says it', () {
    const said = [
      ('change the coffee to 3 dollars', 'en'),
      ('change the coffee to 3', 'en'),
      ('change the coffee amount: 3 dollars', 'en'),
      ('change the coffee to 3 dollars, not 5', 'en'),
      ('change the coffee to 3 dollars instead of 5', 'en'),
      ('change the coffee from 5 to 3 dollars', 'en'),
      ('ändere den coffee auf 3 Dollar', 'de'),
      ('cambia el coffee a 3 dólares', 'es'),
      ('change le coffee à 3 dollars', 'fr'),
      ('cambia il coffee a 3 USD', 'it'),
      ('muda o coffee para 3 dólares', 'pt'),
      ('zmień coffee na 3 USD', 'pl'),
      ('ubah coffee menjadi 3 USD', 'id'),
      ('coffee kaydını 3 dolar yap', 'tr'),
      ("coffee'yi 5 değil 3 dolar yap", 'tr'),
      ('عدل coffee إلى ٣ USD', 'ar'),
      ('coffee को ३ USD में बदलो', 'hi'),
      ('coffeeを3 USDに変更', 'ja'),
      ('coffee를 3 USD로 바꿔', 'ko'),
      ('把coffee改成3 USD', 'zh'),
    ];
    for (final (words, app) in said) {
      expect(_read(words, coffee, app: app, editable: amount), {
        'amount': const Money(300, 'USD'),
      }, reason: words);
    }
    for (final words in [
      'coffee 7 liraya değiştir',
      "coffee'yi 5 liradan 7 liraya değiştir",
      'coffee 7 TL olarak düzelt',
    ]) {
      expect(_read(words, lira, app: 'tr', editable: amount), {
        'amount': const Money(700, 'TRY'),
      }, reason: words);
    }
    expect(
      _read('change the coffee to 1,250.50 dollars', coffee, editable: amount),
      {'amount': const Money(125050, 'USD')},
    );
    expect(_read('عدل coffee إلى ٣٫٥ USD', coffee, app: 'ar'), {
      'amount': const Money(350, 'USD'),
    });
  });

  test('another currency, a sign, a change by, a choice: nothing', () {
    for (final words in [
      'make the coffee 200 rub',
      'make the coffee 7 lei',
      r'make the coffee NT$ 200',
      'make the coffee 5 pesos',
      'make the coffee 50 kr',
      'make the coffee ¥1500',
      'make the coffee 1500 yen',
      'change the coffee from 5 USD to 7 EUR',
      'change the coffee to 3 euros',
      'change the coffee to -7 dollars',
      'make the coffee 2 dollars more',
      'change the coffee: add 7 dollars',
      'reduce the coffee by 10%',
      'change the coffee to 10%',
      'change the coffee to 5 or 7 dollars',
      'change the coffee to 5-7 dollars',
      'change the coffee to 5 dollars and the tea to 3 dollars',
      'change the coffee to 7:30',
      'change the coffee to 2 cups',
      'make the coffee 2 dollars cheaper',
      'change the coffee: take 2 dollars off',
      'change the coffee to 5, not 4',
      'change the coffee from 4 USD to 3 USD',
    ]) {
      expect(_read(words, coffee, editable: amount), isEmpty, reason: words);
    }
    for (final words in [
      'coffee kaydını 2 lira daha fazla yap',
      'coffee kaydını 5 ya da 7 lira yap',
      'coffee kaydını 7 bardak yap',
      'coffee kaydına 2 lira zam yap',
    ]) {
      expect(
        _read(words, lira, app: 'tr', editable: amount),
        isEmpty,
        reason: words,
      );
    }
  });

  test('sentences a reader found with a wrong value: nothing, or the right '
      'one', () {
    final coffee = _saved(ExpenseKind.kindId, 'coffee 5 euros', 'EUR');
    final chf = _saved(ExpenseKind.kindId, 'coffee 5 CHF', 'CHF');
    final weight = _saved(_body, 'my weight is 72 kg', 'EUR');
    final waist = _saved(_body, 'my waist is 85 cm', 'EUR');
    final cases = <(Proposal, String, String, double?)>[
      (weight, 'en', 'change my weight to 160 lbs', null),
      (weight, 'en', 'change my weight to 72,400', null),
      (weight, 'tr', 'kilomu 72.500 yap', null),
      (weight, 'en', 'change my weight to 71.5 kg', 71.5),
      (waist, 'en', 'change my waist to 32 inches', null),
      for (final (app, words) in [
        ('en', 'change the coffee to 3 euros 50'),
        ('en', 'change the coffee to 3 euros 50 cents'),
        ('en', 'change the coffee to 3€50'),
        ('en', 'change the coffee to 3 euros and 50 cents'),
        ('en', 'change the coffee to 1 250 euros'),
        ('en', "change the coffee to 1'250 euros"),
        ('en', "don't change the coffee to 3 euros"),
        ('en', 'never change the coffee to 3 euros'),
        ('en', 'change the coffee to 1 euro higher'),
        ('en', 'change the coffee up 3 euros'),
        ('en', 'remove 2 euros from the coffee'),
        ('en', 'update the coffee with a 2 euro tip'),
        ('en', 'change the 4 euro coffee'),
        ('en', 'change the 4 euro coffee to 3 euros'),
        ('en', 'change the coffee to 2 hundred euros'),
        ('en', 'change the coffee to 2 x 3 euros'),
        ('en', 'change the coffee to 2 x €3'),
        ('en', 'change the coffee to between 3 and 4 euros'),
        ('en', 'change the coffee to 3k'),
        ('en', 'change the coffee to 3½ euros'),
        ('en', 'change the coffee: 3 euros too much'),
        ('en', 'correct the coffee, 3 euros is wrong'),
        ('en', 'change the coffee machine to 300 euros'),
        ('en', 'change the coffee 3 euros'),
        ('fr', 'change le coffee à 3 euros 50'),
        ('fr', 'ne change pas le coffee à 3 euros'),
        ('es', 'cambia el coffee a 3 euros con 50'),
        ('es', 'no cambies el coffee a 3 euros'),
        ('de', 'ändere den coffee nicht auf 3 Euro'),
        ('de', 'ändere den coffee um 2 Euro'),
        ('it', 'non cambiare il coffee a 3 euro'),
        ('it', 'cambia il coffee a 3 euro e 50'),
        ('pl', 'nie zmieniaj coffee na 3 euro'),
        ('zh', '不要把coffee改成3欧元'),
        ('zh', '把coffee改成3欧元5角'),
        ('zh', '把coffee改贵3欧元'),
      ])
        (coffee, app, words, null),
      (coffee, 'en', 'change the 5 euro coffee to 3 euros', 3),
      (coffee, 'en', 'change the coffee to 1,250 euros', 1250),
      (coffee, 'en', 'change the coffee to 1.250 euros', null),
      (coffee, 'de', 'ändere den coffee auf 1.250 Euro', 1250),
      (coffee, 'de', 'ändere den coffee auf 1.250,50 Euro', 1250.5),
      (chf, 'de', "ändere den coffee auf 1'250 Franken", null),
      (chf, 'de', "ändere den coffee auf CHF 1'250.50", null),
      for (final words in [
        'coffee kaydını 60 lira 50 kuruşa değiştir',
        'coffee kaydını 60 lira yapma',
        'coffee kaydını düzelt, 60 lira değil',
        'coffee 60 lira değil',
        '40 liralık coffee kaydını düzelt',
        'coffee kaydını 60 bin lira yap',
        'coffee kaydını 60 buçuk lira yap',
        'coffee kaydını yüz 60 lira yap',
        'coffee kaydını 2 katı yap',
        'coffeeye 10 lira ekle',
        'coffeeden 10 lira düş',
      ])
        (_saved(ExpenseKind.kindId, 'coffee 5 TRY', 'TRY'), 'tr', words, null),
    ];
    for (final (saved, app, words, value) in cases) {
      final v = _read(words, saved, app: app, editable: {'amount', 'value'});
      final got = switch (v.values.singleOrNull) {
        Money(:final minor, :final currency) => fromMinor(minor, currency),
        Quantity(:final value) => value,
        _ => v.isEmpty ? null : -1,
      };
      expect(got, value, reason: words);
    }
  });

  test('1,500 is never read as one and a half', () {
    for (final (code, words) in [
      ('INR', 'change the coffee to 1,500 INR'),
      ('CAD', 'change the coffee to 1,200 CAD'),
      ('BRL', 'change the coffee to 1.500 BRL'),
    ]) {
      final saved = _saved(ExpenseKind.kindId, 'coffee 5 $code', code);
      final v = _read(words, saved, editable: amount)['amount'];
      expect(v, anyOf(isNull, Money(150000, code), Money(120000, code)));
    }
  });

  test('another unit gives nothing, a known one neither', () {
    final run = _saved(WorkoutKind.kindId, 'ran for 30 minutes', 'USD');
    for (final words in [
      'change the run to 3 miles',
      'change the run to 5 mg',
      'change the run to 2 glasses',
    ]) {
      expect(_read(words, run), isEmpty, reason: words);
    }
    expect(
      _read('change the run to 45 minutes', run)['minutes'],
      const Quantity(45, 'min'),
    );
    expect(
      _read('change the run to 45', run)['minutes'],
      const Quantity(45, 'min'),
    );
    // Nothing is converted: the form opens without a value.
    for (final words in [
      'change the run to 1 hour',
      'change the run to 1 hour 30 minutes',
      'change the run to 1 hour and 30 minutes',
    ]) {
      expect(_read(words, run), isEmpty, reason: words);
    }
  });

  test('a new name as each language says it, or none', () {
    final netflix = _saved(
      subscriptionKind,
      'my Netflix subscription is 10 USD a month',
      'USD',
    );
    const both = {'name', 'amount'};
    const said = {
      'change Netflix to Netflix family': 'Netflix family',
      'change Netflix to Netflix 4K': 'Netflix 4K',
      'change the name of Netflix to Cinema': 'Cinema',
      'change Netflix to "Cinema"': 'Cinema',
      'ändere den Namen von Netflix in Kino': 'Kino',
      'cambia el nombre de Netflix por Cine': 'Cine',
      'modifie le nom de Netflix en Cinéma': 'Cinéma',
      'cambia il nome di Netflix in Cinema': 'Cinema',
      'muda o nome do Netflix para Cinema': 'Cinema',
      'zmień nazwę Netflix na Kino': 'Kino',
      'ubah nama Netflix menjadi Bioskop': 'Bioskop',
      "Netflix'in adını Sinema olarak değiştir": 'Sinema',
      "Netflix'i 'Sinema' olarak değiştir": null,
      'بدل اسم Netflix إلى سينما': 'سينما',
      'Netflix को "सिनेमा" में बदलो': 'सिनेमा',
      'Netflixを「映画」に変更': '映画',
      'Netflix를 "영화"로 바꿔': '영화',
      '把Netflix改成“电影”': '电影',
    };
    for (final MapEntry(key: words, value: name) in said.entries) {
      expect(_read(words, netflix, editable: both), {
        'name': ?name,
      }, reason: words);
    }
    for (final words in [
      'change Netflix',
      'change Netflix to 01.03.2029',
      'change HBO to Netflix family',
      'change Netflix to Cinema yesterday',
      'change Netflix to Cinema and delete the coffee',
      'change Netflix in cash',
      // A word that is not said to be a name can be anything.
      'change Netflix to Cinema',
      'change Netflix to twenty',
      'change Netflix to free',
      'change Netflix to paused',
      'change Netflix to half price',
      'change Netflix to every two months',
      'ändere Netflix auf zwölf',
      'cambia Netflix a doce',
      "Netflix'i yüz yap",
      "don't change Netflix to \"Cinema\"",
      "don't change the name of Netflix to Cinema",
      'change Netflix to Netflix 12',
      'change Netflix to Netflix monthly',
      'change Netflix in my plan to Cinema',
      'change Netflix to three dollars',
      'change Netflix to five',
      "Netflix'i yıllık yap",
      'change Netflix to Cinema 12',
      "Netflix family'yi Sinema olarak değiştir",
    ]) {
      expect(_read(words, netflix, editable: both), isEmpty, reason: words);
    }
  });

  test('a number inside a name is no value', () {
    final studio = _saved(
      subscriptionKind,
      'my Netflix subscription is 10 USD a month',
      'USD',
    ).withField('name', 'Studio 54');
    const both = {'name', 'amount'};
    expect(
      _read('change the name of Studio 54 to Cinema', studio, editable: both),
      {'name': 'Cinema'},
    );
    expect(_read('change Studio 54 to 12 USD', studio, editable: both), {
      'amount': const Money(1200, 'USD'),
    });
  });
}
