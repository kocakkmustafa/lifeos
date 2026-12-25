// L2-156 — a Loop file through the source strip lands as the day logs of
// the routine the person matched the habit to, where the routine screens
// read them, through the real gate (routine log family) and the real
// binding: a done day is a completed log, a skipped day a skipped one; an
// unmatched habit is counted; a retry or a second import adds nothing;
// undo takes them away; a day the routine is already logged is a conflict;
// another owner reads and writes nothing. All habits are invented.
import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/habit_check_port_binding.dart';
import 'package:lifeos/application/sources/file_adapters.dart';
import 'package:lifeos/application/sources/source_status_store.dart';
import 'package:lifeos/application/sources/source_strip.dart';
import 'package:lifeos/application/sources/sources.dart';
import 'package:lifeos/application/story/kinds/habit_check_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/repositories/write/routine_writes.dart';
import 'package:lifeos/data/sources/journal_source_memory.dart';
import 'package:lifeos/data/write_families/families_042.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/sources/source_adapter.dart';
import 'package:lifeos/domain/sources/source_duplicates.dart'
    show SourceDuplicate;
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_duplicates.dart' show ConflictChoice;
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

class _Keys implements SourceRowKeys {
  @override
  Future<List<int>> keyFor(String ownerRef) async =>
      List<int>.generate(32, (i) => ownerRef.codeUnits.last + i);
}

const _loop =
    'Date,Read,Run,\n'
    '2026-12-06,YES_MANUAL,YES_AUTO,\n'
    '2026-12-05,SKIP,NO,\n';

