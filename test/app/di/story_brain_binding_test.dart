// L2-100 — water and sleep saved from a story reach the brain's day cell the
// insights read: bound by the real start of the write gate, derived from the
// stored day entries. Invented values only.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/story_brain_binding.dart';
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
import 'package:lifeos/features/brain/capture_brain_bridge.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/story_day_cells.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/data/repositories/daily_entry_repository.dart';
import 'package:lifeos/features/today/domain/capture_finance_once.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
