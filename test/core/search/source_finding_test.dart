// L2-105: does the record search find the source of an answer, in every
// language of the app? Measured on the made-up set of
// source_finding_set_v1.json through the search the screens use
// (searchRecords over the record table and the older stores, first five
// hits, the words only: the meaning part stays off). The set was committed
// before the first measurement and is never changed after a run; the numbers
// are written in docs/search/source-finding.md and held here.
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/search/old_record_search.dart';
import 'package:lifeos/core/search/record_search.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/sources/old_entries_search_source.dart';

import '../../app/di/story_binding_harness.dart';

const _owner = storyBindingOwnerA;

/// What came of one question.
enum Outcome {
  /// The record that answers it is among the first five and nothing the set
  /// names as wrong is; for a question without an answer: no hit.
  found,

  /// Something came, but not the source (or a record that must stay out, or
  /// anything at all for a question without an answer).
  wrong,

  /// Nothing came though a record answers it.
  silent,
}

/// Per language, per group: [found, wrong, silent].
typedef Table = Map<String, Map<String, List<int>>>;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final set =
      jsonDecode(
            File(
              'test/core/search/source_finding_set_v1.json',
            ).readAsStringSync(),
          )
          as Map<String, Object?>;
  final shapes = set['records']! as Map<String, Object?>;
  final languages = set['languages']! as Map<String, Object?>;
  final now = DateTime.parse(set['now']! as String);
  final limit = set['limit']! as int;

  final h = StoryBindingHarness();
  late DatabaseSearchRecordSource records;
  late SearchIndex index;

  setUp(() async {
    await h.setUp();
    records = DatabaseSearchRecordSource(h.db);
    index = SearchIndex(
      WithOldRecords(records, old: () => OldEntriesSearchSource(h.db)),
    );
  });
  tearDown(() async {
    index.dispose();
    await records.close();
    await closeOldTableChanges(h.db);
    await h.tearDown();
  });

  Map<String, Object?> payloadOf(Map<String, Object?> shape, List<Object?> w) =>
      {
        ...?(shape['payload'] as Map<String, Object?>?),
        for (final (i, field) in (shape['words']! as List).indexed)
          field as String: w[i],
      };

  Future<void> fill(Map<String, Object?> words) async {
    for (final MapEntry(key: id, value: raw) in shapes.entries) {
      final shape = raw! as Map<String, Object?>;
      final day = shape['day']! as String;
      final at = DateTime.parse('${day}T09:00:00');
      final payload = payloadOf(shape, words[id]! as List);
      switch (shape['store']) {
        case 'records':
          await h.db
              .into(h.db.records)
              .insert(
                RecordsCompanion.insert(
                  id: id,
                  ownerRef: const Value(_owner),
                  sourceRef: 'new/$id',
                  kind: shape['kind']! as String,
                  kindVersion: 2,
                  occurredAt: at.millisecondsSinceEpoch,
                  recordedAt: at.millisecondsSinceEpoch,
                  localDay: day,
                  utcOffsetMinutes: 180,
                  source: 'test',
                  payload: jsonEncode(payload),
                ),
              );
        case 'old_money':
          await h.db
              .into(h.db.financeTransactions)
              .insert(
                FinanceTransactionsCompanion.insert(
                  ownerRef: const Value(_owner),
                  id: id,
                  date: day,
                  type: 'expense',
                  amount: (payload['amount']! as num).toDouble(),
                  category: payload['category']! as String,
                  note: Value(payload['note']! as String),
                  createdAt: at,
                  updatedAt: at,
                ),
              );
        case 'old_water':
          await h.db
              .into(h.db.healthDailyLogs)
              .insert(
                HealthDailyLogsCompanion.insert(
                  ownerRef: const Value(_owner),
                  id: id,
                  date: day,
                  caloriesConsumed: 0,
                  protein: 0,
                  carbs: 0,
                  fats: 0,
                  waterMl: payload['waterMl']! as int,
                  sleepHours: 0,
                  workoutCompleted: false,
                  cardioMinutes: 0,
                  stretchCompleted: false,
                  createdAt: at,
                  updatedAt: at,
                ),
              );
        default:
          fail('unknown store of $id');
      }
    }
  }

  /// The set's id of a hit.
  String nameOf(SearchHit hit) {
    if (hit.ref.startsWith(kOldMoneyRefPrefix)) {
      return hit.ref.substring(kOldMoneyRefPrefix.length);
    }
    if (hit.ref.startsWith('${kOldHealthRefPrefix}log:')) {
      return hit.ref.split(':')[2];
    }
    return hit.ref;
  }

  Future<List<String>> ask(String text) async => [
    for (final hit in await searchRecords(
      index,
      raw: text,
      now: now,
      owner: _owner,
      enabledMask: SearchSensitive.all,
      limit: limit,
    ))
      nameOf(hit),
  ];

  Future<void> changeWords(String id, List<Object?> to) async {
    final payload = payloadOf(shapes[id]! as Map<String, Object?>, to);
    await (h.db.update(h.db.records)..where((r) => r.id.equals(id))).write(
      RecordsCompanion(
        payload: Value(jsonEncode(payload)),
        revision: const Value(2),
      ),
    );
  }

  test('the set covers every language of the app, each with every record and '
      'the same number of questions', () {
    final app = {
      for (final f in Directory('lib/l10n').listSync())
        if (RegExp(r'app_(\w+)\.arb$').firstMatch(f.path) case final m?) m[1]!,
    };
    expect(languages.keys.toSet(), app);
    for (final MapEntry(:key, :value) in languages.entries) {
      final language = value! as Map<String, Object?>;
      expect(
        (language['records']! as Map).keys.toSet(),
        shapes.keys.toSet(),
        reason: key,
      );
      final counts = <String, int>{};
      for (final q in language['questions']! as List) {
        final group = (q as List)[0] as String;
        counts[group] = (counts[group] ?? 0) + 1;
        if (q[2] != null) expect(shapes.keys, contains(q[2]), reason: key);
      }
      expect(counts, kAsked, reason: key);
    }
  });

  final measured = <String, Map<String, List<int>>>{};
  for (final MapEntry(key: language, :value) in languages.entries) {
    test('measured: $language', () async {
      final own = value! as Map<String, Object?>;
      await fill(own['records']! as Map<String, Object?>);
      final table = <String, List<int>>{};
      final lines = <String>[];
      for (final q in own['questions']! as List) {
        final [String group, String text, String? want, ...rest] = q as List;
        final not = rest.isEmpty ? null : rest.first as String;
        final hits = await ask(text);
        final outcome = want == null
            ? (hits.isEmpty ? Outcome.found : Outcome.wrong)
            : hits.isEmpty
            ? Outcome.silent
            : hits.contains(want) && !hits.contains(not)
            ? Outcome.found
            : Outcome.wrong;
        (table[group] ??= [0, 0, 0])[outcome.index]++;
        lines.add(
          [language, group, outcome.name, text, want ?? '-', hits].join('\t'),
        );
      }

      // A source that changes: found by its words of now, never by those of
      // before; and a removed one is no source any more.
      final change = own['change']! as Map<String, Object?>;
      final id = change['record']! as String;
      final old = change['old']! as String;
      final fresh = change['new']! as String;
      final before = (await ask(old)).contains(id);
      final tooEarly = (await ask(fresh)).contains(id);
      await changeWords(id, change['to']! as List);
      final stale = (await ask(old)).contains(id);
      final after = (await ask(fresh)).contains(id);
      final body = (await index.open(
        id,
        owner: _owner,
        enabledMask: SearchSensitive.all,
      ))?.body;
      await (h.db.update(h.db.records)..where((r) => r.id.equals(id))).write(
        const RecordsCompanion(deleted: Value(true), revision: Value(3)),
      );
      final removed = (await ask(fresh)).contains(id);
      final right =
          before &&
          !tooEarly &&
          !stale &&
          after &&
          body == (change['to']! as List).join(' ') &&
          !removed;
      table['change'] = [right ? 1 : 0, right ? 0 : 1, 0];
      lines.add(
        [
          language,
          'change',
          right ? 'found' : 'wrong',
          '$old > $fresh',
          id,
          'before=$before early=$tooEarly stale=$stale after=$after '
              'removed=$removed',
        ].join('\t'),
      );
      measured[language] = table;
      // The raw result is the output of this test.
      // ignore: avoid_print
      print(lines.join('\n'));
      expect(table, kMeasured[language]);
    });
  }

  tearDownAll(() {
    // The table of docs/search/source-finding.md.
    // ignore: avoid_print
    print(jsonEncode(measured));
  });
}

