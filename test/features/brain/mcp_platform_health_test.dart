// L2-167: a health platform anywhere in the source chain gives no output;
// the period the person chose bounds the days; the owner travels with the
// record.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/insight_service.dart';
import 'package:lifeos/features/brain/domain/mcp_access.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/features/brain/domain/correlation_candidate.dart';
import 'package:lifeos/features/settings/mcp_snapshot_source.dart';

final _now = DateTime(2026, 11, 2, 9);

Cell _cell(String id, String kind, Map<String, Object?> data) => Cell(
  id: id,
  family: CellFamily.measurement,
  domain: LifeDomain.health,
  kind: kind,
  label: kind,
  occurredAt: _now,
  recordedAt: _now,
  provenance: Provenance.userStated,
  data: data,
);

/// The word of every kind these tests use (a kind without one does not go).
const _words = {
  'sleep': 'Sleep',
  'workout': 'Workout',
  'steps': 'Steps',
  'heart_rate': 'Heart rate',
  'mood': 'Mood',
  'spend': 'Spend',
};

Map<String, Object?> _snap({
  Set<String> excluded = const {},
  int period = 90,
}) => buildMcpSnapshot(
  categories: McpCategory.values.toSet(),
  byKindDay: {
    'sleep': {'2026-11-01': 7, '2026-10-20': 6},
    'workout': {'2026-11-01': 1},
    'steps': {'2026-11-01': 9000},
    'heart_rate': {'2026-11-01': 61},
    'mood': {'2026-11-01': 4, '2026-08-10': 3},
  },
  domains: const {
    'sleep': LifeDomain.health,
    'workout': LifeDomain.health,
    'steps': LifeDomain.health,
    'heart_rate': LifeDomain.health,
    'mood': LifeDomain.life,
  },
  labels: _words,
  insights: const [],
  now: _now,
  periodDays: period,
  excludedKinds: excluded,
);