void main() {
  late AppDatabase db;
  late DriftJournaledWriter gate;
  late SourceStrip strip;
  final keys = _Keys();

  String owner() => ownerRefForScope(ScopeService.currentScope());

  Future<List<(String, bool, bool)>> logs() async => [
    for (final l in await RoutineRepository(
      db,
    ).logsForRoutine('r-read', days: 100000))
      (l.date, l.completed, l.skipped),
  ];

  Future<int> journalRows() async =>
      (await db.select(db.writeJournals).get()).length;

  Future<SourceBatch> read({bool match = true}) => strip.read(
    kLoopSourceId,
    SourceReadRequest(
      ownerRef: owner(),
      types: const {kFileHabitCheck},
      from: DateTime(2026, 12, 1),
      to: DateTime(2026, 12, 19),
      file: SourceFile(
        name: 'Checkmarks.csv',
        bytes: Uint8List.fromList(utf8.encode(_loop)),
        options: {if (match) loopHabitOption('Read'): 'r-read'},
      ),
    ),
    SourceCancelFlag(),
  );

  setUp(() async {
    AccountSwitchBarrier.debugReset();
    ScopeService.setCurrentUserId('user-a');
    db = AppDatabase.forTesting(NativeDatabase.memory());
    gate = DriftJournaledWriter(db, families: writeFamilies(db));
    JournaledWriters.current = gate;
    final at = DateTime.utc(2026, 11, 1);
    await RoutineWrites(db).createRoutine(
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
    bindHabitCheckPort(db);
    final kinds = StoryKinds.forTest([HabitCheckKind()]);
    strip = SourceStrip(
      sources: Sources.forTest([LoopAdapter(keys: keys)]),
      kinds: kinds,
      status: MemorySourceStatusStore(),
      commit: StoryCommit(
        kinds: kinds,
        gate: () => gate,
        activeOwner: owner,
        isUndone: (j) async =>
            (await db
                    .customSelect(
                      'SELECT 1 FROM write_journals WHERE journal_id = ?',
                      variables: [Variable.withString('j-undo-$j')],
                    )
                    .get())
                .isNotEmpty,
      ),
      memory: JournalSourceMemory(db),
      keys: keys,
    );
  });

  tearDown(() async {
    HabitCheckPorts.current = null;
    JournaledWriters.current = null;
    ScopeService.setCurrentUserId(null);
    await db.close();
  });

  test('matched checks land as the routine\'s day logs (done and skipped); '
      'the unmatched habit is counted; a retry and a second import add '
      'nothing; undo takes them away', () async {
    final b = await read();
    expect(b.items, hasLength(2));
    expect(
      b.rejects.where((r) => r.reason == FileRowReject.noTarget),
      hasLength(1), // Run, not matched
    );
    final c = await strip.chooseAll(b, ownerRefNow: owner());
    expect({for (final i in c.items) i.state}, {StripItemState.saved});
    expect(await logs(), [
      ('2026-12-05', false, true),
      ('2026-12-06', true, false),
    ]);
    expect(
      await RoutineRepository(db).countCompletedOn(DateTime(2026, 12, 6)),
      1,
    );
    final rows = await journalRows();
    expect(
      (await db.select(db.writeJournals).get()).map((r) => r.kind).toList(),
      [Kinds042.routine, Kinds042.routineLog, Kinds042.routineLog],
    );

    final retry = await strip.chooseAll(
      b.withItems([
        for (final i in c.items) i.copyWith(state: StripItemState.open),
      ]),
      ownerRefNow: owner(),
    );
    expect({for (final i in retry.items) i.state}, {StripItemState.saved});
    expect(await journalRows(), rows);
    expect(await logs(), hasLength(2));

    final again = await read();
    expect([again.items.length, again.known], [0, 2]);

    await strip.undoAll(c, ownerRefNow: owner());
    expect(await logs(), isEmpty);
    final after = await read();
    expect([after.items.length, after.status.undoneCount], [0, 2]);
  });

  test('without the person\'s match no check is offered', () async {
    final b = await read(match: false);
    expect(b.items, isEmpty);
    expect(
      b.rejects.where((r) => r.reason == FileRowReject.noTarget),
      hasLength(3),
    );
  });

  test('a day the routine is logged already (on the routine screen) is a '
      'conflict: the default writes nothing', () async {
    await RoutineRepository(db).markCompleted('r-read', DateTime(2026, 12, 6));
    final b = await read();
    expect(
      b.items.where((i) => i.duplicate == SourceDuplicate.likely),
      hasLength(1),
    );
    await strip.chooseAll(b, ownerRefNow: owner());
    expect(await logs(), [
      ('2026-12-05', false, true),
      ('2026-12-06', true, false),
    ]);
  });

  test('another owner: a choose for it writes nothing; it reads nothing of '
      'the first owner\'s logs and cannot log the first owner\'s '
      'routine', () async {
    final b = await read();
    final c = await strip.chooseAll(b, ownerRefNow: 'acct:user-b');
    expect(c.items.every((i) => i.state == StripItemState.open), isTrue);
    await strip.chooseAll(b, ownerRefNow: owner());
    final port = HabitCheckPorts.current!;
    expect(await port.checksOn('acct:user-b', '2026-12-06'), isEmpty);
    ScopeService.setCurrentUserId('user-b');
    expect(await port.checksOn('acct:user-a', '2026-12-06'), isEmpty);
    expect(await port.checksOn('acct:user-b', '2026-12-06'), isEmpty);
    final theirs = await read();
    expect(theirs.items, hasLength(2));
    final tried = await strip.chooseAll(theirs, ownerRefNow: owner());
    expect(tried.items.any((i) => i.state == StripItemState.saved), isFalse);
    ScopeService.setCurrentUserId('user-a');
    expect(await logs(), hasLength(2));
  });

  test('without the binding nothing is written', () async {
    HabitCheckPorts.current = null;
    final c = await strip.chooseAll(await read(), ownerRefNow: owner());
    expect(c.items.any((i) => i.state == StripItemState.saved), isFalse);
    expect(await logs(), isEmpty);
  });

  test('a day logged after the read is checked inside the write: no second '
      'log; two habit folders of one name matched to one routine write one '
      'log a day', () async {
    final b = await read();
    await RoutineRepository(db).markCompleted('r-read', DateTime(2026, 12, 6));
    final c = await strip.chooseAll(b, ownerRefNow: owner());
    expect(c.items.where((i) => i.state == StripItemState.saved), hasLength(1));
    expect(await logs(), [
      ('2026-12-05', false, true),
      ('2026-12-06', true, false),
    ]);

    final zip = Archive()
      ..addFile(
        ArchiveFile.string(
          '001 Read/Checkmarks.csv',
          'Date,Value,Notes\n2026-12-03,YES_MANUAL,\n',
        ),
      )
      ..addFile(
        ArchiveFile.string(
          '002 Read/Checkmarks.csv',
          'Date,Value,Notes\n2026-12-03,YES_MANUAL,\n',
        ),
      );
    final twice = await strip.read(
      kLoopSourceId,
      SourceReadRequest(
        ownerRef: owner(),
        types: const {kFileHabitCheck},
        from: DateTime(2026, 12, 1),
        to: DateTime(2026, 12, 19),
        file: SourceFile(
          name: 'Loop.zip',
          bytes: Uint8List.fromList(ZipEncoder().encode(zip)),
          options: {loopHabitOption('Read'): 'r-read'},
        ),
      ),
      SourceCancelFlag(),
    );
    expect(twice.items, hasLength(2));
    await strip.chooseAll(twice, ownerRefNow: owner());
    expect((await logs()).where((l) => l.$1 == '2026-12-03'), hasLength(1));
  });

  test('replace keeps the person\'s note when the row has none; undo puts '
      'the previous log back exactly', () async {
    await RoutineRepository(
      db,
    ).markCompleted('r-read', DateTime(2026, 12, 5), note: 'own words');
    Future<RoutineLogData> log5() => (db.select(
      db.routineLogs,
    )..where((l) => l.date.equals('2026-12-05'))).getSingle();
    final before = await log5();
    final b = await read();
    final conflict = b.items.singleWhere(
      (i) => i.duplicate == SourceDuplicate.likely,
    );
    final replaced = await strip.commit.chooseSource(
      conflict.copyWith(conflict: ConflictChoice.replace),
      ownerRef: owner(),
      ownerRefNow: owner(),
    );
    expect(replaced.state, StripItemState.saved);
    final now = await log5();
    expect((now.completed, now.skipped, now.note), (false, true, 'own words'));
    await strip.commit.undo(replaced, ownerRefNow: owner());
    expect((await log5()).toJson(), before.toJson());
  });

  test(
    'the adapter gives a habit check proposal for a matched habit',
    () async {
      final r = await LoopAdapter(keys: keys).read(
        SourceReadRequest(
          ownerRef: owner(),
          types: const {kFileHabitCheck},
          from: DateTime(2026, 12, 1),
          to: DateTime(2026, 12, 19),
          file: SourceFile(
            name: 'Checkmarks.csv',
            bytes: Uint8List.fromList(utf8.encode(_loop)),
            options: {loopHabitOption('read'): 'r-read'},
          ),
        ),
        SourceCancelFlag(),
      );
      final adapter = LoopAdapter(keys: keys);
      final read = r.records.firstWhere((x) => x.fields['habit'] == 'Read');
      final p = adapter.toProposal(read, [HabitCheckKind()]);
      expect(p, isA<HabitCheckProposal>());
      expect((p! as HabitCheckProposal).routineId, 'r-read');
      final run = r.records.firstWhere((x) => x.fields['habit'] == 'Run');
      expect(adapter.toProposal(run, [HabitCheckKind()]), isNull);
    },
  );
}
