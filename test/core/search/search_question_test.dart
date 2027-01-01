// L2-105: the parts of a whole question: letters in one form, days and
// months of a language, what is asked for, forms of a word. The measured
// comparison over every language is source_finding_test.dart.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/search_language_provider.dart';
import 'package:lifeos/core/localization/app_locale.dart';
import 'package:lifeos/core/search/record_search.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_language.dart';
import 'package:lifeos/core/search/search_letters.dart';
import 'package:lifeos/core/search/search_money.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/search/search_question.dart';
import 'package:lifeos/core/search/search_words.dart';
import 'package:lifeos/core/search/sourced_answer.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/sources/old_boxes_search_source.dart';
import 'package:lifeos/data/sources/personal_words_search_source.dart';

final _now = DateTime(2026, 12, 26, 12);

const _owner = 'acct:a';

/// What each subject of
/// everyday_questions.json is answered by.
const Map<String, Set<String>> _answers = {
  'water': {'water', 'water_old'},
  'sleep': {'sleep', 'sleep_old'},
  'spending': {'lunch', 'lunch_old', 'groceries'},
  'training': {'workout', 'workout_old', 'box:workouts:w-1', 'health:run'},
  'weight': {'weight', 'weight_old'},
};

/// What the search the screens use brings for [question].
Future<Set<String>> _ask(SearchIndex index, String question, String tag) async {
  final hits = await searchRecords(
    index,
    raw: question,
    now: _now,
    owner: _owner,
    enabledMask: SearchSensitive.all,
    language: tag,
  );
  return {for (final hit in hits) hit.ref};
}

/// The records of [_owner]: those of [_answers] and others beside them.
class _Records implements SearchRecordSource {
  const _Records([this.more = const []]);

  final List<RecordRow> more;

  @override
  Future<String> stampOf(String owner) async => 'same';

  @override
  Future<List<RecordRow>> recordsOf(String owner) async => [
    for (final (id, day, metric, unit, value) in const [
      ('water', '2026-12-26', 'water_ml', 'ml', 300),
      ('water_old', '2026-12-25', 'water_ml', 'ml', 900),
      ('sleep', '2026-12-26', 'sleep_hours', 'h', 7),
      ('sleep_old', '2026-12-25', 'sleep_hours', 'h', 6),
      ('weight', '2026-12-26', 'weight', 'kg', 78),
      ('weight_old', '2026-11-20', 'weight', 'kg', 80),
      ('workout', '2026-12-26', 'workout_minutes', 'min', 45),
      ('health:run', '2026-12-25', 'cardio_minutes', 'min', 30),
      ('steps', '2026-12-26', 'steps', 'steps', 9200),
      ('mood', '2026-12-26', 'mood', 'score', 4),
    ])
      _row(id, 'measurement', day, {
        'metric': metric,
        'unit': unit,
        'value': value,
      }),
    _row('box:workouts:w-1', 'measurement', '2026-12-24', {
      'title': 'Push day',
      'durationMinutes': 50,
    }),
    _row('lunch', 'movement', '2026-12-26', {
      'amountMinor': 700,
      'currency': 'USD',
      'direction': 'out',
      'category': 'Lunch',
    }),
    _row('lunch_old', 'movement', '2026-12-25', {
      'amountMinor': 900,
      'currency': 'USD',
      'direction': 'out',
      'category': 'Lunch',
    }),
    _row('groceries', 'movement', '2026-12-22', {
      'amount': 40,
      'txType': 'expense',
      'category': 'Groceries',
    }),
    _row('salary', 'movement', '2026-12-26', {
      'amountMinor': 90000,
      'currency': 'USD',
      'direction': 'in',
      'category': 'Salary',
    }),
    _row('dentist', 'event', '2026-12-26', {
      'title': 'Dentist',
      'note': 'Check-up',
    }),
    _row('plan', 'intent', '2026-12-26', {'title': 'Trip to the lake'}),
    ...more,
  ];

  /// Money that went out for [name].
  static RecordRow bought(String id, String name) =>
      _row('paid:$id', 'movement', '2026-12-23', {
        'amountMinor': 1500,
        'currency': 'USD',
        'direction': 'out',
        'category': name,
      });

  /// What was drunk, eaten, taken or trained under the same [name].
  static RecordRow used(String id, String name) =>
      _row(id, 'measurement', '2026-12-26', {'title': name, 'value': 1});

  static RecordRow _row(
    String id,
    String kind,
    String day,
    Map<String, Object?> payload,
  ) => RecordRow(
    id: id,
    ownerRef: _owner,
    sourceRef: 'new/$id',
    kind: kind,
    kindVersion: 2,
    occurredAt: 0,
    recordedAt: 0,
    localDay: day,
    utcOffsetMinutes: 0,
    source: 'test',
    revision: 1,
    deleted: false,
    payload: jsonEncode(payload),
  );
}

SearchLanguage _of(String tag) => SearchLanguage.of(tag)!;

(String, int?, int?) _days(String text, String tag, {DateTime? now}) {
  final w = takeDays(SearchWords(text: text), _of(tag), now: now ?? _now);
  return (w.text, w.fromDay, w.toDay);
}

