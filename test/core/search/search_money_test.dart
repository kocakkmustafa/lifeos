// L2-093: every word of kMoneyWords, clear and unclear, asked with every
// subject in every language, with and without a payment for it.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/search_language_provider.dart';
import 'package:lifeos/core/localization/app_locale.dart';
import 'package:lifeos/core/search/record_search.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_language.dart';
import 'package:lifeos/core/search/search_money.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/data/database/app_database.dart';

const _owner = 'acct:a';

/// The things as they are called in a record: gym, coffee, medicine, food.
/// Water, sleep and weight carry the word the app shows for the measure.
const Map<String, List<String>> _things = {
  'tr': ['Spor salonu', 'Kahve', 'İlaç', 'Yemek'],
  'en': ['Gym', 'Coffee', 'Medicine', 'Food'],
  'de': ['Fitnessstudio', 'Kaffee', 'Medikamente', 'Essen'],
  'es': ['Gimnasio', 'Café', 'Medicinas', 'Comida'],
  'fr': ['Salle de sport', 'Café', 'Médicaments', 'Nourriture'],
  'it': ['Palestra', 'Caffè', 'Medicine', 'Cibo'],
  'pt': ['Academia', 'Café', 'Remédios', 'Comida'],
  'pl': ['Siłownia', 'Cappuccino', 'Leki', 'Jedzenie'],
  'id': ['Gym', 'Kopi', 'Obat', 'Makanan'],
  'ar': ['النادي', 'قهوة', 'دواء', 'طعام'],
  'hi': ['जिम', 'कॉफी', 'दवा', 'खाना'],
  'ko': ['헬스장', '커피', '감기약', '식비'],
  'ja': ['ジム', 'コーヒー', '薬', '食料品'],
  'zh': ['健身房', '咖啡', '药', '食品'],
};

/// Ways to ask; `t` is the thing, `w` the word of money.
const Map<String, List<String>> _ways = {
  'tr': ['{t} {w} ne kadar', '{t} için ne kadar {w}'],
  'en': ['how much {w} for {t}', '{t} {w}'],
  'de': ['wie viel {w} für {t}', '{t} {w}'],
  'es': ['cuánto {w} en {t}', '{t} {w}'],
  'fr': ['combien {w} pour {t}', '{t} {w}'],
  'it': ['quanto {w} per {t}', '{t} {w}'],
  'pt': ['quanto {w} com {t}', '{t} {w}'],
  'pl': ['ile {w} na {t}', '{t} {w}'],
  'id': ['berapa {w} untuk {t}', '{t} {w} berapa'],
  'ar': ['كم {w} على {t}', 'كم كان {w} {t}'],
  'hi': ['{t} पर कितना {w}', '{t} का {w} कितना है'],
  'ko': ['{t}에 얼마나 {w}', '{t} {w} 얼마나'],
  'ja': ['{t}に{w}', '{t}の{w}はいくら'],
  'zh': ['{t}{w}多少', '{t}的{w}'],
};

