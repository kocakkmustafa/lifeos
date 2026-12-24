// L2-062 — the measure part of the first slice over the real health family
// of L2-044 (requests/L2-062.md section 15): one story, water and sleep
// chosen each on its own, written through the journaled gate into the store
// the Today tiles read, undone; the totals are right after each step, after
// a cut in the middle, and for another account. Temporary encrypted Hive
// folder, in-memory SQLite; invented values only.
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/aes_gcm_inverse_cipher.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/tracker_hive_executor.dart';
import 'package:lifeos/data/repositories/write/health_entry_writes.dart';
import 'package:lifeos/data/write_families/families_044.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/inverse_cipher.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/recovery.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/story/health_measure_port.dart';

import '../../domain/write_gate/write_gate_test_support.dart';

final now = DateTime(2026, 3, 10, 21);
const yesterday = '2026-03-09';

/// Cuts once after the health step, before the journal says applied.
class _Cut implements StoreExecutor, InverseCipherHolder {
  _Cut(this.inner);
  final DriftJournalExecutor inner;
  bool beforeApplied = false;

  @override
  InverseCipher? get inverseCipher => inner.inverseCipher;
  @override
  Future<void> write(StoreKind s, String t, Map<String, Object?> p) =>
      inner.write(s, t, p);
  @override
  Future<void> delete(StoreKind s, String t) => inner.delete(s, t);
  @override
  Future<Map<String, Object?>?> read(StoreKind s, String t) => inner.read(s, t);
  @override
  Future<void> putJournal(JournalEntry e) {
    if (beforeApplied && e.status == JournalStatus.applied) {
      beforeApplied = false;
      throw SimulatedCrash();
    }
    return inner.putJournal(e);
  }

  @override
  Future<JournalEntry?> getJournal(String id) => inner.getJournal(id);
  @override
  Future<List<JournalEntry>> journalByStatus(JournalStatus s) =>
      inner.journalByStatus(s);
  @override
  Future<bool> isStepDone(String k, int n) => inner.isStepDone(k, n);
  @override
  Future<void> markStepDone(String k, int n) => inner.markStepDone(k, n);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late AppDatabase db;
  late DriftJournalExecutor exec;
  late _Cut cut;
  late DriftJournaledWriter gate;
  late MeasureKind measure;
  late StoryKinds kinds;

  String owner() => ownerRefForScope(ScopeService.currentScope());

  StoryInput story(String text) => StoryInput(
    inputId: 'story-1',
    text: text,
    ownerRef: owner(),
    writtenAt: now,
    appLanguage: 'tr',
    profileCurrency: 'TRY',
  );

  StoryCommit commit() => StoryCommit(
    kinds: kinds,
    activeOwner: owner,
    isUndone: (j) async => (await _rows(exec)).any((r) => r.undoOf == j),
    gate: () => gate,
  );

  /// The totals with a value; an empty total is left out.
  Future<Map<String, Map<String, num>>> totals([
    String day = yesterday,
  ]) async => {
    for (final e in (await readTotals(
      measure.totals,
      TotalQuery(ownerRef: owner(), day: day),
    )).entries)
      if (e.value.isNotEmpty) e.key: e.value,
  };

  StripItem item(List<StripItem> items, MeasureType t) => items.firstWhere(
    (i) =>
        i.proposal is MeasureProposal &&
        (i.proposal as MeasureProposal).type == t,
  );

