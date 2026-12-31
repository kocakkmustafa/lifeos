// L2-105: does a question about what a person did ("how many steps did I
// walk yesterday") find the record that answers it, and only that one, in
// every language of the app? The same verb about another thing ("when did I
// walk the dog") must still find that thing alone.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/search_language_provider.dart';
import 'package:lifeos/core/search/record_search.dart';
import 'package:lifeos/core/search/search_deeds.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/data/database/app_database.dart';

const _owner = 'acct:a';

/// A Wednesday: "yesterday" is the 29th, "Sunday" the 27th.
final _now = DateTime(2026, 12, 30, 12);

class _Records implements SearchRecordSource {
  const _Records(
    this.titles, {
    this.named,
    this.paid,
    this.meal,
    this.namedKind = 'measurement',
    this.day = '2026-12-10',
    this.measured = true,
  });

  /// The titles of the records without a metric; those without one here are
  /// not recorded.
  final Map<String, String> titles;

  /// The title of one more record, `named`.
  final String? named;

  /// Whether steps, calories and study time are recorded.
  final bool measured;

  /// The name of one meal of the meal list.
  final String? meal;

  /// The kind and the day of the record `named`.
  final String namedKind;
  final String day;

  /// What one payment went to.
  final String? paid;

  @override
  Future<String> stampOf(String owner) async => 'same';

  @override
  Future<List<RecordRow>> recordsOf(String owner) async => [
    // What was measured is known without words of its own.
    if (measured) ...[
      _row('steps', '2026-12-29', {
        'metric': 'steps',
        'unit': 'steps',
        'value': 9200,
      }),
      _row('eat', '2026-12-29', {
        'metric': 'calories',
        'unit': 'kcal',
        'value': 420,
      }),
      _row('study', '2026-12-29', {
        'metric': 'study',
        'unit': 'min',
        'value': 45,
      }),
    ],
    // A run of the cardio list; a book and a meditation as logged values.
    if (titles['run'] != null)
      _row('box:cardio:run', '2026-12-26', {'title': titles['run']}),
    for (final (id, day) in const [
      ('read', '2026-12-27'),
      ('meditate', '2026-12-29'),
    ])
      if (titles[id] != null) _row(id, day, {'title': titles[id]}),
    for (final (id, day) in const [
      ('pressure', '2026-12-14'),
      ('dog', '2026-12-28'),
      ('contract', '2026-12-21'),
      ('dishwasher', '2026-12-22'),
    ])
      if (titles[id] != null)
        _row(id, day, {'title': titles[id]}, kind: 'event'),
    if (named != null) _row('named', day, {'title': named}, kind: namedKind),
    if (meal != null) _row('box:nutrition:meal', '2026-12-29', {'title': meal}),
    if (paid != null)
      _row('paid', '2026-12-10', {
        'amountMinor': 900,
        'currency': 'USD',
        'direction': 'out',
        'category': paid,
      }, kind: 'movement'),
  ];

