import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/integrations/brain_embedder.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/features/finance/domain/finance_entry_service.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/compute/import_model.dart';
import 'package:lifeos/features/import/domain/import_apply_service.dart';
import 'package:lifeos/features/import/domain/import_providers.dart';
import 'package:lifeos/features/onboarding/domain/onboarding_v2_seeder.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/data/repositories/daily_entry_repository.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';

Cell _cell([String id = 'synthetic-private-cell']) => Cell(
  id: id,
  family: CellFamily.measurement,
  domain: LifeDomain.health,
  kind: 'water',
  label: 'synthetic-private-label',
  occurredAt: DateTime(2026, 9, 13),
  recordedAt: DateTime(2026, 9, 13),
  provenance: Provenance.userStated,
  data: const {'value': 3, 'note': 'synthetic-private-note'},
);

/// Gecikmeli sahte gömme + çıkarıcı: [operation] ('embed' | 'extract')
/// çağrısında [release] verilene dek bekler; her çağrıyı sayar.
class _DelayedAi implements BrainEmbedder {
  _DelayedAi(this.operation);
  final String operation;
  final started = Completer<void>();
  final release = Completer<void>();
  int calls = 0;

  Future<void> _wait(String name) async {
    calls++;
    if (name != operation) return;
    if (!started.isCompleted) started.complete();
    await release.future;
  }

  @override
  Future<List<double>> embed(
    String text, {
    EmbeddingPurpose purpose = EmbeddingPurpose.document,
  }) async {
    await _wait('embed');
    return [1, 0];
  }

  Future<Map<String, Object?>> extract(String transcript) async {
    await _wait('extract');
    return {
      'metrics': [
        {
          'metricKind': 'water',
          'domain': 'health',
          'value': 3,
          'kind': 'total',
          'unit': 'L',
        },
      ],
    };
  }
}

class _DelayedHealth extends DailyEntryRepository {
  final started = Completer<void>();
  final release = Completer<void>();
  final entries = <DailyEntry>[];
  @override
  bool get isReady => true;
  @override
  List<DailyEntry> listEntriesByDate(
    DateTime date, {
    String module = 'health',
  }) => entries;
  @override
  Future<DailyEntry> addEntry(DailyEntry entry) async {
    if (!started.isCompleted) started.complete();
    await release.future;
    entries.add(entry);
    return entry;
  }
}

class _DelayedRepository extends DriftBrainRepository {
  _DelayedRepository(super.db, this.operation);
  final String operation;
  final started = Completer<void>();
  final release = Completer<void>();

  @override
  Future<void> upsertCell(Cell cell) async {
    if (operation == 'write') {
      started.complete();
      await release.future;
    }
    await super.upsertCell(cell);
  }

  @override
  Future<Cell?> cellById(String id) async {
    final result = await super.cellById(id);
    if (operation == 'read') {
      started.complete();
      await release.future;
    }
    return result;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final persistent in [false, true]) {
    test(
      'reset revokes all old handles; fresh CRUD remains usable ($persistent)',
      () async {
        final db = BrainDatabase(NativeDatabase.memory());
        final container = ProviderContainer(
          overrides: persistent ? persistentBrainOverrides(db) : [],
        );
        addTearDown(db.close);
        addTearDown(container.dispose);
        final repo = container.read(brainRepositoryProvider);
        final index = container.read(semanticIndexProvider);
        await repo.upsertCell(_cell());
        await index.put('orphan', [1, 0]);
        final first = container.read(brainSessionProvider);
        await container.read(brainSessionProvider.notifier).erase();
        expect(first.isCurrent, isFalse);
        final revoked = throwsA(isA<BrainOperationCancelled>());
        await expectLater(repo.upsertCell(_cell()), revoked);
        await expectLater(
          repo.upsertEdge(
            const Edge(
              id: 'edge',
              fromCellId: 'a',
              toCellId: 'b',
              type: EdgeType.temporal,
              weight: 1,
              confidence: 1,
              provenance: Provenance.userStated,
            ),
          ),
          revoked,
        );
        await expectLater(repo.cellById('x'), revoked);
        await expectLater(repo.queryCells(), revoked);
        await expectLater(repo.edgesOf('x'), revoked);
        await expectLater(repo.neighbors('x'), revoked);
        await expectLater(repo.removeCell('x'), revoked);
        await expectLater(repo.cellCount(), revoked);
        await expectLater(index.put('orphan', [1, 0]), revoked);
        await expectLater(index.remove('x'), revoked);
        await expectLater(index.nearest([1, 0]), revoked);
        await expectLater(index.size(), revoked);
        final fresh = container.read(brainRepositoryProvider);
        expect(await fresh.cellCount(), 0);
        expect(await container.read(semanticIndexProvider).size(), 0);
        await fresh.upsertCell(_cell('new-consented-cell'));
        expect((await fresh.queryCells()).single.id, 'new-consented-cell');
        await container.read(brainSessionProvider.notifier).erase();
        expect(await container.read(brainRepositoryProvider).cellCount(), 0);
      },
    );
  }

