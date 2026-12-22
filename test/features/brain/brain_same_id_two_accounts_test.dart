// YENI-79: two accounts may use the same cell id. Synthetic data only.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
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
import 'package:lifeos/features/finance/domain/finance_owner_guard.dart';

final _day = DateTime.utc(2026, 12, 22);
const _mood = 'mood:2026-12-22';

Cell _cell(String id, int value, {String kind = 'mood'}) => Cell(
  id: id,
  family: CellFamily.measurement,
  domain: LifeDomain.life,
  kind: kind,
  label: kind,
  occurredAt: _day,
  recordedAt: _day,
  provenance: Provenance.userStated,
  data: {'value': value},
);

Edge _edge(String id, String a, String b, {double weight = 1}) => Edge(
  id: id,
  fromCellId: a,
  toCellId: b,
  type: EdgeType.temporal,
  weight: weight,
  provenance: Provenance.deterministic,
);

const _sleep = 'sleep:2026-12-22';
const _link = 'tmp:$_mood->$_sleep';

void main() {
  tearDown(() => ScopeService.setCurrentUserId(null));

  for (final persistent in [false, true]) {
    group(persistent ? 'drift' : 'in memory', () {
      late BrainRepository raw;
      late SemanticIndex rawIndex;
      late BrainStore store;
      String? claimant;

      setUp(() {
        claimant = null;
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
        );
      });

      BrainSession as(String? user) {
        ScopeService.setCurrentUserId(user);
        return store.session;
      }

      Future<void> tryWrite(String? user, Cell cell) async {
        try {
          await as(user).repository.upsertCell(cell);
        } on Exception catch (_) {}
      }

      for (final order in [
        ['a', 'b'],
        ['b', 'a'],
        [null, 'a'],
        ['a', null],
      ]) {
        test('owner check: a later same-id write by ${order.last ?? 'guest'} '
            'leaves the row of ${order.first ?? 'guest'}', () async {
          await as(order.first).repository.upsertCell(_cell(_mood, 1));
          await as(order.last).repository.upsertCell(_cell(_mood, 2));
          final written = await as(order.last).repository.cellById(_mood);
          expect(written?.data['value'], 2);
          final kept = await as(order.first).repository.cellById(_mood);
          expect(kept?.data['value'], 1);
        });
      }

      test('owner check: an unclaimed legacy row is not overwritten', () async {
        await raw.upsertCell(_cell(_mood, 7));
        await as('b').repository.upsertCell(_cell(_mood, 2));
        final written = await as('b').repository.cellById(_mood);
        expect(written?.data['value'], 2);
        final legacy = (await raw.cellById(_mood))!;
        expect(legacy.data, {'value': 7});
      });

      Future<int?> value(String? user, [String id = _mood]) async =>
          (await as(user).repository.cellById(id))?.data['value'] as int?;

      for (final users in [
        ['a', 'b', 'c'],
        ['c', 'b', null],
        [null, 'a', 'b'],
      ]) {
        test('coexist: $users each keep and update their own cell', () async {
          for (final (i, u) in users.indexed) {
            await as(u).repository.upsertCell(_cell(_mood, i));
          }
          for (final (i, u) in users.indexed) {
            expect(await value(u), i);
            await as(u).repository.upsertCell(_cell(_mood, i + 10));
          }
          for (final (i, u) in users.indexed) {
            final repo = as(u).repository;
            expect(await value(u), i + 10);
            final all = await repo.queryCells(kind: 'mood');
            expect(all.map((c) => c.id), [_mood]);
            expect(all.single.data['value'], i + 10);
            expect(await repo.cellCount(), 1);
          }
          expect(await raw.cellCount(), 3);
        });
      }

      test('coexist: a write in flight at the account switch', () async {
        // The old session may finish or be cancelled; it never mixes with b.
        final old = tryWrite('a', _cell(_mood, 1));
        final next = as('b').repository.upsertCell(_cell(_mood, 2));
        await Future.wait([old, next]);
        expect(await value('b'), 2);
        expect(await value('a'), anyOf(isNull, 1));
        await as('a').repository.upsertCell(_cell(_mood, 3));
        expect(await value('b'), 2);
        expect(await value('a'), 3);
      });

      test('coexist: a read cell can be written back', () async {
        await as('a').repository.upsertCell(_cell(_mood, 1));
        final b = as('b').repository;
        await b.upsertCell(_cell(_mood, 2));
        final read = (await b.cellById(_mood))!;
        await b.upsertCell(read.copyWith(data: {...read.data, 'value': 3}));
        expect(await b.cellCount(), 1);
        expect(await value('b'), 3);
        expect(await value('a'), 1);
      });

      for (final first in ['a', 'b']) {
        final other = first == 'a' ? 'b' : 'a';
        test('delete by $first leaves $other; ids stay stable', () async {
          await as('a').repository.upsertCell(_cell(_mood, 1));
          await as('a').index.put(_mood, [1, 0]);
          await as('b').repository.upsertCell(_cell(_mood, 2));
          await as('b').index.put(_mood, [0, 1]);
          final erased = <String>[];
          RecordErasureHook.handler = (id) async => erased.add(id);
          addTearDown(() => RecordErasureHook.handler = null);

          await as(first).repository.removeCell(_mood);
          await as(first).index.remove(_mood);
          expect(erased, [_mood]);
          expect(await value(first), isNull);
          expect(await value(other), other == 'a' ? 1 : 2);
          expect(await as(other).index.size(), 1);
          expect(await as(first).index.size(), 0);

          await as(other).repository.upsertCell(_cell(_mood, 5));
          await as(first).repository.upsertCell(_cell(_mood, 6));
          expect(await value(other), 5);
          expect(await value(first), 6);
          expect(await raw.cellCount(), 2);
          await as(other).repository.removeCell(_mood);
          expect(await value(first), 6);
        });

        test('account purge of $first leaves $other', () async {
          await as('a').repository.upsertCell(_cell(_mood, 1));
          await as('b').repository.upsertCell(_cell(_mood, 2));
          for (final u in ['a', 'b']) {
            await as(u).index.put(_mood, [1, 0]);
          }
          expect(await store.purgeOwner('acct:$first'), 1);
          expect(await value(first), isNull);
          expect(await value(other), other == 'a' ? 1 : 2);
          expect(await rawIndex.size(), 1);
          expect((await as(other).index.nearest([1, 0])).single.id, _mood);
        });
      }

      test('vectors: each account finds its own, by the logical id', () async {
        await as('a').repository.upsertCell(_cell(_mood, 1));
        await as('b').repository.upsertCell(_cell(_mood, 2));
        await as('a').index.put(_mood, [1, 0]);
        expect(await as('b').index.size(), 0);
        await as('b').index.put(_mood, [0, 1]);
        for (final (u, v) in [
          ('a', <double>[1, 0]),
          ('b', <double>[0, 1]),
        ]) {
          final hit = (await as(u).index.nearest(v, k: 1)).single;
          expect(hit.id, _mood);
          expect(hit.score, closeTo(1, 1e-9));
          expect(await as(u).index.size(), 1);
        }
        await as('b').index.remove(_mood);
        expect(await as('a').index.size(), 1);
      });

      test('a stale vector does not become the new cell vector', () async {
        await rawIndex.put(_mood, [1, 0]);
        await as('b').repository.upsertCell(_cell(_mood, 2));
        expect(await as('b').index.nearest([1, 0]), isEmpty);
      });

      test('an id in the scoped form reaches no other row', () async {
        await as('a').repository.upsertCell(_cell(_mood, 1));
        await as('b').repository.upsertCell(_cell(_mood, 2));
        final forB = BrainIdScope.scoped('acct:b', _mood);
        expect(await raw.cellById(forB), isNotNull);
        // c, and b itself, use the stored form as if it were a caller id.
        for (final (u, v) in [('c', 3), ('b', 4)]) {
          final s = as(u);
          expect(await s.repository.cellById(forB), isNull);
          await s.repository.removeCell(forB);
          await s.index.remove(forB);
          await s.repository.upsertCell(_cell(forB, v));
          expect(await value(u, forB), v);
        }
        expect(await value('b'), 2);
        expect(await value('a'), 1);
        // Taking the form BEFORE its owner writes does not occupy the slot.
        final forD = BrainIdScope.scoped('acct:d', _mood);
        await as('c').repository.upsertCell(_cell(forD, 8));
        await as('d').repository.upsertCell(_cell(_mood, 9));
        expect(await value('d'), 9);
        expect(await value('c', forD), 8);
      });

      test(
        'unclaimed legacy row coexists; a late claim shows one cell',
        () async {
          await raw.upsertCell(_cell(_mood, 7));
          await as('b').repository.upsertCell(_cell(_mood, 2));
          expect(await value('b'), 2);
          claimant = 'acct:b';
          final b = as('b').repository;
          expect((await b.queryCells()).single.data['value'], 2);
          expect(await b.cellCount(), 1);
          await b.removeCell(_mood);
          expect(await b.queryCells(), isEmpty);
        },
      );

      Future<void> linked(String? user, int v, {double weight = 1}) async {
        final repo = as(user).repository;
        await repo.upsertCell(_cell(_mood, v));
        await repo.upsertCell(_cell(_sleep, v + 1, kind: 'sleep'));
        await repo.upsertEdge(_edge(_link, _mood, _sleep, weight: weight));
      }

      Future<void> expectLinked(String? user, int v, double weight) async {
        final repo = as(user).repository;
        for (final id in [_mood, _sleep]) {
          final edge = (await repo.edgesOf(id)).single;
          expect(
            [edge.id, edge.fromCellId, edge.toCellId, edge.weight],
            [_link, _mood, _sleep, weight],
          );
        }
        final near = (await repo.neighbors(_mood)).single;
        expect((near.id, near.data['value']), (_sleep, v + 1));
      }

      for (final users in [
        ['a', 'b'],
        ['b', 'a'],
        [null, 'a'],
      ]) {
        final (x, y) = (users.first, users.last);
        test('relations: $users, same edge id, own cells only', () async {
          await linked(x, 1, weight: 0.1);
          await linked(y, 5, weight: 0.5);
          await expectLinked(x, 1, 0.1);
          await expectLinked(y, 5, 0.5);
          // An update stays in its own row.
          await linked(x, 1, weight: 0.2);
          await expectLinked(x, 1, 0.2);
          await expectLinked(y, 5, 0.5);
        });

        test('relations: $users, delete by one leaves the other', () async {
          await linked(x, 1);
          await linked(y, 5);
          await as(x).repository.removeCell(_mood);
          expect(await as(x).repository.edgesOf(_sleep), isEmpty);
          await expectLinked(y, 5, 1);
          await linked(x, 3);
          await as(y).repository.removeCell(_mood);
          await expectLinked(x, 3, 1);
        });
      }

      test('relations: purge of one account leaves the other', () async {
        for (final gone in ['a', 'b']) {
          await linked('a', 1);
          await linked('b', 5);
          expect(await store.purgeOwner('acct:$gone'), 2);
          await (gone == 'a'
              ? expectLinked('b', 5, 1)
              : expectLinked('a', 1, 1));
          expect(await as(gone).repository.edgesOf(_mood), isEmpty);
        }
      });

      test('relations: one edge id between different cells', () async {
        for (final u in ['a', 'b']) {
          final repo = as(u).repository;
          await repo.upsertCell(_cell('$u:1', 1));
          await repo.upsertCell(_cell('$u:2', 2));
          await repo.upsertEdge(_edge('e', '$u:1', '$u:2'));
        }
        for (final u in ['a', 'b']) {
          final edge = (await as(u).repository.edgesOf('$u:1')).single;
          expect((edge.id, edge.toCellId), ('e', '$u:2'));
        }
      });

      test('relations: two hops stay inside the account', () async {
        for (final (i, u) in ['a', 'b'].indexed) {
          await linked(u, i);
          final repo = as(u).repository;
          await repo.upsertCell(_cell('far', i + 20));
          await repo.upsertEdge(_edge('e2', _sleep, 'far'));
        }
        for (final (i, u) in ['a', 'b'].indexed) {
          final near = await as(u).repository.neighbors(_mood, hops: 2);
          expect(
            {for (final c in near) c.id: c.data['value']},
            {_sleep: i + 1, 'far': i + 20},
          );
        }
      });

      test('relations: an edge written before its cell waits for it', () async {
        final b = as('b').repository;
        await b.upsertCell(_cell(_mood, 5));
        await b.upsertEdge(_edge(_link, _mood, _sleep));
        await b.upsertEdge(_edge('early', 'p', 'q')); // no cell at all yet
        // a takes the same ids first and must not inherit the relations.
        final a = as('a').repository;
        for (final id in [_sleep, 'p', 'q']) {
          await a.upsertCell(_cell(id, 1));
          expect(await a.edgesOf(id), isEmpty);
        }
        await as('b').repository.upsertCell(_cell(_sleep, 6, kind: 'sleep'));
        await expectLinked('b', 5, 1);
        await as('b').repository.upsertCell(_cell('p', 7));
        expect((await as('b').repository.edgesOf('p')).single.id, 'early');
        await store.purgeOwner('acct:b');
        expect(await raw.edgesOf(BrainIdScope.scoped('acct:b', 'q')), isEmpty);
        expect(await raw.cellCount(), 3);
      });

      test('relations: old dangling edges are not inherited', () async {
        claimant = 'acct:b';
        await raw.upsertCell(_cell(_mood, 5));
        await raw.upsertEdge(_edge(_link, _mood, _sleep));
        await as('a').repository.upsertCell(_cell(_sleep, 1, kind: 'sleep'));
        expect(await as('a').repository.edgesOf(_sleep), isEmpty);
        await as('b').repository.upsertCell(_cell(_sleep, 6, kind: 'sleep'));
        await expectLinked('b', 5, 1);
      });

      BrainReviewBatch review(int v) => BrainReviewBatch(
        cells: [_cell('zr:day:water', v, kind: 'water')],
        edges: [_edge('sem:zr', 'zr:day:water', _mood)],
        vectors: {
          'zr:day:water': [1, 0],
        },
      );

      for (final order in [
        ['a', 'b'],
        ['b', 'a'],
      ]) {
        test('review: $order save the same day; undo is own only', () async {
          for (final (i, u) in order.indexed) {
            await as(u).repository.upsertCell(_cell(_mood, i));
            await (as(u).repository as BrainReviewRepository).insertReview(
              review(i),
            );
          }
          for (final (i, u) in order.indexed) {
            expect(await value(u, 'zr:day:water'), i);
            final near = await as(u).repository.neighbors('zr:day:water');
            expect((near.single.id, near.single.data['value']), (_mood, i));
            // The same account still cannot save the day twice.
            await expectLater(
              (as(u).repository as BrainReviewRepository).insertReview(
                review(i),
              ),
              throwsA(isA<BrainReviewConflict>()),
            );
          }
          final (first, second) = (order.first, order.last);
          await (as(first).repository as BrainReviewRepository).undoReview(
            review(0),
          );
          expect(await value(first, 'zr:day:water'), isNull);
          expect(await value(second, 'zr:day:water'), 1);
          expect(await as(second).repository.edgesOf(_mood), hasLength(1));
          await (as(second).repository as BrainReviewRepository).undoReview(
            review(1),
          );
          expect(await as(second).repository.edgesOf(_mood), isEmpty);
          expect(await raw.cellCount(), 2);
        });
      }

      test('finance: a foreign same-id write is still refused', () async {
        await as('a').repository.upsertCell(_cell('s:1', 1, kind: 'spending'));
        await expectLater(
          as('b').repository.upsertCell(_cell('s:1', 2, kind: 'spending')),
          throwsA(isA<FinanceOwnerMutationDenied>()),
        );
        await as('b').repository.upsertCell(_cell('s:1', 3));
        expect(await store.purgeFinanceOwner('acct:a'), 1);
        expect(await value('b', 's:1'), 3);
      });
    });
  }

  test('export filter: each account gets exactly its own stored row', () async {
    final db = BrainDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final raw = DriftBrainRepository(db);
    final store = BrainStore(
      repository: raw,
      index: DriftSemanticIndex(db),
      erase: db.eraseAll,
    );
    for (final (i, u) in ['a', 'b'].indexed) {
      ScopeService.setCurrentUserId(u);
      await store.session.repository.upsertCell(_cell(_mood, i));
    }
    for (final (i, u) in ['a', 'b'].indexed) {
      ScopeService.setCurrentUserId(u);
      final id = (await visibleBrainCellIds(db))!.single;
      expect((await raw.cellById(id))!.data['value'], i);
    }
  });

  test('restart: a reopened database file keeps both accounts apart', () async {
    final dir = await Directory.systemTemp.createTemp('brain_same_id_');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/brain.sqlite');
    Future<void> opened(Future<void> Function(BrainStore store) body) async {
      final db = BrainDatabase(NativeDatabase(file));
      try {
        await body(
          BrainStore(
            repository: DriftBrainRepository(db),
            index: DriftSemanticIndex(db),
            erase: db.eraseAll,
          ),
        );
      } finally {
        await db.close();
      }
    }

    BrainSession as(BrainStore store, String user) {
      ScopeService.setCurrentUserId(user);
      return store.session;
    }

    await opened((store) async {
      for (final (i, u) in ['a', 'b'].indexed) {
        final s = as(store, u);
        await s.repository.upsertCell(_cell(_mood, i));
        await s.repository.upsertCell(_cell(_sleep, i, kind: 'sleep'));
        await s.repository.upsertEdge(_edge(_link, _mood, _sleep));
        await s.index.put(_mood, [1, 0]);
      }
      await as(store, 'a').repository.removeCell(_sleep);
    });
    await opened((store) async {
      await as(store, 'b').repository.upsertCell(_cell(_mood, 9));
      for (final (u, v, edges) in [('a', 0, 0), ('b', 9, 1)]) {
        final s = as(store, u);
        expect((await s.repository.cellById(_mood))!.data['value'], v);
        expect(await s.repository.edgesOf(_mood), hasLength(edges));
        expect((await s.index.nearest([1, 0])).single.id, _mood);
      }
    });
  });
}
