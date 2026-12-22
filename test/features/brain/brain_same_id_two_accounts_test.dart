// YENI-79: two accounts may use the same cell id. Synthetic data only.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_id_scope.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/brain_repository.dart';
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
          await tryWrite(order.last, _cell(_mood, 2));
          final kept = await as(order.first).repository.cellById(_mood);
          expect(kept?.data['value'], 1);
        });
      }

      test('owner check: an unclaimed legacy row is not overwritten', () async {
        await raw.upsertCell(_cell(_mood, 7));
        await tryWrite('b', _cell(_mood, 2));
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
}
