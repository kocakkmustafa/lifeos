// L2-100 — water and sleep saved from a story reach the brain's day cell the
// insights read: bound by the real start of the write gate, derived from the
// stored day entries. Invented values only.
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/story_brain_binding.dart';
import 'package:lifeos/app/di/today_providers.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/capture_brain_bridge.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_id_scope.dart';
import 'package:lifeos/features/brain/data/brain_owner_move.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/mcp_access.dart';
import 'package:lifeos/features/brain/story_day_cells.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/data/repositories/daily_entry_repository.dart';
import 'package:lifeos/features/today/domain/capture_finance_once.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/ai_answer_confirmed.dart';
import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late StoryKinds kinds;
  late BrainDatabase brain;
  late BrainStore store;
  const a = storyBindingOwnerA;
  final day = DateTime(2026, 12, 23);
  const water = 'water:2026-12-23';
  const sleep = 'sleep:2026-12-23';

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      MemoryCategoryPreferences.key('health'): true,
    });
    await h.setUp();
    brain = BrainDatabase(NativeDatabase.memory());
    store = BrainStore(
      repository: DriftBrainRepository(brain),
      index: DriftSemanticIndex(brain),
      erase: brain.eraseAll,
      legacyClaimant: (o) => o,
    );
    kinds = StoryKinds.forTest([MeasureKind()]);
  });
  tearDown(() async {
    unbindStoryBrain();
    await storyBrainSettled();
    await store.close();
    await brain.close();
    await h.tearDown();
  });

  Future<Cell?> cell(String id) async {
    await storyBrainSettled();
    return store.session.repository.cellById(id);
  }

  Future<num?> value(String id) async =>
      (await cell(id))?.data['value'] as num?;

  Future<StripItem> say(String text, {String id = 'in-1'}) async {
    final saved = await h
        .commit(kinds)
        .choose(
          h.items(kinds, text, id: id).single,
          ownerRefNow: a,
          now: h.now,
        );
    expect(saved.state, StripItemState.saved, reason: '${saved.note}');
    return saved;
  }

  Future<void> answer(bool on) async => MemoryCategoryPreferences.write(
    await SharedPreferences.getInstance(),
    'health',
    on,
  );

  Future<DailyEntry> onlyEntry() async {
    final repo = DailyEntryRepository();
    await repo.ensureBoxOpen();
    return repo.listEntriesByDate(day).single;
  }

  /// One write of the story port, as the strip makes it for [source].
  Future<void> write(
    WriteOp op,
    String id,
    Quantity q, {
    MeasureType type = MeasureType.water,
    WriteSource source = WriteSource.ui,
  }) async {
    final r = await MeasureEntryPorts.current!.writeEntry(
      KindWriteContext(
        ownerRef: a,
        key: 'k-${op.name}-$id-${q.value}',
        recordId: id,
        source: source,
        occurredAt: h.now,
        gate: JournaledWriters.current!,
        op: op,
        replaces: op == WriteOp.create ? null : id,
      ),
      type: type,
      value: q,
      day: '2026-12-23',
    );
    expect(r.error, isNull);
  }

  Future<void> change(WriteOp op, String id, Quantity q) async {
    final r = await MeasureEntryPorts.current!.writeEntry(
      KindWriteContext(
        ownerRef: a,
        key: 'k-${op.name}',
        recordId: id,
        source: WriteSource.ui,
        occurredAt: h.now,
        gate: JournaledWriters.current!,
        op: op,
        replaces: id,
      ),
      type: MeasureType.water,
      value: q,
      day: '2026-12-23',
    );
    expect(r.error, isNull);
  }

  test('L2-175: a day value that holds an entry of a source says so, until '
      'that entry is gone; what the person said does not', () async {
    Quantity ml(double v) => Quantity(v, MeasureType.water.unit);
    await write(WriteOp.create, 'own', ml(300));
    expect((await cell(water))!.data, isNot(contains(kCellHoldsImported)));
    await write(WriteOp.create, 'src', ml(200), source: WriteSource.import);
    expect((await cell(water))!.data[kCellHoldsImported], isTrue);
    expect(await value(water), 500);
    expect(
      await mcpPlatformHealthKinds([(await cell(water))!], (_) async => false),
      contains('water'),
    );
    await write(WriteOp.delete, 'src', ml(200));
    expect((await cell(water))!.data, isNot(contains(kCellHoldsImported)));
    expect(await value(water), 300);
    // The person's own value replaced by the one of a source.
    await write(WriteOp.update, 'own', ml(400), source: WriteSource.import);
    expect((await cell(water))!.data[kCellHoldsImported], isTrue);
    // Sleep too.
    await write(
      WriteOp.create,
      'night',
      Quantity(420, MeasureType.sleep.unit),
      type: MeasureType.sleep,
      source: WriteSource.import,
    );
    expect((await cell(sleep))!.data[kCellHoldsImported], isTrue);
    // A normal quick entry on top keeps what the sum holds.
    await CaptureBrainBridge(
      store.session.repository,
      (_) async {},
    ).ingest(CaptureType.water, 50, day);
    expect(await value(water), 450);
    expect((await cell(water))!.data[kCellHoldsImported], isTrue);
  });

  test(
    'L2-175: the same amount given again by a source is marked too',
    () async {
      Quantity ml(double v) => Quantity(v, MeasureType.water.unit);
      await write(WriteOp.create, 'own', ml(300));
      await write(WriteOp.update, 'own', ml(300), source: WriteSource.import);
      expect(await value(water), 300);
      expect((await cell(water))!.data[kCellHoldsImported], isTrue);
      Quantity night() => Quantity(420, MeasureType.sleep.unit);
      await write(WriteOp.create, 'n', night(), type: MeasureType.sleep);
      expect((await cell(sleep))!.data, isNot(contains(kCellHoldsImported)));
      await write(
        WriteOp.update,
        'n',
        night(),
        type: MeasureType.sleep,
        source: WriteSource.import,
      );
      expect((await cell(sleep))!.data[kCellHoldsImported], isTrue);
    },
  );

  test('L2-175: two water days joined keep the mark of either', () {
    Cell c(num value, Map<String, num> story, {bool imported = false}) => Cell(
      id: water,
      family: CellFamily.measurement,
      domain: LifeDomain.health,
      kind: 'water',
      label: 'water',
      occurredAt: day,
      recordedAt: day,
      provenance: Provenance.userStated,
      data: {
        'value': value,
        'story': story,
        if (imported) kCellHoldsImported: true,
      },
    );
    Object? mark(Cell moving, Cell own) =>
        joinStoryWater(moving, own)!.data[kCellHoldsImported];
    final plain = c(200, {'s-1': 200});
    expect(mark(c(300, {}), plain), isNull);
    expect(mark(c(300, {}), c(200, {'s-1': 200}, imported: true)), isTrue);
    expect(mark(c(300, {'s-2': 300}, imported: true), plain), isTrue);
  });

  test(
    'a saved water counts once, again after a retry and a new start',
    () async {
      await say('dün 2 litre su içtim');
      expect(await value(water), 2000);
      await say('dün 300 ml su içtim', id: 'in-2');
      expect(await value(water), 2300);
      await h
          .commit(kinds)
          .choose(
            h.items(kinds, 'dün 2 litre su içtim').single,
            ownerRefNow: a,
            now: h.now,
          );
      bindStoryBrain();
      expect(await value(water), 2300);
    },
  );

  test('AI on: water and sleep saved from the AI card reach the day cell '
      'through the real writer, beside a story, once each', () async {
    await say('dün 300 ml su içtim');
    final c = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(h.db)],
    );
    addTearDown(c.dispose);
    final applied = await c
        .read(aiEntryApplyServiceProvider)
        .applyConfirmed(
          const AiParseResult(
            confidence: 1,
            actions: [
              AiAction(
                type: 'health_log',
                date: '2026-12-23',
                data: {'water_ml': 500, 'sleep_hours': 7},
              ),
            ],
          ),
        );
    expect(applied, 1);
    expect(await value(water), 800);
    expect(await value(sleep), 7);
    // A new start counts nothing twice.
    unbindStoryBrain();
    bindStoryBrain();
    expect(await value(water), 800);
    expect(await value(sleep), 7);
  });

  test('undo takes it back; nothing left is no cell', () async {
    final saved = await say('dün 2 litre su içtim');
    expect(await value(water), 2000);
    await h.commit(kinds).undo(saved, ownerRefNow: a);
    expect(await cell(water), isNull);
  });

  test('a correction replaces the amount, a deletion takes it out', () async {
    await say('dün 2 litre su içtim');
    final id = (await onlyEntry()).id;
    await change(WriteOp.update, id, const Quantity(500, 'ml'));
    expect(await value(water), 500);
    await change(WriteOp.delete, id, const Quantity(500, 'ml'));
    expect(await cell(water), isNull);
  });

  test(
    'a cut between the entry and the cell is finished by the next start',
    () async {
      unbindStoryBrain();
      await say('dün 2 litre su içtim');
      expect(await cell(water), isNull);
      bindStoryBrain();
      expect(await value(water), 2000);
    },
  );

  test('health memory unanswered or off learns nothing; what was taken back '
      'still goes; the answer yes reaches the stored entries', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(MemoryCategoryPreferences.key('health'));
    final saved = await say('dün 2 litre su içtim');
    expect(await cell(water), isNull);
    await answer(true);
    expect(await value(water), 2000);
    await answer(false);
    await say('dün 300 ml su içtim', id: 'in-2');
    expect(await value(water), 2000);
    await h.commit(kinds).undo(saved, ownerRefNow: a);
    expect(await cell(water), isNull);
  });

  test('learning switched off adds nothing', () async {
    await MemoryLearningPreference.write(
      await SharedPreferences.getInstance(),
      false,
    );
    await say('dün 2 litre su içtim');
    expect(await cell(water), isNull);
  });

  test('another account sees and gets nothing', () async {
    await say('dün 2 litre su içtim');
    expect(await value(water), 2000);
    ScopeService.setCurrentUserId('user-b');
    HealthEntryStore.changed();
    expect(await cell(water), isNull);
    ScopeService.setCurrentUserId('user-a');
    HealthEntryStore.changed();
    expect(await value(water), 2000);
  });

  test(
    'sleep: the last one said is the day; undo gives the one before',
    () async {
      await say('dün 6 saat uyudum');
      expect(await value(sleep), 6);
      final saved = await say('dün 8 saat uyudum', id: 'in-2');
      expect(await value(sleep), 8);
      await h.commit(kinds).undo(saved, ownerRefNow: a);
      expect(await value(sleep), 6);
    },
  );

  test('sleep: a newer quick entry decides the day; when it is gone the '
      'story decides again', () async {
    await say('dün 6 saat uyudum');
    expect(await value(sleep), 6);
    final repo = DailyEntryRepository();
    await repo.ensureBoxOpen();
    final quick = await repo.addEntry(
      DailyEntry(
        date: day,
        trackerType: TrackerTypes.sleepTstMin,
        value: 480,
        unit: 'dk',
        source: 'quick_capture',
        createdAt: DateTime.now().add(const Duration(minutes: 1)),
      ),
    );
    await CaptureBrainBridge(
      store.session.repository,
      (_) async {},
    ).ingest(CaptureType.sleep, 8, day);
    HealthEntryStore.changed();
    expect(await value(sleep), 8);
    await repo.deleteEntry(quick.id);
    await store.session.repository.removeCell(sleep);
    HealthEntryStore.changed();
    expect(await value(sleep), 6);
  });

  test('after a reset of the brain old entries are not learned again, new '
      'ones are', () async {
    final before = await say('dün 2 litre su içtim');
    await say('dün 6 saat uyudum', id: 'in-s');
    expect(await value(water), 2000);
    final container = ProviderContainer(
      overrides: [brainStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
    await StoryShareReset.mark(DateTime.now()); // as the reset screen does
    await container.read(brainSessionProvider.notifier).erase();
    HealthEntryStore.changed();
    expect(await cell(water), isNull);
    bindStoryBrain();
    expect(await cell(water), isNull);
    expect(await cell(sleep), isNull);
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await say('dün 300 ml su içtim', id: 'in-2');
    expect(await value(water), 300);
    await h.commit(kinds).undo(before, ownerRefNow: a);
    expect(await value(water), 300);
  });

  test('health memory off: a sleep of another way in never enters through '
      'the story', () async {
    final saved = await say('dün 6 saat uyudum');
    expect(await value(sleep), 6);
    await answer(false);
    final repo = DailyEntryRepository();
    await repo.ensureBoxOpen();
    await repo.addEntry(
      DailyEntry(
        date: day,
        trackerType: TrackerTypes.sleepTstMin,
        value: 480,
        unit: 'dk',
        source: 'ai_chat',
        createdAt: DateTime.now().add(const Duration(minutes: 1)),
      ),
    );
    HealthEntryStore.changed();
    expect(await value(sleep), 6);
    await h.commit(kinds).undo(saved, ownerRefNow: a);
    expect(await cell(sleep), isNull);
  });

  test('the answer no in the middle of a run stops it', () async {
    final at = DateTime(2026, 12, 24);
    var asked = 0;
    await StoryDayCells(
      repo: store.session.repository,
      mayLearn: () async => asked++ == 0,
      learnFrom: null,
      entries: () async => [
        for (final d in ['2026-12-20', '2026-12-21'])
          (
            id: d,
            day: d,
            kind: 'water',
            amount: 100.0,
            story: true,
            imported: false,
            createdAt: at,
          ),
      ],
      checkCurrent: () {},
    ).settle();
    final written = [
      for (final d in ['2026-12-20', '2026-12-21'])
        if (await cell('water:$d') != null) d,
    ];
    expect(asked, 2);
    expect(written, hasLength(1));
  });

  test("the guest's water day joins an account day that holds only what "
      'stories said; another day of the account stays its own', () {
    Cell c(String id, num value, Map<String, num> story, String owner) => Cell(
      id: id,
      family: CellFamily.measurement,
      domain: LifeDomain.health,
      kind: 'water',
      label: 'water',
      occurredAt: day,
      recordedAt: day,
      provenance: Provenance.userStated,
      data: {
        'value': value,
        'source': 'quick_capture',
        'story': story,
        BrainCellOwnership.ownerKey: owner,
      },
    );
    BrainOwnerMovePlan plan(Cell own) => planBrainOwnerMove(
      cells: [
        c(water, 2250, {'s-1': 2000}, 'guest'),
        own,
      ],
      edges: const [],
      from: 'guest',
      to: a,
      legacyClaimant: null,
    );
    final scoped = BrainIdScope.scoped(a, water);
    final joined = plan(c(scoped, 2300, {'s-1': 2000, 's-2': 300}, a));
    expect(joined.cells.values.single.id, scoped);
    expect(joined.cells.values.single.data['value'], 2550);
    expect(joined.cells.values.single.data['story'], {'s-1': 2000, 's-2': 300});
    expect(joined.erasedCells.keys, [scoped]);
    final kept = plan(c(scoped, 2100, {'s-1': 2000}, a));
    expect(kept.cells, isEmpty);
    expect(kept.keptCells, 1);
  });

  test('beside a quick capture: both count, and each goes alone', () async {
    final repo = DailyEntryRepository();
    await repo.ensureBoxOpen();
    final bridge = CaptureBrainBridge(store.session.repository, (_) async {});
    Future<void> quick(double ml, {bool fresh = true}) => captureWaterCellOnce(
      cellId: water,
      amount: ml,
      fresh: fresh,
      cell: store.session.repository.cellById,
      quickEntries: () async => [
        for (final e in repo.listEntriesByDate(day))
          if (captureWaterSources.contains(e.source)) e,
      ],
      put: store.session.repository.upsertCell,
      add: (v) => bridge.ingest(CaptureType.water, v, day),
    );
    Future<DailyEntry> entry(double ml) => repo.addEntry(
      DailyEntry(
        date: day,
        trackerType: TrackerTypes.hydrationMl,
        value: ml,
        unit: 'ml',
        source: 'quick_capture',
      ),
    );

    final first = await entry(250);
    await quick(250);
    final saved = await say('dün 2 litre su içtim');
    expect(await value(water), 2250);
    await entry(100);
    await quick(100);
    expect(await value(water), 2350);
    // A plain addition by the bridge keeps the story's share apart.
    await bridge.ingest(CaptureType.water, 50, day);
    expect(storyShareOf(await cell(water)), 2000);
    expect(await value(water), 2400);
    await repo.deleteEntry(first.id);
    await quick(0, fresh: false);
    expect(await value(water), 2100);
    await h.commit(kinds).undo(saved, ownerRefNow: a);
    expect(await value(water), 100);
    expect((await cell(water))!.data.containsKey(kStoryShare), isFalse);
  });
}
