// YENI-78: every brain cell belongs to one account scope. Synthetic only.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/features/brain/data/brain_legacy_claim.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';

final _day = DateTime(2026, 12, 1);

Cell _cell(String id, {String kind = 'habit'}) => Cell(
  id: id,
  family: CellFamily.event,
  domain: LifeDomain.life,
  kind: kind,
  label: id,
  occurredAt: _day,
  recordedAt: _day,
  provenance: Provenance.userStated,
  data: const {'value': 1},
);

Edge _edge(String id, String a, String b) => Edge(
  id: id,
  fromCellId: a,
  toCellId: b,
  type: EdgeType.temporal,
  provenance: Provenance.deterministic,
);

void main() {
  late InMemoryBrainRepository repo;
  late InMemorySemanticIndex index;
  String? claimant;
  late BrainStore store;

  setUp(() {
    ScopeService.setCurrentUserId(null);
    repo = InMemoryBrainRepository();
    index = InMemorySemanticIndex();
    claimant = null;
    store = BrainStore.memory(
      repository: repo,
      index: index,
      legacyClaimant: (_) => claimant,
    );
  });
  tearDown(() => ScopeService.setCurrentUserId(null));

  test(
    'A cells, edges, neighbours, queries, vectors are invisible to B',
    () async {
      ScopeService.setCurrentUserId('a');
      final a = store.session;
      await a.repository.upsertCell(_cell('habit:1'));
      await a.repository.upsertCell(_cell('mood:1', kind: 'mood'));
      await a.repository.upsertEdge(_edge('e1', 'habit:1', 'mood:1'));
      await a.index.put('habit:1', [1, 0]);

      ScopeService.setCurrentUserId('b');
      final b = store.session;
      expect(await b.repository.cellById('habit:1'), isNull);
      expect(await b.repository.queryCells(), isEmpty);
      expect(await b.repository.queryCells(kind: 'mood'), isEmpty);
      expect(await b.repository.cellCount(), 0);
      expect(await b.repository.edgesOf('habit:1'), isEmpty);
      expect(await b.repository.neighbors('habit:1'), isEmpty);
      expect(await b.index.nearest([1, 0]), isEmpty);
      await b.repository.upsertCell(_cell('habit:b'));
      await expectLater(
        b.repository.upsertEdge(_edge('e2', 'habit:b', 'habit:1')),
        throwsA(anything),
      );
      await b.repository.removeCell('habit:1');
      expect(await repo.cellById('habit:1'), isNotNull);

      ScopeService.setCurrentUserId('a');
      final a2 = store.session;
      expect((await a2.repository.queryCells()).length, 2);
      expect(await a2.repository.cellCount(), 2);
      expect((await a2.repository.neighbors('habit:1')).single.id, 'mood:1');
      expect((await a2.repository.edgesOf('habit:1')).single.id, 'e1');
      expect((await a2.index.nearest([1, 0])).single.id, 'habit:1');
    },
  );

  test(
    'guest follows the finance rule: own area, hidden from accounts',
    () async {
      await store.session.repository.upsertCell(_cell('habit:g'));
      expect(
        (await repo.cellById('habit:g'))!.data[BrainCellOwnership.ownerKey],
        'guest',
      );
      ScopeService.setCurrentUserId('a');
      expect(await store.session.repository.queryCells(), isEmpty);
      ScopeService.setCurrentUserId(null);
      expect(await store.session.repository.queryCells(), hasLength(1));
    },
  );

  test('legacy unstamped cells: one-scope claim, two-scope hidden', () async {
    await repo.upsertCell(_cell('habit:old'));
    await repo.upsertCell(_cell('spending:old', kind: 'spending'));
    ScopeService.setCurrentUserId('a');
    expect(await store.session.repository.queryCells(), isEmpty);
    claimant = 'acct:a';
    expect((await store.session.repository.queryCells()).map((c) => c.id), [
      'habit:old',
    ]);
    ScopeService.setCurrentUserId('b');
    expect(await store.session.repository.queryCells(), isEmpty);
    claimant = null; // two known scopes
    ScopeService.setCurrentUserId('a');
    expect(await store.session.repository.queryCells(), isEmpty);
  });

  test('BrainLegacyClaim.decide', () {
    expect(
      BrainLegacyClaim.decide(meta: {}, currentScope: 'a').claimant,
      'acct:a',
    );
    expect(
      BrainLegacyClaim.decide(
        meta: {
          'guestDataClaim': {'owner': 'a'},
        },
        currentScope: 'guest',
      ).claimant,
      'acct:a',
    );
    expect(
      BrainLegacyClaim.decide(
        meta: {
          'guestDataClaim': {'owner': 'a'},
        },
        currentScope: 'b',
      ).claimant,
      '',
    );
    expect(BrainLegacyClaim.decide(meta: {}, currentScope: 'guest'), (
      claimant: 'guest',
      final_: false,
    ));
    expect(
      BrainLegacyClaim.decide(
        meta: {
          'brainLegacyClaim': {'owner': 'acct:a'},
        },
        currentScope: 'b',
      ).claimant,
      'acct:a',
    );
  });

  test(
    'purgeOwner removes every cell, edge and vector of that owner',
    () async {
      await repo.upsertCell(_cell('habit:old'));
      ScopeService.setCurrentUserId('a');
      claimant = 'acct:a';
      final a = store.session;
      await a.repository.upsertCell(_cell('habit:1'));
      await a.repository.upsertCell(_cell('spending:a', kind: 'spending'));
      await a.repository.upsertEdge(_edge('e1', 'habit:1', 'habit:old'));
      await a.index.put('habit:1', [1, 0]);
      ScopeService.setCurrentUserId('b');
      await store.session.repository.upsertCell(_cell('habit:b'));

      expect(await store.purgeOwner('acct:a'), 3);
      expect((await repo.queryCells()).map((c) => c.id), ['habit:b']);
      expect(await repo.edgesOf('habit:1'), isEmpty);
      expect(await index.size(), 0);
    },
  );

  test('A signed out before upgrade, B signs in first: B gets nothing', () {
    final meta = {
      'scopes': {
        'a': {
          'entitlement': {'tier': 'x'},
        },
        'guest': {'k': 1},
        'empty': <String, dynamic>{},
      },
    };
    final b = BrainLegacyClaim.decide(meta: meta, currentScope: 'b');
    expect(b.claimant, '');
    // Only A known and A active: A claims.
    expect(
      BrainLegacyClaim.decide(meta: meta, currentScope: 'a').claimant,
      'acct:a',
    );
  });

  test('claim resolver fails closed without readable app_meta', () {
    // Hive is not initialised in unit tests: hidden, nothing written, no throw.
    expect(BrainLegacyClaim.resolve('acct:a'), isNull);
    expect(BrainLegacyClaim.resolve('guest'), isNull);
  });

  test('first-owner purge also removes hidden legacy cells', () async {
    await repo.upsertCell(_cell('habit:old'));
    await repo.upsertCell(_cell('habit:old2'));
    await repo.upsertEdge(_edge('eo', 'habit:old', 'habit:old2'));
    await index.put('habit:old', [1, 0]);
    ScopeService.setCurrentUserId('b');
    await store.session.repository.upsertCell(_cell('habit:b'));
    expect(await store.purgeOwner('acct:a'), 0);
    final first = BrainStore.memory(
      repository: repo,
      index: index,
      legacyClaimant: (_) => null,
      deletesUnclaimed: (ref) => ref == 'acct:a',
    );
    expect(await first.purgeOwner('acct:a'), 2);
    expect((await repo.queryCells()).map((c) => c.id), ['habit:b']);
    expect(await repo.edgesOf('habit:old'), isEmpty);
    expect(await index.size(), 0);
  });

  group('YENI-80b semantic index respects the cell owner', () {
    test('B cannot overwrite or remove the vector of A cell', () async {
      ScopeService.setCurrentUserId('a');
      await store.session.repository.upsertCell(_cell('habit:1'));
      await store.session.index.put('habit:1', [1, 0]);
      ScopeService.setCurrentUserId('b');
      final b = store.session;
      await b.index.put('habit:1', [0, 1]);
      await b.index.remove('habit:1');
      ScopeService.setCurrentUserId('a');
      final hit = (await store.session.index.nearest([1, 0])).single;
      expect(hit.id, 'habit:1');
      expect(hit.score, closeTo(1, 1e-9));
    });

    test('size counts only the vectors of visible cells', () async {
      ScopeService.setCurrentUserId('a');
      await store.session.repository.upsertCell(_cell('habit:1'));
      await store.session.index.put('habit:1', [1, 0]);
      ScopeService.setCurrentUserId('b');
      final b = store.session;
      await b.repository.upsertCell(_cell('habit:b'));
      await b.index.put('habit:b', [0, 1]);
      await index.put('orphan:1', [1, 1]);
      expect(await b.index.size(), 1);
    });

    test('an orphan vector never shows up in nearest', () async {
      await index.put('orphan:1', [1, 0]);
      ScopeService.setCurrentUserId('a');
      expect(await store.session.index.nearest([1, 0]), isEmpty);
    });

    test('many closer vectors of A do not hide the result of B', () async {
      ScopeService.setCurrentUserId('a');
      // More than the first candidate window (k * 3 + 8 = 11 for k = 1).
      for (var i = 0; i < 30; i++) {
        await store.session.repository.upsertCell(_cell('habit:a$i'));
        await store.session.index.put('habit:a$i', [1, 0]);
      }
      ScopeService.setCurrentUserId('b');
      await store.session.repository.upsertCell(_cell('habit:b'));
      await store.session.index.put('habit:b', [0.6, 0.8]);
      final hits = await store.session.index.nearest([1, 0], k: 1);
      expect(hits.map((c) => c.id).toList(), ['habit:b']);
    });

    test(
      'purgeOwner removes owner vectors and orphans, keeps others',
      () async {
        ScopeService.setCurrentUserId('a');
        await store.session.repository.upsertCell(_cell('habit:a'));
        await store.session.index.put('habit:a', [1, 0]);
        ScopeService.setCurrentUserId('b');
        await store.session.repository.upsertCell(_cell('habit:b'));
        await store.session.index.put('habit:b', [0, 1]);
        await index.put('orphan:1', [1, 1]);
        await store.purgeOwner('acct:a');
        expect((await index.nearest([1, 1], k: 10)).map((c) => c.id).toList(), [
          'habit:b',
        ]);
      },
    );
  });
}
