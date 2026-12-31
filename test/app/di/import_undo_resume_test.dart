// L2-161 — an undo of a whole import that was cut goes on by itself, through
// the REAL start of the write gate (StoryBindingHarness) and the real plans
// of the owner: at the next start and when the owner signs in again, for a
// file and for the phone's health source, once per record and only for its
// own owner. The strip's switch is off at every new start here, as in the
// app. All data is invented.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/health_source_connect_binding.dart';
import 'package:lifeos/app/di/source_file_import_binding.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/application/sources/file_adapters.dart';
import 'package:lifeos/application/sources/health_source_connect.dart';
import 'package:lifeos/application/sources/import_run_undo.dart';
import 'package:lifeos/application/sources/source_file_import.dart';
import 'package:lifeos/application/sources/sources.dart';
import 'package:lifeos/application/story/kinds/habit_check_kind.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/repositories/write/routine_writes.dart';
import 'package:lifeos/data/sources/health_read_port.dart';
import 'package:lifeos/data/sources/healthkit_adapter.dart';
import 'package:lifeos/domain/sources/source_adapter.dart' show SourceFile;
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import 'story_binding_harness.dart';

class _Keys implements SourceRowKeys {
  @override
  Future<List<int>> keyFor(String ownerRef) async =>
      List<int>.generate(32, (i) => ownerRef.codeUnits.last + i);
}

/// The real gate, with a word before and after each undo (counted from 0).
class _Gate implements JournaledWriter {
  _Gate(this.inner, {this.before, this.after});
  final JournaledWriter inner;
  final FutureOr<UndoResult?> Function(int n)? before;
  final void Function(int n)? after;
  int undos = 0;

  @override
  Future<WriteResult> run(TxWrite w, Future<void> Function() apply) =>
      inner.run(w, apply);

  @override
  Future<UndoResult> undo(String journalId, {required String ownerRef}) async {
    final n = undos++;
    final told = await before?.call(n);
    if (told != null) return told;
    final r = await inner.undo(journalId, ownerRef: ownerRef);
    after?.call(n);
    return r;
  }
}

class _BrokenPlans extends MemoryRunUndoStore {
  @override
  Future<List<RunUndoPlan>> all(String ownerRef) async =>
      throw StateError('plans');
}

class _Port implements HealthReadPort {
  @override
  HealthPlatform? get platform => HealthPlatform.appleHealth;

  @override
  Future<Map<HealthReadType, TypeAccess>> access(
    Set<HealthReadType> t, {
    String? owner,
  }) async => {for (final x in t) x: TypeAccess.granted};

  @override
  Future<Map<HealthReadType, TypeAccess>> askAccess(Set<HealthReadType> t) =>
      access(t);

  @override
  Future<int?> stepsTotal(
    DateTime from,
    DateTime to, {
    required String owner,
  }) async => null;

  @override
  Future<List<HealthSample>> samples(
    HealthReadType type,
    DateTime from,
    DateTime to, {
    required String owner,
  }) async => [
    if (type == HealthReadType.workout)
      HealthSample(
        id: 'run-1',
        type: type,
        from: DateTime(2026, 12, 23, 7),
        to: DateTime(2026, 12, 23, 7, 40),
      ),
    if (type == HealthReadType.sleep)
      HealthSample(
        id: 'night-1',
        type: type,
        from: DateTime(2026, 12, 22, 23),
        to: DateTime(2026, 12, 23, 6, 30),
      ),
  ];
}

const _loop =
    'Date,Read,\n'
    '2026-12-06,YES_MANUAL,\n'
    '2026-12-05,SKIP,\n';

