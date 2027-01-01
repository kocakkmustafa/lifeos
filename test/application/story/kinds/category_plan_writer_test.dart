// L2-069 — a category and a plan of a story are each ONE journaled write
// through the gate: one journal row, a double tap is a duplicate, undo removes
// it exactly, a cut leaves nothing, another owner writes and reads nothing; a
// plan never creates a category and the same plan is never made twice.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/application/story/kinds/category_kind.dart';
import 'package:lifeos/application/story/kinds/plan_kind.dart';
import 'package:lifeos/application/story/kinds/plan_story_port.dart';
import 'package:lifeos/application/story/kinds/tracker_story_port.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/aes_gcm_inverse_cipher.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/tracker_hive_executor.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/recovery.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import '../../../domain/write_gate/write_gate_test_support.dart';

/// Cuts the first Hive write of the tracker box once.
class _CutOnce implements StoreExecutor {
  _CutOnce(this.inner);
  final StoreExecutor inner;
  bool armed = false;
  String prefix = 'tracker_plans/';

  @override
  Future<void> write(StoreKind s, String t, Map<String, Object?> p) {
    if (armed && t.startsWith(prefix)) {
      armed = false;
      throw SimulatedCrash();
    }
    return inner.write(s, t, p);
  }

  @override
  Future<Map<String, Object?>?> read(StoreKind s, String t) => inner.read(s, t);
  @override
  Future<void> delete(StoreKind s, String t) => inner.delete(s, t);
  @override
  Future<void> putJournal(JournalEntry e) => inner.putJournal(e);
  @override
  Future<JournalEntry?> getJournal(String id) => inner.getJournal(id);
  @override
  Future<List<JournalEntry>> journalByStatus(JournalStatus s) =>
      inner.journalByStatus(s);
  @override
  Future<bool> isStepDone(String k, int n) => inner.isStepDone(k, n);
  @override
  Future<void> markStepDone(String k, int n) => inner.markStepDone(k, n);
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final now = DateTime(2026, 3, 10, 21);
  late Directory dir;
  late AppDatabase db;
  late _CutOnce exec;
  late StoryKinds kinds;
  var allow = true;