/// Ways to ask with a verb of spending. First where a sum is asked and the
/// thing says that the money went to it: the payment alone. Then every other:
/// the verb can mean using, giving or handing in, so the thing itself has to
/// come as well.
const Map<String, (List<String>, List<String>)> _spendWays = {
  'tr': (
    ['{t} için ne kadar {w}', '{t} için {w} ne kadar'],
    ['{t} {w}', '{t} ne zaman {w}', '{t} nerede {w}', '{t} {w} mi'],
  ),
  'en': (
    ['how much {w} for {t}', 'how much {w} on {t}'],
    ['{t} {w}', 'when {w} {t}', 'where {w} {t}', 'how much {t} {w}'],
  ),
  'de': (
    ['wie viel {w} für {t}', 'wie viel für {t} {w}'],
    ['{t} {w}', 'wann {t} {w}', 'wo habe ich {t} {w}', 'wie viel {t} {w}'],
  ),
  'es': (
    ['cuánto {w} en {t}', 'cuánto {w} para {t}'],
    ['{t} {w}', 'cuándo {w} {t}', 'dónde {w} {t}', 'cuánto {t} {w}'],
  ),
  'fr': (
    ['combien {w} pour {t}', 'combien {w} en {t}'],
    ['{t} {w}', "quand j'ai {w} {t}", 'où {w} {t}', 'combien de {t} {w}'],
  ),
  'it': (
    ['quanto {w} per {t}', 'quanto {w} in {t}'],
    ['{t} {w}', 'quando {w} {t}', 'dove {w} {t}', 'quante {t} {w}'],
  ),
  'pt': (
    ['quanto {w} com {t}', 'quanto {w} em {t}'],
    ['{t} {w}', 'quando {w} {t}', 'onde {w} {t}', 'quanto {t} {w}'],
  ),
  'pl': (
    ['ile {w} na {t}', 'ile na {t} {w}'],
    ['{t} {w}', 'kiedy {w} {t}', 'gdzie {w} {t}', 'czy {w} {t}', 'ile {t} {w}'],
  ),
  'id': (
    ['berapa {w} untuk {t}', 'berapa saya {w} untuk {t}'],
    ['{t} {w}', 'kapan {t} {w}', 'dimana {t} {w}', '{t} {w} berapa'],
  ),
  'ar': (
    ['كم {w} على {t}', 'كم {w} في {t}'],
    ['{t} {w}', 'متى {w} {t}', 'أين {w} {t}', 'هل {w} {t}', 'كم {t} {w}'],
  ),
  'hi': (
    ['{t} पर कितना {w}', '{t} का {w} कितना है'],
    ['{t} {w}', '{t} कब {w}', '{t} कहाँ {w}', 'क्या मैंने {t} {w}'],
  ),
  'ko': (
    ['{t}에 얼마나 {w}', '{t}에 얼마 {w}'],
    ['{t} {w}', '{t} 언제 {w}', '{t} 어디에 {w}', '{t} 얼마나 {w}', '{t} 얼마 {w}'],
  ),
  'ja': (['{t}にいくら{w}', '{t}には合計いくら{w}'], ['{t}{w}', '{t}はどこ{w}']),
  'zh': (['{t}{w}多少', '{t}一共{w}多少'], ['{t}{w}', '{t}什么时候{w}', '什么时候{w}{t}']),
};

/// Of the second ways those that ask for a sum beside a verb of costing.
const Map<String, List<String>> _costWays = {
  'en': ['how much {t} {w}'],
  'de': ['wie viel {t} {w}'],
  'es': ['cuánto {t} {w}'],
  'fr': ['combien de {t} {w}'],
  'it': ['quante {t} {w}'],
  'pt': ['quanto {t} {w}'],
  'pl': ['ile {t} {w}'],
  'ar': ['كم {t} {w}'],
};

/// Of the second ways those that ask for a sum beside a word of paying.
const Map<String, List<String>> _payWays = {
  'id': ['{t} {w} berapa'],
  'ko': ['{t} 얼마나 {w}', '{t} 얼마 {w}'],
};

/// A price asked beside a word of buying.
const Map<String, String> _priceWays = {
  'tr': '{t} kaça {w}',
  'en': 'for how much {w} {t}',
  'de': 'für wie viel {w} {t}',
  'es': 'por cuánto {w} {t}',
  'fr': 'pour combien {w} {t}',
  'it': 'per quanto {w} {t}',
  'pt': 'por quanto {w} {t}',
  'pl': 'za ile {w} {t}',
  'id': 'dengan berapa {w} {t}',
  'ar': 'بكم {w} {t}',
  'hi': '{t} कितने में {w}',
  'ko': '{t} 얼마에 {w}',
  'ja': '{t}をいくらで{w}',
  'zh': '{w}{t}多少钱',
};

RecordRow _row(String id, String kind, Map<String, Object?> payload) =>
    RecordRow(
      id: id,
      ownerRef: _owner,
      sourceRef: 'new/$id',
      kind: kind,
      kindVersion: 2,
      occurredAt: 0,
      recordedAt: 0,
      localDay: '2026-12-26',
      utcOffsetMinutes: 0,
      source: 'test',
      revision: 1,
      deleted: false,
      payload: jsonEncode(payload),
    );

class _Records implements SearchRecordSource {
  const _Records(this.rows);