const _plans = PersonalMetaRunUndoStore();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();

  setUp(h.setUp);
  tearDown(() async {
    HealthReadPorts.current = null;
    BackupLifecycle.debugResetForTesting();
    await h.tearDown();
  });

  String owner() => RecordErasureHook.currentOwnerRef();

  Future<List<WriteJournalRow>> undoRows() async => [
    for (final r in await h.db.select(h.db.writeJournals).get())
      if (r.undoOf != null) r,
  ];

  /// Every undone record has exactly one undo row.
  Future<void> expectUndoneOnce(int records) async {
    final of = [for (final r in await undoRows()) r.undoOf];
    expect(of, hasLength(records));
    expect(of.toSet(), hasLength(records));
  }

  Future<List<RoutineLogData>> logs() => h.db.select(h.db.routineLogs).get();

  /// A Loop file with two days, saved for the signed-in owner.
  Future<(SourceFileImport, FileSaved)> savedFile() async {
    final at = DateTime.utc(2026, 11, 1);
    await RoutineWrites(h.db).createRoutine(
      OwnerAtWrite.now(),
      RoutinesCompanion.insert(
        id: 'r-read',
        moduleType: 'life',
        name: 'Read',
        frequency: 'daily',
        createdAt: at,
        updatedAt: at,
      ),
    );
    bindSourceFileImport(
      h.db,
      sources: Sources.forTest(const [LoopAdapter(release: KindRelease.on)]),
      kinds: StoryKinds.forTest([HabitCheckKind()]),
      keys: _Keys(),
      clock: () => h.now,
    );
    final way = SourceFileImports.current!;
    final p = await way.preview(
      kLoopSourceId,
      SourceFile(
        name: 'Checkmarks.csv',
        bytes: Uint8List.fromList(utf8.encode(_loop)),
        options: {loopHabitOption('Read'): 'r-read'},
      ),
    );
    final s = await way.save(p);
    expect(s.saved, 2);
    expect(await logs(), hasLength(2));
    return (way, s);
  }

  /// Two invented readings of the health source, saved.
  Future<(HealthSourceConnect, HealthConnectSaved)> savedHealth() async {
    HealthReadPorts.current = _Port();
    bindHealthSourceConnect(
      h.db,
      sources: Sources.forTest([
        HealthSourceAdapter(
          sourceId: 'healthkit',
          platform: HealthPlatform.appleHealth,
          release: KindRelease.on,
          now: () => h.now,
        ),
      ]),
      kinds: StoryKinds.forTest([MeasureKind()]),
      keys: _Keys(),
      clock: () => h.now,
    );
    final way = HealthSourceConnects.current!;
    final s = await way.save(await way.connect('healthkit'));
    expect(s.saved, 2);
    return (way, s);
  }

  _Gate gated({
    FutureOr<UndoResult?> Function(int n)? before,
    void Function(int n)? after,
  }) => JournaledWriters.current = _Gate(
    JournaledWriters.current!,
    before: before,
    after: after,
  );

  UndoResult? cut(int n) => n == 1 ? throw StateError('cut') : null;

  /// Undoes [run] and is cut after the first record; its plan stays.
  Future<void> cutUndo(Future<Object?> Function() run) async {
    gated(before: cut);
    await expectLater(run(), throwsStateError);
    expect(await undoRows(), hasLength(1));
    expect(await _plans.all(owner()), hasLength(1));
  }

  /// The app is closed and opened again over the same storage; [begun] runs
  /// once the new gate stands and before the start goes on.
  Future<List<String>> restart({void Function()? begun}) async {
    WriteGateRuntime.resetForTest();
    final said = <String>[];
    final start = startWriteGateRuntime(h.db, diag: said.add);
    begun?.call();
    expect(await start, isNotNull, reason: said.join('\n'));
    return [
      for (final l in said)
        if (l.startsWith('import_undo')) l,
    ];
  }

  Future<void> until(Future<bool> Function() done) async {
    for (var i = 0; i < 400; i++) {
      if (await done()) return;
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    fail('did not happen');
  }

  /// Long enough for work that nothing holds back.
  Future<void> aWhile() =>
      Future<void>.delayed(const Duration(milliseconds: 150));

  test('a file: cut after the first record, the next start takes the rest '
      'back, once per record, and drops the plan', () async {
    final (way, s) = await savedFile();
    await cutUndo(() => way.undo(s));
    expect(await logs(), hasLength(1));
    final said = await restart();
    expect(await logs(), isEmpty);
    expect(await _plans.all(owner()), isEmpty);
    await expectUndoneOnce(2);
    // Counts only.
    expect(said, ['import_undo: plans=1 undone=2 kept=0 open=0']);
    // One more start finds nothing to do.
    expect(await restart(), isEmpty);
    await expectUndoneOnce(2);
  });

  test('the health source: cut after the first record, the next start takes '
      'the rest back', () async {
    final (way, s) = await savedHealth();
    await cutUndo(() => way.undo(s));
    await restart();
    expect(await _plans.all(owner()), isEmpty);
    await expectUndoneOnce(2);
  });

  test('the health source: the number shown is what this press took back, '
      'also after a cut and on a second press', () async {
    final (way, s) = await savedHealth();
    final real = JournaledWriters.current;
    await cutUndo(() => way.undo(s));
    JournaledWriters.current = real;
    expect(await way.undo(s), 1);
    expect(await way.undo(s), 0);
    await expectUndoneOnce(2);
    expect(await _plans.all(owner()), isEmpty);
  });

  test('cut after the gate undid a record but before the plan knew it: the '
      'next start does not undo it twice', () async {
    final (way, s) = await savedFile();
    gated(after: (n) => throw StateError('cut'));
    await expectLater(way.undo(s), throwsStateError);
    final plan = (await _plans.all(owner())).single;
    expect(plan.count(RunUndoMark.open), 2);
    expect(await undoRows(), hasLength(1));
    await restart();
    expect(await logs(), isEmpty);
    expect(await _plans.all(owner()), isEmpty);
    await expectUndoneOnce(2);
  });

  test('another account signed in: nothing of the first owner is touched and '
      'the plan waits; it goes on when the first signs in again', () async {
    final (way, s) = await savedFile();
    final first = owner();
    await cutUndo(() => way.undo(s));
    ScopeService.setCurrentUserId('user-b');
    expect(await restart(), isEmpty);
    final gate = gated();
    await aWhile();
    expect(gate.undos, 0);
    expect(await logs(), hasLength(1));
    expect(await _plans.all(first), hasLength(1));

    ScopeService.setCurrentUserId('user-a');
    await until(() async => (await _plans.all(first)).isEmpty);
    expect(await logs(), isEmpty);
    await expectUndoneOnce(2);
  });

  test('a record changed between the cut and the start stays as the person '
      'left it, and is counted', () async {
    final (way, s) = await savedFile();
    await cutUndo(() => way.undo(s));
    final left = (await logs()).single;
    await (h.db.update(h.db.routineLogs)..where((t) => t.id.equals(left.id)))
        .write(const RoutineLogsCompanion(note: Value('my own words')));
    expect(await restart(), ['import_undo: plans=1 undone=1 kept=1 open=0']);
    expect((await logs()).single.note, 'my own words');
    expect(await _plans.all(owner()), isEmpty);
    await expectUndoneOnce(1);
  });

  for (final who in ['user-a', null]) {
    test('${who == null ? 'the guest' : 'an account'} erased while the undo '
        'goes on: neither a record nor a plan comes back', () async {
      ScopeService.setCurrentUserId(who);
      final (way, s) = await savedFile();
      final erased = owner();
      final scope = ScopeService.currentScope();
      await cutUndo(() => way.undo(s));

      final hold = Completer<UndoResult?>();
      late _Gate gate;
      late Future<Object?> press;
      late Future<void> wipe;
      WriteGateRuntime.resetForTest();
      final start = startWriteGateRuntime(h.db, diag: (_) {});
      gate = gated(before: (n) => n == 0 ? hold.future : null);
      await until(() async => gate.undos == 1);
      // The button is pressed again meanwhile: its turn comes after.
      press = SourceFileImports.current!.undo(s);
      wipe = BackupLifecycle.wipe(() async {
        await h.db.delete(h.db.routineLogs).go();
        await DriftWriteJournalStore(h.db).deleteOwner(erased);
        await HiveService.clearScopeData(scope);
      });
      await aWhile();
      // A deleted account is signed out as soon as its records are gone.
      if (who != null) ScopeService.setCurrentUserId(null);
      hold.complete(null);
      expect(await start, isNotNull);
      await press;
      await wipe;
      await aWhile();
      expect(await logs(), isEmpty);
      expect(await undoRows(), isEmpty);
      expect(await _plans.all(erased), isEmpty);
    });
  }

  test('the button pressed while the start carries the undo on: one after '
      'the other, no plan is written back after it was finished', () async {
    final (way, s) = await savedFile();
    await cutUndo(() => way.undo(s));
    final hold = Completer<UndoResult?>();
    var released = false;
    late _Gate gate;
    WriteGateRuntime.resetForTest();
    final start = startWriteGateRuntime(h.db, diag: (_) {});
    gate = gated(
      before: (n) {
        if (n == 0) return hold.future;
        // The next record after the wait meets a storage error, once.
        if (released) {
          released = false;
          return const UndoResult(UndoStatus.failed);
        }
        return null;
      },
    );
    await until(() async => gate.undos == 1);
    final press = SourceFileImports.current!.undo(s);
    await aWhile();
    released = true;
    hold.complete(null);
    await start;
    expect((await press)!.finished, isTrue);
    expect(await logs(), isEmpty);
    expect(await _plans.all(owner()), isEmpty);
    await expectUndoneOnce(2);
  });

  test('two starts in a row: an account change carries on once, a dropped '
      'binding not at all', () async {
    final (way, s) = await savedFile();
    final first = owner();
    await cutUndo(() => way.undo(s));
    ScopeService.setCurrentUserId('user-b');
    WriteGateRuntime.resetForTest();
    final said = <String>[];
    await startWriteGateRuntime(h.db, diag: said.add);
    await startWriteGateRuntime(h.db, diag: said.add);
    final other = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(other.close);
    await startWriteGateRuntime(other, diag: said.add);
    await startWriteGateRuntime(h.db, diag: said.add);
    said.clear();
    // The storage does not answer: the plan stays, each try says so.
    final gate = gated(before: (_) => const UndoResult(UndoStatus.failed));
    ScopeService.setCurrentUserId('user-a');
    await until(() async => said.isNotEmpty);
    await aWhile();
    expect(said, ['import_undo: plans=1 undone=0 kept=0 open=2']);
    expect(gate.undos, 2);
    expect(await _plans.all(first), hasLength(1));

    WriteGateRuntime.resetForTest();
    ScopeService.setCurrentUserId('user-b');
    ScopeService.setCurrentUserId('user-a');
    await aWhile();
    expect(said, hasLength(1));
    expect(gate.undos, 2);
  });

  test('a storage error at the start: the start still answers, the plan '
      'stays for the next one', () async {
    final (way, s) = await savedFile();
    await cutUndo(() => way.undo(s));
    expect(
      await restart(
        begun: () => gated(before: (_) => throw StateError('storage')),
      ),
      ['import_undo: plans=1 undone=0 kept=0 open=2'],
    );
    expect(await _plans.all(owner()), hasLength(1));
    // The plans themselves cannot be read.
    expect(
      await restart(
        begun: () => bindSourceFileImport(h.db, undoStore: _BrokenPlans()),
      ),
      ['import_undo: error StateError'],
    );
    await restart();
    expect(await logs(), isEmpty);
    expect(await _plans.all(owner()), isEmpty);
    await expectUndoneOnce(2);
  });

  test('the owner\'s store closed at the start: it is not opened for this, '
      'the plan waits for the next start', () async {
    final (way, s) = await savedFile();
    await cutUndo(() => way.undo(s));
    late _Gate gate;
    await Hive.box<dynamic>(PersonalMetaBox.boxName).close();
    expect(await restart(begun: () => gate = gated()), isEmpty);
    expect(gate.undos, 0);
    expect(Hive.isBoxOpen(PersonalMetaBox.boxName), isFalse);
    expect(await logs(), hasLength(1));
    expect(await PersonalMetaBox.ensureOpen(), isTrue);
    await restart();
    expect(await logs(), isEmpty);
    expect(await _plans.all(owner()), isEmpty);
    await expectUndoneOnce(2);
  });

  test('without a plan nothing is asked of the journal and nothing is '
      'written', () async {
    await savedFile();
    late _Gate gate;
    expect(await restart(begun: () => gate = gated()), isEmpty);
    expect(gate.undos, 0);
    expect(await logs(), hasLength(2));
    expect(PersonalMetaBox.read().containsKey(importUndoKey), isFalse);
  });
}
