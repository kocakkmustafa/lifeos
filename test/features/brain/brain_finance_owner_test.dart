// A/1 finance isolation inside the device-global brain graph. Synthetic only.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/features/brain/capture_brain_bridge.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/finance/domain/finance_owner_guard.dart';

final _day = DateTime(2026, 10, 21);

Cell _cell(String id, {String kind = 'mood', Map<String, Object?>? data}) =>
    Cell(
      id: id,
      family: CellFamily.measurement,
      domain: kind == 'spending' ? LifeDomain.finance : LifeDomain.life,
      kind: kind,
      label: kind,
      occurredAt: _day,
      recordedAt: _day,
      provenance: Provenance.userStated,
      data: data ?? const {'value': 1},
    );

void main() {
  late InMemoryBrainRepository repo;
  late InMemorySemanticIndex index;
  late BrainStore store;

  setUp(() async {
    ScopeService.setCurrentUserId(null);
    repo = InMemoryBrainRepository();
    index = InMemorySemanticIndex();
    store = BrainStore.memory(repository: repo, index: index);
    // Unstamped legacy spending cell from before owner isolation.
    await repo.upsertCell(_cell('spending:2026-10-21', kind: 'spending'));
    await index.put('spending:2026-10-21', [1, 0]);
  });

  tearDown(() => ScopeService.setCurrentUserId(null));

  Future<void> ingest(double amount) => CaptureBrainBridge(
    store.session.repository,
    (_) async {},
  ).ingest(CaptureType.expense, amount, _day);

  test(
    'each owner gets its own stamped spending series; legacy hidden',
    () async {
      ScopeService.setCurrentUserId('synthetic-a');
      await ingest(10);
      await ingest(5);
      ScopeService.setCurrentUserId('synthetic-b');
      await ingest(7);

      final aId = 'spending:acct:synthetic-a:2026-10-21';
      final bId = 'spending:acct:synthetic-b:2026-10-21';
      expect((await repo.cellById(aId))!.data['value'], 15);
      expect(
        (await repo.cellById(aId))!.data['financeOwnerRef'],
        'acct:synthetic-a',
      );
      expect((await repo.cellById(bId))!.data['value'], 7);

      final b = store.session.repository;
      expect((await b.queryCells(kind: 'spending')).map((c) => c.id), [bId]);
      expect(await b.cellById(aId), isNull);
      expect(await b.cellById('spending:2026-10-21'), isNull);

      ScopeService.setCurrentUserId(null);
      final guest = store.session.repository;
      expect(await guest.queryCells(kind: 'spending'), isEmpty);
      expect(await guest.queryCells(domain: LifeDomain.finance), isEmpty);
    },
  );

  test(
    'foreign or legacy finance cells cannot be overwritten or removed',
    () async {
      ScopeService.setCurrentUserId('synthetic-a');
      await ingest(10);
      const aId = 'spending:acct:synthetic-a:2026-10-21';
      ScopeService.setCurrentUserId('synthetic-b');
      final b = store.session.repository;
      for (final id in [aId, 'spending:2026-10-21']) {
        await expectLater(
          b.upsertCell(_cell(id, kind: 'spending', data: {'value': 999})),
          throwsA(isA<FinanceOwnerMutationDenied>()),
        );
        await b.removeCell(id); // the same silent no-op as a missing ID
        expect((await repo.cellById(id)), isNotNull);
      }
      expect((await repo.cellById(aId))!.data['value'], 10);
      await expectLater(
        b.upsertCell(
          _cell(
            'spending:forged',
            kind: 'spending',
            data: {'value': 1, 'financeOwnerRef': 'acct:synthetic-a'},
          ),
        ),
        throwsA(isA<FinanceOwnerMutationDenied>()),
      );
    },
  );

  test(
    'spending removeCell: foreign no-op without erased; own/stamped erases',
    () async {
      final erased = <String>[];
      RecordErasureHook.handler = (id) async => erased.add(id);
      addTearDown(() => RecordErasureHook.handler = null);
      ScopeService.setCurrentUserId('synthetic-a');
      await ingest(10);
      const aId = 'spending:acct:synthetic-a:2026-10-21';
      ScopeService.setCurrentUserId('synthetic-b');
      final b = store.session.repository;
      for (final id in [aId, 'spending:2026-10-21']) {
        await b.removeCell(id);
        expect(await repo.cellById(id), isNotNull);
      }
      expect(erased, isEmpty);
      ScopeService.setCurrentUserId('synthetic-a');
      await store.session.repository.removeCell(aId);
      expect(await repo.cellById(aId), isNull);
      expect(erased, [aId]);
      // Damgalı ama kind'i spending olmayan kendi hücre de silinir.
      const stamped = 'other:stamped';
      await repo.upsertCell(
        _cell(
          stamped,
          kind: 'spending',
          data: {'value': 1, 'financeOwnerRef': 'acct:synthetic-a'},
        ),
      );
      await store.session.repository.removeCell(stamped);
      expect(await repo.cellById(stamped), isNull);
      expect(erased, [aId, stamped]);
    },
  );

  test(
    'neighbours, edges and semantic seeds never surface foreign finance',
    () async {
      ScopeService.setCurrentUserId('synthetic-a');
      await ingest(10);
      const aId = 'spending:acct:synthetic-a:2026-10-21';
      await index.put(aId, [1, 0]);
      // A non-finance cell, linked (pre-existing edges) to finance cells.
      await repo.upsertCell(_cell('mood:2026-10-21'));
      await index.put('mood:2026-10-21', [0.9, 0.1]);
      for (final target in [aId, 'spending:2026-10-21']) {
        await repo.upsertEdge(
          Edge(
            id: 'sem:mood->$target',
            fromCellId: 'mood:2026-10-21',
            toCellId: target,
            type: EdgeType.semantic,
            provenance: Provenance.deterministic,
          ),
        );
      }

      ScopeService.setCurrentUserId('synthetic-b');
      final session = store.session;
      expect(
        (await session.repository.neighbors(
          'mood:2026-10-21',
        )).map((c) => c.id),
        isEmpty,
      );
      expect(await session.repository.edgesOf('mood:2026-10-21'), isEmpty);
      expect(await session.repository.edgesOf(aId), isEmpty);
      final seeds = await session.index.nearest([1, 0], k: 1);
      expect(seeds.map((s) => s.id), ['mood:2026-10-21']);
      await expectLater(
        session.repository.upsertEdge(
          const Edge(
            id: 'sem:x',
            fromCellId: 'mood:2026-10-21',
            toCellId: 'spending:acct:synthetic-a:2026-10-21',
            type: EdgeType.semantic,
            provenance: Provenance.deterministic,
          ),
        ),
        throwsA(isA<FinanceOwnerMutationDenied>()),
      );

      ScopeService.setCurrentUserId('synthetic-a');
      final a = store.session;
      expect(
        (await a.repository.neighbors('mood:2026-10-21')).map((c) => c.id),
        [aId],
      );
      expect((await a.index.nearest([1, 0], k: 1)).map((s) => s.id), [aId]);
    },
  );

  test('account erasure purges only that owner\'s finance cells', () async {
    ScopeService.setCurrentUserId('synthetic-a');
    await ingest(10);
    ScopeService.setCurrentUserId('synthetic-b');
    await ingest(7);
    await repo.upsertCell(_cell('mood:2026-10-21'));
    await index.put('spending:acct:synthetic-a:2026-10-21', [1, 0]);
    expect(await store.purgeFinanceOwner('acct:synthetic-a'), 1);
    expect(await repo.cellById('spending:acct:synthetic-a:2026-10-21'), isNull);
    expect(
      await repo.cellById('spending:acct:synthetic-b:2026-10-21'),
      isNotNull,
    );
    expect(await repo.cellById('spending:2026-10-21'), isNotNull);
    expect(await repo.cellById('mood:2026-10-21'), isNotNull);
    expect(await index.size(), 1, reason: 'only the legacy vector remains');
    expect(() => store.purgeFinanceOwner(''), throwsArgumentError);
  });
}
