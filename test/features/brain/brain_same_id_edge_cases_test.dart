// YENI-79 edge cases: purge, export, finance stamp, queued writes. Synthetic.
import 'dart:async';
import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_export_filter.dart';
import 'package:lifeos/features/brain/data/brain_id_scope.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/brain/domain/brain_review_batch.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/semantic_index.dart';

final _day = DateTime.utc(2026, 12, 22);
const _mood = 'mood:2026-12-22';
const _sleep = 'sleep:2026-12-22';

Cell _cell(String id, int value, {String kind = 'mood', String? label}) => Cell(
  id: id,
  family: CellFamily.measurement,
  domain: kind == 'spending' ? LifeDomain.finance : LifeDomain.life,
  kind: kind,
  label: label ?? kind,
  occurredAt: _day,
  recordedAt: _day,
  provenance: Provenance.userStated,
  data: {'value': value},
);

Edge _edge(String id, String a, String b, {String? rationale}) => Edge(
  id: id,
  fromCellId: a,
  toCellId: b,
  type: EdgeType.temporal,
  rationale: rationale,
  provenance: Provenance.deterministic,
);

/// Holds or fails the raw cell write on demand.
class _ControlledRepo extends InMemoryBrainRepository {
  bool failNext = false;
  Completer<void>? gate;
  final started = Completer<void>();

  @override
  Future<void> upsertCell(Cell cell) async {
    if (!started.isCompleted) started.complete();
    if (gate case final gate?) await gate.future;
    if (failNext) {
      failNext = false;
      throw StateError('disk');
    }
    await super.upsertCell(cell);
  }
}

