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

/// Verbs of spending that also mean giving, using up, handing in or throwing
/// away, and ways to ask when, how often or whether that was done to the
/// thing itself: no question about money.
const Map<String, (String, List<String>)> _given = {
  'tr': (
    'verdim verdik vermişim vermiştim veriyorum',
    ['{t} {w} mi', '{t} ne zaman {w}', 'en son ne zaman {t} {w}', '{t} {w}'],
  ),
  'de': (
    'ausgegeben',
    ['wann habe ich {t} {w}', 'wie oft habe ich {t} {w}', 'habe ich {t} {w}'],
  ),
  'es': ('gasté gastamos', ['cuándo {w} {t}', 'cuántas veces {w} {t}']),
  'fr': (
    'dépensé claqué',
    ["quand ai-je {w} {t}", "combien de fois j'ai {w} {t}", "j'ai {w} {t}"],
  ),
  'it': ('speso buttato', ['quando ho {w} {t}', 'quante volte ho {w} {t}']),
  'pt': ('gastei gastamos torrei', ['quando {w} {t}', 'quantas vezes {w} {t}']),
  'pl': (
    'wydałem wydałam wydaliśmy',
    ['kiedy {w} {t}', 'ile razy {w} {t}', 'czy {w} {t}', 'kiedy {t} {w}'],
  ),
  'ar': (
    'صرفت صرفنا أصرف بذرت',
    ['متى {w} {t}', 'كم مرة {w} {t}', 'هل {w} {t}'],
  ),
  'hi': (
    'खर्च उड़ाए',
    ['{t} कब {w}', '{t} कितनी बार {w}', 'क्या मैंने {t} {w} किया'],
  ),
  'ko': (
    '썼지 썼나 썼어 썼더 썼다 썼습 썼는 썼니 냈지 냈나 냈어 냈더 냈다 냈습 냈는 냈니 긁었',
    ['{t} 언제 {w}', '{t} 몇 번 {w}', '{t} 얼마나 자주 {w}', '{t} {w}', '{t}을 {w}'],
  ),
  'ja': ('に使った', ['{t}をいつ何{w}', '{t}は何回何{w}', 'いつ{t}を何{w}']),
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
        '${value.pay} ${value.price} ${value.expense} ${value.spend} '
        '${value.cost} ${value.given} ${value.named}',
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

          for (final word in _split(
            '${money.pay} ${money.price} ${money.expense} ${money.spend} '
            '${money.cost} ${money.given}',
          )) {
            final (question, with_, without) = await both(word);
            // It costs sleep: unclear, so the sleep comes first.
            final idiom = thing == 'sleep' && _split(money.cost).contains(word);
            // "Kilo verdim" is weight that was lost, not money given for it.
            final lost =
                code == 'tr' && thing == 'weight' && word.startsWith('ver');
            final right = idiom || lost
                ? with_.first == 'used:$thing' && without.length == 1
                : with_.length == 1 &&
                      with_.single == 'paid:$thing' &&
                      without.isEmpty;
            if (!right) wrong.add('$word: $question -> $with_ | $without');
          }
          for (final word in _split(money.named)) {
            final (question, with_, without) = await both(word);
            if (with_.any((r) => r != 'paid:$thing') || without.isNotEmpty) {
              wrong.add('$word: $question -> $with_ | $without');
            }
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
      // The same verbs where nothing was paid: the thing itself first.
      if (_given[code] case (final verbs, final ways)) {
        for (final thing in ['coffee', 'medicine', 'food']) {
          for (final word in _split(verbs)) {
            for (final way in ways) {
              final question = way
                  .replaceAll('{t}', names[thing]!)
                  .replaceAll('{w}', word);
              count += 2;
              final with_ = await ask(paid, question);
              final without = await ask(unpaid, question);
              if (with_.join(' ') != 'used:$thing paid:$thing' ||
                  without.join(' ') != 'used:$thing') {
                wrong.add('given $word: $question -> $with_ | $without');
              }
            }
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