void main() {
  test('letters typed one for the other are one; the last character of an '
      'unspaced run begins a piece of its own', () {
    expect(plainLetters('Łukasz Straße Œuvre'), 'lukasz strasse oeuvre');
    expect(plainLetters('أحمد'), plainLetters('احمد'));
    expect(plainLetters('फ़रहान'), plainLetters('फरहान'));
    expect(plainLetters('ＡＢＣ　１２'), 'abc 12');
    expect(plainLetters('٥'), '5');
    expect(queryLetters('サクラ'), queryLetters('さくら'));
    expect(queryLetters('航空券'), '航空 空券');
    expect(indexLetters('航空券'), '航空 空券 券');
    expect(indexLetters('الصيدلية').split(' '), hasLength(2));
    // A Hindi word stays one word for the index's tokenizer.
    expect(
      plainLetters('पानी').runes.where((r) => r >= 0x0900 && r < 0xA00),
      hasLength(2),
    );
  });

  test('days said in a language, also around a new year', () {
    expect(_days('gestern gelaufen', 'de'), ('gelaufen', 20261225, 20261225));
    expect(_days('corsa di ieri', 'it'), ('corsa', 20261225, 20261225));
    expect(_days('先週の家賃', 'ja'), ('家賃', 20261214, 20261220));
    final january = DateTime(2027, 1, 1, 0, 5);
    expect(_days('el mes pasado alquiler', 'es', now: january), (
      'alquiler',
      20261201,
      20261231,
    ));
    expect(_days('어제 달리기', 'ko', now: january).$2, 20261231);
    // Particles written onto the day.
    expect(_days('지난달에 약국', 'ko'), ('약국', 20261101, 20261130));
    expect(_days('어제는 달리기', 'ko').$2, 20261225);
    expect(_days('पिछले महीने दवा', 'hi').$2, 20261101);
    expect(_days('इस हफ्ते दवा', 'hi').$2, 20261221);
    expect(_days('परसों दवा', 'hi').$2, 20261224);
    // "kemarin" alone is yesterday, after week or month the last one.
    expect(_days('belanja kemarin', 'id').$2, 20261225);
    expect(_days('belanja minggu kemarin', 'id'), (
      'belanja',
      20261214,
      20261220,
    ));
    expect(_days('belanja bulan kemarin', 'id').$2, 20261101);
    // A word that only holds one is no day.
    expect(_days('heutzutage', 'de').$2, isNull);
  });

  test('a day found is one day of the calendar when the clock changes', () {
    // 2026-03-29: the clock goes forward in Europe, 25 hours in October.
    for (final now in [DateTime(2026, 3, 30, 0, 30), DateTime(2026, 10, 26)]) {
      final before = DateTime(now.year, now.month, now.day - 1);
      expect(
        _days('hier', 'fr', now: now).$2,
        before.year * 10000 + before.month * 100 + before.day,
      );
    }
  });

  test('a month alone, with a year and as a number', () {
    (String, int?, int?)? month(String text, String tag, {DateTime? now}) {
      final w = takeMonth(SearchWords(text: text), _of(tag), now: now ?? _now);
      return w == null ? null : (w.text, w.fromDay, w.toDay);
    }

    expect(month('farmacia noviembre', 'es'), ('farmacia', 20261101, 20261130));
    expect(month('loyer en février 2024', 'fr'), ('loyer', 20240201, 20240229));
    expect(month('11月の薬局', 'ja'), ('薬局', 20261101, 20261130));
    expect(month('十一月 药店', 'zh'), ('药店', 20261101, 20261130));
    expect(month('2025년 3월 월세', 'ko')!.$2, 20250301);
    // A month that has not begun is last year's.
    expect(month('rent march', 'en', now: DateTime(2027, 2, 1))!.$2, 20260301);
    expect(month('loyer', 'fr'), isNull);
  });

  test('what a question asks for', () {
    expect(questionTerms('when did I last go to the dentist', _of('en')), [
      'dentist',
    ]);
    expect(questionTerms('ne kadar kira ödedim', _of('tr')), ['kira']);
    expect(questionTerms('歯医者に行ったのはいつ', _of('ja')), ['歯医者']);
    expect(questionTerms('我在药店买了什么', _of('zh')), ['药店']);
    expect(questionTerms('what did I buy', _of('en')), isEmpty);
    expect(questionTerms('when did I buy a watch', _of('en')), ['watch']);
    // A quiet character inside a word belongs to it.
    expect(questionTerms('銀行の手数料', _of('ja')), ['銀行', '手数料']);
    expect(questionTerms('ねこのワクチン', _of('ja')), hasLength(2));
    expect(questionTerms('信用卡', _of('zh')), ['信用卡']);
    expect(questionTerms('花园', _of('zh')), ['花园']);
    expect(SearchLanguage.of('xx'), isNull);
    expect(SearchLanguage.of('zh-Hans'), same(SearchLanguage.of('zh')));
  });

  test('forms of one word, and words that are not', () {
    for (final (a, b) in [
      ('run', 'running'),
      ('hekimi', 'hekimine'),
      ('aptece', 'apteka'),
      ('약국', '약국에서'),
    ]) {
      expect(relatedWords(a, b), isTrue, reason: '$a $b');
      expect(relatedWords(b, a), isTrue, reason: '$b $a');
    }
    for (final (a, b) in [
      ('car', 'carpet'),
      ('rent', 'ran'),
      ('2026', '20267'),
      ('엄마', '엄지'),
    ]) {
      expect(relatedWords(a, b), isFalse, reason: '$a $b');
    }
  });

  test('stored values have the app\'s word, unknown ones none', () {
    var tag = 'de';
    final labels = searchLabelsOf(() => tag);
    expect(labels.word('metric', 'water_ml'), 'Wasser');
    tag = 'pt-BR';
    expect(labels.word('metric', 'water_ml'), 'Água');
    expect(labels.word('metric', 'no_such_metric'), isNull);
    expect(labels.word('direction', 'out'), isNull);
    tag = 'zh-Hans';
    expect(labels.word('metric', 'sleep_hours'), '睡眠');
  });

  test('no number is computed over the hits of a question', () {
    const hit = SearchHit(
      ref: 'r1',
      kind: 'movement',
      day: 20261201,
      areas: 2,
      body: 'rent',
    );
    expect(draftFromHits([hit], limit: 50), isNotNull);
    expect(draftFromHits([hit.asNear()], limit: 50), isNull);
  });

  test('what is said of water and of sleep names what was measured, in '
      'every language of the app, and the search finds it; other words name '
      'nothing', () async {
    const asked = {
      'tr': ('ne kadar su içtim', 'dün kaç saat uyudum'),
      'en': ('how much water did I drink', 'how long have I slept'),
      'de': ('wie viel Wasser habe ich getrunken', 'wie lange geschlafen'),
      'es': ('cuánta agua bebí', 'cuánto dormí'),
      'fr': ("combien d'eau ai-je bu", 'combien ai-je dormi'),
      'it': ('quanta acqua ho bevuto', 'quanto ho dormito'),
      'pt': ('quanta água bebi', 'quanto dormi'),
      'pl': ('ile wody wypiłam', 'ile spałem'),
      'id': ('berapa banyak air saya minum', 'berapa lama saya tidur'),
      'ar': ('كم شربت من الماء', 'كم ساعة نمت'),
      'hi': ('कितना पानी पिया', 'कितने घंटे सोया'),
      'ko': ('물을 얼마나 마셨나요', '몇 시간 잤어요'),
      'ja': ('水をどれくらい飲みましたか', '何時間寝たか'),
      'zh': ('我喝了多少水', '我睡了多久'),
    };
    for (final locale in AppLocale.supported) {
      final tag = locale.toLanguageTag();
      final language = _of(tag);
      Set<String> measures(String text) => {
        for (final t in questionTerms(text, language))
          ...language.measuresOf(t),
      };
      final (water, sleep) = asked[locale.languageCode]!;
      expect(measures(water), {'water', 'water_ml'}, reason: tag);
      expect(measures(sleep), {'sleep', 'sleep_hours'}, reason: tag);
      final index = SearchIndex(
        const _Records(),
        labels: searchLabelsOf(() => tag),
      );
      expect(_answers['water'], containsAll(await _ask(index, water, tag)));
      expect(await _ask(index, water, tag), isNotEmpty, reason: '$tag $water');
      expect(_answers['sleep'], containsAll(await _ask(index, sleep, tag)));
      expect(await _ask(index, sleep, tag), isNotEmpty, reason: '$tag $sleep');
      index.dispose();
      for (final w in {
        ...language.water,
        ...language.sleep,
        ...language.weight,
        ...language.training,
      }) {
        expect(language.quiet, isNot(contains(w)), reason: '$tag $w');
      }
    }
    expect(_of('en').measuresOf('dentist'), isEmpty);
    expect(_of('en').measuresOf('drinks'), isEmpty);
  });

  test('the older training lists are named as their reader names them', () {
    expect(kOldTrainingRefPrefixes, [
      for (final part in ['workouts', 'cardio']) '$kOldBoxRefPrefix$part:',
    ]);
    expect(kOldBoxParts, containsAll(['workouts', 'cardio']));
  });

  group('everyday questions through the real search', () {
    final asked =
        jsonDecode(
              File(
                'test/core/search/everyday_questions.json',
              ).readAsStringSync(),
            )
            as Map<String, Object?>;

    test('every language of the app is asked about every subject', () {
      expect(asked.keys.toSet()..remove('about'), {
        for (final l in AppLocale.supported) l.languageCode,
      });
      for (final MapEntry(:key, :value) in asked.entries) {
        if (value is! Map<String, Object?>) continue;
        expect(value.keys.toSet(), {
          ..._answers.keys,
          'none',
          'paid',
          'amount',
          'price or amount',
          'given',
          'bought',
        }, reason: key);
        for (final MapEntry(key: subject, value: list) in value.entries) {
          if (list is! List) continue;
          expect(
            list.toSet(),
            hasLength(greaterThanOrEqualTo(5)),
            reason: '$key $subject',
          );
        }
      }
    });

    for (final locale in AppLocale.supported) {
      final tag = locale.toLanguageTag();
      test('each finds its records and no other: $tag', () async {
        final index = SearchIndex(
          const _Records(),
          labels: searchLabelsOf(() => tag),
        );
        addTearDown(index.dispose);
        final own = asked[locale.languageCode]! as Map<String, Object?>;
        final missed = <String>[];
        var count = 0;
        for (final MapEntry(key: subject, value: list) in own.entries) {
          if (list is! List) continue;
          final want = _answers[subject] ?? const <String>{};
          for (final question in list.cast<String>()) {
            count++;
            final refs = await _ask(index, question, tag);
            // A question about a day or a month brings the records of it:
            // some of what was asked for, and nothing else.
            final right = want.isEmpty
                ? refs.isEmpty
                : refs.isNotEmpty && want.containsAll(refs);
            if (!right) missed.add('$subject: $question -> $refs');
          }
        }
        // The count per language is the output of this test.
        // ignore: avoid_print
        print('$tag: ${count - missed.length} of $count');
        expect(missed, isEmpty);
      });

      test('a question about money brings what was paid, never what was '
          'trained, drunk or taken: $tag', () async {
        final own = asked[locale.languageCode]! as Map<String, Object?>;
        final things = {
          for (final MapEntry(:key, :value)
              in (own['paid']! as Map<String, Object?>).entries)
            key: (value! as List).cast<String>(),
        };
        final hours = things.remove('time')!;
        expect(things.keys, [
          'gym',
          'water',
          'coffee',
          'medicine',
          'shoes',
          'food',
        ]);
        final labels = searchLabelsOf(() => tag);
        final used = [
          for (final MapEntry(:key, :value) in things.entries)
            _Records.used('used:$key', value.first),
        ];
        final paid = SearchIndex(
          _Records([
            ...used,
            for (final MapEntry(:key, :value) in things.entries)
              _Records.bought(key, value.first),
          ]),
          labels: labels,
        );
        // The same without any of the payments.
        final unpaid = SearchIndex(_Records(used), labels: labels);
        addTearDown(paid.dispose);
        addTearDown(unpaid.dispose);
        final wrong = <String>[];
        for (final MapEntry(:key, :value) in things.entries) {
          for (final question in value.skip(1)) {
            final refs = await _ask(paid, question, tag);
            if (refs.length != 1 || refs.single != 'paid:$key') {
              wrong.add('$key: $question -> $refs');
            }
            final none = await _ask(unpaid, question, tag);
            if (none.isNotEmpty) wrong.add('$key, unpaid: $question -> $none');
          }
        }
        // Not for a sum: the payment first, then the thing; no training that
        // is not called so.
        for (final MapEntry(:key, :value)
            in (own['bought']! as Map<String, Object?>).entries) {
          final [name, ...questions] = (value! as List).cast<String>();
          expect(name, things[key]!.first);
          for (final question in questions) {
            final own = {'used:$key', ...?_answers[key]};
            final refs = await _ask(paid, question, tag);
            if (refs.firstOrNull != 'paid:$key' ||
                !own.containsAll(refs.skip(1)) ||
                !refs.contains('used:$key')) {
              wrong.add('$key bought: $question -> $refs');
            }
            final none = await _ask(unpaid, question, tag);
            if (none.isEmpty || !own.containsAll(none)) {
              wrong.add('$key bought, unpaid: $question -> $none');
            }
          }
        }
        // Hours are spent too: they ask for the trainings.
        final trained = SearchIndex(const _Records(), labels: labels);
        addTearDown(trained.dispose);
        for (final question in hours) {
          final refs = await _ask(trained, question, tag);
          if (refs.isEmpty || !_answers['training']!.containsAll(refs)) {
            wrong.add('time: $question -> $refs');
          }
        }
        // A word that can mean an amount decides nothing: the measurement
        // comes, and before any payment for a thing of its name.
        for (final MapEntry(:key, :value)
            in (own['amount']! as Map<String, Object?>).entries) {
          for (final question in (value! as List).cast<String>()) {
            final refs = await _ask(paid, question, tag);
            final first = {...used.map((r) => r.id), ..._answers[key]!};
            if (refs.isEmpty ||
                refs.intersection(_answers[key]!).isEmpty ||
                !first.contains(refs.first)) {
              wrong.add('amount of $key: $question -> $refs');
            }
          }
        }
        for (final MapEntry(:key, :value)
            in (own['price or amount']! as Map<String, Object?>).entries) {
          for (final question in (value! as List).cast<String>()) {
            final refs = await _ask(paid, question, tag);
            if (!refs.contains('paid:$key')) {
              wrong.add('price or amount of $key: $question -> $refs');
            }
          }
        }
        expect(wrong, isEmpty);
      });

      test('what was given, used or handed in is found, also where the verb '
          'can mean money: $tag', () async {
        final own = asked[locale.languageCode]! as Map<String, Object?>;
        final things = {
          for (final MapEntry(:key, :value)
              in (own['given']! as Map<String, Object?>).entries)
            key: (value! as List).cast<String>(),
        };
        final labels = searchLabelsOf(() => tag);
        final wrong = <String>[];
        for (final MapEntry(:key, :value) in things.entries) {
          final used = _Records.used('used:$key', value.first);
          final bought = _Records.bought(key, value.first);
          for (final (records, want) in [
            ([used], ['used:$key']),
            ([used, bought], ['used:$key', 'paid:$key']),
          ]) {
            final index = SearchIndex(_Records(records), labels: labels);
            for (final question in value.skip(1)) {
              final refs = await _ask(index, question, tag);
              // The day of a question can leave out the payment.
              if (refs.firstOrNull != want.first ||
                  !want.toSet().containsAll(refs)) {
                wrong.add('$key: $question -> $refs');
              }
            }
            index.dispose();
          }
        }
        expect(wrong, isEmpty);
      });
    }

    test('an item of the medicine stock answers after the payments, and not '
        'where a sum is asked; '
        'other words for money and hours', () async {
      expect(kBoughtRefPrefix, kStockRefPrefix);
      final item = _Records.used('stock:Magnesium', 'Magnesium');
      final labels = searchLabelsOf(() => 'en');
      const when = 'when did I buy magnesium';
      const howMuch = 'how much did I pay for magnesium';
      final bought = _Records.bought('magnesium', 'Magnesium');
      for (final (records, question, want) in [
        ([item], when, ['stock:Magnesium']),
        ([item, bought], when, ['paid:magnesium', 'stock:Magnesium']),
        ([item], howMuch, ['stock:Magnesium']),
        ([item, bought], howMuch, ['paid:magnesium']),
      ]) {
        final index = SearchIndex(_Records(records), labels: labels);
        expect((await _ask(index, question, 'en')).toList(), want);
        index.dispose();
      }
      // "şu" (that) is no water where it is typed with its own letters.
      final that = SearchIndex(
        _Records([_Records.bought('ilac', 'İlaç')]),
        labels: searchLabelsOf(() => 'tr'),
      );
      expect(await _ask(that, 'şu ilaca ne kadar ödedim', 'tr'), {'paid:ilac'});
      expect(await _ask(that, 'su ne kadar içtim', 'tr'), _answers['water']);
      that.dispose();
      for (final (tag, text, money) in [
        ('en', 'how long did I spend at the gym', false),
        ('en', 'how much did I pay for an hour at the gym', true),
        ('tr', 'kaç kilo verdim', false),
        ('tr', 'sporda kaç kalori harcadım', false),
        ('tr', 'haftada kaç gün spora giderim', false),
        ('fr', "combien de calories j'ai dépensées au sport", false),
        ('id', 'berapa gelas air yang saya habiskan', false),
        ('zh', '我花了多少时间睡觉', false),
        ('en', 'how much water did I drink', false),
        ('en', 'time spent at the gym', false),
        ('en', 'how much is the weight I lost', false),
      ]) {
        expect(
          moneyAsked(text, _of(tag)) == MoneyAsked.yes,
          money,
          reason: '$tag $text',
        );
      }
    });

    test('a verb of consuming names no thing where another one is named, and '
        'a way to ask a price finds the payment (L2-239)', () async {
      // Per language: a medicine and a gym as recorded, questions of water,
      // of the medicine, and of the price of the gym.
      const asked =
          <String, (String, String, List<String>, List<String>, List<String>)>{
            'tr': (
              'İlaç',
              'Spor salonu',
              ['kaç litre su tükettim'],
              [
                'ilacı ne zaman içtim',
                'ilacı ne zaman yuttum',
                'ilaç tükettim mi',
              ],
              ['spor salonu bana kaça patladı'],
            ),
            'en': (
              'Medicine',
              'Gym',
              ['how many litres of water did i consume'],
              [
                'when did i swallow the medicine',
                'did i eat the medicine',
                'when did i consume medicine',
              ],
              ['how much did the gym set me back'],
            ),
            'de': (
              'Medizin',
              'Fitnessstudio',
              ['wie viel Wasser habe ich konsumiert'],
              ['wann habe ich die Medizin eingenommen'],
              ['wie viel habe ich für das Fitnessstudio hingelegt'],
            ),
            'es': (
              'Medicina',
              'Gimnasio',
              ['cuántos litros de agua consumí'],
              ['cuándo consumí la medicina', 'cuándo tragué la medicina'],
              ['cuánto me salió el gimnasio'],
            ),
            'fr': (
              'Médicament',
              'Salle',
              ["combien de litres d'eau ai-je consommé"],
              ['quand ai-je avalé le médicament'],
              ["combien la salle m'est revenue"],
            ),
            'it': (
              'Medicina',
              'Palestra',
              ['quanti litri di acqua ho consumato'],
              ['quando ho assunto la medicina'],
              ['quanto mi è venuta la palestra'],
            ),
            'pt': (
              'Remédio',
              'Academia',
              ['quantos litros de água consumi'],
              ['quando engoli o remédio'],
              ['quanto saiu a academia'],
            ),
            'pl': (
              'Lek',
              'Siłownia',
              ['ile litrów wody spożyłem'],
              ['kiedy brałam lek'],
              ['ile wyszła siłownia'],
            ),
            'id': (
              'Obat',
              'Gym',
              ['berapa liter air yang saya konsumsi'],
              ['kapan saya minum obat'],
              ['gym kena berapa'],
            ),
            'ar': (
              'الدواء',
              'النادي',
              ['كم لتر ماء استهلكت'],
              ['متى شربت الدواء', 'متى تناولت الدواء'],
              ['كم كلفني النادي'],
            ),
            'hi': (
              'दवा',
              'जिम',
              ['कितने लीटर पानी का सेवन किया'],
              ['दवा कब खाई'],
              ['जिम कितने का पड़ा'],
            ),
            'ko': (
              '감기약',
              '헬스장',
              ['물 몇 리터 섭취했어'],
              ['감기약 언제 먹었어', '감기약 언제 복용했어'],
              ['헬스장에 얼마 들었어'],
            ),
            'ja': (
              '薬',
              'ジム',
              ['水を何リットル摂取した'],
              ['薬をいつ飲んだ', '薬をいつ食べた', '薬を服用したのはいつ'],
              ['ジムにいくらかかった', 'ジムにいくらかかりましたか'],
            ),
            'zh': (
              '药',
              '健身房',
              ['我摄入了多少水'],
              ['什么时候吃的药', '什么时候喝的药', '什么时候服药'],
              ['健身房花了多少'],
            ),
          };
      final wrong = <String>[];
      for (final locale in AppLocale.supported) {
        final tag = locale.toLanguageTag();
        final (medicine, gym, water, taken, price) =
            asked[locale.languageCode]!;
        final index = SearchIndex(
          _Records([
            _Records.used('used:medicine', medicine),
            _Records.bought('medicine', medicine),
            _Records.bought('gym', gym),
          ]),
          labels: searchLabelsOf(() => tag),
        );
        for (final (questions, want) in [
          (water, _answers['water']!),
          (taken, {'used:medicine', 'paid:medicine'}),
          (price, {'paid:gym'}),
        ]) {
          for (final question in questions) {
            final refs = await _ask(index, question, tag);
            if (refs.length != want.length || !refs.containsAll(want)) {
              wrong.add('$tag: $question -> $refs');
            }
          }
        }
        index.dispose();
      }
      expect(wrong, isEmpty);
    });

    test('words that can also ask a price take no answer away: hours, water '
        'and sleep beside them are found (L2-239)', () async {
      const asked = <(String, String, List<String>)>[
        (
          'ja',
          'training',
          ['運動に時間はいくらかかった', '運動の時間はいくらかかりましたか', 'ジムに時間はいくらかかる'],
        ),
        ('ja', 'sleep', ['睡眠時間はいくらかかった', '寝るのに時間はいくらかかった']),
        ('fr', 'water', ["combien d'eau ai-je bu quand je suis revenu"]),
        (
          'fr',
          'sleep',
          ['combien de temps de sommeil dormi depuis que je suis revenu'],
        ),
        (
          'it',
          'water',
          [
            'quanto acqua ho bevuto quando sono venuto',
            'quanto ho bevuto di acqua quando è venuto',
          ],
        ),
        ('es', 'water', ['cuánto bebí de agua cuando salió']),
        ('es', 'sleep', ['cuánto sueño dormí cuando salió']),
        ('pt', 'water', ['quanto bebi de água quando saiu']),
        ('pt', 'sleep', ['quanto tempo dormi de sono quando ela saiu']),
        ('de', 'water', ['wie viel Wasser getrunken und hingelegt']),
        ('id', 'water', ['berapa air saya minum kena']),
        ('pl', 'water', ['ile wyszło wody wypiłem']),
        ('hi', 'water', ['कितना पड़ा पानी पिया']),
        ('ko', 'water', ['물에 얼마 들었어 마셨어']),
        ('tr', 'water', ['ne kadar su içtim patladı']),
      ];
      final wrong = <String>[];
      for (final (tag, subject, questions) in asked) {
        final labels = searchLabelsOf(() => tag);
        // Also beside a payment of the name of what was measured.
        for (final records in [
          const _Records(),
          _Records([
            _Records.bought('water', 'Water'),
            _Records.bought('gym', 'Gym'),
          ]),
        ]) {
          final index = SearchIndex(records, labels: labels);
          for (final question in questions) {
            final refs = await _ask(index, question, tag);
            if (refs.isEmpty || !_answers[subject]!.containsAll(refs)) {
              wrong.add('$tag: $question -> $refs');
            }
          }
          index.dispose();
        }
      }
      expect(wrong, isEmpty);
    });

    test('the thing before or behind the verb, the yes and no form, and each '
        'ending of the asking word (L2-239)', () async {
      // Per language: the names of a medicine and of a gym as recorded,
      // whether the medicine was taken, and what the gym cost.
      const things = {
        'tr': ('İlaç', 'Spor salonu'),
        'en': ('Medicine', 'Gym'),
        'de': ('Medizin', 'Fitnessstudio'),
        'es': ('Medicina', 'Gimnasio'),
        'fr': ('Médicament', 'Salle'),
        'it': ('Medicina', 'Palestra'),
        'pt': ('Remédio', 'Academia'),
        'pl': ('Lek', 'Siłownia'),
        'id': ('Obat', 'Gym'),
        'ar': ('الدواء', 'النادي'),
        'hi': ('दवा', 'जिम'),
        'ko': ('감기약', '헬스장'),
        'ja': ('薬', 'ジム'),
        'zh': ('药', '健身房'),
      };
      const asked = {
        'tr': (
          [
            'ilaç içtim mi',
            'ilacı içtim mi bugün',
            'ilaç içildi mi',
            'ilacı içmiş miydim',
            'ilacımı içtim mi',
            'ilaç içmiş mi',
            'ilaç alındı mı',
            'ilacı yuttum mu',
            'ilaç kullandım mı',
            'ilacı içmeyi ne zaman',
            'ilaç ne zaman içilmiş',
            'ilaç yuttun mu',
          ],
          [
            'spor salonu ne kadara patladı',
            'spor salonu kaça patladı',
            'spor salonu kaç paraya patladı',
            'spor salonu kaç liraya patladı',
            'spor salonu ne kadar patladı',
            'spor salonu ne kadara mal oldu',
            'spor salonu kaça mal oldu',
            'spor salonu kaça geldi',
            'spor salonu ne kadara geldi',
            'spor salonu kaça patlamış',
            'spor salonu bana kaçtan patladı',
          ],
        ),
        'en': (
          [
            'did i take the medicine',
            'have i taken my medicine',
            'medicine taken?',
            'was the medicine swallowed',
            'the medicine i drank',
            'have i eaten the medicine',
            'did i have the medicine',
            'medicine consumed today',
          ],
          [
            'how much did the gym set me back',
            'how much has the gym set me back',
            'how much does the gym set me back',
            'how much is the gym setting me back',
            'what did the gym run me',
          ],
        ),
        'de': (
          [
            'habe ich die Medizin genommen',
            'Medizin genommen?',
            'habe ich die Medizin schon eingenommen',
            'wurde die Medizin eingenommen',
            'nahm ich die Medizin ein',
            'habe ich die Medizin geschluckt',
            'die Medizin getrunken?',
            'nehme ich die Medizin ein',
          ],
          [
            'wie viel habe ich für das Fitnessstudio hingeblättert',
            'wieviel habe ich für das Fitnessstudio berappt',
            'wie viel musste ich für das Fitnessstudio hinlegen',
            'wie viel musste ich fürs Fitnessstudio blechen',
            'wie teuer war das Fitnessstudio',
            'wie viel hat mich das Fitnessstudio gekostet',
          ],
        ),
        'es': (
          [
            '¿me tomé la medicina?',
            '¿me he tomado la medicina?',
            '¿ya tomé la medicina?',
            'la medicina tomada',
            '¿he ingerido la medicina?',
            '¿tragué la medicina?',
            '¿me he bebido la medicina?',
            '¿comí la medicina?',
            '¿me tomaste la medicina?',
          ],
          [
            'cuánto me salió el gimnasio',
            'cuánto me ha salido el gimnasio',
            'cuánto me sale el gimnasio',
            'en cuánto me salió el gimnasio',
            'por cuánto me salió el gimnasio',
          ],
        ),
        'fr': (
          [
            'ai-je pris le médicament',
            'est-ce que j’ai pris le médicament',
            'le médicament a-t-il été pris',
            'ai-je avalé le médicament',
            'est-ce que j’ai bu le médicament',
            'j’ai mangé le médicament ?',
            'ai-je ingéré le médicament',
          ],
          [
            'combien la salle m’est revenue',
            'à combien m’est revenue la salle',
            'combien me revient la salle',
            'combien la salle m’a-t-elle coûté',
          ],
        ),
        'it': (
          [
            'ho preso la medicina',
            'l’ho presa la medicina?',
            'ho già assunto la medicina',
            'la medicina è stata assunta',
            'ho ingerito la medicina',
            'ho bevuto la medicina',
            'ho ingoiato la medicina',
          ],
          [
            'quanto mi è venuta la palestra',
            'quanto mi viene la palestra',
            'a quanto mi è venuta la palestra',
            'quanto è venuta la palestra',
          ],
        ),
        'pt': (
          [
            'tomei o remédio?',
            'já tomei o remédio',
            'o remédio foi tomado',
            'engoli o remédio?',
            'ingeri o remédio?',
            'bebi o remédio?',
            'você tomou o remédio',
          ],
          [
            'quanto saiu a academia',
            'quanto ficou a academia',
            'em quanto ficou a academia',
            'por quanto saiu a academia',
            'quanto me saiu a academia',
          ],
        ),
        'pl': (
          [
            'czy wziąłem lek',
            'czy lek wzięty',
            'czy brałem lek',
            'czy zażyłem lek',
            'czy zażyłam już lek',
            'czy połknąłem lek',
            'czy wypiłem lek',
            'lek zażyty?',
            'czy lek był brany',
            'czy przyjąłem lek',
          ],
          [
            'ile wyszła siłownia',
            'ile mnie wyniosła siłownia',
            'na ile wyszła siłownia',
            'ile wyniosła siłownia',
          ],
        ),
        'id': (
          [
            'sudah minum obat belum',
            'obat sudah diminum',
            'apakah saya sudah makan obat',
            'udah minum obat',
            'sudahkah saya minum obat',
            'obatnya sudah saya telan',
            'obat sudah dikonsumsi belum',
          ],
          [
            'gym kena berapa',
            'kena berapa gym',
            'gym habis berapa',
            'gym habisnya berapa',
          ],
        ),
        'ar': (
          [
            'هل أخذت الدواء',
            'هل شربت الدواء',
            'هل تناولت الدواء',
            'الدواء هل تناولته',
            'الدواء شربته',
            'هل أكلت الدواء',
            'هل بلعت الدواء',
            'هل تم تناول الدواء',
            'هل استهلكت الدواء',
          ],
          [
            'كم طلع النادي',
            'بكم طلع النادي',
            'كم كلفني النادي',
            'بكم طلع علي النادي',
          ],
        ),
        'hi': (
          [
            'क्या मैंने दवा ली',
            'दवा खा ली',
            'दवा खा ली क्या',
            'क्या दवा खाई',
            'दवा पी ली',
            'दवा खा लिया',
            'दवा खाई थी क्या',
            'दवा निगली क्या',
          ],
          [
            'जिम कितने का पड़ा',
            'जिम कितने में पड़ा',
            'जिम कितना पड़ा',
            'जिम कितनी की पड़ी',
          ],
        ),
        'ko': (
          [
            '감기약 먹었나',
            '감기약 먹었니',
            '감기약 먹었어?',
            '감기약 먹었나요',
            '감기약 복용했나',
            '감기약 드셨어',
            '감기약 먹은 적 있어',
            '감기약 마셨지',
            '감기약 먹었던가',
          ],
          [
            '헬스장에 얼마 들었어',
            '헬스장 얼마 들었어',
            '헬스장에 얼마 들었지',
            '헬스장에 얼마 나갔어',
            '헬스장에 얼마나 들었어',
            '헬스장 얼마 나갔지',
          ],
        ),
        'ja': (
          [
            '薬を飲んだ？',
            '薬飲んだ',
            '薬は飲んだか',
            '薬飲んだっけ',
            '薬を飲みましたか',
            '薬は飲んでいた',
            '薬食べた',
            '薬服用した',
            '薬を服用しましたか',
            '飲んだ薬',
            '薬を摂取したか',
            '薬もう飲んだ',
          ],
          [
            'ジムにいくらかかった',
            'ジムにいくらかかってる',
            'ジムはいくらかかりましたか',
            'ジムにいくらぐらいかかるの',
            'ジムはいくらかかったっけ',
            'ジムいくらかかった',
          ],
        ),
        'zh': (
          [
            '药吃了吗',
            '药吃了没有',
            '今天药吃了没',
            '药喝了吗',
            '药服了吗',
            '什么时候吃过药',
            '我吃过药了吗',
            '今天吃过药吗',
            '有没有吃药',
            '吃药了没',
            '药吃过了吗',
            '吃了药没有',
            '药服用了吗',
            '药吃没吃',
            '今天的药吃了吗',
            '药已经吃了吗',
            '吃没吃药',
            '药有没有吃',
            '我是不是吃药了',
            '药喝过没',
          ],
          ['健身房花了多少', '健身房多少钱', '健身房花了多少钱', '健身房一共花费多少'],
        ),
      };
      final wrong = <String>[];
      for (final locale in AppLocale.supported) {
        final tag = locale.toLanguageTag();
        final (medicine, gym) = things[locale.languageCode]!;
        final (taken, price) = asked[locale.languageCode]!;
        final index = SearchIndex(
          _Records([
            _Records.used('used:medicine', medicine),
            _Records.bought('medicine', medicine),
            _Records.bought('gym', gym),
          ]),
          labels: searchLabelsOf(() => tag),
        );
        for (final question in taken) {
          final refs = await _ask(index, question, tag);
          if (!refs.contains('used:medicine') ||
              !const {'used:medicine', 'paid:medicine'}.containsAll(refs)) {
            wrong.add('$tag: $question -> $refs');
          }
        }
        for (final question in price) {
          final refs = await _ask(index, question, tag);
          // In Arabic the verb is also a word that counts a measure.
          if (!refs.contains('paid:gym') || tag != 'ar' && refs.length != 1) {
            wrong.add('$tag: $question -> $refs');
          }
        }
        index.dispose();
      }
      expect(wrong, isEmpty);
    });

    test('a question that found its records gets no other beside them: a verb '
        'of consuming may be a part of a name (L2-239)', () async {
      // Per language: what a question names, a neighbour that shares its
      // other word, and questions of the first.
      const asked = <(String, String, String, List<String>)>[
        (
          'en',
          'Energy drink',
          'Energy bill',
          [
            'did i drink the energy drink',
            'when did i drink an energy drink',
            'how much did i pay for the energy drink',
            'when did i buy an energy drink',
          ],
        ),
        (
          'en',
          'Soft drinks',
          'Soft toys',
          ['how much did i spend on soft drinks'],
        ),
        ('id', 'Tempat minum', 'Tempat tidur', ['berapa harga tempat minum']),
        ('id', 'Meja makan', 'Meja kerja', ['berapa harga meja makan']),
        (
          'es',
          'Bebida energética',
          'Factura energética',
          ['cuánto costó la bebida energética'],
        ),
        (
          'pt',
          'Mesa de comer',
          'Mesa de centro',
          ['quanto custou a mesa de comer'],
        ),
        (
          'it',
          'Tavolo da mangiare',
          'Tavolo da lavoro',
          ['quanto è costato il tavolo da mangiare'],
        ),
        ('ja', '断食', '断捨離', ['断食はいつした']),
        ('zh', '吃鸡', '鸡肉', ['吃鸡花了多少钱']),
      ];
      final wrong = <String>[];
      for (final (tag, name, neighbour, questions) in asked) {
        final index = SearchIndex(
          _Records([
            _Records.used('used:name', name),
            _Records.bought('name', name),
            _Records.used('used:neighbour', neighbour),
            _Records.bought('neighbour', neighbour),
          ]),
          labels: searchLabelsOf(() => tag),
        );
        for (final question in questions) {
          final refs = await _ask(index, question, tag);
          if (refs.isEmpty ||
              !const {'used:name', 'paid:name'}.containsAll(refs)) {
            wrong.add('$tag: $question -> $refs');
          }
        }
        index.dispose();
      }
      expect(wrong, isEmpty);
    });

    test('with a verb of spending: whether a sum is asked, and what says that '
        'the money went to it', () {
      const spent = MoneyAsked.spent, howMuch = MoneyAsked.howMuchSpent;
      const paid = MoneyAsked.paid;
      for (final (tag, text, money, on) in [
        ('en', 'how much did I spend on coffee', howMuch, ['coffee']),
        ('en', 'how much did I pay for coffee', MoneyAsked.yes, ['coffee']),
        ('en', 'when did I pay for coffee', paid, ['coffee']),
        ('en', 'how much coffee did I pay for', paid, <String>[]),
        ('en', 'how much coffee did I buy', paid, <String>[]),
        ('en', 'how many dollars for coffee', MoneyAsked.yes, ['coffee']),
        ('en', 'how many times did I pay for coffee', paid, ['coffee']),
        ('es', 'cuántas veces pagué el café', paid, <String>[]),
        ('de', 'wie viel Kaffee habe ich gekauft', paid, <String>[]),
        ('tr', 'ne kadar çay satın aldım', paid, <String>[]),
        ('tr', 'kahveyi kaça satın aldım', MoneyAsked.yes, <String>[]),
        ('ko', '커피를 얼마에 샀어', MoneyAsked.yes, ['얼마에']),
        ('zh', '买了多少咖啡', paid, <String>[]),
        ('en', 'how much did I spend a week on coffee', howMuch, ['coffee']),
        ('en', 'when was my last expense for coffee', paid, ['coffee']),
        ('en', 'my expenses for coffee', MoneyAsked.yes, ['coffee']),
        ('ja', 'コーヒーの出費はいつも', MoneyAsked.yes, <String>[]),
        ('en', 'when did I last spend on coffee', spent, ['coffee']),
        ('de', 'was habe ich für Kaffee ausgegeben', howMuch, ['kaffee']),
        ('es', 'cuánta medicina gasté en casa', howMuch, ['casa']),
        ('es', 'gasté la medicina', spent, <String>[]),
        ('it', "quanto ho speso all'ospedale", howMuch, ['ospedale']),
        ('pl', 'ile razy wydałem na leki', spent, ['leki']),
        ('pl', 'gdzie wydałem leki', spent, <String>[]),
        ('id', 'berapa kali obat habis', spent, <String>[]),
        ('ar', 'كم صرفت على الدواء', howMuch, ['الدواء']),
        ('ar', 'كم مرة صرفت الدواء', spent, <String>[]),
        ('hi', 'दवा पर कितना खर्च किया', howMuch, ['दवा']),
        ('hi', 'अस्पताल में दवा कितनी खर्च की', howMuch, ['अस्पताल']),
        ('tr', 'su için ne kadar harcadım', howMuch, ['su']),
        ('tr', 'kahveye ne kadar harcadım', howMuch, ['kahveye']),
        ('tr', 'ilacı ne zaman verdim', spent, <String>[]),
        ('ko', '소변 검사 병원에 얼마 냈어', howMuch, ['병원에']),
        ('ko', '인슐린 얼마나 자주 썼어', spent, <String>[]),
        ('ja', '目薬を目にいくら使った', howMuch, ['目']),
        ('ja', 'コーヒーに使った', spent, ['コーヒー']),
        ('zh', '咖啡花了多少', howMuch, ['咖啡']),
        ('zh', '今天花了多少水', howMuch, <String>[]),
        ('zh', '眼睛花了', spent, <String>[]),
      ]) {
        final asked = takeDays(SearchWords(text: text), _of(tag), now: _now);
        expect(moneyAsked(asked.text, _of(tag)), money, reason: '$tag $text');
        expect(
          [
            for (final (:word, ending: _) in spentOn(asked.text, _of(tag)))
              word,
          ],
          [for (final word in on) plainLetters(word)],
          reason: '$tag $text',
        );
      }
      // The value of the blood sugar is no price, "I receive" no receipt.
      expect(moneyAsked('혈당 값이 얼마였어', _of('ko')), MoneyAsked.maybe);
      expect(moneyAsked('커피 값 언제 냈어', _of('ko')), paid);
      expect(
        moneyAsked('cuándo recibo la medicina', _of('es')),
        MoneyAsked.maybe,
      );
      expect(moneyAsked('recibo del gimnasio', _of('es')), paid);
      // "Kahveye giderim": my expense where a sum is asked, else "I go".
      expect(moneyAsked('kahveye aylık giderim', _of('tr')), MoneyAsked.yes);
      expect(moneyAsked('spora giderim', _of('tr')), spent);
    });
  });
}
