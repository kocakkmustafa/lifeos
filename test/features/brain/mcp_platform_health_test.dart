// L2-167: a health platform anywhere in the source chain gives no output;
// the period the person chose bounds the days; the owner travels with the
// record.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/mcp_access.dart';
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
  labels: const {},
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
}
