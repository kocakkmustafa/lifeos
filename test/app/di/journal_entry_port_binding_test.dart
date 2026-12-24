// L2-156 — a Day One file through the source strip lands as journal
// entries the journal screen reads, through the real gate (the journal list
// record) and the real binding: one entry per Day One entry with its own
// words and day; a retry or a second import adds nothing; undo takes it
// away; the same words already on that day are a conflict; another owner
// reads and writes nothing. All entries are invented.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/journal_entry_port_binding.dart';
import 'package:lifeos/application/sources/dayone_adapter.dart';
import 'package:lifeos/application/sources/file_adapters.dart'
    show FileRowReject;
import 'package:lifeos/application/sources/source_status_store.dart';
import 'package:lifeos/application/sources/source_strip.dart';
import 'package:lifeos/application/sources/sources.dart';
import 'package:lifeos/application/story/kinds/journal_entry_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/aes_gcm_inverse_cipher.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/journal_gate_writer.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_hive_executor.dart';
import 'package:lifeos/data/sources/journal_source_memory.dart';
import 'package:lifeos/domain/compute/import_parsers/dayone_parser.dart';
import 'package:lifeos/domain/sources/source_adapter.dart';
import 'package:lifeos/domain/sources/source_duplicates.dart'
    show SourceDuplicate;
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import '../../domain/write_gate/write_gate_test_support.dart';

class _Keys implements SourceRowKeys {
  @override
  Future<List<int>> keyFor(String ownerRef) async =>
      List<int>.generate(32, (i) => ownerRef.codeUnits.last + i);
}

/// Every zone at offset zero: the day is the UTC day.
class _Zones implements ZoneOffsets, ZoneTable {
  @override
  Future<ZoneTable> load(Set<String> zones) async => this;
  @override
  Duration? offsetAt(String zone, DateTime utc) => Duration.zero;
}

String _file(List<(String, String)> entries) => jsonEncode({
  'metadata': {'version': '1.0'},
  'entries': [
    for (final (at, text) in entries)
      {
        'uuid': 'U${at.hashCode}',
        'creationDate': at,
        'modifiedDate': at,
        'timeZone': 'UTC',
        'text': text,
        'starred': false,
      },
  ],
});

