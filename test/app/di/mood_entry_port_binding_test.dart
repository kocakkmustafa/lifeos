// L2-156 — a Daylio file through the source strip lands as the day's mood
// the mood screen reads (the brain's `mood:<day>` cell), through the real
// gate and the real binding: one mood per day (the latest entry), a retry
// or a second import adds nothing, undo takes it away, a day that has a
// mood is a conflict, another owner reads and writes nothing. Without the
// binding nothing is offered. All entries are invented.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/mood_entry_port_binding.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart' show recordEraseLocker;
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/core/storage/record_write_lock.dart';
import 'package:lifeos/domain/write_gate/write_lock.dart' show WriteGateBarrier;
import 'package:lifeos/application/sources/file_adapters.dart';
import 'package:lifeos/application/sources/source_status_store.dart';
import 'package:lifeos/application/sources/source_strip.dart';
import 'package:lifeos/application/sources/sources.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/aes_gcm_inverse_cipher.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/data/repositories/write/brain_rows.dart';
import 'package:lifeos/data/sources/journal_source_memory.dart';
import 'package:lifeos/data/write_families/families_044.dart';
import 'package:lifeos/domain/sources/source_adapter.dart';
import 'package:lifeos/domain/sources/source_duplicates.dart'
    show SourceDuplicate;
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_duplicates.dart' show ConflictChoice;
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';

import '../../domain/write_gate/write_gate_test_support.dart';

class _Keys implements SourceRowKeys {
  @override
  Future<List<int>> keyFor(String ownerRef) async =>
      List<int>.generate(32, (i) => ownerRef.codeUnits.last + i);
}

const _file =
    'full_date,date,weekday,time,mood,activities,note_title,note\n'
    '2026-12-05,5 Dec,Saturday,21:00,rad,friends,Good day,long walk\n'
    '2026-12-05,5 Dec,Saturday,08:10,meh,,,\n'
    '2026-12-04,4 Dec,Friday,19:45,bad,,,\n';