  setUp(() async {
    AccountSwitchBarrier.debugReset();
    fixture = await Directory.systemTemp.createTemp('l2062-measure-');
    ScopeService.setCurrentUserId('synthetic-a');
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': 'fixture-device',
    });
    DeviceIdService.debugResetCacheForTesting();
    await HiveService.initForTesting(
      fixture.path,
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 7 + 5) % 256)),
    );
    db = AppDatabase.forTesting(NativeDatabase.memory());
    exec = DriftJournalExecutor(
      journal: DriftWriteJournalStore(db),
      data: wrapExecutor044(TrackerHiveExecutor(others: FakeExecutor())),
      inverseCipher: AesGcmInverseCipher(
        () async => Uint8List.fromList(List<int>.generate(32, (i) => i + 9)),
      ),
    );
    cut = _Cut(exec);
    gate = DriftJournaledWriter(db, families: const {}, planned: exec);
    JournaledWriters.current = gate;
    measure = MeasureKind(
      port: HealthMeasurePort(HealthEntryWrites(executor: () => cut)),
    );
    kinds = StoryKinds.forTest([measure]);
  });

  tearDown(() async {
    JournaledWriters.current = null;
    await db.close();
    HiveService.debugClearOnDataChangedForTesting();
    await Hive.close();
    ScopeService.setCurrentUserId(null);
    await fixture.delete(recursive: true);
  });

  test('water and sleep chosen each on its own, duplicate, undo: the tiles '
      'read 0, then the values, then 0', () async {
    expect(await totals(), isEmpty);
    final items = proposeStory(
      story('dün 2 litre su içtim, dün gece 7 saat uyudum'),
      kinds.all,
      now: now,
    );
    final water = item(items, MeasureType.water);
    final sleep = item(items, MeasureType.sleep);

    final w = await commit().choose(water, ownerRefNow: owner(), now: now);
    expect(w.state, StripItemState.saved, reason: '${w.note}');
    expect((await totals())['water.day'], {'ml': 2000});
    expect((await totals('2026-03-10'))['sleep.night'], isNull);

    // Last night's sleep belongs to the day of waking, as the sleep tile
    // shows it.
    expect((sleep.proposal as MeasureProposal).dayValue, '2026-03-10');
    final s = await commit().choose(sleep, ownerRefNow: owner(), now: now);
    expect(s.state, StripItemState.saved, reason: '${s.note}');
    expect((await totals('2026-03-10'))['sleep.night'], {'h': 7});
    final box = Hive.box<Map>(HealthEntryStore.boxName);
    final stored = {
      for (final v in box.values) v['trackerType']: (v['value'], v['unit']),
    };
    expect(stored, {
      'hydration_ml': (2000.0, 'ml'),
      'sleep_tst_min': (420.0, 'dk'),
    });

    final again = await commit().choose(water, ownerRefNow: owner(), now: now);
    expect(again.note, StripNote.duplicate);
    expect((await totals())['water.day'], {'ml': 2000});
    expect(box.length, 2);

    final undone = await commit().undo(w, ownerRefNow: owner());
    expect(undone.state, StripItemState.undone);
    expect((await totals())['water.day'], isNull);
    expect((await totals('2026-03-10'))['sleep.night'], {'h': 7});
    expect(box.length, 1);
  });

  test('a cut after the step leaves nothing after Recovery; the tiles read '
      '0 and no item says saved', () async {
    final water = item(
      proposeStory(story('dün 500 ml su içtim'), kinds.all, now: now),
      MeasureType.water,
    );
    cut.beforeApplied = true;
    StripItem? r;
    try {
      r = await commit().choose(water, ownerRefNow: owner(), now: now);
    } on SimulatedCrash {
      r = null;
    }
    expect(r?.state, isNot(StripItemState.saved));
    await Recovery.run(exec, (_) async => null);
    expect(await totals(), isEmpty);
    expect(Hive.box<Map>(HealthEntryStore.boxName).isEmpty, isTrue);
    final applied = await exec.journalByStatus(JournalStatus.applied);
    expect(applied, isEmpty);
    // Chosen again after the cut with the same key: not shown as saved,
    // nothing stored; a new choice takes a new key and writes once.
    final again = await commit().choose(water, ownerRefNow: owner(), now: now);
    expect(again.state, isNot(StripItemState.saved));
    expect(Hive.box<Map>(HealthEntryStore.boxName).isEmpty, isTrue);
    final reopened = await commit().choose(
      commit().reopen(again),
      ownerRefNow: owner(),
      now: now,
    );
    expect(reopened.state, StripItemState.saved, reason: '${reopened.note}');
    expect((await totals())['water.day'], {'ml': 500});
    expect(Hive.box<Map>(HealthEntryStore.boxName).length, 1);
  });

  test('another account signed in before the write: nothing written, and '
      'it reads no total of the first', () async {
    final items = proposeStory(
      story('dün 2 litre su içtim'),
      kinds.all,
      now: now,
    );
    final water = item(items, MeasureType.water);
    final a = owner();
    final saved = await commit().choose(water, ownerRefNow: a, now: now);
    expect(saved.state, StripItemState.saved);
    ScopeService.setCurrentUserId('synthetic-b');
    final again = proposeStory(
      story('dün 1 litre su içtim'),
      kinds.all,
      now: now,
    );
    final r = await commit().choose(
      item(again, MeasureType.water),
      ownerRefNow: a,
      now: now,
    );
    expect(r.note, StripNote.foreignOwner);
    expect(await totals(), isEmpty, reason: 'B reads nothing of A');
    expect(
      await HealthMeasurePort().total(a, yesterday, MeasureType.water),
      isEmpty,
      reason: 'A is not the signed-in account',
    );
    ScopeService.setCurrentUserId('synthetic-a');
    expect((await totals())['water.day'], {'ml': 2000});
  });

  test(
    'measures without a row in this family are refused, nothing written',
    () async {
      final port = HealthMeasurePort(HealthEntryWrites(executor: () => cut));
      final c = KindWriteContext(
        ownerRef: owner(),
        key: 'k-steps',
        recordId: 'r-steps',
        source: WriteSource.ui,
        occurredAt: now,
        gate: gate,
      );
      for (final t in [
        MeasureType.caffeine,
        MeasureType.steps,
        MeasureType.mood,
        MeasureType.workout,
      ]) {
        final r = await port.writeEntry(
          c,
          type: t,
          value: Quantity(3, t.unit),
          day: yesterday,
        );
        expect(r.status, WriteStatus.rejected, reason: t.name);
      }
      final wrongUnit = await port.writeEntry(
        c,
        type: MeasureType.water,
        value: const Quantity(2, 'l'),
        day: yesterday,
      );
      expect(wrongUnit.error, 'unit');
      final badDay = await port.writeEntry(
        c,
        type: MeasureType.water,
        value: const Quantity(200, 'ml'),
        day: 'dün',
      );
      expect(badDay.status, WriteStatus.rejected);
      expect(Hive.box<Map>(HealthEntryStore.boxName).isEmpty, isTrue);
      expect(await _rows(exec), isEmpty);
    },
  );
}

Future<List<JournalEntry>> _rows(DriftJournalExecutor exec) async => [
  for (final s in JournalStatus.values) ...await exec.journalByStatus(s),
];