void main() {
  test('a kind with a platform cell gives no output at all', () async {
    final routines = <String, bool?>{
      'r-steps': true, // a routine a platform completes
      'r-own': false,
    };
    final kinds = await mcpPlatformHealthKinds([
      _cell('c1', 'sleep', {'source': 'healthkit'}),
      _cell('c2', 'workout', {'sourceId': 'health_connect'}),
      _cell('src:healthkit:w1', 'swim', const {}),
      _cell('rt:r-steps:2026-11-01', 'walk', {'routineId': 'r-steps'}),
      _cell('rt:r-own:2026-11-01', 'mood', {'routineId': 'r-own'}),
      _cell('rt:r-gone:2026-11-01', 'stretch', {'routineId': 'r-gone'}),
      _cell('c3', 'run', {'healthSource': 'steps'}),
      _cell('c4', 'water', {'source': 'quick_capture'}),
    ], (id) async => routines[id]);
    expect(kinds, containsAll({'sleep', 'workout', 'swim', 'walk', 'run'}));
    // A routine that cannot be read any more counts as a platform one.
    expect(kinds, contains('stretch'));
    // The person's own entries stay.
    expect(kinds, isNot(contains('mood')));
    expect(kinds, isNot(contains('water')));
    // Kinds only a platform gives are always in.
    expect(kinds, containsAll(kMcpPlatformOnlyKinds));
  });

  test('L2-175: a value the person did not give keeps its kind out, in every '
      'area; the ways of the person stay', () async {
    Future<Set<String>> out(Cell c) async => (await mcpPlatformHealthKinds([
      c,
    ], (_) async => false)).difference(kMcpPlatformOnlyKinds);
    for (final data in <Map<String, Object?>>[
      {'source': 'daylio'},
      {'source': 'some_later_source'},
      {'source': 7},
      {'sourceId': 'daylio'},
      {'source': 'quick_capture', kCellHoldsImported: true},
    ]) {
      expect(await out(_cell('c', 'mood', data)), {'mood'}, reason: '$data');
    }
    expect(await out(_cell('src:file:1', 'mood', const {})), {'mood'});
    final fetched = Cell(
      id: 'c',
      family: CellFamily.measurement,
      domain: LifeDomain.finance,
      kind: 'spending',
      label: 'spending',
      occurredAt: _now,
      recordedAt: _now,
      provenance: Provenance.apiFetched,
    );
    expect(await out(fetched), {'spending'});
    for (final own in <Object?>[null, ...kMcpOwnSources]) {
      expect(
        await out(_cell('c', 'mood', {'source': ?own})),
        isEmpty,
        reason: '$own',
      );
    }
  });

  test('the routine of a cell is asked once', () async {
    var asked = 0;
    await mcpPlatformHealthKinds(
      [
        for (var i = 0; i < 5; i++)
          _cell('rt:r1:$i', 'k$i', {'routineId': 'r1'}),
      ],
      (id) async {
        asked++;
        return false;
      },
    );
    expect(asked, 1);
  });

  test('the summary leaves out every excluded kind and every platform-only '
      'kind, in every area', () {
    final json = jsonEncode(_snap(excluded: {'sleep'}));
    expect(json, isNot(contains('"sleep"')));
    expect(json, isNot(contains('steps')));
    expect(json, isNot(contains('heart_rate')));
    expect(json, contains('"workout"'));
    expect(json, contains('"mood"'));
    // Without the exclusion the same kind is there: the rule is what holds.
    expect(jsonEncode(_snap()), contains('"sleep"'));
  });

  test('the period bounds the days; only the offered periods', () {
    final week = _snap(period: 7);
    expect(week['from'], '2026-10-27');
    final metrics = week['metrics']! as Map;
    expect((metrics['sleep'] as Map)['days'], {'2026-11-01': 7});
    expect((metrics['mood'] as Map)['days'], {'2026-11-01': 4});
    expect(_snap(period: 30)['from'], '2026-10-04');
    expect(() => _snap(period: 14), throwsArgumentError);
  });

  test('the sample shows the newest rows first, at most five', () {
    final rows = mcpSampleRows(_snap());
    expect(rows.first.date, '2026-11-01');
    expect(rows.length, lessThanOrEqualTo(5));
    expect(rows.map((r) => r.label), isNot(contains('steps')));
  });

  test('the owner travels with the record and back', () {
    final r = McpTokenRecord(
      tokenId: 'a' * 32,
      label: 'Known',
      categories: {McpCategory.life},
      createdAt: _now,
      expiresAt: _now.add(kMcpGrantLifetime),
      ownerId: 'owner-a',
    );
    final back = McpTokenRecord.fromJson(
      jsonDecode(jsonEncode(r.toJson())) as Map<String, Object?>,
    );
    expect(back.ownerId, 'owner-a');
    expect(back.revoked(_now).ownerId, 'owner-a');
    final old = Map<String, Object?>.of(r.toJson())..remove('ownerId');
    expect(McpTokenRecord.fromJson(old).ownerId, isNull);
  });

  test('a kind written in two areas goes only when both are chosen', () {
    Map<String, Object?> snap(Set<McpCategory> chosen) => buildMcpSnapshot(
      categories: chosen,
      byKindDay: {
        'sleep': {'2026-11-01': 7},
        'mood': {'2026-11-01': 4},
      },
      domains: const {'sleep': LifeDomain.life, 'mood': LifeDomain.life},
      kindAreas: const {
        'sleep': {LifeDomain.health, LifeDomain.life},
        'mood': {LifeDomain.life},
      },
      labels: _words,
      insights: const [],
      now: _now,
    );
    final lifeOnly = snap({McpCategory.life});
    expect((lifeOnly['metrics']! as Map).keys, ['mood']);
    final both = snap({McpCategory.life, McpCategory.health});
    expect((both['metrics']! as Map).keys.toSet(), {'mood', 'sleep'});
  });

  test(
    'patterns are found again from the chosen period and kinds only',
    () async {
      final seen = <Map<String, Map<String, double>>>[];
      final view = BrainInsightsView(
        insights: const [
          CrossMetricInsight(
            metricA: 'sleep',
            metricB: 'mood',
            r: 0.9,
            n: 200,
            verdict: CorrelationVerdict.strong,
            note: 'whole history',
          ),
        ],
        labels: const {},
        domains: const {
          'sleep': LifeDomain.health,
          'mood': LifeDomain.life,
          'spend': LifeDomain.finance,
        },
        series: const {},
        byKindDay: const {
          'sleep': {'2026-11-01': 7, '2026-01-01': 5},
          'mood': {'2026-11-01': 4, '2026-01-01': 2},
          'spend': {'2026-11-01': 30},
        },
      );
      final out = await buildMcpSummary(
        categories: {McpCategory.health, McpCategory.life},
        view: view,
        now: _now,
        periodDays: 7,
        excludedKinds: const {},
        words: _words,
        insightsOf: (series) async {
          seen.add(series);
          return const [
            CrossMetricInsight(
              metricA: 'sleep',
              metricB: 'mood',
              r: 0.5,
              n: 6,
              verdict: CorrelationVerdict.candidate,
              note: 'period',
            ),
          ];
        },
      );
      expect(seen.single, {
        'mood': {'2026-11-01': 4.0},
        'sleep': {'2026-11-01': 7.0},
      });
      final insights = out['insights']! as List;
      expect(insights.single, containsPair('n', 6));
    },
  );

  test('one kind in the period: no patterns are looked for', () async {
    var asked = false;
    final out = await buildMcpSummary(
      categories: {McpCategory.life},
      view: const BrainInsightsView(
        insights: [],
        labels: {},
        domains: {'mood': LifeDomain.life},
        series: {},
        byKindDay: {
          'mood': {'2026-11-01': 4},
        },
      ),
      now: _now,
      periodDays: 7,
      excludedKinds: const {},
      words: _words,
      insightsOf: (_) async {
        asked = true;
        return const [];
      },
    );
    expect(asked, isFalse);
    expect(out['insights'], isEmpty);
  });
}