final _two = _file([
  ('2026-12-05T20:15:00Z', 'A quiet evening, a long walk.'),
  ('2026-12-04T07:30:00Z', 'Early start, fresh coffee.'),
]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late AppDatabase db;
  late DriftJournaledWriter gate;
  late SourceStrip strip;
  final keys = _Keys();

  String owner() => ownerRefForScope(ScopeService.currentScope());

  /// What the journal screen reads: the active owner's list.
  List<(String, String)> journal() => [
    for (final e
        in readJournalListInScope(ScopeService.currentScope()) ?? const [])
      ('${e['date']}'.substring(0, 10), '${e['content']}'),
  ];

  Future<int> journalRows() async =>
      (await db.select(db.writeJournals).get()).length;

  Future<SourceBatch> read(String file) => strip.read(
    kDayOneSourceId,
    SourceReadRequest(
      ownerRef: owner(),
      types: const {kDayOneJournalEntry},
      from: DateTime(2026, 12, 1),
      to: DateTime(2026, 12, 19),
      file: SourceFile(
        name: 'Journal.json',
        bytes: Uint8List.fromList(utf8.encode(file)),
      ),
    ),
    SourceCancelFlag(),
  );

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_journal_port_');
    ScopeService.setCurrentUserId('user-a');
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': 'fixture-device',
    });
    DeviceIdService.debugResetCacheForTesting();
    await HiveService.initForTesting(
      fixture.path,
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 7 + 5) % 256)),
    );
    db = AppDatabase.forTesting(NativeDatabase.memory());
    final exec = DriftJournalExecutor(
      journal: DriftWriteJournalStore(db),
      data: TrackerHiveExecutor(others: FakeExecutor()),
      inverseCipher: AesGcmInverseCipher(
        () async => Uint8List.fromList(List<int>.generate(32, (i) => i + 9)),
      ),
    );
    TrackerEntryGateWriter.executor = exec;
    gate = DriftJournaledWriter(db, families: const {}, planned: exec);
    JournaledWriters.current = gate;
    bindJournalEntryPort();
    final kinds = StoryKinds.forTest([JournalEntryKind()]);
    strip = SourceStrip(
      sources: Sources.forTest([DayOneAdapter(keys: keys, zones: _Zones())]),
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
    JournalEntryPorts.current = null;
    TrackerEntryGateWriter.executor = null;
    JournaledWriters.current = null;
    await db.close();
    HiveService.debugClearOnDataChangedForTesting();
    await Hive.close();
    ScopeService.setCurrentUserId(null);
    await fixture.delete(recursive: true);
  });

  test('chosen entries land in the journal the screen reads, each with its '
      'own words and day; a retry and a second import add nothing; undo '
      'takes them away', () async {
    final b = await read(_two);
    expect(b.items, hasLength(2));
    final c = await strip.chooseAll(b, ownerRefNow: owner());
    expect({for (final i in c.items) i.state}, {StripItemState.saved});
    expect(journal(), [
      ('2026-12-05', 'A quiet evening, a long walk.'),
      ('2026-12-04', 'Early start, fresh coffee.'),
    ]);
    final rows = await journalRows();
    expect(
      (await db.select(db.writeJournals).get()).map((r) => r.kind).toSet(),
      {JournalGateWriter.kind},
    );

    final retry = await strip.chooseAll(
      b.withItems([
        for (final i in c.items) i.copyWith(state: StripItemState.open),
      ]),
      ownerRefNow: owner(),
    );
    expect({for (final i in retry.items) i.state}, {StripItemState.saved});
    expect(await journalRows(), rows);
    expect(journal(), hasLength(2));

    final again = await read(_two);
    expect([again.items.length, again.known], [0, 2]);

    // The journal is one list record: the last write is undone first.
    for (final i in c.items.reversed) {
      expect(
        (await strip.commit.undo(i, ownerRefNow: owner())).state,
        StripItemState.undone,
      );
    }
    expect(journal(), isEmpty);
    final after = await read(_two);
    expect([after.items.length, after.status.undoneCount], [0, 2]);
  });

  test('the same words already on that day are a conflict: the default '
      'writes nothing', () async {
    final first = await read(
      _file([('2026-12-05T09:00:00Z', 'A quiet evening, a long walk.')]),
    );
    await strip.chooseAll(first, ownerRefNow: owner());
    final b = await read(_two);
    expect(
      b.items.where((i) => i.duplicate == SourceDuplicate.likely),
      hasLength(1),
    );
    await strip.chooseAll(b, ownerRefNow: owner());
    expect(journal(), hasLength(2));
  });

  test('another owner: a choose for it writes nothing; it reads nothing of '
      'the first owner\'s journal', () async {
    final b = await read(_two);
    final c = await strip.chooseAll(b, ownerRefNow: 'acct:user-b');
    expect(c.items.every((i) => i.state == StripItemState.open), isTrue);
    expect(journal(), isEmpty);
    await strip.chooseAll(b, ownerRefNow: owner());
    final port = JournalEntryPorts.current!;
    expect(await port.entriesOn('acct:user-b', '2026-12-05'), isEmpty);
    ScopeService.setCurrentUserId('user-b');
    expect(await port.entriesOn('acct:user-a', '2026-12-05'), isEmpty);
    expect(journal(), isEmpty);
    final theirs = await read(_two);
    expect(theirs.items, hasLength(2));
  });

  test('the adapter gives a journal entry proposal with its words; an '
      'entry without a kind to write it is counted', () async {
    final r = await DayOneAdapter(keys: keys, zones: _Zones()).read(
      SourceReadRequest(
        ownerRef: owner(),
        types: const {kDayOneJournalEntry},
        from: DateTime(2026, 12, 1),
        to: DateTime(2026, 12, 19),
        file: SourceFile(
          name: 'Journal.json',
          bytes: Uint8List.fromList(utf8.encode(_two)),
        ),
      ),
      SourceCancelFlag(),
    );
    const adapter = DayOneAdapter();
    final p = adapter.toProposal(r.records.first, [JournalEntryKind()]);
    expect(p, isA<JournalEntryProposal>());
    expect((p! as JournalEntryProposal).time, '20:15');
    expect(adapter.toProposal(r.records.first, const []), isNull);
    expect(adapter.rejectReason(r.records.first), FileRowReject.noTarget);
  });
}
