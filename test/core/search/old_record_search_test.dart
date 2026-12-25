// L2-093: the record source of the search with the old entries next to the
// record table: unbound reads the table only, an entry filled into the
// table is left out, another owner's row never comes through, and the stamp
// changes with either side.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/search/old_record_search.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/data/database/app_database.dart';

RecordRow _row(String id, {String owner = 'acct:a', String source = ''}) =>
    RecordRow(
      id: id,
      ownerRef: owner,
      sourceRef: source,
      kind: 'movement',
      kindVersion: 2,
      occurredAt: 0,
      recordedAt: 0,
      localDay: '2026-12-01',
      utcOffsetMinutes: 0,
      source: 'userStated',
      revision: 1,
      deleted: false,
      payload: '{}',
    );

class _Rows implements SearchRecordSource {
  _Rows(this.rows, this.stamp);
  List<RecordRow> rows;
  String stamp;
  @override
  Future<List<RecordRow>> recordsOf(String owner) async => rows;
  @override
  Future<String> stampOf(String owner) async => stamp;
}

class _Broken implements SearchRecordSource {
  @override
  Future<List<RecordRow>> recordsOf(String owner) => throw StateError('x');
  @override
  Future<String> stampOf(String owner) => throw StateError('x');
}

void main() {
  test('unbound: the record table only, its stamp unchanged', () async {
    final table = _Rows([_row('r1')], 's1');
    final source = WithOldRecords(table, old: () => null);
    expect((await source.recordsOf('acct:a')).map((r) => r.id), ['r1']);
    expect(await source.stampOf('acct:a'), 's1');
  });

  test('bound: old entries follow; a filled one and another owner\'s are '
      'left out; the stamp follows the old side', () async {
    final table = _Rows([_row('r1', source: 'drift/t/1')], 's1');
    final old = _Rows([
      _row('money:tx-1', source: 'drift/t/1'),
      _row('money:tx-2', source: 'drift/t/2'),
      _row('money:tx-3', owner: 'acct:b', source: 'x'),
    ], 'o1');
    final source = WithOldRecords(table, old: () => old);
    expect((await source.recordsOf('acct:a')).map((r) => r.id), [
      'r1',
      'money:tx-2',
    ]);
    final before = await source.stampOf('acct:a');
    old.stamp = 'o2';
    expect(await source.stampOf('acct:a'), isNot(before));
  });

  test('the old side failing leaves the record table', () async {
    final source = WithOldRecords(
      _Rows([_row('r1')], 's1'),
      old: () => _Broken(),
    );
    expect((await source.recordsOf('acct:a')).map((r) => r.id), ['r1']);
    expect(await source.stampOf('acct:a'), 's1|none');
  });
}