  for (final operation in ['embed', 'extract']) {
    test('late AI $operation cannot resurrect or publish private data', () async {
      final db = BrainDatabase(NativeDatabase.memory());
      final ai = _DelayedAi(operation);
      final container = ProviderContainer(
        overrides: [
          ...persistentBrainOverrides(db),
          brainEmbedderProvider.overrideWithValue(ai),
          // Explicit fixture: this suite tests embed/extract seam reset lifetimes
          // (no on-device model exists; LIFE-093). Production uses the separately
          // consented gateway; its lifetimes are covered in ai_gateway_test, not
          // silently routed through this fixture.
          brainServiceProvider.overrideWith(
            (ref) => BrainService(
              repo: ref.watch(brainRepositoryProvider),
              index: ref.watch(semanticIndexProvider),
              embedder: ref.watch(brainEmbedderProvider),
              extractor: ai.extract,
              checkCurrent: ref.watch(brainSessionProvider).checkCurrent,
            ),
          ),
        ],
      );
      addTearDown(db.close);
      addTearDown(container.dispose);
      final brain = container.read(brainServiceProvider);
      await brain.repo.upsertCell(_cell());
      await brain.index.put(_cell().id, [1, 0]);
      final Future<Object?> pending = switch (operation) {
        'embed' => brain.indexAndLink(_cell()),
        _ => brain.ingestZReport(
          'synthetic-private-input',
          day: DateTime(2026, 9, 13),
        ),
      };
      final rejected = expectLater(
        pending,
        throwsA(isA<BrainOperationCancelled>()),
      );
      await ai.started.future;
      await container.read(brainSessionProvider.notifier).erase();
      expect(
        ai.release.isCompleted,
        isFalse,
        reason: 'reset never waits for AI',
      );
      ai.release.complete();
      await rejected;
      expect(await db.select(db.cells).get(), isEmpty);
      expect(await db.select(db.edges).get(), isEmpty);
      expect(await db.select(db.vectors).get(), isEmpty);
      final calls = ai.calls;
      await expectLater(
        brain.ingestZReport('old-handle', day: DateTime(2026, 9, 13)),
        throwsA(isA<BrainOperationCancelled>()),
      );
      await expectLater(
        brain.indexAndLink(_cell()),
        throwsA(isA<BrainOperationCancelled>()),
      );
      expect(
        ai.calls,
        calls,
        reason: 'revoked handle cannot start more inference',
      );
      final fresh = container.read(brainServiceProvider);
      await fresh.repo.upsertCell(_cell());
      await fresh.indexAndLink(_cell());
      expect(await fresh.index.size(), 1);
      final preview = await fresh.ingestZReport(
        'new-request',
        day: DateTime(2026, 9, 13),
      );
      expect(preview.cells, hasLength(1));
    });
  }

  for (final operation in ['read', 'write']) {
    test(
      'reset drains actual SQLite $operation then rejects old result',
      () async {
        final db = BrainDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        await DriftBrainRepository(db).upsertCell(_cell());
        final raw = _DelayedRepository(db, operation);
        final store = BrainStore(
          repository: raw,
          index: DriftSemanticIndex(db),
          erase: db.eraseAll,
        );
        addTearDown(store.dispose);
        final old = store.session;
        final pending = operation == 'read'
            ? old.repository.cellById(_cell().id)
            : old.repository.upsertCell(_cell('late-write'));
        final rejected = expectLater(
          pending,
          throwsA(isA<BrainOperationCancelled>()),
        );
        await raw.started.future;
        var erased = false;
        final reset = store.erase().then((_) => erased = true);
        expect(old.isCurrent, isFalse);
        await expectLater(
          store.session.repository.cellCount(),
          throwsA(isA<BrainOperationCancelled>()),
        );
        await Future<void>.delayed(Duration.zero);
        expect(erased, isFalse);
        raw.release.complete();
        await rejected;
        await reset;
        expect(await db.select(db.cells).get(), isEmpty);
      },
    );
  }