void main() {
  late AppDatabase db;
  late BrainDatabase brain;
  late BrainStore store;
  late DriftJournaledWriter gate;
  late SourceStrip strip;
  final keys = _Keys();

  String owner() => ownerRefForScope(ScopeService.currentScope());

  Future<Cell?> moodOf(String day) =>
      store.session.repository.cellById('mood:$day');

  Future<int> journalRows() async =>
      (await db.select(db.writeJournals).get()).length;

  Future<SourceBatch> read({String? as}) => strip.read(
    kDaylioSourceId,
    SourceReadRequest(
      ownerRef: as ?? owner(),
      types: const {kFileMood},
      from: DateTime(2026, 12, 1),
      to: DateTime(2026, 12, 19),
      file: SourceFile(
        name: 'daylio.csv',
        bytes: Uint8List.fromList(utf8.encode(_file)),
      ),
    ),
    SourceCancelFlag(),
  );

  setUp(() {
    ScopeService.setCurrentUserId('user-a');
    db = AppDatabase.forTesting(NativeDatabase.memory());
    brain = BrainDatabase(NativeDatabase.memory());
    final exec = DriftJournalExecutor(
      journal: DriftWriteJournalStore(db),
      data: wrapExecutor044(FakeExecutor()),
      inverseCipher: AesGcmInverseCipher(
        () async => Uint8List.fromList(List<int>.generate(32, (i) => i + 3)),
      ),
    );
    TrackerEntryGateWriter.executor = exec;
    // As production binds them (write_gate_runtime.dart): the record lock
    // and the account switch barrier.
    RecordErasureHook.locker = recordEraseLocker;
    RecordWriteLock.locker = recordEraseLocker;
    WriteGateBarrier.hold = AccountSwitchBarrier.hold;
    gate = DriftJournaledWriter(db, families: const {}, planned: exec);
    JournaledWriters.current = gate;
    store = BrainStore(
      repository: DriftBrainRepository(brain),
      index: DriftSemanticIndex(brain),
      erase: brain.eraseAll,
      legacyClaimant: (o) => o,
    );
    bindMoodEntryPort();
    final kinds = StoryKinds.forTest([MeasureKind()]);
    final status = MemorySourceStatusStore();
    strip = SourceStrip(
      sources: Sources.forTest([DaylioAdapter(keys: keys)]),
      kinds: kinds,
      status: status,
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
    RecordErasureHook.locker = null;
    RecordWriteLock.locker = null;
    WriteGateBarrier.hold = null;
    MoodEntryPorts.current = null;
    await store.close();
    TrackerEntryGateWriter.executor = null;
    JournaledWriters.current = null;
    ScopeService.setCurrentUserId(null);
    await brain.close();
    await db.close();
  });

  test('chosen entries land as the day\'s mood the mood screen reads, one '
      'per day (the latest); a retry and a second import add nothing; '
      'undo takes them away and the next read knows them as undone', () async {
    final b = await read();
    expect(b.items, hasLength(2));
    expect(
      b.rejects.map((r) => (r.line, r.reason)),
      contains((3, FileRowReject.earlierMoodOfDay)),
    );
    final c = await strip.chooseAll(b, ownerRefNow: owner());
    expect({for (final i in c.items) i.state}, {StripItemState.saved});
    final d5 = await moodOf('2026-12-05');
    expect(d5?.data['value'], 5);
    expect(d5?.data['note'], 'Good day long walk');
    expect((await moodOf('2026-12-04'))?.data['value'], 2);
    final rows = await journalRows();
    expect(rows, 2);
    expect(
      (await db.select(db.writeJournals).get()).map((r) => r.kind).toSet(),
      {BrainKinds.cell},
    );

    // A retry of the same items: the gate answers the keys, nothing new.
    final retry = await strip.chooseAll(
      b.withItems([
        for (final i in c.items) i.copyWith(state: StripItemState.open),
      ]),
      ownerRefNow: owner(),
    );
    expect({for (final i in retry.items) i.state}, {StripItemState.saved});
    expect(await journalRows(), rows);
    expect((await moodOf('2026-12-05'))?.data['value'], 5);

    final again = await read();
    expect([again.items.length, again.known], [0, 2]);

    await strip.undoAll(c, ownerRefNow: owner());
    expect(await moodOf('2026-12-05'), isNull);
    expect(await moodOf('2026-12-04'), isNull);
    final after = await read();
    expect([after.items.length, after.status.undoneCount], [0, 2]);
  });

  test('a day that has a mood (the mood screen\'s) is a conflict: the '
      'default writes nothing; replace writes it and undo brings the old '
      'one back', () async {
    await store.session.repository.upsertCell(
      Cell(
        id: 'mood:2026-12-05',
        family: CellFamily.measurement,
        domain: LifeDomain.health,
        kind: 'mood',
        label: 'Ruh hâli',
        occurredAt: DateTime(2026, 12, 5),
        recordedAt: DateTime(2026, 12, 5, 22),
        provenance: Provenance.userStated,
        data: const {
          'value': 3,
          'gratitude': 'tea',
          'note': 'own words',
          'factors': ['work'],
        },
      ),
    );
    final before = (await moodOf('2026-12-05'))!.data;
    final b = await read();
    final conflict = b.items.singleWhere(
      (i) => i.duplicate == SourceDuplicate.likely,
    );
    final c = await strip.chooseAll(b, ownerRefNow: owner());
    expect((await moodOf('2026-12-05'))?.data['value'], 3);
    expect(c.items.where((i) => i.state == StripItemState.saved), hasLength(1));

    final replaced = await strip.commit.chooseSource(
      conflict.copyWith(conflict: ConflictChoice.replace),
      ownerRef: owner(),
      ownerRefNow: owner(),
    );
    expect(replaced.state, StripItemState.saved);
    final now = (await moodOf('2026-12-05'))!.data;
    expect(
      (now['value'], now['gratitude'], now['note']),
      (5, 'tea', 'Good day long walk'),
    );
    expect(now['factors'], ['work']);
    await strip.commit.undo(replaced, ownerRefNow: owner());
    expect((await moodOf('2026-12-05'))!.data, before);
  });

  test('another owner: a choose for it writes nothing, it reads nothing of '
      'the first owner\'s moods, its own read is new', () async {
    final b = await read();
    final c = await strip.chooseAll(b, ownerRefNow: 'acct:user-b');
    expect(c.items.every((i) => i.state == StripItemState.open), isTrue);
    expect(await moodOf('2026-12-05'), isNull);
    await strip.chooseAll(b, ownerRefNow: owner());
    final port = MoodEntryPorts.current!;
    expect(await port.moodOn('acct:user-b', '2026-12-05'), isNull);
    ScopeService.setCurrentUserId('user-b');
    expect(await port.moodOn('acct:user-a', '2026-12-05'), isNull);
    expect(await moodOf('2026-12-05'), isNull);
    final theirs = await read();
    expect(theirs.items, hasLength(2));
  });

  for (final op in ['a save', 'a deletion']) {
    test('$op while another writer of the same day holds the record and '
        'still has to write: neither waits for the other for ever', () async {
      const id = 'mood:2026-12-05';
      Cell mood(int v) => Cell(
        id: id,
        family: CellFamily.measurement,
        domain: LifeDomain.health,
        kind: 'mood',
        label: 'Ruh hali',
        occurredAt: DateTime(2026, 12, 5),
        recordedAt: DateTime(2026, 12, 5, 22),
        provenance: Provenance.userStated,
        data: {'value': v, 'source': 'story'},
      );
      final repo = store.session.repository;
      if (op == 'a deletion') await repo.upsertCell(mood(1));
      final held = Completer<void>();
      final go = Completer<void>();
      // As the mood screen writes: the record first, then the cell.
      final screen = RecordErasureHook.guard<void>([id], () async {
        held.complete();
        await go.future;
        await repo.upsertCell(mood(2));
      });
      await held.future;
      final c = KindWriteContext(
        ownerRef: owner(),
        key: 'k-both',
        recordId: 'r-both',
        source: WriteSource.ui,
        occurredAt: DateTime(2026, 12, 5, 21),
        gate: gate,
        op: op == 'a save' ? WriteOp.create : WriteOp.delete,
      );
      final port = MoodEntryPorts.current!;
      final said = op == 'a save'
          ? port.writeMood(c, value: 4, day: '2026-12-05')
          : port.removeMood(c, day: '2026-12-05');
      await Future<void>.delayed(const Duration(milliseconds: 100));
      go.complete();
      await screen.timeout(const Duration(seconds: 5));
      final r = await said.timeout(const Duration(seconds: 5));
      if (op == 'a save') {
        // The day has the other writer's mood by now.
        expect(r.error, kMoodDayTaken);
        expect((await moodOf('2026-12-05'))?.data['value'], 2);
      } else {
        expect(r.status, WriteStatus.applied);
        expect(await moodOf('2026-12-05'), isNull);
      }
    });
  }

  test('without the binding no mood is offered: counted with its reason, '
      'nothing written', () async {
    MoodEntryPorts.current = null;
    final b = await read();
    expect(b.items, isEmpty);
    expect(
      b.rejects.where((r) => r.reason == FileRowReject.noDoublesCheck),
      hasLength(2),
    );
    expect(await journalRows(), 0);
  });

  test('the adapter gives a mood proposal once the port is bound', () async {
    final r = await DaylioAdapter(keys: keys).read(
      SourceReadRequest(
        ownerRef: owner(),
        types: const {kFileMood},
        from: DateTime(2026, 12, 1),
        to: DateTime(2026, 12, 19),
        file: SourceFile(
          name: 'daylio.csv',
          bytes: Uint8List.fromList(utf8.encode(_file)),
        ),
      ),
      SourceCancelFlag(),
    );
    final p = DaylioAdapter(
      keys: keys,
    ).toProposal(r.records.first, [MeasureKind()]);
    expect(p, isA<FileMeasureProposal>());
    expect((p! as FileMeasureProposal).note, 'Good day long walk');
  });
}
