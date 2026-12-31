// L2-105: does a question about what a person did ("how many steps did I
// walk yesterday") find the record that answers it, and only that one, in
// every language of the app? The same verb about another thing ("when did I
// walk the dog") must still find that thing alone.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/search_language_provider.dart';
import 'package:lifeos/core/search/record_search.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/data/database/app_database.dart';

const _owner = 'acct:a';

/// A Wednesday: "yesterday" is the 29th, "Sunday" the 27th.
final _now = DateTime(2026, 12, 30, 12);

class _Records implements SearchRecordSource {
  const _Records(this.titles);

  final Map<String, String> titles;

  @override
  Future<String> stampOf(String owner) async => 'same';

  @override
  Future<List<RecordRow>> recordsOf(String owner) async => [
    // What was measured is known without words of its own.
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
    for (final (id, day) in const [
      ('run', '2026-12-26'),
      ('read', '2026-12-27'),
      ('meditate', '2026-12-29'),
      ('pressure', '2026-12-14'),
      ('dog', '2026-12-28'),
      ('contract', '2026-12-21'),
      ('dishwasher', '2026-12-22'),
    ])
      _row(id, day, {'title': titles[id]}, kind: 'event'),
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

void main() {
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
        for (final MapEntry(key: wanted, value: question) in part(
          name,
        ).entries) {
          final hits = await searchRecords(
            index,
            raw: question,
            now: _now,
            owner: _owner,
            enabledMask: SearchSensitive.all,
            language: tag,
          );
          final refs = [for (final hit in hits) hit.ref];
          if (refs.length != 1 || refs.single != wanted) got[question] = refs;
        }
        expect(got, isEmpty);
      });
    }
  }
}
