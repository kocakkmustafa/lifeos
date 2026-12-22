// L2-022: the guest area's cells, relations and vectors move to one account,
// exactly once. Synthetic data only.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_id_scope.dart';
import 'package:lifeos/features/brain/data/brain_owner_move.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/semantic_index.dart';

final _day = DateTime.utc(2026, 12, 1);
const _guest = 'guest';
const _a = 'acct:a';

Cell _cell(
  String id, {
  String kind = 'habit',
  num value = 1,
  CellFamily family = CellFamily.event,
}) => Cell(
  id: id,
  family: family,
  domain: LifeDomain.life,
  kind: kind,
  label: id,
  occurredAt: _day,
  recordedAt: _day,
  provenance: Provenance.userStated,
  data: {'value': value},
);

Edge _edge(
  String id,
  String a,
  String b, [
  EdgeType type = EdgeType.temporal,
]) => Edge(
  id: id,
  fromCellId: a,
  toCellId: b,
  type: type,
  provenance: Provenance.deterministic,
);

void main() {
  for (final persistent in [false, true]) {
    group(persistent ? 'database' : 'memory', () {
      late BrainRepository repo;
      late SemanticIndex index;
      late BrainStore store;
      BrainDatabase? db;
      String? claimant;

      setUp(() {
        ScopeService.setCurrentUserId(null);
        claimant = null;
        if (persistent) {
          db = BrainDatabase(NativeDatabase.memory());
          repo = DriftBrainRepository(db!);
          index = DriftSemanticIndex(db!);
        } else {
          repo = InMemoryBrainRepository();
          index = InMemorySemanticIndex();
        }
        store = BrainStore(
          repository: repo,
          index: index,
          erase: () async {},
          legacyClaimant: (_) => claimant,
        );
      });
      tearDown(() async {
        ScopeService.setCurrentUserId(null);
        await db?.close();
        db = null;
      });

      BrainSession as(String? user) {
        ScopeService.setCurrentUserId(user);
        return store.session;
      }

      Future<Set<String>> idsOf(String? user) async => {
        for (final c in await as(user).repository.queryCells()) c.id,
      };

      Future<Map<String, String?>> stored() async => {
        for (final c in await repo.queryCells())
          c.id: BrainCellOwnership.stampOf(c),
      };

      Future<void> seedGuest() async {
        final g = as(null);
        await g.repository.upsertCell(_cell('habit:1'));
        await g.repository.upsertCell(_cell('mood:1', kind: 'mood'));
        await g.repository.upsertCell(
          _cell('insight:1', kind: 'insight', family: CellFamily.inference),
        );
        await g.repository.upsertEdge(_edge('e1', 'habit:1', 'mood:1'));
        await g.index.put('habit:1', [1, 0]);
      }

      test(
        'cells, relations, insights and vectors change owner once',
        () async {
          await seedGuest();
          final a = as('a'); // opened before the move
          final first = await store.moveOwner(from: _guest, to: _a);
          expect(first.cells, hasLength(3));
          expect(a.isCurrent, isTrue, reason: 'a move revokes no session');

          expect(await idsOf('a'), {'habit:1', 'mood:1', 'insight:1'});
          final a2 = as('a');
          expect((await a2.repository.edgesOf('habit:1')).single.id, 'e1');
          expect(
            (await a2.repository.neighbors('habit:1')).single.id,
            'mood:1',
          );
          expect((await a2.index.nearest([1, 0])).single.id, 'habit:1');

          final g = as(null);
          expect(await g.repository.queryCells(), isEmpty);
          expect(await g.repository.edgesOf('habit:1'), isEmpty);
          expect(await g.index.nearest([1, 0]), isEmpty);
          expect((await stored()).values.toSet(), {_a});

          final before = await stored();
          expect((await store.moveOwner(from: _guest, to: _a)).cells, isEmpty);
          expect(await stored(), before);
        },
      );

      test('a second account gets nothing and sees nothing', () async {
        await seedGuest();
        await store.moveOwner(from: _guest, to: _a);
        expect(
          (await store.moveOwner(from: _guest, to: 'acct:b')).cells,
          isEmpty,
        );
        expect(await idsOf('b'), isEmpty);
        expect(await idsOf('a'), hasLength(3));
      });

      test('two moves at the same time do not double a row', () async {
        await seedGuest();
        final both = await Future.wait([
          store.moveOwner(from: _guest, to: _a),
          store.moveOwner(from: _guest, to: 'acct:b'),
        ]);
        expect(both.map((p) => p.cells.length), [3, 0]);
        expect(await stored(), hasLength(3));
      });

      test('the account keeps its own cell with the same id; the guest one '
          'stays in the guest area', () async {
        await as(
          'a',
        ).repository.upsertCell(_cell('mood:1', kind: 'mood', value: 5));
        await seedGuest();
        final plan = await store.moveOwner(from: _guest, to: _a);
        expect(plan.keptCells, 1);

        final a = as('a').repository;
        expect((await a.cellById('mood:1'))!.data['value'], 5);
        expect(await idsOf('a'), {'habit:1', 'mood:1', 'insight:1'});
        // The relation follows the moved cell to the account's own one.
        expect(
          (await as('a').repository.neighbors('habit:1')).single.id,
          'mood:1',
        );
        expect(
          (await as(null).repository.cellById('mood:1'))!.data['value'],
          1,
        );
        expect(await as(null).repository.edgesOf('mood:1'), isEmpty);
      });

      test(
        'an older unscoped id of the account counts as its own too',
        () async {
          await as('a').repository.upsertCell(_cell('habit:1', value: 9));
          await as(null).repository.upsertCell(_cell('habit:1', value: 1));
          final plan = await store.moveOwner(from: _guest, to: _a);
          expect(plan.cells, isEmpty);
          expect(plan.keptCells, 1);
          expect(await stored(), hasLength(2));
        },
      );

      test('a similarity to a cell that stays is not claimed for the '
          "account's own cell", () async {
        await as('a').repository.upsertCell(_cell('mood:1', value: 5));
        final g = as(null);
        await g.repository.upsertCell(_cell('mood:1'));
        await g.repository.upsertCell(_cell('habit:1'));
        await g.repository.upsertEdge(
          _edge('s', 'habit:1', 'mood:1', EdgeType.semantic),
        );
        await store.moveOwner(from: _guest, to: _a);
        expect(await as('a').repository.edgesOf('habit:1'), isEmpty);
        expect(await as(null).repository.edgesOf('mood:1'), isEmpty);
      });

      test('two relations under one id both survive', () async {
        final a = as('a').repository;
        await a.upsertCell(_cell('x'));
        await a.upsertCell(_cell('y'));
        await a.upsertEdge(_edge('e1', 'x', 'y'));
        await seedGuest();
        await store.moveOwner(from: _guest, to: _a);
        expect(await as('a').repository.edgesOf('x'), hasLength(1));
        expect(await as('a').repository.edgesOf('habit:1'), hasLength(1));
      });

      test('money cells stay in the guest area; a relation never crosses '
          'two owners', () async {
        await seedGuest();
        final g = as(null).repository;
        await g.upsertCell(_cell('spending:1', kind: 'spending'));
        await g.upsertEdge(_edge('e2', 'spending:1', 'mood:1'));
        await store.moveOwner(from: _guest, to: _a);
        expect(await idsOf(null), {'spending:1'});
        expect(await as(null).repository.edgesOf('spending:1'), isEmpty);
        expect(await as('a').repository.edgesOf('mood:1'), hasLength(1));
      });

      test(
        'unstamped old cells move only when they are the guest\'s',
        () async {
          await repo.upsertCell(_cell('old:1'));
          claimant = 'acct:b';
          expect((await store.moveOwner(from: _guest, to: _a)).cells, isEmpty);
          expect(await store.hasUnstampedCells(), isTrue);
          claimant = _guest;
          expect(
            (await store.moveOwner(from: _guest, to: _a)).cells,
            hasLength(1),
          );
          expect(await idsOf('a'), {'old:1'});
          expect(await store.hasUnstampedCells(), isFalse);
        },
      );

      test('a cell being erased is removed, not moved; a corrected one moves '
          'corrected', () async {
        await seedGuest();
        await as(
          null,
        ).repository.upsertCell(_cell('water:1', kind: 'water', value: 700));
        final plan = await store.moveOwner(
          from: _guest,
          to: _a,
          pendingErase: (c) => switch (c.id) {
            'mood:1' => null,
            'water:1' => c.copyWith(data: {...c.data, 'value': 200}),
            _ => c,
          },
        );
        expect(plan.erasedCells.values, ['mood:1']);
        expect(await idsOf('a'), {'habit:1', 'insight:1', 'water:1'});
        final a = as('a').repository;
        expect((await a.cellById('water:1'))!.data['value'], 200);
        expect(await a.edgesOf('habit:1'), isEmpty);
        expect(await idsOf(null), isEmpty);
      });

      test('cells left out by the caller stay', () async {
        await seedGuest();
        await store.moveOwner(
          from: _guest,
          to: _a,
          eligible: (c) => c.id != 'mood:1',
        );
        expect(await idsOf(null), {'mood:1'});
        expect(await idsOf('a'), {'habit:1', 'insight:1'});
      });

      test('a preview changes nothing', () async {
        await seedGuest();
        final before = await stored();
        final plan = await store.previewOwnerMove(from: _guest, to: _a);
        expect(plan.cells, hasLength(3));
        expect(await stored(), before);
      });

      test('the account erasure takes the moved rows, the guest one does '
          'not', () async {
        await seedGuest();
        await store.moveOwner(from: _guest, to: _a);
        expect(await store.purgeOwner(_guest), 0);
        expect(await idsOf('a'), hasLength(3));
        expect(await store.purgeOwner(_a), 3);
        expect(await repo.queryCells(), isEmpty);
        expect(await index.size(), 0);
      });

      test('the guest can write the same ids again', () async {
        await seedGuest();
        await store.moveOwner(from: _guest, to: _a);
        await as(null).repository.upsertCell(_cell('habit:1', value: 3));
        await as('a').repository.upsertCell(_cell('habit:1', value: 4));
        expect(
          (await as(null).repository.cellById('habit:1'))!.data['value'],
          3,
        );
        expect(
          (await as('a').repository.cellById('habit:1'))!.data['value'],
          4,
        );
        expect(await idsOf('a'), hasLength(3));
      });
    });
  }

  test('a failure in the middle of the database step moves nothing', () async {
    final db = BrainDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = DriftBrainRepository(db);
    final index = DriftSemanticIndex(db);
    await repo.upsertCell(
      _cell('habit:1').copyWith(data: {'ownerRef': _guest}),
    );
    await index.put('habit:1', [1, 0]);
    BrainOwnerMovePlan plan(List<Cell> cells, List<Edge> edges) =>
        planBrainOwnerMove(
          cells: cells,
          edges: edges,
          from: _guest,
          to: _a,
          legacyClaimant: null,
        );
    await expectLater(
      repo.applyOwnerMove(plan, onApplied: (_) => throw StateError('stop')),
      throwsStateError,
    );
    expect((await repo.queryCells()).single.data['ownerRef'], _guest);
    expect(await index.vectorIds(), ['habit:1']);

    await repo.applyOwnerMove(plan);
    final id = BrainIdScope.scoped(_a, 'habit:1');
    expect((await repo.queryCells()).single.id, id);
    expect(await index.vectorIds(), [id]);
  });
}