void main() {
  tearDown(() => ScopeService.setCurrentUserId(null));

  for (final persistent in [false, true]) {
    group(persistent ? 'drift' : 'in memory', () {
      late BrainRepository raw;
      late SemanticIndex rawIndex;
      late BrainStore store;
      String? claimant;
      var deletesUnclaimed = false;

      setUp(() {
        claimant = null;
        deletesUnclaimed = false;
        if (persistent) {
          final db = BrainDatabase(NativeDatabase.memory());
          addTearDown(db.close);
          raw = DriftBrainRepository(db);
          rawIndex = DriftSemanticIndex(db);
        } else {
          raw = InMemoryBrainRepository();
          rawIndex = InMemorySemanticIndex();
        }
        store = BrainStore(
          repository: raw,
          index: rawIndex,
          erase: () async {},
          legacyClaimant: (_) => claimant,
          deletesUnclaimed: (_) => deletesUnclaimed,
        );
      });

      BrainSession as(String? user) {
        ScopeService.setCurrentUserId(user);
        return store.session;
      }

      Future<int?> value(String? user, [String id = _mood]) async =>
          (await as(user).repository.cellById(id))?.data['value'] as int?;

      /// An old unstamped row, then the same id written by b.
      Future<void> legacyThenB() async {
        await raw.upsertCell(_cell(_mood, 7));
        await rawIndex.put(_mood, [1, 0]);
        await as('b').repository.upsertCell(_cell(_mood, 2));
        await as('b').index.put(_mood, [0, 1]);
        await as('a').repository.upsertCell(_cell(_mood, 1));
        expect(await raw.cellCount(), 3);
      }

      test('purge takes the claimed, shadowed legacy row too', () async {
        await legacyThenB();
        await raw.upsertCell(_cell('old', 8)); // claimed, not shadowed
        claimant = 'acct:b';
        expect(await value('b'), 2);
        expect(await store.purgeOwner('acct:b'), 3);
        expect(await raw.cellById(_mood), isNull);
        expect(await raw.cellById('old'), isNull);
        expect(await rawIndex.size(), 0);
        expect(await raw.cellCount(), 1);
        expect(await value('a'), 1);
      });

      test('purge leaves the legacy row of nobody', () async {
        await legacyThenB();
        expect(await store.purgeOwner('acct:b'), 1);
        expect((await raw.cellById(_mood))!.data, {'value': 7});
        expect(await rawIndex.size(), 1);
        expect(await value('a'), 1);
        expect(await value('b'), isNull);
      });

      test('first-owner purge takes the legacy row of nobody', () async {
        await legacyThenB();
        deletesUnclaimed = true;
        expect(await store.purgeOwner('acct:b'), 2);
        expect(await raw.cellById(_mood), isNull);
        expect(await raw.cellCount(), 1);
        expect(await value('a'), 1);
      });

      for (final order in [
        [null, 'a'],
        ['a', null],
      ]) {
        test('guest purge, colliding ids, order $order', () async {
          for (final u in order) {
            final v = u == null ? 1 : 5;
            final repo = as(u).repository;
            await repo.upsertCell(_cell(_mood, v));
            await repo.upsertCell(_cell(_sleep, v, kind: 'sleep'));
            await repo.upsertEdge(_edge('e', _mood, _sleep));
            await as(u).index.put(_mood, [1, 0]);
          }
          expect(await store.purgeOwner('guest'), 2);
          expect(await as(null).repository.queryCells(), isEmpty);
          expect(await as(null).repository.edgesOf(_mood), isEmpty);
          expect(await value('a'), 5);
          expect(await value('a', _sleep), 5);
          final edge = (await as('a').repository.edgesOf(_mood)).single;
          expect((edge.id, edge.toCellId), ('e', _sleep));
          expect(await as('a').index.size(), 1);
          expect(await rawIndex.size(), 1);
        });
      }

      test('purge keeps the dangling edges of another owner', () async {
        for (final u in ['a', 'b']) {
          await as(u).repository.upsertEdge(_edge('early', 'p', 'q'));
        }
        expect(await store.purgeOwner('acct:b'), 0);
        Future<List<Edge>> stored(String owner) =>
            raw.edgesOf(BrainIdScope.scoped(owner, 'p'));
        expect(await stored('acct:b'), isEmpty);
        expect(await stored('acct:a'), hasLength(1));
        for (final u in ['b', 'a']) {
          await as(u).repository.upsertCell(_cell('p', 1));
          await as(u).repository.upsertCell(_cell('q', 2));
        }
        expect(await as('b').repository.edgesOf('p'), isEmpty);
        final edge = (await as('a').repository.edgesOf('p')).single;
        expect((edge.id, edge.toCellId), ('early', 'q'));
      });

      test('review: finance cells are stamped on insert and undo', () async {
        const id = 'zr:day:spending';
        BrainReviewBatch review(int v) =>
            BrainReviewBatch(cells: [_cell(id, v, kind: 'spending')]);
        BrainReviewRepository reviews(String u) =>
            as(u).repository as BrainReviewRepository;

        await reviews('a').insertReview(review(1));
        await reviews('b').insertReview(review(2));
        final stamps = {
          for (final c in await raw.queryCells())
            c.data[BrainFinanceOwnership.financeOwnerKey]: c.data['value'],
        };
        expect(stamps, {'acct:a': 1, 'acct:b': 2});
        expect(await value('a', id), 1);
        expect(await value('b', id), 2);

        await reviews('a').undoReview(review(1));
        expect(await value('a', id), isNull);
        expect(await value('b', id), 2);
        await reviews('b').undoReview(review(2));
        expect(await raw.cellCount(), 0);
      });
    });
  }

  test('full export: every own row, nothing of the other account', () async {
    final db = BrainDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final store = BrainStore(
      repository: DriftBrainRepository(db),
      index: DriftSemanticIndex(db),
      erase: db.eraseAll,
      legacyClaimant: (_) => null,
    );
    for (final u in ['a', 'b']) {
      ScopeService.setCurrentUserId(u);
      final s = store.session;
      for (final id in [_mood, _sleep]) {
        await s.repository.upsertCell(_cell(id, 1, kind: id, label: 'of-$u'));
      }
      await s.repository.upsertEdge(
        _edge('e', _mood, _sleep, rationale: 'of-$u'),
      );
      await s.index.put(_mood, u == 'a' ? [1, 0] : [0, 1]);
    }
    for (final u in ['a', 'b']) {
      ScopeService.setCurrentUserId(u);
      final zip = await FullExportService(
        databases: {'brain_database': db},
        appVersion: '9.9.9',
        brainCellIds: visibleBrainCellIds,
      ).buildZip();
      final files = {
        for (final f in ZipDecoder().decodeBytes(zip).files)
          if (f.isFile) f.name: utf8.decode(f.content as List<int>),
      };
      List<Map<String, dynamic>> rows(String table) =>
          (jsonDecode(files['db/$table.json']!) as List)
              .cast<Map<String, dynamic>>();
      final cells = rows('cells');
      expect(cells.map((r) => r['label']), ['of-$u', 'of-$u']);
      expect(cells.map((r) => r['kind']).toSet(), {_mood, _sleep});
      final idOf = {for (final r in cells) r['kind']: r['id']};
      final edge = rows('edges').single;
      expect(edge['rationale'], 'of-$u');
      expect(edge['from_cell_id'], idOf[_mood]);
      expect(edge['to_cell_id'], idOf[_sleep]);
      // Derived data: left out of every export by contract.
      expect(files.containsKey('db/vectors.json'), isFalse);
    }
  });

  group('write queue', () {
    late _ControlledRepo raw;
    late BrainStore store;
    setUp(() {
      raw = _ControlledRepo();
      store = BrainStore.memory(repository: raw);
    });

    test('a failed raw write does not block the next one', () async {
      raw.failNext = true;
      final repo = store.session.repository;
      final failed = expectLater(
        repo.upsertCell(_cell(_mood, 1)),
        throwsStateError,
      );
      final queued = repo.upsertCell(_cell(_mood, 2));
      await failed;
      await queued.timeout(const Duration(seconds: 5));
      await repo
          .upsertCell(_cell(_sleep, 3))
          .timeout(const Duration(seconds: 5));
      expect((await repo.cellById(_mood))!.data['value'], 2);
      expect(await repo.cellCount(), 2);
    });

    for (final close in [false, true]) {
      test('${close ? 'close' : 'erase'} with queued writes', () async {
        final gate = raw.gate = Completer<void>();
        final repo = store.session.repository;
        final writes = [
          for (var i = 0; i < 4; i++)
            expectLater(
              repo.upsertCell(_cell('w:$i', i)),
              throwsA(isA<BrainOperationCancelled>()),
            ),
        ];
        await raw.started.future;
        final ending = close ? store.close() : store.erase();
        gate.complete();
        await Future.wait([
          ending,
          ...writes,
        ]).timeout(const Duration(seconds: 5));
        // Only the write already in storage finished; no queued one ran late.
        expect(await raw.cellCount(), close ? 1 : 0);
        if (close) return;
        await store.session.repository
            .upsertCell(_cell(_mood, 9))
            .timeout(const Duration(seconds: 5));
        expect(await raw.cellCount(), 1);
      });
    }
  });
}
