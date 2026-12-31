import 'dart:async';
import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/brain/domain/brain_review_batch.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/integrations/brain_embedder.dart';

import '../../helpers/health_value_gate_fake.dart';

class _Embedder implements BrainEmbedder {
  _Embedder({this.gate, this.invalidVector = false});
  final Completer<List<double>>? gate;
  final bool invalidVector;
  @override
  Future<List<double>> embed(
    String text, {
    EmbeddingPurpose purpose = EmbeddingPurpose.document,
  }) => gate?.future ?? Future.value(invalidVector ? [double.nan] : [1, 0]);
}

Future<Map<String, Object?>> _extract(String transcript) async => const {
  'metrics': [
    {
      'metricKind': 'water',
      'domain': 'health',
      'value': 500,
      'kind': 'increment',
      'unit': 'ml',
    },
    {
      'metricKind': 'water',
      'domain': 'health',
      'value': 500,
      'kind': 'increment',
      'unit': 'ml',
    },
    {
      'metricKind': 'steps',
      'domain': 'health',
      'value': 8000,
      'kind': 'total',
      'unit': 'steps',
    },
  ],
};

void main() {
  final day = DateTime(2026, 10, 16);
  late BrainDatabase db;
  late DriftBrainRepository repo;
  late DriftSemanticIndex index;
  setUp(() {
    db = BrainDatabase(NativeDatabase.memory());
    repo = DriftBrainRepository(db);
    index = DriftSemanticIndex(db);
  });
  tearDown(() => db.close());
  BrainService service([BrainEmbedder? embedder]) => BrainService(
    repo: repo,
    index: index,
    embedder: embedder ?? _Embedder(),
    extractor: _extract,
  );
  Future<List<int>> counts() async => [
    await repo.cellCount(),
    (await db.select(db.edges).get()).length,
    await index.size(),
  ];
  Cell manual(String id, String kind, double value) => Cell(
    id: id,
    family: CellFamily.measurement,
    domain: LifeDomain.health,
    kind: kind,
    label: 'SYNTHETIC EXISTING',
    occurredAt: day,
    recordedAt: day,
    provenance: Provenance.userStated,
    data: {'value': value, 'unit': 'ml'},
  );
  Future<ZReportCommit> save(BrainService svc) async {
    final preview = await svc.ingestZReport('SYNTHETIC', day: day);
    return svc.confirmZReport(preview, preview.cells.map((c) => c.id).toSet());
  }

  test(
    'preview/cancel leaves all three real SQLite tables untouched',
    () async {
      final svc = service();
      final preview = await svc.ingestZReport('SYNTHETIC', day: day);
      expect(await counts(), [0, 0, 0]);
      svc.discardZReport(preview);
      await expectLater(
        svc.confirmZReport(preview, preview.cells.map((c) => c.id).toSet()),
        throwsA(isA<BrainReviewConflict>()),
      );
      expect(await counts(), [0, 0, 0]);
    },
  );
  test(
    'explicit save is atomic and repeated confirmation adds no duplicate',
    () async {
      final svc = service();
      final preview = await svc.ingestZReport('SYNTHETIC', day: day);
      final selected = preview.cells.map((c) => c.id).toSet();
      final receipts = await Future.wait([
        svc.confirmZReport(preview, selected),
        svc.confirmZReport(preview, selected),
      ]);
      expect(identical(receipts.first, receipts.last), isTrue);
      expect(
        identical(await svc.confirmZReport(preview, selected), receipts.first),
        isTrue,
      );
      expect(await counts(), [2, 0, 2]);
      expect(
        (await repo.cellById(preview.cells.first.id))!.data['value'],
        1000,
      );
      final next = await svc.ingestZReport('SYNTHETIC', day: day);
      expect(next.cells.every((c) => !next.canSave(c)), isTrue);
    },
  );
  test(
    'successful undo deletes only receipt cells/edges/vectors and is repeat safe',
    () async {
      final prior = manual('keep', 'unrelated', 3);
      await repo.upsertCell(prior);
      await index.put(prior.id, [1, 0]);
      final before = reviewCellSnapshot((await repo.cellById('keep'))!);
      final svc = service();
      final receipt = await save(svc);
      expect(receipt.batch.edges, hasLength(2));
      expect(await counts(), [3, 2, 3]);
      await svc.undoZReport(receipt);
      await svc.undoZReport(receipt);
      expect(await counts(), [1, 0, 1]);
      expect(reviewCellSnapshot((await repo.cellById('keep'))!), before);
    },
  );
  test(
    'existing measurement is shown and cannot be replaced even by direct caller',
    () async {
      final existing = manual('water:2026-10-16', 'water', 777);
      await repo.upsertCell(existing);
      final before = reviewCellSnapshot(existing);
      final svc = service();
      final preview = await svc.ingestZReport('SYNTHETIC', day: day);
      final water = preview.cells.singleWhere((c) => c.kind == 'water');
      expect(preview.existing['water']!.single.id, existing.id);
      expect(preview.canSave(water), isFalse);
      await expectLater(
        svc.confirmZReport(preview, {water.id}),
        throwsA(isA<BrainReviewConflict>()),
      );
      expect(reviewCellSnapshot((await repo.cellById(existing.id))!), before);
      expect(await counts(), [1, 0, 0]);
    },
  );
  test(
    'manual record appearing after preview rejects whole batch without overwrite',
    () async {
      final svc = service();
      final preview = await svc.ingestZReport('SYNTHETIC', day: day);
      await repo.upsertCell(manual('later', 'water', 777));
      await expectLater(
        svc.confirmZReport(preview, preview.cells.map((c) => c.id).toSet()),
        throwsA(isA<BrainReviewConflict>()),
      );
      expect(await counts(), [1, 0, 0]);
    },
  );
  test('second-cell SQLite failure rolls back cells edges and vectors', () async {
    await db.customStatement(
      "CREATE TRIGGER fail_steps BEFORE INSERT ON cells WHEN NEW.kind='steps' BEGIN SELECT RAISE(ABORT,'synthetic failure'); END",
    );
    final svc = service();
    await expectLater(save(svc), throwsA(anything));
    expect(await counts(), [0, 0, 0]);
  });
  test(
    'vector write failure rolls back the previously inserted cells and edges',
    () async {
      final prior = manual('keep', 'unrelated', 3);
      await repo.upsertCell(prior);
      await index.put('keep', [1, 0]);
      await db.customStatement(
        "CREATE TRIGGER fail_vector BEFORE INSERT ON vectors WHEN NEW.cell_id!='keep' BEGIN SELECT RAISE(ABORT,'synthetic vector failure'); END",
      );
      await expectLater(save(service()), throwsA(anything));
      expect(await counts(), [1, 0, 1]);
    },
  );
  for (final change in ['payload', 'edge', 'vector']) {
    test(
      'undo refuses later $change changes without deleting any data',
      () async {
        final svc = service();
        final receipt = await save(svc);
        final cell = receipt.batch.cells.first;
        if (change == 'payload') {
          await repo.upsertCell(
            cell.copyWith(data: {...cell.data, 'value': 1234}),
          );
        }
        if (change == 'edge') {
          await repo.upsertEdge(
            Edge(
              id: 'foreign',
              fromCellId: cell.id,
              toCellId: receipt.batch.cells.last.id,
              type: EdgeType.structural,
              provenance: Provenance.userStated,
            ),
          );
        }
        if (change == 'vector') await index.put(cell.id, [0, 1]);
        final before = await counts();
        await expectLater(
          svc.undoZReport(receipt),
          throwsA(isA<BrainReviewConflict>()),
        );
        expect(await counts(), before);
        expect(receipt.undone, isFalse);
      },
    );
  }
  test('undo deletion failure rolls back all tables', () async {
    final svc = service();
    final receipt = await save(svc);
    await db.customStatement(
      "CREATE TRIGGER fail_delete BEFORE DELETE ON cells WHEN OLD.kind='steps' BEGIN SELECT RAISE(ABORT,'synthetic undo failure'); END",
    );
    await expectLater(svc.undoZReport(receipt), throwsA(anything));
    expect(await counts(), [2, 0, 2]);
    expect(receipt.undone, isFalse);
  });
  test(
    'deep immutable receipt does not share mutable payload or vector inputs',
    () async {
      final payload = <String, Object?>{
        'value': 5,
        'nested': <String, Object?>{'note': 'SYNTHETIC'},
      };
      final vector = <double>[1, 0];
      final cell = manual('deep', 'water', 5).copyWith(data: payload);
      final batch = BrainReviewBatch(cells: [cell], vectors: {cell.id: vector});
      payload['value'] = 9;
      (payload['nested'] as Map)['note'] = 'CHANGED';
      vector[0] = 99;
      expect(batch.cells.single.data['value'], 5);
      expect((batch.cells.single.data['nested'] as Map)['note'], 'SYNTHETIC');
      expect(batch.vectors[cell.id], [1, 0]);
      await repo.insertReview(batch);
      await repo.undoReview(batch);
      expect(await counts(), [0, 0, 0]);
    },
  );
  test(
    'reset while embedding is pending revokes confirmation and writes nothing',
    () async {
      final store = BrainStore(
        repository: repo,
        index: index,
        erase: db.eraseAll,
      );
      addTearDown(store.dispose);
      final session = store.session;
      final gate = Completer<List<double>>();
      final svc = BrainService(
        repo: session.repository,
        index: session.index,
        embedder: _Embedder(gate: gate),
        extractor: _extract,
        checkCurrent: session.checkCurrent,
      );
      final preview = await svc.ingestZReport('SYNTHETIC', day: day);
      final pending = svc.confirmZReport(
        preview,
        preview.cells.map((c) => c.id).toSet(),
      );
      final observed = expectLater(
        pending,
        throwsA(isA<BrainOperationCancelled>()),
      );
      await store.erase();
      gate.complete([1, 0]);
      await observed;
      expect(await counts(), [0, 0, 0]);
    },
  );
  test('invalid embedding fails before any persistent change', () async {
    await expectLater(
      save(service(_Embedder(invalidVector: true))),
      throwsA(isA<BrainReviewConflict>()),
    );
    expect(await counts(), [0, 0, 0]);
  });
  test('file reopen preserves consent and duplicate guard', () async {
    await db.close();
    final root = await Directory.systemTemp.createTemp(
      'lifeos_review_persist_',
    );
    final file = File('${root.path}/fixture.sqlite');
    var disk = BrainDatabase(NativeDatabase(file));
    try {
      var repository = DriftBrainRepository(disk);
      var vectors = DriftSemanticIndex(disk);
      var svc = BrainService(
        repo: repository,
        index: vectors,
        embedder: _Embedder(),
        extractor: _extract,
      );
      await save(svc);
      await disk.close();
      disk = BrainDatabase(NativeDatabase(file));
      repository = DriftBrainRepository(disk);
      vectors = DriftSemanticIndex(disk);
      svc = BrainService(
        repo: repository,
        index: vectors,
        embedder: _Embedder(),
        extractor: _extract,
      );
      final preview = await svc.ingestZReport('SYNTHETIC', day: day);
      expect(preview.cells.every((c) => !preview.canSave(c)), isTrue);
      expect(await repository.cellCount(), 2);
      expect(await vectors.size(), 2);
    } finally {
      await disk.close();
      await root.delete(recursive: true);
    }
  });
  test(
    'discard during pending embedding revokes consent before any write',
    () async {
      final gate = Completer<List<double>>();
      final svc = service(_Embedder(gate: gate));
      final preview = await svc.ingestZReport('SYNTHETIC', day: day);
      final pending = svc.confirmZReport(
        preview,
        preview.cells.map((c) => c.id).toSet(),
      );
      final observed = expectLater(
        pending,
        throwsA(isA<BrainReviewConflict>()),
      );
      svc.discardZReport(preview);
      gate.complete([1, 0]);
      await observed;
      expect(await counts(), [0, 0, 0]);
    },
  );
  test('legacy cell vector mutation also prevents undo', () async {
    final svc = service();
    final receipt = await save(svc);
    await db.customStatement('UPDATE cells SET vector_json=? WHERE id=?', [
      '[0,1]',
      receipt.batch.cells.first.id,
    ]);
    await expectLater(
      svc.undoZReport(receipt),
      throwsA(isA<BrainReviewConflict>()),
    );
    expect(await counts(), [2, 0, 2]);
  });
  test(
    'changed selection cannot share or replay another save intent',
    () async {
      final gate = Completer<List<double>>();
      final svc = service(_Embedder(gate: gate));
      final preview = await svc.ingestZReport('SYNTHETIC', day: day);
      final first = {preview.cells.first.id};
      final second = {preview.cells.last.id};
      final pending = svc.confirmZReport(preview, first);
      await expectLater(
        svc.confirmZReport(preview, second),
        throwsA(isA<BrainReviewConflict>()),
      );
      gate.complete([1, 0]);
      await pending;
      await expectLater(
        svc.confirmZReport(preview, second),
        throwsA(isA<BrainReviewConflict>()),
      );
      expect(await counts(), [1, 0, 1]);
    },
  );
  test('concurrent services cannot save the same day-kind twice', () async {
    final first = save(service()).then((_) => true, onError: (_) => false);
    final second = save(service()).then((_) => true, onError: (_) => false);
    final results = await Future.wait([first, second]);
    expect(results.where((ok) => ok), hasLength(1));
    expect(await counts(), [2, 0, 2]);
  });
  test(
    'revocation inside transaction rolls back the whole insertion',
    () async {
      var checks = 0;
      final batch = BrainReviewBatch(
        cells: [manual('first', 'water', 1), manual('second', 'steps', 2)],
        vectors: {
          'first': [1, 0],
          'second': [1, 0],
        },
      );
      await expectLater(
        repo.insertReview(
          batch,
          checkCurrent: () {
            if (++checks == 4) throw const BrainReviewConflict();
          },
        ),
        throwsA(isA<BrainReviewConflict>()),
      );
      expect(await counts(), [0, 0, 0]);
    },
  );
  test(
    'ignored SQLite insert fails readback and rolls back dangling vectors',
    () async {
      await db.customStatement(
        "CREATE TRIGGER ignore_steps BEFORE INSERT ON cells WHEN NEW.kind='steps' BEGIN SELECT RAISE(IGNORE); END",
      );
      await expectLater(save(service()), throwsA(anything));
      expect(await counts(), [0, 0, 0]);
    },
  );
  test('ignored SQLite delete cannot report a successful partial undo', () async {
    final svc = service();
    final receipt = await save(svc);
    await db.customStatement(
      "CREATE TRIGGER ignore_delete BEFORE DELETE ON cells WHEN OLD.kind='steps' BEGIN SELECT RAISE(IGNORE); END",
    );
    await expectLater(svc.undoZReport(receipt), throwsA(anything));
    expect(await counts(), [2, 0, 2]);
    expect(receipt.undone, isFalse);
  });

  test('L2-173: a reviewed health number is not kept without the consent, and '
      'taken back also without it', () async {
    final svc = service();
    final preview = await svc.ingestZReport('water', day: day);
    final ids = preview.cells.map((c) => c.id).toSet();
    final gate = bindFakeHealthGate();
    await expectLater(
      svc.confirmZReport(preview, ids),
      throwsA(isA<HealthValueNotAllowed>()),
    );
    expect(await counts(), [0, 0, 0]);
    gate.yes = true;
    final receipt = await svc.confirmZReport(preview, ids);
    expect(await repo.cellCount(), ids.length);
    gate.open = false;
    await svc.undoZReport(receipt);
    expect(await counts(), [0, 0, 0]);
    expect(gate.asked, hasLength(2));
  });
}