  test(
    'delete error rolls back all three tables; explicit retry clears them',
    () async {
      final db = BrainDatabase(NativeDatabase.memory());
      final container = ProviderContainer(
        overrides: persistentBrainOverrides(db),
      );
      addTearDown(db.close);
      addTearDown(container.dispose);
      await container.read(brainRepositoryProvider).upsertCell(_cell());
      await container.read(semanticIndexProvider).put(
        'synthetic-private-cell',
        [1, 0],
      );
      await db.customStatement(
        "INSERT INTO edges (id,from_cell_id,to_cell_id,type,weight,confidence,provenance) VALUES ('edge','a','b','temporal',1,1,'userStated')",
      );
      await db.customStatement(
        "CREATE TRIGGER deny_reset BEFORE DELETE ON cells BEGIN SELECT RAISE(ABORT, 'synthetic failure'); END;",
      );
      await expectLater(
        container.read(brainSessionProvider.notifier).erase(),
        throwsA(anything),
      );
      expect(await container.read(brainRepositoryProvider).cellCount(), 1);
      expect(await container.read(semanticIndexProvider).size(), 1);
      expect(await db.select(db.edges).get(), hasLength(1));
      await db.customStatement('DROP TRIGGER deny_reset');
      await container.read(brainSessionProvider.notifier).erase();
      expect(await db.select(db.cells).get(), isEmpty);
      expect(await db.select(db.edges).get(), isEmpty);
      expect(await db.select(db.vectors).get(), isEmpty);
    },
  );

  for (final mood in [false, true]) {
    test(
      'import cannot reacquire erased Brain while batch finance awaits ($mood)',
      () async {
        final appDb = AppDatabase.forTesting(NativeDatabase.memory());
        final db = BrainDatabase(NativeDatabase.memory());
        addTearDown(appDb.close);
        addTearDown(db.close);
        final started = Completer<void>();
        final release = Completer<void>();
        final finance = FinanceEntryService((_) async {
          if (!started.isCompleted) started.complete();
          await release.future;
        }, (_) async {});
        final container = ProviderContainer(
          overrides: [
            ...persistentBrainOverrides(db),
            appDatabaseProvider.overrideWithValue(appDb),
            financeEntryServiceProvider.overrideWithValue(finance),
          ],
        );
        addTearDown(container.dispose);
        final service = container.read(importApplyServiceProvider);
        final date = DateTime(2026, 9, 13);
        final plan = ImportPlan([
          ImportPlanItem(
            row: ImportRow(
              kind: mood
                  ? ImportRowKind.financeIncome
                  : ImportRowKind.financeExpense,
              date: date,
              sourceLine: 1,
              amount: 12,
            ),
            decision: ImportRowDecision.apply,
          ),
          if (mood)
            ImportPlanItem(
              row: ImportRow(
                kind: ImportRowKind.mood,
                date: date,
                sourceLine: 2,
                mood: 4,
                note: 'synthetic-private-import',
              ),
              decision: ImportRowDecision.apply,
            ),
        ]);
        final pending = service
            .apply(plan)
            .then<Object?>(
              (result) => result,
              onError: (Object error, StackTrace _) => error,
            );
        await started.future;
        await container.read(brainSessionProvider.notifier).erase();
        release.complete();
        expect(await pending, isA<BrainOperationCancelled>());
        expect(await db.select(db.cells).get(), isEmpty);
        final fresh = container.read(importApplyServiceProvider);
        expect((await fresh.apply(plan)).written, mood ? 2 : 1);
        expect(await db.select(db.cells).get(), hasLength(1));
      },
    );
  }

  test(
    'onboarding first water cannot late-bind a new Brain after reset',
    () async {
      final appDb = AppDatabase.forTesting(NativeDatabase.memory());
      final db = BrainDatabase(NativeDatabase.memory());
      addTearDown(appDb.close);
      addTearDown(db.close);
      final health = _DelayedHealth();
      final container = ProviderContainer(
        overrides: [
          ...persistentBrainOverrides(db),
          appDatabaseProvider.overrideWithValue(appDb),
          dailyEntryRepositoryProvider.overrideWithValue(health),
        ],
      );
      addTearDown(container.dispose);
      final seeder = container.read(onboardingV2SeederProvider);
      final pending = seeder.logFirstWater(cups: 2);
      await health.started.future;
      await container.read(brainSessionProvider.notifier).erase();
      health.release.complete();
      await pending;
      expect(await db.select(db.cells).get(), isEmpty);
      expect(health.entries.single.value, 500);
      expect(
        (await appDb.select(appDb.healthDailyLogs).get()).single.waterMl,
        500,
      );
      // The independent first-water same-day SQL upsert defect is tracked in
      // RELEASE-155-QUALITY-QUEUE.md; this test owns only the Brain lifetime.
      expect(
        identical(container.read(onboardingV2SeederProvider), seeder),
        isFalse,
      );
    },
  );

