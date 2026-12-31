// A record erased for good leaves the protected copy of the old store too
// (L2-031, L2-045). The real start of the gate, real boxes, the real copy;
// invented data only.

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/legacy_copy_runtime.dart';
import 'package:lifeos/app/di/legacy_hold_erasure_binding.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/tracker_erasure_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/repositories/journal_gate_writer.dart';
import 'package:lifeos/data/repositories/legacy_copy_brain.dart';
import 'package:lifeos/data/repositories/legacy_copy_sources.dart';
import 'package:lifeos/data/repositories/legacy_copy_store.dart';
import 'package:lifeos/data/repositories/lifestyle_gate_writer.dart';
import 'package:lifeos/domain/migration/legacy_copy_plan.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();

  Future<void> tracker(String id, {bool archived = true}) =>
      HiveService.writeTracker(
        id,
        Tracker(
          id: id,
          title: 'Title of $id',
          icon: 'category',
          colorHex: '#5B8DEF',
          sortOrder: 0,
          isArchived: archived,
          valueType: TrackerValueType.numeric,
          unit: 'count',
          createdAtEpochMs: 100,
          updatedAtEpochMs: 200,
        ).toMap(),
      );

  Future<void> entry(String id, String trackerId) =>
      HiveService.writeTrackerEntry(
        id,
        TrackerEntry(
          id: id,
          trackerId: trackerId,
          occurredAt: DateTime(2026, 9, 13),
          entryDate: DateTime(2026, 9, 13),
          valueNum: 7,
          note: 'Note of $id',
          createdAtEpochMs: 100,
          updatedAtEpochMs: 200,
          isDeleted: false,
        ).toMap(),
      );

  Future<void> copy() async {
    final r = await LegacyCopier(
      h.db,
      moneyOf: legacyCopyMoney,
    ).run(await legacyCopySources(h.db));
    expect(r.sources, isNotEmpty);
  }

  Future<Map<String, String>> held() async => {
    for (final r
        in await h.db
            .customSelect(
              'SELECT owner_ref, source_ref, payload '
              'FROM legacy_holds',
            )
            .get())
      '${r.read<String>('owner_ref')} ${r.read<String>('source_ref')}': r
          .read<String>('payload'),
  };

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await h.setUp();
    // An app that ran before: its device-wide marks are there.
    await HiveService.writeAppMeta({'schemaVersion': 1});
    // The other account uses the same ids.
    ScopeService.setCurrentUserId('acct-b');
    await tracker('t1');
    await entry('e1', 't1');
    ScopeService.setCurrentUserId('acct-a');
  });

  tearDown(h.tearDown);

  test('an erased tracker takes its own copy and those of its entries and '
      'plans; everything else stays held as it was', () async {
    await tracker('t1');
    await entry('e1', 't1');
    await HiveService.writeTrackerPlan('p1', {
      'id': 'p1',
      'trackerId': 't1',
      'title': 'Plan of t1',
    });
    await tracker('t2');
    await entry('e2', 't2');
    // Deleted the ordinary way before the copy is asked again: its tracker
    // is what is erased for good later.
    await entry('e-old', 't1');
    await copy();
    await HiveService.deleteTrackerEntry('e-old');
    final before = await held();
    expect(before.keys.where((k) => k.startsWith('acct:acct-a')), hasLength(6));

    await TrackerErasureService.deleteArchived(['t1']);

    final gone = before.keys.toSet().difference((await held()).keys.toSet());
    expect(gone, {
      'acct:acct-a hive/lifeos_categories/s:acct-a::t1',
      'acct:acct-a hive/lifeos_category_entries/s:acct-a::e1',
      'acct:acct-a hive/lifeos_category_entries/s:acct-a::e-old',
      'acct:acct-a hive/lifeos_category_plans/s:acct-a::p1',
    });
    final after = await held();
    for (final k in after.keys) {
      expect(after[k], before[k], reason: k);
    }
  });

  test('a lifestyle record erased for good leaves the copy', () async {
    await LifestyleGateWriter.write('walk-1', {'id': 'walk-1', 'n': 'Walk'});
    await LifestyleGateWriter.write('walk-2', {'id': 'walk-2', 'n': 'Run'});
    await copy();
    await LifestyleGateWriter.erase('walk-1');
    final keys = (await held()).keys;
    expect(keys.where((k) => k.contains('walk-1')), isEmpty);
    expect(keys.where((k) => k.contains('walk-2')), hasLength(1));
  });

  test('an ordinary deletion keeps the copy: it is the way back', () async {
    await tracker('t2');
    await entry('e2', 't2');
    await copy();
    final before = await held();
    await HiveService.deleteTrackerEntry('e2');
    expect(await held(), before);
  });

  test('a journal entry erased for good leaves the held list; the other '
      'entries stay in it', () async {
    await putJournalListInScope('acct-a', [
      {'id': 'j1', 'text': 'First words'},
      {'id': 'j2', 'text': 'Second words'},
    ]);
    await putJournalListInScope('acct-b', [
      {'id': 'j1', 'text': 'Words of b'},
    ]);
    await copy();
    await JournalGateWriter.erase('acct-a', (e) => e['id'] == 'j1');
    final after = await held();
    final mine = after['acct:acct-a hive/lifeos/s:acct-a::journal_entries']!;
    expect(mine, isNot(contains('First words')));
    expect(mine, contains('Second words'));
    expect(
      after['acct:acct-b hive/lifeos/s:acct-b::journal_entries'],
      contains('Words of b'),
    );
  });

  test('a conflict record of the erased one leaves the copy; one of another '
      'account with the same id stays', () async {
    await tracker('t1');
    for (final scope in ['acct-a', 'acct-b']) {
      await HiveService.conflictAudits!.add({
        'id': 'c-$scope',
        'scope': scope,
        'entityId': 't1',
        'localSnapshot': {'id': 't1', 'title': 'Earlier title $scope'},
      }, now: DateTime.now().millisecondsSinceEpoch);
    }
    await copy();
    expect('${await held()}', contains('Earlier title acct-a'));
    await TrackerErasureService.deleteArchived(['t1']);
    expect('${await held()}', isNot(contains('Earlier title acct-a')));
    expect('${await held()}', contains('Earlier title acct-b'));
  });

  test('an old record that names nobody: only the erasure of the owner of '
      'such records reaches its copy', () async {
    final box = Hive.box<Map>('lifeos_lifestyle');
    await box.put('walk-1', {'id': 'walk-1', 'n': 'Bare walk'});
    await copy();
    await box.delete('walk-1');
    Future<bool> stands() async =>
        (await held()).containsKey(' hive/lifeos_lifestyle/s:walk-1');
    // Nobody claimed the device yet: such records are the guest's.
    await RecordErasureHook.erased('walk-1', ownerRef: 'acct:acct-a');
    expect(await stands(), isTrue);
    await RecordErasureHook.erased('walk-1', ownerRef: 'guest');
    expect(await stands(), isFalse);
  });

  test('the sentence a record was told in, and a memory whose time is over, '
      'leave the copy', () async {
    await h.db.customStatement(
      'INSERT INTO capture_candidates (id, owner_ref, kind, raw_text, source, '
      'confidence, fingerprint, created_at, confirmed_at) '
      "VALUES ('cand-1', 'acct:acct-a', 'expense', 'told words', "
      "'user_manual', 1.0, 'f', 1, 1)",
    );
    final facts = MemoryFactsService();
    final fact = await facts.add(content: 'Remembered words');
    await copy();
    expect('${await held()}', contains('told words'));
    expect('${await held()}', contains('Remembered words'));

    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(h.db)],
    );
    addTearDown(container.dispose);
    await container
        .read(captureEraseStoresProvider)
        .removeCandidate('cand-1', 'acct:acct-a');
    expect('${await held()}', isNot(contains('told words')));

    // Deleted, it can still come back; after its time it is gone for good.
    expect(await facts.delete(fact.id), isTrue);
    expect('${await held()}', contains('Remembered words'));
    final box = HiveService.aiMemoryFactsBox()!;
    final key = box.keys.singleWhere((k) => '$k'.contains(fact.id));
    await box.put(key, {
      ...box.get(key)!,
      'deletedAt': DateTime.now()
          .subtract(const Duration(days: 60))
          .toIso8601String(),
    });
    expect(await facts.purgeExpiredDeletions(), 1);
    expect('${await held()}', isNot(contains('Remembered words')));
  });

  group('the brain', () {
    late BrainDatabase brain;
    late BrainStore store;

    setUp(() {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      brain = BrainDatabase(NativeDatabase.memory());
      final owner = BrainPersistenceOwner(
        brain,
        BrainStorageMode.encrypted,
        null,
      );
      LegacyLiveValues.brain = () => owner;
      store = BrainStore(
        repository: DriftBrainRepository(brain),
        index: DriftSemanticIndex(brain),
        erase: brain.eraseAll,
        legacyClaimant: (_) => null,
      );
    });
    tearDown(() async {
      LegacyLiveValues.brain = null;
      await brain.close();
    });

    Cell cell(String id, String label) => Cell(
      id: id,
      family: CellFamily.concept,
      domain: LifeDomain.health,
      kind: 'mood',
      label: label,
      occurredAt: DateTime.utc(2026, 9, 13),
      recordedAt: DateTime.utc(2026, 9, 13),
      provenance: Provenance.values.first,
    );

    Future<void> copyBrain() async => LegacyCopier(h.db).run([
      BrainTableCopySource(brain, 'cells'),
      BrainTableCopySource(brain, 'edges'),
    ]);

    test('an erased cell takes its copy and those of its relations; the same '
        'id of another account stays', () async {
      ScopeService.setCurrentUserId('acct-b');
      await store.session.repository.upsertCell(cell('mood:d', 'Mood of b'));
      ScopeService.setCurrentUserId('acct-a');
      final repo = store.session.repository;
      await repo.upsertCell(cell('mood:d', 'Mood of a'));
      await repo.upsertCell(cell('other', 'Other of a'));
      await repo.upsertEdge(
        Edge(
          id: 'edge-1',
          fromCellId: 'mood:d',
          toCellId: 'other',
          type: EdgeType.values.first,
          provenance: Provenance.values.first,
          validFrom: DateTime.utc(2026, 9, 13),
        ),
      );
      await copyBrain();
      final before = await held();
      expect(before.keys.where((k) => k.contains('edge-1')), hasLength(1));
      await repo.removeCell('mood:d');
      final after = await held();
      expect('$after', isNot(contains('Mood of a')));
      expect('$after', contains('Mood of b'));
      expect('$after', contains('Other of a'));
      expect(after.keys.where((k) => k.contains('edge-1')), isEmpty);
    });

    test(
      'a day whose earlier mood stands again is held as it stands',
      () async {
        final repo = store.session.repository;
        await repo.upsertCell(cell('mood:d', 'Later mood'));
        await copyBrain();
        await repo.upsertCell(cell('mood:d', 'Earlier mood'));
        await RecordErasureHook.erased('mood:d');
        final after = await held();
        expect(after, hasLength(1));
        expect('$after', contains('Earlier mood'));
        expect('$after', isNot(contains('Later mood')));
      },
    );

    test(
      'a brain that cannot be read gives no answer: the copy stays',
      () async {
        final repo = store.session.repository;
        await repo.upsertCell(cell('mood:d', 'A mood'));
        await copyBrain();
        LegacyLiveValues.brain = null;
        await RecordErasureHook.erased('mood:d');
        expect(await held(), hasLength(1));
      },
    );
  });

  test('a record erased while the copy runs does not come back with the '
      'page read before; also not from a box read once', () async {
    await LifestyleGateWriter.write('walk-1', {'id': 'walk-1', 'n': 'Walk'});
    await LifestyleGateWriter.write('walk-2', {'id': 'walk-2', 'n': 'Run'});
    final box = Hive.box<Map>('lifeos_lifestyle');
    Future<void> erase() => LifestyleGateWriter.erase('walk-1');
    final live = _AfterRead(box, erase);
    await LegacyCopier(h.db).run([live]);
    expect(live.erased, isTrue);
    expect((await held()).keys, [
      'acct:acct-a hive/lifeos_lifestyle/s:acct-a::walk-2',
    ]);

    await h.db.customStatement('DELETE FROM legacy_holds');
    final once = HiveBoxCopySource.snapshot(box.name, {
      ...box.toMap(),
      'acct-a::walk-3': {'id': 'walk-3', 'n': 'Old'},
    });
    await RecordErasureHook.erased('walk-3');
    await LegacyCopier(h.db).run([once]);
    expect((await held()).keys, [
      'acct:acct-a hive/lifeos_lifestyle/s:acct-a::walk-2',
    ]);
  });

  test('an erasure cut before it reached the copy is finished by the next '
      'one', () async {
    await tracker('t1');
    await tracker('t2');
    await copy();
    // The record and its undo data are gone, the copy was not reached.
    final handler = RecordErasureHook.copyHandler;
    RecordErasureHook.copyHandler = (_, _) async => throw StateError('cut');
    await TrackerErasureService.deleteArchived(['t1']);
    const key = 'acct:acct-a hive/lifeos_categories/s:acct-a::t1';
    expect(await held(), contains(key));
    RecordErasureHook.copyHandler = handler;
    await TrackerErasureService.deleteArchived(['t2']);
    expect(await held(), isNot(contains(key)));
  });
}

/// An open box whose record is erased right after a page of it was read.
class _AfterRead extends HiveBoxCopySource {
  _AfterRead(super.box, this._erase);
  final Future<void> Function() _erase;
  bool erased = false;

  @override
  Future<LegacyCopyPage> read({String? after, required int limit}) async {
    final page = await super.read(after: after, limit: limit);
    if (!erased) {
      erased = true;
      await _erase();
    }
    return page;
  }
}