  void useKinds({StoreExecutor? Function()? executor}) {
    final ex = executor ?? () => exec;
    kinds = StoryKinds.forTest([
      CategoryKind(
        port: GateTrackerStoryPort(
          allowsOneMore: (_) => allow,
          executor: ex,
          clock: () => now,
        ),
      ),
      PlanKind(
        port: GatePlanStoryPort(
          executor: ex,
          clock: () => now,
          deviceId: () async => 'fixture-device',
        ),
      ),
    ]);
  }

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('lifeos_l2_069_');
    ScopeService.setCurrentUserId('synthetic-a');
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': 'fixture-device',
    });
    DeviceIdService.debugResetCacheForTesting();
    await HiveService.initForTesting(
      dir.path,
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 13 + 2) % 256)),
    );
    db = AppDatabase.forTesting(NativeDatabase.memory());
    exec = _CutOnce(
      DriftJournalExecutor(
        journal: DriftWriteJournalStore(db),
        data: TrackerHiveExecutor(others: FakeExecutor()),
        inverseCipher: AesGcmInverseCipher(
          () async => Uint8List.fromList(List<int>.generate(32, (i) => i + 5)),
        ),
      ),
    );
    allow = true;
    useKinds();
  });

  tearDown(() async {
    await db.close();
    await Hive.close();
    ScopeService.setCurrentUserId(null);
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  StoryCommit commit() => StoryCommit(
    kinds: kinds,
    activeOwner: () => 'acct:${ScopeService.currentUserId()}',
    isUndone: (j) async =>
        (await db.select(db.writeJournals).get()).any((r) => r.undoOf == j),
    gate: () => DriftJournaledWriter(db, families: const {}, planned: exec),
  );

  const a = 'acct:synthetic-a';
  const b = 'acct:synthetic-b';

  StripItem item(String text, {String owner = a, String id = 'in-1'}) =>
      proposeStory(
        StoryInput(
          inputId: id,
          text: text,
          ownerRef: owner,
          writtenAt: now,
          appLanguage: 'en',
        ),
        kinds.all,
        now: now,
      ).single;

  Future<List<WriteJournalRow>> journal() => db.select(db.writeJournals).get();

  Future<num> total(String key, String owner) async =>
      (await readTotals([
        for (final k in kinds.all) ...k.totals,
      ], TotalQuery(ownerRef: owner, day: '2026-03-10')))[key]?['count'] ??
      -1;

  /// The category "reading", made through the strip.
  Future<StripItem> reading() async {
    final saved = await commit().choose(
      item('new category: reading', id: 'in-c'),
      ownerRefNow: a,
      now: now,
    );
    expect(saved.state, StripItemState.saved);
    return saved;
  }

  test(
    'category: one journal row, a yes/no category; twice is a duplicate; undo restores',
    () async {
      final it = item('new category: reading');
      expect(it.canChoose, isTrue, reason: '${it.problems} ${it.verdict.gaps}');
      final saved = await commit().choose(it, ownerRefNow: a, now: now);
      expect(saved.state, StripItemState.saved);
      final rows = await journal();
      expect(rows, hasLength(1));
      expect(rows.single.kind, 'tracker');
      expect(rows.single.ownerRef, a);
      final cats = HiveService.readTrackers();
      expect(cats, hasLength(1));
      expect(cats.single['title'], 'reading');
      expect(cats.single['valueType'], 'boolean');
      expect(cats.single['unit'], '');
      expect(cats.single['icon'], GateTrackerStoryPort.categoryIcon);
      expect(rows.single.recordId, cats.single['id']);
      expect(await total('categories.active', a), 1);

      final again = await commit().choose(it, ownerRefNow: a, now: now);
      expect(again.note, StripNote.duplicate);
      expect(HiveService.readTrackers(), hasLength(1));

      // A second story with the same name cannot be chosen.
      expect(item('new category: Reading', id: 'in-2').canChoose, isFalse);

      final undone = await commit().undo(saved, ownerRefNow: a);
      expect(undone.state, StripItemState.undone);
      expect(HiveService.readTrackers(), isEmpty);
      expect(await total('categories.active', a), 0);
    },
  );

  test(
    'plan: one journal row on the existing category; twice is a duplicate; undo restores',
    () async {
      await reading();
      final it = item('weekly plan for reading: finish one book');
      expect(it.canChoose, isTrue, reason: '${it.problems} ${it.verdict.gaps}');
      final saved = await commit().choose(it, ownerRefNow: a, now: now);
      expect(saved.state, StripItemState.saved);
      final rows = (await journal()).where((r) => r.kind == 'tracker_plan');
      expect(rows, hasLength(1));
      expect(rows.single.status, 'applied');
      final plans = HiveService.readTrackerPlans();
      expect(plans, hasLength(1));
      final cat = HiveService.readTrackers().single;
      expect(plans.single['trackerId'], cat['id']);
      expect(plans.single['cadence'], 'weekly');
      expect(plans.single['title'], 'finish one book');
      expect(plans.single['deviceId'], 'fixture-device');
      expect(
        plans.single['id'],
        matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-5[0-9a-f]{3}-')),
      );
      expect(rows.single.recordId, plans.single['id']);
      // Never a category of its own.
      expect(HiveService.readTrackers(), hasLength(1));
      expect(await total('plans.all', a), 1);

      final again = await commit().choose(it, ownerRefNow: a, now: now);
      expect(again.note, StripNote.duplicate);
      expect(HiveService.readTrackerPlans(), hasLength(1));
      // The same plan in a new story is refused.
      expect(
        item('Weekly plan for Reading: Finish one book', id: 'in-3').canChoose,
        isFalse,
      );

      final undone = await commit().undo(saved, ownerRefNow: a);
      expect(undone.state, StripItemState.undone);
      expect(HiveService.readTrackerPlans(), isEmpty);
      expect(HiveService.readTrackers(), hasLength(1));
    },
  );

  test('a category kept as deleted in the old field takes no plan', () async {
    await reading();
    final cat = HiveService.readTrackers().single;
    final legacy = Map<String, dynamic>.from(cat)
      ..remove('isArchived')
      ..['isDeleted'] = true;
    await HiveService.writeTracker(cat['id'] as String, legacy);
    final it = item('weekly plan for reading: finish one book');
    expect(it.canChoose, isFalse);
    final r = await commit().choose(it, ownerRefNow: a, now: now);
    expect(r.state, isNot(StripItemState.saved));
    expect(HiveService.readTrackerPlans(), isEmpty);
    expect(await total('categories.active', a), 0);
  });

  test('a plan for a name the owner lacks: nothing is created', () async {
    final it = item('weekly plan for chess: one game');
    expect(it.canChoose, isFalse);
    final r = await commit().choose(it, ownerRefNow: a, now: now);
    expect(r.state, isNot(StripItemState.saved));
    expect(HiveService.readTrackers(), isEmpty);
    expect(HiveService.readTrackerPlans(), isEmpty);
    expect(await journal(), isEmpty);
  });

  /// The plan port alone, with [between] run after the writer's own checks
  /// and before the trackers' queue (where the port reads again).
  void planPortWith(Future<void> Function() between) {
    kinds = StoryKinds.forTest([
      PlanKind(
        port: GatePlanStoryPort(
          executor: () => exec,
          clock: () => now,
          deviceId: () async {
            await between();
            return 'fixture-device';
          },
        ),
      ),
    ]);
  }

  test(
    'the category archived after the writer checked: refused in the queue',
    () async {
      await reading();
      planPortWith(() async {
        final cat = HiveService.readTrackers().single;
        await HiveService.writeTracker(cat['id'] as String, {
          ...cat,
          'isArchived': true,
        });
      });
      final it = item('weekly plan for reading: finish one book');
      expect(it.canChoose, isTrue);
      final r = await commit().choose(it, ownerRefNow: a, now: now);
      expect(r.state, isNot(StripItemState.saved));
      expect(HiveService.readTrackerPlans(), isEmpty);
      expect((await journal()).where((r) => r.kind == 'tracker_plan'), isEmpty);
    },
  );

  test(
    'the same plan made after the writer checked: refused in the queue',
    () async {
      await reading();
      final catId = HiveService.readTrackers().single['id'] as String;
      planPortWith(() async {
        await HiveService.writeTrackerPlan('screen-plan', {
          'id': 'screen-plan',
          'trackerId': catId,
          'cadence': 'weekly',
          'title': 'Finish one book',
          'createdAtEpochMs': 1,
          'updatedAtEpochMs': 1,
        });
      });
      final it = item('weekly plan for reading: finish one book');
      expect(it.canChoose, isTrue);
      final r = await commit().choose(it, ownerRefNow: a, now: now);
      expect(r.state, isNot(StripItemState.saved));
      expect(HiveService.readTrackerPlans(), hasLength(1));
      expect((await journal()).where((r) => r.kind == 'tracker_plan'), isEmpty);
    },
  );

  test('two same plans at once: one plan, one row', () async {
    await reading();
    final first = item('weekly plan for reading: one book');
    final second = item('weekly plan for reading: One Book', id: 'in-2');
    final both = await Future.wait([
      commit().choose(first, ownerRefNow: a, now: now),
      commit().choose(second, ownerRefNow: a, now: now),
    ]);
    expect(both.where((r) => r.state == StripItemState.saved), hasLength(1));
    expect(HiveService.readTrackerPlans(), hasLength(1));
    expect(
      (await journal()).where(
        (r) => r.kind == 'tracker_plan' && r.status == 'applied',
      ),
      hasLength(1),
    );
  });

  test(
    'a cut at the plan step leaves nothing; the retry writes once',
    () async {
      await reading();
      final it = item('weekly plan for reading: one book');
      exec.armed = true;
      await expectLater(
        commit().choose(it, ownerRefNow: a, now: now),
        throwsA(isA<SimulatedCrash>()),
      );
      expect(HiveService.readTrackerPlans(), isEmpty);
      await Recovery.run(exec, (_) async => null);
      final sameKey = await commit().choose(it, ownerRefNow: a, now: now);
      expect(sameKey.note, StripNote.failed);
      expect(HiveService.readTrackerPlans(), isEmpty);
      final retry = await commit().choose(sameKey, ownerRefNow: a, now: now);
      expect(retry.state, StripItemState.saved);
      expect(HiveService.readTrackerPlans(), hasLength(1));
    },
  );

  test('another owner: choose and undo by B change nothing', () async {
    await reading();
    final it = item('weekly plan for reading: one book');
    final foreign = await commit().choose(it, ownerRefNow: b, now: now);
    expect(foreign.note, StripNote.foreignOwner);
    expect(HiveService.readTrackerPlans(), isEmpty);
    final saved = await commit().choose(it, ownerRefNow: a, now: now);
    final byB = await commit().undo(saved, ownerRefNow: b);
    expect(byB.note, StripNote.foreignOwner);
    expect(HiveService.readTrackerPlans(), hasLength(1));
    ScopeService.setCurrentUserId('synthetic-b');
    expect(await total('plans.all', b), 0);
    expect(await total('plans.all', a), -1);
    expect(await total('categories.active', a), -1);
  });

  test('the product limit refuses a category; nothing written', () async {
    allow = false;
    final r = await commit().choose(
      item('new category: reading'),
      ownerRefNow: a,
      now: now,
    );
    expect(r.state, isNot(StripItemState.saved));
    expect(HiveService.readTrackers(), isEmpty);
  });

  test('no gate: the answer is noGate, nothing written', () async {
    await reading();
    useKinds(executor: () => null);
    final r = await commit().choose(
      item('weekly plan for reading: one book'),
      ownerRefNow: a,
      now: now,
    );
    expect(r.note, StripNote.noGate);
    expect(HiveService.readTrackerPlans(), isEmpty);
  });

  test('sync after a new plan only; its failure keeps it saved', () async {
    await reading();
    var syncs = 0;
    kinds = StoryKinds.forTest([
      PlanKind(
        port: GatePlanStoryPort(
          executor: () => exec,
          clock: () => now,
          deviceId: () async => throw StateError('no id'),
          afterWrite: () async {
            syncs++;
            throw StateError('offline');
          },
        ),
      ),
    ]);
    final it = item('weekly plan for reading: one book');
    final saved = await commit().choose(it, ownerRefNow: a, now: now);
    expect(saved.state, StripItemState.saved);
    expect(syncs, 1);
    expect(HiveService.readTrackerPlans().single['deviceId'], isNull);
    await commit().choose(it, ownerRefNow: a, now: now);
    expect(syncs, 1);
  });

  group('a changed plan and the writer of its row', () {
    final readers = <String, (Future<String?> Function(), String)>{
      'an id that cannot be read': (
        () async => throw StateError('no id'),
        'fixture-device',
      ),
      'no id': (() async => null, 'fixture-device'),
      'a readable id': (() async => 'second-device', 'second-device'),
    };
    for (final entry in readers.entries) {
      final (reader, expected) = entry.value;
      test(entry.key, () async {
        await reading();
        await commit().choose(
          item('weekly plan for reading: one book'),
          ownerRefNow: a,
          now: now,
        );
        final before = HiveService.readTrackerPlans().single;
        expect(before['deviceId'], 'fixture-device');

        final port = GatePlanStoryPort(
          executor: () => exec,
          clock: () => now,
          deviceId: reader,
        );
        final result = await port.amendPlan(
          KindWriteContext(
            ownerRef: a,
            key: 'story:in-amend:0:0',
            recordId: before['id'] as String,
            source: WriteSource.ui,
            occurredAt: now,
            gate: DriftJournaledWriter(db, families: const {}, planned: exec),
            op: WriteOp.update,
          ),
          cadence: 'daily',
          title: 'two pages',
        );

        expect(result.status, WriteStatus.applied);
        final after = HiveService.readTrackerPlans().single;
        expect(after['title'], 'two pages');
        expect(after['deviceId'], expected);
      });
    }
  });

  test('a wipe under way: nothing written, the answer is failed', () async {
    await reading();
    final it = item('weekly plan for reading: one book');
    final hold = Completer<void>();
    final wipe = BackupLifecycle.wipe(() => hold.future);
    addTearDown(() async {
      if (!hold.isCompleted) hold.complete();
      await wipe;
      BackupLifecycle.debugResetForTesting();
    });
    final r = await commit().choose(it, ownerRefNow: a, now: now);
    expect(r.state, StripItemState.open);
    expect(r.note, StripNote.failed);
    expect(HiveService.readTrackerPlans(), isEmpty);
  });
}