/// Questions of each group, per language.
const Map<String, int> kAsked = {
  'same': 4,
  'typed': 2,
  'forms': 6,
  'date': 2,
  'old': 2,
  'none': 4,
};

/// The numbers of docs/search/source-finding.md: per language and group
/// [found, wrong, silent].
const Table kMeasured = {
  'tr': {
    'same': [4, 0, 0],
    'typed': [2, 0, 0],
    'forms': [0, 0, 6],
    'date': [1, 0, 1],
    'old': [1, 1, 0],
    'none': [4, 0, 0],
    'change': [1, 0, 0],
  },
  'en': {
    'same': [4, 0, 0],
    'typed': [2, 0, 0],
    'forms': [0, 0, 6],
    'date': [2, 0, 0],
    'old': [2, 0, 0],
    'none': [4, 0, 0],
    'change': [1, 0, 0],
  },
  'de': {
    'same': [4, 0, 0],
    'typed': [2, 0, 0],
    'forms': [0, 0, 6],
    'date': [0, 0, 2],
    'old': [1, 0, 1],
    'none': [4, 0, 0],
    'change': [1, 0, 0],
  },
  'es': {
    'same': [4, 0, 0],
    'typed': [2, 0, 0],
    'forms': [0, 0, 6],
    'date': [0, 0, 2],
    'old': [1, 0, 1],
    'none': [4, 0, 0],
    'change': [1, 0, 0],
  },
  'es_419': {
    'same': [4, 0, 0],
    'typed': [2, 0, 0],
    'forms': [0, 0, 6],
    'date': [0, 0, 2],
    'old': [1, 0, 1],
    'none': [4, 0, 0],
    'change': [1, 0, 0],
  },
  'fr': {
    'same': [4, 0, 0],
    'typed': [2, 0, 0],
    'forms': [0, 0, 6],
    'date': [0, 0, 2],
    'old': [1, 0, 1],
    'none': [4, 0, 0],
    'change': [1, 0, 0],
  },
  'it': {
    'same': [4, 0, 0],
    'typed': [2, 0, 0],
    'forms': [0, 0, 6],
    'date': [0, 0, 2],
    'old': [1, 0, 1],
    'none': [4, 0, 0],
    'change': [1, 0, 0],
  },
  'pt': {
    'same': [4, 0, 0],
    'typed': [2, 0, 0],
    'forms': [0, 0, 6],
    'date': [0, 0, 2],
    'old': [1, 0, 1],
    'none': [4, 0, 0],
    'change': [1, 0, 0],
  },
  'pt_BR': {
    'same': [4, 0, 0],
    'typed': [2, 0, 0],
    'forms': [0, 0, 6],
    'date': [0, 0, 2],
    'old': [1, 0, 1],
    'none': [4, 0, 0],
    'change': [1, 0, 0],
  },
  'pl': {
    'same': [4, 0, 0],
    'typed': [1, 0, 1],
    'forms': [0, 0, 6],
    'date': [0, 0, 2],
    'old': [1, 0, 1],
    'none': [4, 0, 0],
    'change': [1, 0, 0],
  },
  'ja': {
    'same': [3, 0, 1],
    'typed': [0, 0, 2],
    'forms': [0, 0, 6],
    'date': [0, 0, 2],
    'old': [1, 1, 0],
    'none': [4, 0, 0],
    'change': [1, 0, 0],
  },
  'ko': {
    'same': [4, 0, 0],
    'typed': [1, 0, 1],
    'forms': [0, 0, 6],
    'date': [0, 0, 2],
    'old': [1, 0, 1],
    'none': [4, 0, 0],
    'change': [1, 0, 0],
  },
  'zh': {
    'same': [2, 0, 2],
    'typed': [0, 0, 2],
    'forms': [0, 0, 6],
    'date': [0, 0, 2],
    'old': [1, 0, 1],
    'none': [4, 0, 0],
    'change': [1, 0, 0],
  },
  'zh_Hans': {
    'same': [2, 0, 2],
    'typed': [0, 0, 2],
    'forms': [0, 0, 6],
    'date': [0, 0, 2],
    'old': [1, 0, 1],
    'none': [4, 0, 0],
    'change': [1, 0, 0],
  },
  'ar': {
    'same': [4, 0, 0],
    'typed': [0, 0, 2],
    'forms': [0, 0, 6],
    'date': [0, 0, 2],
    'old': [1, 0, 1],
    'none': [4, 0, 0],
    'change': [1, 0, 0],
  },
  'hi': {
    'same': [4, 0, 0],
    'typed': [1, 0, 1],
    'forms': [0, 0, 6],
    'date': [0, 0, 2],
    'old': [1, 1, 0],
    'none': [4, 0, 0],
    'change': [1, 0, 0],
  },
  'id': {
    'same': [4, 0, 0],
    'typed': [2, 0, 0],
    'forms': [0, 0, 6],
    'date': [0, 0, 2],
    'old': [1, 0, 1],
    'none': [4, 0, 0],
    'change': [1, 0, 0],
  },
};