  final List<RecordRow> rows;

  @override
  Future<String> stampOf(String owner) async => 'same';

  @override
  Future<List<RecordRow>> recordsOf(String owner) async => rows;
}

List<String> _split(String words) => [
  for (final w in words.split(RegExp(r'\s+')))
    if (w.isNotEmpty) w.replaceAll('_', ' '),
];

/// Unclear words that a way to ask makes clear: "habis untuk" (spent on),
/// "uscite per" (outgoings for), "にいくら使" (how much was spent on).
final Map<String, RegExp> _clearTogether = {
  'id': RegExp('(?:habis|habiskan) untuk '),
  'it': RegExp('uscite per '),
  'ja': RegExp('にいくら使'),
};

void main() {
  test('both lists are there for every language, and no word is in both', () {
    expect(kMoneyWords.keys.toSet(), {
      for (final l in AppLocale.supported) l.languageCode,
    });
    for (final MapEntry(:key, :value) in kMoneyWords.entries) {
      final clear = _split(
        '${value.pay} ${value.buy} ${value.price} ${value.expense} ${value.spend} '
        '${value.cost} ${value.named}',
      );
      final unclear = _split('${value.unclear} ${value.unclearSpent}');
      expect(clear.toSet().intersection(unclear.toSet()), isEmpty);
      expect(clear.toSet(), hasLength(clear.length), reason: '$key twice');
      final language = SearchLanguage.of(key)!;
      for (final list in [
        language.water,
        language.sleep,
        language.weight,
        language.training,
      ]) {
        expect(list.intersection(language.moneyWords), isEmpty, reason: key);
      }
    }
  });

  for (final locale in AppLocale.supported) {
    final code = locale.languageCode;
    final tag = locale.toLanguageTag();
    test('every word of money with every subject: $tag', () async {
      final labels = searchLabelsOf(() => tag);
      final [gym, coffee, medicine, food] = _things[code]!;
      final names = {
        'gym': gym,
        'coffee': coffee,
        'medicine': medicine,
        'food': food,
        'water': labels.word('metric', 'water_ml')!,
        'sleep': labels.word('metric', 'sleep_hours')!,
        'weight': labels.word('metric', 'weight')!,
      };
      final measured = [
        for (final (id, metric) in const [
          ('used:water', 'water_ml'),
          ('used:sleep', 'sleep_hours'),
          ('used:weight', 'weight'),
          ('used:gym', 'workout_minutes'),
        ])
          _row(id, 'measurement', {'metric': metric, 'value': 7}),
        for (final id in ['coffee', 'medicine', 'food'])
          _row('used:$id', 'measurement', {'title': names[id], 'value': 1}),
      ];
      final paid = SearchIndex(
        _Records([
          ...measured,
          for (final MapEntry(:key, :value) in names.entries)
            _row('paid:$key', 'movement', {
              'amountMinor': 1500,
              'currency': 'USD',
              'direction': 'out',
              'category': value,
            }),
        ]),
        labels: labels,
      );
      final unpaid = SearchIndex(_Records(measured), labels: labels);
      addTearDown(paid.dispose);
      addTearDown(unpaid.dispose);
      Future<List<String>> ask(SearchIndex index, String question) async => [
        for (final hit in await searchRecords(
          index,
          raw: question,
          now: DateTime(2026, 12, 26, 12),
          owner: _owner,
          enabledMask: SearchSensitive.all,
          language: tag,
        ))
          hit.ref,
      ];

      final money = kMoneyWords[code]!;
      final wrong = <String>[];
      var count = 0;
      for (final MapEntry(key: thing, value: name) in names.entries) {
        for (final way in _ways[code]!) {
          Future<(String, List<String>, List<String>)> both(String word) async {
            final question = way
                .replaceAll('{t}', name)
                .replaceAll('{w}', word);
            count += 2;
            return (
              question,
              await ask(paid, question),
              await ask(unpaid, question),
            );
          }

          for (final word in _split('${money.price} ${money.expense}')) {
            final (question, with_, without) = await both(word);
            // The value of the weight is a number, not a price.
            final value =
                code == 'ko' &&
                thing == 'weight' &&
                word.startsWith('값') &&
                way.startsWith('{t} ');
            final right = value
                ? with_.first == 'used:$thing' && without.length == 1
                : with_.length == 1 &&
                      with_.single == 'paid:$thing' &&
                      without.isEmpty;
            if (!right) wrong.add('$word: $question -> $with_ | $without');
          }
          for (final word in _split('${money.unclear} ${money.unclearSpent}')) {
            final (question, with_, without) = await both(word);
            // A gym is called so by its payment only.
            if (_clearTogether[code]?.hasMatch(question) ?? false) {
              if (with_.join() != 'paid:$thing' || without.isNotEmpty) {
                wrong.add('together $word: $question -> $with_ | $without');
              }
              continue;
            }
            final right =
                with_.last == 'paid:$thing' &&
                (thing == 'gym' || with_.first == 'used:$thing') &&
                without.length == 1 &&
                without.single == 'used:$thing';
            if (!right) {
              wrong.add('unclear $word: $question -> $with_ | $without');
            }
          }
        }
      }
      final (sure, open) = _spendWays[code]!;
      final asks = RegExp(money.notSum);
      final whenOrWhere = [...open.where(asks.hasMatch)];
      for (final (words, sum) in [
        (money.pay, [...sure, ..._payWays[code] ?? const []]),
        (money.buy, [_priceWays[code]!]),
        (money.named, sure),
        (money.cost, [...sure, ..._costWays[code] ?? const []]),
        ('${money.price} ${money.expense}', sure),
      ]) {
        final named = words.startsWith(money.price);
        for (final word in _split(words)) {
          for (final MapEntry(key: thing, value: name) in names.entries) {
            for (final way in [...sum, ...named ? whenOrWhere : open]) {
              final question = way
                  .replaceAll('{t}', name)
                  .replaceAll('{w}', word);
              final with_ = await ask(paid, question);
              final without = await ask(unpaid, question);
              count += 2;
              if (words == money.cost && thing == 'sleep') {
                // "It cost me my sleep": unclear, so the sleep comes first.
                if (with_.first != 'used:sleep' || without.length != 1) {
                  wrong.add('$way $word: $question -> $with_ | $without');
                }
                continue;
              }
              // Where no sum is asked nothing that is called so is left out.
              final called =
                  !sum.contains(way) &&
                  word != '何円' &&
                  word != 'いくらかか' &&
                  thing != 'gym';
              final right = words == money.named
                  // A bill is looked for by its name too.
                  ? called || without.isEmpty && !with_.contains('used:$thing')
                  : with_.join(' ') ==
                            'paid:$thing${called ? ' used:$thing' : ''}' &&
                        without.join(' ') == (called ? 'used:$thing' : '');
              if (!right) {
                wrong.add('$way $word: $question -> $with_ | $without');
              }
            }
          }
        }
      }
      for (final word in _split(money.spend)) {
        for (final MapEntry(key: thing, value: name) in names.entries) {
          for (final way in [...sure, ...open]) {
            final question = way
                .replaceAll('{t}', name)
                .replaceAll('{w}', word);
            final with_ = await ask(paid, question);
            final without = await ask(unpaid, question);
            count += 2;
            // A gym is called so by its payment only: no training comes.
            final called =
                !sure.contains(way) &&
                (!word.endsWith('多少') || way.endsWith('{t}')) &&
                thing != 'gym';
            final right =
                code == 'tr' &&
                    (thing == 'weight' && word.startsWith('ver') ||
                        way.contains('ne zaman') && word.startsWith('gider'))
                // "Kilo verdim" is weight that was lost, "ne zaman giderim"
                // asks for the trainings.
                ? without.contains('used:$thing')
                : {...with_}.containsAll([
                        'paid:$thing',
                        if (called) 'used:$thing',
                      ]) &&
                      with_.length == (called ? 2 : 1) &&
                      without.join(' ') == (called ? 'used:$thing' : '');
            if (!right) wrong.add('$way $word: $question -> $with_ | $without');
          }
        }
      }
      // The count per language is an output of this test.
      // ignore: avoid_print
      print('$tag: ${count - wrong.length} of $count');
      expect(wrong, isEmpty);
    });
  }
}