  test(
    'committed erasure survives actual SQLite file close and reopen',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'lifeos-brain-reset-',
      );
      final file = File('${directory.path}/brain.sqlite');
      var db = BrainDatabase(NativeDatabase(file));
      var container = ProviderContainer(
        overrides: persistentBrainOverrides(db),
      );
      try {
        await container.read(brainRepositoryProvider).upsertCell(_cell());
        await container.read(semanticIndexProvider).put('orphan', [1, 0]);
        await container.read(brainSessionProvider.notifier).erase();
        container.dispose();
        await db.close();
        db = BrainDatabase(NativeDatabase(file));
        container = ProviderContainer(overrides: persistentBrainOverrides(db));
        expect(
          await container.read(brainRepositoryProvider).queryCells(),
          isEmpty,
        );
        expect(await container.read(semanticIndexProvider).size(), 0);
        expect(await db.select(db.edges).get(), isEmpty);
        await container
            .read(brainRepositoryProvider)
            .upsertCell(_cell('new-record'));
        container.dispose();
        await db.close();
        db = BrainDatabase(NativeDatabase(file));
        container = ProviderContainer(overrides: persistentBrainOverrides(db));
        expect(
          (await container.read(brainRepositoryProvider).queryCells())
              .single
              .id,
          'new-record',
        );
      } finally {
        container.dispose();
        await db.close();
        await directory.delete(
          recursive: true,
        ); // Only this test's created fixture.
      }
    },
  );

  test('silent ignored DELETE fails readback instead of false success', () async {
    final db = BrainDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final container = ProviderContainer(
      overrides: persistentBrainOverrides(db),
    );
    addTearDown(container.dispose);
    await container.read(brainRepositoryProvider).upsertCell(_cell());
    await container.read(semanticIndexProvider).put('synthetic-private-cell', [
      1,
      0,
    ]);
    await db.customStatement(
      'CREATE TRIGGER ignore_delete BEFORE DELETE ON cells BEGIN SELECT RAISE(IGNORE); END;',
    );
    await expectLater(
      container.read(brainSessionProvider.notifier).erase(),
      throwsStateError,
    );
    expect(await container.read(brainRepositoryProvider).cellCount(), 1);
    expect(await container.read(semanticIndexProvider).size(), 1);
  });

  test('container disposal revokes captured Brain service', () async {
    final container = ProviderContainer();
    final brain = container.read(brainServiceProvider);
    container.dispose();
    await expectLater(
      brain.repo.upsertCell(_cell()),
      throwsA(isA<BrainOperationCancelled>()),
    );
    await expectLater(
      brain.ingestZReport('old', day: DateTime(2026, 9, 13)),
      throwsA(isA<BrainOperationCancelled>()),
    );
    await expectLater(
      brain.indexAndLink(_cell()),
      throwsA(isA<BrainOperationCancelled>()),
    );
  });

  test(
    'quick capture cannot obtain a new Brain handle after finance await',
    () async {
      final started = Completer<void>();
      final release = Completer<void>();
      var financeWrites = 0;
      final finance = FinanceEntryService((_) async {
        if (!started.isCompleted) started.complete();
        await release.future;
      }, (_) async => financeWrites++);
      final container = ProviderContainer(
        overrides: [financeEntryServiceProvider.overrideWithValue(finance)],
      );
      addTearDown(container.dispose);
      final old = container.read(quickCaptureApplyProvider);
      const entries = [
        CapturedEntry(
          type: CaptureType.expense,
          amount: 12,
          raw: 'synthetic-private-old-input',
        ),
      ];
      final pending = old.apply(entries, DateTime(2026, 9, 13));
      // Collect either result immediately, so the expected cancelled path has
      // no unhandled asynchronous error while the reset is running.
      final settled = pending.then<Object?>(
        (value) => value,
        onError: (Object error, StackTrace _) => error,
      );
      await started.future;
      await container.read(brainSessionProvider.notifier).erase();
      release.complete();
      final result = await settled;
      expect(await container.read(brainRepositoryProvider).cellCount(), 0);
      expect(result, isA<BrainOperationCancelled>());
      expect(
        financeWrites,
        1,
        reason: 'dedicated Brain reset leaves unrelated finance data intact',
      );
      final fresh = container.read(quickCaptureApplyProvider);
      expect(await fresh.apply(entries, DateTime(2026, 9, 13)), 1);
      expect(await container.read(brainRepositoryProvider).cellCount(), 1);
    },
  );
}
