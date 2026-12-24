// L2-151 — source status, stable file ids and the doubles rules.
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/sources/sources.dart';
import 'package:lifeos/domain/sources/source_duplicates.dart';
import 'package:lifeos/domain/sources/source_switch.dart';
import 'package:lifeos/domain/sources/source_types.dart';

final _at = DateTime(2026, 12, 20, 9);
final _key = List<int>.generate(32, (i) => i);

SourceRecord _rec(
  String id, {
  String type = 'steps',
  String day = '2026-12-19',
}) => SourceRecord(
  ref: SourceRecordRef(sourceId: 'healthkit', externalId: id, readAt: _at),
  type: type,
  day: day,
);

class _Memory implements SourceMemory {
  _Memory(this.ids);
  final Set<String> ids;
  final asked = <String>[];
  @override
  Future<Map<SourceRecordRef, SourceTrace>> traces(
    String ownerRef,
    List<SourceRecordRef> refs,
  ) async {
    asked.add(ownerRef);
    return {
      for (final r in refs)
        if (ids.contains('$ownerRef/${r.externalId}'))
          r: const SourceTrace(lastAttempt: 1),
    };
  }
}

void main() {
  group('state of a read', () {
    test('cancel and error win; nothing of them is usable', () {
      final c = SourceRead(
        sourceId: 'healthkit',
        readAt: _at,
        records: [_rec('a')],
        cancelled: true,
      );
      expect(stateOf(c), SourceState.cancelled);
      expect(c.usable, isEmpty);
      final e = SourceRead(
        sourceId: 'healthkit',
        readAt: _at,
        records: [_rec('a')],
        error: 'io',
      );
      expect(stateOf(e), SourceState.error);
      expect(e.usable, isEmpty);
    });

    test('partial: refused type gives no record, the granted one comes', () {
      final r = SourceRead(
        sourceId: 'health_connect',
        readAt: _at,
        records: [
          _rec('a'),
          _rec('b', type: 'sleep'),
        ],
        access: const {
          'steps': TypeAccess.granted,
          'sleep': TypeAccess.refused,
        },
      );
      expect(stateOf(r), SourceState.partial);
      expect(r.usable.map((x) => x.ref.externalId), ['a']);
    });

    test('revoked and all refused', () {
      SourceRead r(Map<String, TypeAccess> a) =>
          SourceRead(sourceId: 's', readAt: _at, records: const [], access: a);
      expect(
        stateOf(
          r(const {'steps': TypeAccess.granted, 'sleep': TypeAccess.revoked}),
        ),
        SourceState.revoked,
      );
      expect(
        stateOf(r(const {'steps': TypeAccess.refused})),
        SourceState.refused,
      );
      expect(stateOf(r(const {'steps': TypeAccess.granted})), SourceState.ok);
      expect(stateOf(r(const {})), SourceState.ok);
    });
  });

  group('status', () {
    test('counts add up; a cancelled read keeps the last finished time', () {
      final first = statusAfter(
        SourceRead(
          sourceId: 'healthkit',
          readAt: _at,
          records: [_rec('a'), _rec('b'), _rec('c')],
          rejects: const [SourceReject(4, 'no_date')],
        ),
        known: 1,
        conflicts: 1,
      );
      expect(
        [
          first.newCount,
          first.knownCount,
          first.conflictCount,
          first.rejectCount,
        ],
        [1, 1, 1, 1],
      );
      expect(first.lastReadAt, _at);
      final later = statusAfter(
        SourceRead(
          sourceId: 'healthkit',
          readAt: _at.add(const Duration(hours: 1)),
          records: const [],
          cancelled: true,
        ),
        before: first,
      );
      expect(later.state, SourceState.cancelled);
      expect(later.lastReadAt, _at);
      expect(later.newCount, 0);
    });

    test('more known than usable is refused', () {
      expect(
        () => statusAfter(
          SourceRead(sourceId: 's', readAt: _at, records: [_rec('a')]),
          known: 2,
        ),
        throwsArgumentError,
      );
    });
  });

  group('file row ids', () {
    test('equal rows stay two records; a newer export gives the same ids', () {
      final old = fileRowIds(key: _key, [
        ['2026-12-01', 45.0, 'Kahve'],
        ['2026-12-01', 45.0, 'kahve '],
        ['2026-12-02', 120.5, 'Market'],
      ]);
      expect(old[0], isNot(old[1]));
      expect(old[0].split('#').first, old[1].split('#').first);
      expect(old[1].endsWith('#2'), isTrue);
      final newer = fileRowIds(key: _key, [
        ['2026-12-01', 45, 'Kahve'],
        ['2026-12-01', 45.0, 'Kahve'],
        ['2026-12-02', 120.5, 'Market'],
        ['2026-12-03', 9.0, null],
      ]);
      expect(newer.take(3), old);
      expect(newer.toSet().length, 4);
    });

    test('a different amount is a different id', () {
      final ids = fileRowIds(key: _key, [
        ['2026-12-01', 45.0],
        ['2026-12-01', 46.0],
      ]);
      expect(ids[0], isNot(ids[1]));
      expect(ids.every((i) => i.endsWith('#1')), isTrue);
    });

    test('the id depends on the owner key: another key, other ids; no plain '
        'hash of the row', () {
      final row = [
        ['2026-12-01', 45.0],
      ];
      final a = fileRowIds(row, key: _key);
      final b = fileRowIds(row, key: List.filled(32, 9));
      expect(a, isNot(b));
      final plain = sha256
          .convert(utf8.encode('2026-12-01\u001f45'))
          .toString()
          .substring(0, 32);
      expect(a.single.split('#').first, isNot(plain));
      expect(a.single.split('#').first, hasLength(32));
      expect(() => fileRowIds(row, key: const [1, 2]), throwsArgumentError);
      final odd = fileRowIds(key: _key, [
        ['2026-12-01', double.infinity],
        ['2026-12-01', double.nan],
      ]);
      expect(odd, hasLength(2));
    });
  });

  group('doubles', () {
    test(
      'known by owner, likely by the kind, rest new; repeats count once',
      () async {
        final memory = _Memory({'acct:a/a'});
        final read = SourceRead(
          sourceId: 'healthkit',
          readAt: _at,
          records: [_rec('a'), _rec('b'), _rec('c'), _rec('c')],
        );
        final s = await sortRead(
          read,
          ownerRef: 'acct:a',
          memory: memory,
          likely: (r) async => r.ref.externalId == 'b',
        );
        expect(s.known.map((r) => r.ref.externalId), ['a']);
        expect(s.likely.map((r) => r.ref.externalId), ['b']);
        expect(s.fresh.map((r) => r.ref.externalId), ['c']);
        final st = statusOfSorted(s);
        expect([st.newCount, st.knownCount, st.conflictCount], [1, 1, 1]);
        expect(memory.asked, ['acct:a']);
      },
    );

    test('another owner does not see A as known', () async {
      final s = await sortRead(
        SourceRead(sourceId: 'healthkit', readAt: _at, records: [_rec('a')]),
        ownerRef: 'acct:b',
        memory: _Memory({'acct:a/a'}),
      );
      expect(s.known, isEmpty);
      expect(s.fresh, hasLength(1));
    });

    test('a cancelled read asks nothing and sorts nothing', () async {
      final memory = _Memory({});
      final s = await sortRead(
        SourceRead(
          sourceId: 'healthkit',
          readAt: _at,
          records: [_rec('a')],
          cancelled: true,
        ),
        ownerRef: 'acct:a',
        memory: memory,
      );
      expect(s.fresh, isEmpty);
      expect(memory.asked, isEmpty);
    });
  });

  test('key carries the owner and the attempt', () {
    final ref = _rec('x').ref;
    expect(ref.key('acct:a'), 'src:acct:a:healthkit:x:1');
    expect(ref.key('acct:b', attempt: 2), 'src:acct:b:healthkit:x:2');
    expect(
      ref,
      SourceRecordRef(
        sourceId: 'healthkit',
        externalId: 'x',
        readAt: DateTime(2000),
      ),
    );
  });

  test('kept ids and values are keyed: other key, other hash; key order '
      'and doubles written as whole numbers do not change a value', () {
    final ref = _rec('x').ref;
    final k2 = List<int>.filled(32, 9);
    expect(keptRefId(ref, key: _key), hasLength(32));
    expect(keptRefId(ref, key: _key), isNot(keptRefId(ref, key: k2)));
    expect(
      keptValue({
        'a': 1,
        'b': 2.0,
        'c': {
          'y': 1,
          'x': [DateTime.utc(2026)],
        },
      }, key: _key),
      keptValue({
        'c': {
          'x': [DateTime.utc(2026)],
          'y': 1,
        },
        'b': 2,
        'a': 1,
      }, key: _key),
    );
    expect(
      keptValue({'a': 1}, key: _key),
      isNot(keptValue({'a': 2}, key: _key)),
    );
    expect(keptValue({'a': 1}, key: _key), isNot(keptValue({'a': 1}, key: k2)));
    expect(() => keptRefId(ref, key: const [1]), throwsArgumentError);
  });

  test('switch is off and gives no source', () {
    expect(kSourceStrip, isFalse);
    expect(liveSources([1, 2]), isEmpty);
    expect(liveSources([1, 2], on: true), [1, 2]);
  });
}