  static RecordRow _row(
    String id,
    String day,
    Map<String, Object?> payload, {
    String kind = 'measurement',
  }) => RecordRow(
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

/// The refs [question] brings from [records].
Future<List<String>> _ask(
  SearchRecordSource records,
  String question,
  String tag, {
  bool labelled = true,
}) async {
  final index = SearchIndex(
    records,
    labels: labelled ? searchLabelsOf(() => tag) : null,
  );
  final hits = await searchRecords(
    index,
    raw: question,
    now: _now,
    owner: _owner,
    enabledMask: SearchSensitive.all,
    language: tag,
  );
  index.dispose();
  return [for (final hit in hits) hit.ref];
}

/// The closed list of [kDeeds] speaks only where nothing else answered, and
/// only of what it names.
void _guards() {
  test('a record called by the verb keeps the answer to itself', () async {
    final wrong = <String>[];
    for (final MapEntry(key: tag, value: deeds) in kDeeds.entries) {
      for (final deed in deeds) {
        for (final verb in deed.verbs) {
          // The stored id of a metric is a word of its records.
          if (deed.metrics.contains(verb)) continue;
          // Without the app's words for a metric ("Steps"), which find its
          // records too.
          final got = await _ask(
            _Records(const {}, named: verb),
            verb,
            tag,
            labelled: false,
          );
          if (got.length != 1 || got.single != 'named') {
            wrong.add('$tag $verb: $got');
          }
        }
      }
    }
    expect(wrong, isEmpty);
  });

  test('a thing that is not recorded stays without an answer', () async {
    final set =
        (jsonDecode(
                File(
                  'test/core/search/activity_questions.json',
                ).readAsStringSync(),
              )
              as Map<String, Object?>)
          ..remove('about');
    final got = <String, List<String>>{};
    for (final MapEntry(key: tag, :value) in set.entries) {
      final other = (value! as Map<String, Object?>)['other']!;
      for (final question in (other as Map<String, Object?>).values) {
        final refs = await _ask(const _Records({}), question! as String, tag);
        if (refs.isNotEmpty) got['$tag $question'] = refs;
      }
    }
    expect(got, isEmpty);
  });

  // Records that only share letters with a word of the question, or use it
  // with another meaning, each alone.
  test('a word that only looks like the deed is no answer', () async {
    final got = <String, List<String>>{};
    for (final (tag, question, title) in [
      ('pl', 'kiedy biegałem', 'biegunka'),
      ('de', 'wann bin ich zuletzt gelaufen', 'Laufwerk ersetzt'),
      ('de', 'wann bin ich zuletzt gelaufen', 'Laufzeit des Vertrags'),
      ('tr', 'en son ne zaman koştum', 'koşullar kabul edildi'),
      ('tr', 'dün ne yedim', 'yemek masası'),
      ('tr', 'dün ne yedim', 'yemek tarifi yazdım'),
      ('tr', 'dün ne yedim', 'köpek yemeği aldım'),
      ('en', 'what did I eat yesterday', 'lunchbox bought'),
      ('fr', 'quand ai-je couru', 'coursier passé'),
      ('ko', '어제 뭐 먹었어', '저녁 산책'),
      ('ko', '어제 뭐 먹었어', '아침 회의'),
      ('pt', 'o que comi ontem', 'comprei café'),
      ('es', 'cuándo corrí por última vez', 'carrera universitaria'),
      ('tr', 'kuru yemiş aldım mı', 'kuru temizleme'),
      ('tr', 'kuru yemiş ne zaman aldım', 'kuru temizleme'),
      ('tr', 'çorbayı yemiş miydim', 'çorba tarifi yazdım'),
    ]) {
      for (final kind in ['event', 'intent', 'measurement']) {
        // A logged value under the whole word itself is that thing.
        if (kind == 'measurement' && title.startsWith('çorba')) continue;
        final refs = await _ask(
          _Records(
            const {},
            named: title,
            namedKind: kind,
            day: '2026-12-29',
            measured: false,
          ),
          question,
          tag,
        );
        if (refs.isNotEmpty) got['$tag $question <$kind $title>'] = refs;
      }
    }
    expect(got, isEmpty);
  });

  // Every verb of walking means other things too: only "how many steps" asks
  // for them.
  test('a question that only sounds like steps is no answer', () async {
    final set =
        jsonDecode(
              File(
                'test/core/search/walking_look_alikes.json',
              ).readAsStringSync(),
            )
            as Map<String, Object?>;
    final got = <String, List<String>>{};
    for (final MapEntry(key: tag, value: questions) in set.entries) {
      for (final question in (questions! as List).cast<String>()) {
        // Steps, meals and study time are recorded; nothing is named.
        final refs = await _ask(
          const _Records({}),
          question,
          tag,
          labelled: false,
        );
        if (refs.contains('steps')) got['$tag $question'] = refs;
      }
    }
    expect(got, isEmpty);
  });

  test('a meal of the meal list is what was eaten', () async {
    expect(
      await _ask(
        const _Records({}, meal: 'mercimek çorbası', measured: false),
        'dün ne yedim',
        'tr',
      ),
      ['box:nutrition:meal'],
    );
  });

  test('money paid for a thing is not the deed', () async {
    for (final (tag, question, name) in [
      ('en', 'how many minutes did I meditate', 'meditation'),
      ('tr', 'kaç dakika meditasyon yaptım', 'meditasyon'),
      ('es', 'cuántos minutos medité', 'meditación'),
    ]) {
      expect(
        await _ask(_Records(const {}, paid: name), question, tag),
        isEmpty,
        reason: question,
      );
    }
  });

  test('a form of eating the other lists lack finds the thing', () async {
    for (final question in [
      'çorbayı yemiş miydim',
      'ben çorbayı yemiş miydim',
      'çorbayı ne zaman yemişim',
    ]) {
      expect(await _ask(const _Records({}, named: 'çorba'), question, 'tr'), [
        'named',
      ], reason: question);
    }
    expect(
      await _ask(const _Records({}), 'çorbayı yemiş miydim', 'tr'),
      isEmpty,
    );
  });
}

/// The questions left without an answer on purpose: no sure way to give only
/// the right record (see [kDeeds]).
const Map<String, Set<String>> _silent = {
  'tr': {'pressure'},
  'de': {'run'},
  'ar': {'pressure'},
  'ja': {'run', 'read'},
  'zh': {'meditate', 'read'},
};

void main() {
  _guards();

  final set =
      (jsonDecode(
              File(
                'test/core/search/activity_questions.json',
              ).readAsStringSync(),
            )
            as Map<String, Object?>)
        ..remove('about');

  for (final MapEntry(key: tag, :value) in set.entries) {
    final language = value! as Map<String, Object?>;
    Map<String, String> part(String name) =>
        (language[name]! as Map<String, Object?>).cast<String, String>();

    for (final name in ['ask', 'other']) {
      test('$tag: $name', () async {
        final index = SearchIndex(
          _Records(part('titles')),
          labels: searchLabelsOf(() => tag),
        );
        addTearDown(index.dispose);
        final got = <String, List<String>>{};
        for (final MapEntry(:key, value: question) in part(name).entries) {
          final wanted = key == 'run' ? 'box:cardio:run' : key;
          final hits = await searchRecords(
            index,
            raw: question,
            now: _now,
            owner: _owner,
            enabledMask: SearchSensitive.all,
            language: tag,
          );
          final refs = [for (final hit in hits) hit.ref];
          // "run" is also written on the dishwasher, which the words as typed
          // find.
          final allowed = {
            wanted,
            if (tag == 'en' && key == 'run') 'dishwasher',
          };
          if (name == 'ask' && (_silent[tag]?.contains(key) ?? false)) {
            if (refs.isNotEmpty) got[question] = refs;
          } else if (!refs.contains(wanted) || !allowed.containsAll(refs)) {
            got[question] = refs;
          }
        }
        expect(got, isEmpty);
      });
    }
  }
}
