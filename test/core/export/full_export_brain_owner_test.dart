// YENI-78: the data export carries only the current account's brain rows.
import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_export_filter.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';

final _day = DateTime(2026, 12, 1);

Cell _cell(String id) => Cell(
  id: id,
  family: CellFamily.event,
  domain: LifeDomain.life,
  kind: 'habit',
  label: id,
  occurredAt: _day,
  recordedAt: _day,
  provenance: Provenance.userStated,
);

Edge _edge(String id, String a, String b) => Edge(
  id: id,
  fromCellId: a,
  toCellId: b,
  type: EdgeType.temporal,
  provenance: Provenance.deterministic,
);

Map<String, String> _unzip(List<int> bytes) => {
  for (final f in ZipDecoder().decodeBytes(bytes).files)
    if (f.isFile) f.name: utf8.decode(f.content as List<int>),
};

void main() {
  late BrainDatabase db;
  late BrainStore store;

  setUp(() async {
    db = BrainDatabase(NativeDatabase.memory());
    store = BrainStore(
      repository: DriftBrainRepository(db),
      index: DriftSemanticIndex(db),
      erase: db.eraseAll,
      legacyClaimant: (_) => null,
    );
    for (final u in ['a', 'b']) {
      ScopeService.setCurrentUserId(u);
      final s = store.session;
      await s.repository.upsertCell(_cell('cell-$u-1'));
      await s.repository.upsertCell(_cell('cell-$u-2'));
      await s.repository.upsertEdge(_edge('edge-$u', 'cell-$u-1', 'cell-$u-2'));
      await s.index.put('cell-$u-1', [1, 0]);
    }
  });
  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    await db.close();
  });

  Future<Map<String, String>> export({bool withFilter = true}) async => _unzip(
    await FullExportService(
      databases: {'brain_database': db},
      appVersion: '9.9.9',
      brainCellIds: withFilter ? visibleBrainCellIds : null,
    ).buildZip(),
  );

  test('B export has none of A; A export has its own rows', () async {
    ScopeService.setCurrentUserId('b');
    final zb = await export();
    for (final t in ['cells', 'edges']) {
      expect(zb['db/$t.json'], contains('-b'), reason: t);
      expect(zb['db/$t.json'], isNot(contains('-a')), reason: t);
    }
    ScopeService.setCurrentUserId('a');
    final za = await export();
    for (final t in ['cells', 'edges']) {
      expect(za['db/$t.json'], contains('-a'), reason: t);
      expect(za['db/$t.json'], isNot(contains('-b')), reason: t);
    }
    expect(jsonDecode(za['db/cells.json']!) as List, hasLength(2));
  });

  test('no filter wired: brain tables are empty (fail closed)', () async {
    ScopeService.setCurrentUserId('a');
    final z = await export(withFilter: false);
    for (final t in ['cells', 'edges']) {
      expect(z['db/$t.json'], '[]', reason: t);
    }
  });
}
