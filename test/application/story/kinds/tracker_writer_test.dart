// L2-068 — the tracker of a story is ONE journaled write through the gate:
// one journal row, a double tap is a duplicate, undo removes it exactly, a
// cut leaves nothing and the retry writes once, another owner writes and
// reads nothing, the product's limit and a same-named tracker refuse.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/application/story/kinds/tracker_kind.dart';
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

  @override
  Future<void> write(StoreKind s, String t, Map<String, Object?> p) {
    if (armed && t.startsWith('trackers/')) {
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
  late TrackerKind kind;
  late StoryKinds kinds;
  var allow = true;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('lifeos_l2_068_');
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
    kind = TrackerKind(
      port: GateTrackerStoryPort(
        allowsOneMore: (_) => allow,
        executor: () => exec,
        clock: () => now,
      ),
    );
    kinds = StoryKinds.forTest([kind]);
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

  StoryInput story(String text, String owner) => StoryInput(
    inputId: 'in-1',
    text: text,
    ownerRef: owner,
    writtenAt: now,
    appLanguage: 'en',
  );

  StripItem item(
    String owner, [
    String text = 'track my weight in kg, target 70',
  ]) => proposeStory(story(text, owner), kinds.all, now: now).single;

  Future<num> count(String owner) async =>
      (await readTotals(
        kind.totals,
        TotalQuery(ownerRef: owner, day: '2026-03-10'),
      ))['trackers.active']?['count'] ??
      -1;

  Future<List<WriteJournalRow>> journal() => db.select(db.writeJournals).get();

  const a = 'acct:synthetic-a';
  const b = 'acct:synthetic-b';

  test(
    'choose: one journal row, one tracker with unit and target; twice is a duplicate; undo restores',
    () async {
      expect(await count(a), 0);
      final it = item(a);
      expect(it.canChoose, isTrue, reason: '${it.problems} ${it.verdict.gaps}');
      expect(await journal(), isEmpty);

      final saved = await commit().choose(it, ownerRefNow: a, now: now);
      expect(saved.state, StripItemState.saved);
      final rows = await journal();
      expect(rows, hasLength(1));
      expect(rows.single.status, 'applied');
      expect(rows.single.ownerRef, a);
      expect(rows.single.kind, 'tracker');
      expect(rows.single.op, 'create');
      final trackers = HiveService.readTrackers();
      expect(trackers, hasLength(1));
      expect(trackers.single['title'], 'weight');
      expect(trackers.single['unit'], 'kg');
      expect(trackers.single['targetValue'], 70);
      expect(await count(a), 1);

      // The sync tables key trackers by UUID: the id is one, and the journal
      // names the same record.
      final id = trackers.single['id'] as String;
      expect(id, matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-5[0-9a-f]{3}-')));
      expect(rows.single.recordId, id);

      // The same open item chosen again (a stale copy): the gate's duplicate,
      // saved with the same journal id, never "exists".
      final again = await commit().choose(it, ownerRefNow: a, now: now);
      expect(again.state, StripItemState.saved);
      expect(again.note, StripNote.duplicate);
      expect(again.journalId, saved.journalId);
      expect(HiveService.readTrackers(), hasLength(1));
      expect(await journal(), hasLength(1));

      final undone = await commit().undo(saved, ownerRefNow: a);
      expect(undone.state, StripItemState.undone);
      expect(HiveService.readTrackers(), isEmpty);
      expect(await count(a), 0);
      final twice = await commit().undo(undone, ownerRefNow: a);
      expect(twice.note, StripNote.duplicate);
      expect(await count(a), 0);
    },
  );

  test(
    'a cut at the tracker step leaves nothing; the retry writes once',
    () async {
      final it = item(a);
      exec.armed = true;
      // A cut is the death of the process: the gate does not answer, and
      // nothing of the tracker is in the store (Recovery finishes or rolls back
      // the intent row at the next start).
      await expectLater(
        commit().choose(it, ownerRefNow: a, now: now),
        throwsA(isA<SimulatedCrash>()),
      );
      expect(HiveService.readTrackers(), isEmpty);
      expect(await count(a), 0);
      // The gate's transaction takes the intent row back with the cut: no row
      // says applied.
      expect((await journal()).where((r) => r.status == 'applied'), isEmpty);

      // Next start: Recovery rolls the intent row back. The same key again is
      // never answered as saved (nothing was written under it); a new attempt
      // (new key) writes exactly one tracker.
      await Recovery.run(exec, (_) async => null);
      expect((await journal()).where((r) => r.status == 'intent'), isEmpty);
      expect(HiveService.readTrackers(), isEmpty);
      final sameKey = await commit().choose(it, ownerRefNow: a, now: now);
      expect(sameKey.state, StripItemState.open);
      expect(sameKey.note, StripNote.failed);
      // The strip itself moves the item to a new key.
      expect(sameKey.attempt, it.attempt + 1);
      expect(HiveService.readTrackers(), isEmpty);
      final retry = await commit().choose(sameKey, ownerRefNow: a, now: now);
      expect(retry.state, StripItemState.saved);
      expect(HiveService.readTrackers(), hasLength(1));
      expect(await count(a), 1);
      final again = await commit().choose(sameKey, ownerRefNow: a, now: now);
      expect(again.state, isNot(StripItemState.undone));
      expect(HiveService.readTrackers(), hasLength(1));
    },
  );

  test('another owner: choose and undo of A by B change nothing', () async {
    final it = item(a);
    final foreign = await commit().choose(it, ownerRefNow: b, now: now);
    expect(foreign.note, StripNote.foreignOwner);
    expect(await journal(), isEmpty);
    final saved = await commit().choose(it, ownerRefNow: a, now: now);
    final byB = await commit().undo(saved, ownerRefNow: b);
    expect(byB.note, StripNote.foreignOwner);
    expect(await count(a), 1);
    // B active: A's trackers are not read for B, and not for A either.
    ScopeService.setCurrentUserId('synthetic-b');
    expect(await count(b), 0);
    expect(await count(a), -1);
  });

  test(
    'limit of the product and a same-named tracker refuse; nothing written',
    () async {
      allow = false;
      final limited = await commit().choose(item(a), ownerRefNow: a, now: now);
      expect(limited.state, isNot(StripItemState.saved));
      expect(HiveService.readTrackers(), isEmpty);

      allow = true;
      await commit().choose(item(a), ownerRefNow: a, now: now);
      // A second story with the same name: the strip cannot choose it, and the
      // writer refuses it even when asked.
      final second = proposeStory(
        StoryInput(
          inputId: 'in-2',
          text: 'track my Weight in kg',
          ownerRef: a,
          writtenAt: now,
        ),
        kinds.all,
        now: now,
      ).single;
      expect(second.canChoose, isFalse);
      expect(HiveService.readTrackers(), hasLength(1));
    },
  );

  test(
    'the product limit is the screen rule: five active trackers on free',
    () {
      for (var n = 0; n < 5; n++) {
        expect(productTrackerLimit(n), isTrue, reason: '$n');
      }
      expect(productTrackerLimit(5), isFalse);
      expect(productTrackerLimit(9), isFalse);
    },
  );

  void usePort(GateTrackerStoryPort port) {
    kind = TrackerKind(port: port);
    kinds = StoryKinds.forTest([kind]);
  }

  test(
    'sync after a new write only; its failure keeps the answer saved',
    () async {
      var syncs = 0;
      var fail = false;
      usePort(
        GateTrackerStoryPort(
          allowsOneMore: (_) => allow,
          executor: () => exec,
          clock: () => now,
          afterWrite: () async {
            syncs++;
            if (fail) throw StateError('offline');
          },
        ),
      );
      allow = false;
      await commit().choose(item(a), ownerRefNow: a, now: now);
      expect(syncs, 0);
      allow = true;
      fail = true;
      final saved = await commit().choose(item(a), ownerRefNow: a, now: now);
      expect(saved.state, StripItemState.saved);
      expect(syncs, 1);
      expect(HiveService.readTrackers(), hasLength(1));
    },
  );

  test('a wipe under way: nothing written, the answer is failed', () async {
    final hold = Completer<void>();
    final wipe = BackupLifecycle.wipe(() => hold.future);
    addTearDown(() async {
      if (!hold.isCompleted) hold.complete();
      await wipe;
      BackupLifecycle.debugResetForTesting();
    });
    final it = await commit().choose(item(a), ownerRefNow: a, now: now);
    expect(it.state, StripItemState.open);
    expect(it.note, StripNote.failed);
    expect(HiveService.readTrackers(), isEmpty);
    expect(await journal(), isEmpty);
    // Nothing was written under the key: the next choose keeps it.
    expect(it.attempt, item(a).attempt);
  });

  test(
    'two items of the same name: the second is refused at write time',
    () async {
      final first = item(a);
      final second = proposeStory(
        StoryInput(
          inputId: 'in-2',
          text: 'track my Weight in kg',
          ownerRef: a,
          writtenAt: now,
        ),
        kinds.all,
        now: now,
      ).single;
      expect(second.canChoose, isTrue);
      await commit().choose(first, ownerRefNow: a, now: now);
      final refused = await commit().choose(second, ownerRefNow: a, now: now);
      expect(refused.state, isNot(StripItemState.saved));
      expect(HiveService.readTrackers(), hasLength(1));
      expect(await journal(), hasLength(1));
    },
  );

  test('the limit is checked again inside the trackers queue', () async {
    final it = item(a);
    expect(it.canChoose, isTrue);
    allow = false; // the limit was reached after the strip was shown
    final r = await commit().choose(it, ownerRefNow: a, now: now);
    expect(r.state, isNot(StripItemState.saved));
    expect(HiveService.readTrackers(), isEmpty);
    expect(await journal(), isEmpty);
  });

  test('no gate: the answer is noGate, nothing written', () async {
    usePort(
      GateTrackerStoryPort(
        allowsOneMore: (_) => true,
        executor: () => null,
        clock: () => now,
      ),
    );
    final r = await commit().choose(item(a), ownerRefNow: a, now: now);
    expect(r.note, StripNote.noGate);
    expect(HiveService.readTrackers(), isEmpty);
  });

  test('two chooses of the same name at once: one tracker, one row', () async {
    final first = item(a);
    final second = proposeStory(
      StoryInput(
        inputId: 'in-2',
        text: 'track my Weight in kg',
        ownerRef: a,
        writtenAt: now,
      ),
      kinds.all,
      now: now,
    ).single;
    final both = await Future.wait([
      commit().choose(first, ownerRefNow: a, now: now),
      commit().choose(second, ownerRefNow: a, now: now),
    ]);
    expect(both.where((r) => r.state == StripItemState.saved), hasLength(1));
    expect(HiveService.readTrackers(), hasLength(1));
    expect((await journal()).where((r) => r.status == 'applied'), hasLength(1));
  });

  test('a closed store: the answer is failed, nothing thrown', () async {
    final it = item(a);
    await Hive.close();
    final r = await commit().choose(it, ownerRefNow: a, now: now);
    expect(r.state, StripItemState.open);
    expect(r.note, StripNote.failed);
    expect(r.attempt, it.attempt);
    expect(await journal(), isEmpty);
  });
}
