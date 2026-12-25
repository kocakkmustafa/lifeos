// L2-156, L2-157, L2-159 — the one way in for a file of another app, through
// the REAL start of the write gate (StoryBindingHarness) and the real
// binding: the start binds the way in and its ports (red without the line
// in write_gate_runtime.dart); a Daylio, Loop, Day One or Streaks file gives
// a preview with its counts, saves only on save, a retry writes nothing
// twice, one undo takes the whole import back, another account writes
// nothing. All files are invented.
import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/storage/hive_service.dart'
    show readJournalListInScope;
import 'package:lifeos/app/di/source_file_import_binding.dart';
import 'package:lifeos/application/sources/bank_statement_adapter.dart'
    show BankStatementPorts;
import 'package:lifeos/application/sources/dayone_adapter.dart';
import 'package:lifeos/application/sources/file_adapters.dart';
import 'package:lifeos/application/sources/import_run_undo.dart';
import 'package:lifeos/application/sources/source_file_import.dart';
import 'package:lifeos/application/sources/sources.dart';
import 'package:lifeos/application/sources/streaks_adapter.dart';
import 'package:lifeos/application/story/kinds/habit_check_kind.dart';
import 'package:lifeos/application/story/kinds/journal_entry_kind.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/repositories/write/routine_writes.dart';
import 'package:lifeos/domain/compute/import_parsers/dayone_parser.dart';
import 'package:lifeos/domain/compute/import_parsers/streaks_parser.dart';
import 'package:lifeos/domain/sources/source_adapter.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';

import 'story_binding_harness.dart';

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

SourceFile _file(String name, String text) =>
    SourceFile(name: name, bytes: Uint8List.fromList(utf8.encode(text)));

const _daylio =
    'full_date,date,weekday,time,mood,activities,note_title,note\n'
    '2026-12-06,6 Dec,Sunday,21:00,good,walk,,A calm day\n'
    '2026-12-06,6 Dec,Sunday,08:00,meh,,,\n'
    '2026-12-05,5 Dec,Saturday,19:00,rad,,,\n'
    '2026-12-04,4 Dec,Friday,19:00,sleepy,,,\n'
    'not-a-day,?,?,10:00,good,,,\n';

const _loop =
    'Date,Read,Run,\n'
    '2026-12-06,YES_MANUAL,YES_MANUAL,\n'
    '2026-12-05,SKIP,NO,\n'
    '2026-12-04,NO,UNKNOWN,\n';

const _streaks =
    'entry_date,entry_type,title,task_id\n'
    '20261206,completed_manually,Read,t-1\n'
    '20261205,missed_manually,Read,t-1\n'
    '20261204,completed_auto,Read,t-1\n'
    '20261203,skipped_manually,Read,t-1\n';

String _dayOne(List<Map<String, Object?>> entries) => jsonEncode({
  'metadata': {'version': '1.0'},
  'entries': entries,
});

final _dayOneEntries = [
  {
    'uuid': 'U-1',
    'creationDate': '2026-12-05T20:15:00Z',
    'timeZone': 'UTC',
    'text': 'A quiet evening, a long walk.',
    'photos': [
      {'identifier': 'p1', 'md5': 'aa', 'type': 'jpeg'},
      {'identifier': 'p2', 'md5': 'bb', 'type': 'jpeg'},
    ],
  },
  {
    'uuid': 'U-2',
    'creationDate': '2026-12-04T07:30:00Z',
    'timeZone': 'UTC',
    'text': 'Early start, fresh coffee.',
  },
  {
    'uuid': 'U-3',
    'creationDate': '2026-12-03T07:30:00Z',
    'timeZone': 'UTC',
    'text': '',
  },
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late BrainDatabase brain;

  setUp(() async {
    await h.setUp();
    brain = BrainDatabase(NativeDatabase.memory());
    BrainStore.bound = BrainStore(
      repository: DriftBrainRepository(brain),
      index: DriftSemanticIndex(brain),
      erase: brain.eraseAll,
      legacyClaimant: (o) => o,
    );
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
  });

  tearDown(() async {
    await h.tearDown();
    await brain.close();
  });

  /// The way in over the four file sources with their release on (the
  /// release switches stay off in the app), bound by the real binding.
  SourceFileImport bindOn({StoryKinds? kinds}) {
    bindSourceFileImport(
      h.db,
      sources: Sources.forTest(const [
        DaylioAdapter(release: KindRelease.on),
        LoopAdapter(release: KindRelease.on),
        DayOneAdapter(release: KindRelease.on),
        StreaksAdapter(release: KindRelease.on),
      ]),
      kinds:
          kinds ??
          StoryKinds.forTest([
            MeasureKind(),
            HabitCheckKind(),
            JournalEntryKind(),
          ]),
      keys: _Keys(),
      zones: _Zones(),
      undoStore: MemoryRunUndoStore(),
      clock: () => h.now,
    );
    return SourceFileImports.current!;
  }

  Future<int> journalRows() async =>
      (await h.db.select(h.db.writeJournals).get()).length;

  Future<List<(String, bool, bool)>> logs() async => [
    for (final l in await RoutineRepository(
      h.db,
    ).logsForRoutine('r-read', days: 100000))
      (l.date, l.completed, l.skipped),
  ];

  test('the real start binds the way in and the ports its adapters read; '
      'with the switch off it offers no source', () async {
    final bound = SourceFileImports.current;
    expect(bound, isNotNull);
    expect(BankStatementPorts.keys, isNotNull);
    expect(DayOnePorts.zones, isNotNull);
    // kSourceStrip and the adapters' release are off: nothing is offered,
    // so the import screen keeps its own path.
    expect(bound!.available, isFalse);
    expect(bound.offered, isEmpty);
  });

  test('a source is offered only while the kind its records go to is bound '
      '(both live lists: sources and kinds)', () {
    expect(bindOn(kinds: StoryKinds.forTest(const [])).offered, isEmpty);
    expect(bindOn(kinds: StoryKinds.forTest([HabitCheckKind()])).offered, [
      kLoopSourceId,
      kStreaksSourceId,
    ]);
    expect(
      bindOn(
        kinds: StoryKinds.forTest([MeasureKind(), JournalEntryKind()]),
      ).offered,
      [kDaylioSourceId, kDayOneSourceId],
    );
    // A measure kind that cannot check the day's mood takes no Daylio file.
    final moods = MoodEntryPorts.current;
    expect(moods, isNotNull);
    MoodEntryPorts.current = null;
    addTearDown(() => MoodEntryPorts.current = moods);
    expect(
      bindOn(
        kinds: StoryKinds.forTest([MeasureKind(), JournalEntryKind()]),
      ).offered,
      [kDayOneSourceId],
    );
  });

  test('Daylio: preview counts, save after yes, retry adds nothing, one undo '
      'takes the import back', () async {
    final imp = bindOn();
    final base = await journalRows();
    final file = _file('daylio_export.csv', _daylio);
    final q = await imp.questions(kDaylioSourceId, file);
    expect(q.moods, ['sleepy']);
    final p = await imp.preview(kDaylioSourceId, file);
    expect(p.error, isNull);
    expect(p.toAdd, 2);
    expect(p.alreadyThere, 0);
    expect(p.refused, {
      FileRowReject.earlierMoodOfDay: 1,
      FileRowReject.unknownMood: 1,
      FileRowReject.badDate: 1,
    });
    // The preview writes nothing.
    expect(await journalRows(), base);
    final mood = BrainStore.bound!.session.repository;
    expect(await mood.cellById('mood:2026-12-06'), isNull);

    final s = await imp.save(p);
    expect(s.saved, 2);
    expect(s.otherOwner, isFalse);
    final rows = await journalRows();
    expect(rows, greaterThan(0));
    expect(await mood.cellById('mood:2026-12-06'), isNotNull);
    expect(await mood.cellById('mood:2026-12-05'), isNotNull);

    // A retry of the same yes writes nothing a second time, and says so:
    // nothing saved now, nothing counted as not saved.
    final retry = await imp.save(p);
    expect(retry.saved, 0);
    expect(retry.notSaved, 0);
    expect(retry.otherOwner, isFalse);
    expect(await journalRows(), rows);
    // The same file again: all known, nothing to add.
    final again = await imp.preview(kDaylioSourceId, file);
    expect(again.toAdd, 0);
    expect(again.alreadyThere, 2);

    final undo = await imp.undo(s);
    expect(undo!.undone, 2);
    expect(await mood.cellById('mood:2026-12-06'), isNull);
    expect(await mood.cellById('mood:2026-12-05'), isNull);
  });

  test('Daylio: the answer for a custom mood makes its day a record', () async {
    final imp = bindOn();
    final file = SourceFile(
      name: 'daylio_export.csv',
      bytes: Uint8List.fromList(utf8.encode(_daylio)),
      options: {daylioMoodOption('sleepy'): '2'},
    );
    final p = await imp.preview(kDaylioSourceId, file);
    expect(p.toAdd, 3);
    expect(p.refused.containsKey(FileRowReject.unknownMood), isFalse);
  });

  test('Loop: a habit is asked; matched, its done and skipped days are the '
      'routine\'s logs; an unmarked day is never a success; undo of the whole '
      'import', () async {
    final imp = bindOn();
    final plain = _file('Checkmarks.csv', _loop);
    final q = await imp.questions(kLoopSourceId, plain);
    expect(q.habits, ['Read', 'Run']);
    // Nothing matched: nothing to add, every check counted with its reason.
    final none = await imp.preview(kLoopSourceId, plain);
    expect(none.toAdd, 0);
    expect(none.refused, {FileRowReject.noTarget: 3});

    final file = SourceFile(
      name: 'Checkmarks.csv',
      bytes: plain.bytes,
      options: {loopHabitOption('Read'): 'r-read'},
    );
    final p = await imp.preview(kLoopSourceId, file);
    expect(p.toAdd, 2);
    expect(p.refused, {FileRowReject.noTarget: 1});
    expect(await logs(), isEmpty);
    final s = await imp.save(p);
    expect(s.saved, 2);
    expect(
      await logs(),
      unorderedEquals([
        ('2026-12-06', true, false),
        ('2026-12-05', false, true),
      ]),
    );
    final rows = await journalRows();
    final retry = await imp.save(p);
    expect(retry.saved, 0);
    expect(retry.notSaved, 0);
    expect(await journalRows(), rows);
    expect((await logs()).length, 2);

    final undo = await imp.undo(s);
    expect(undo!.undone, 2);
    expect(await logs(), isEmpty);
  });

  test('Streaks: a matched task\'s done and skipped marks are logs; missed '
      'and app-filled marks are counted, never a success', () async {
    final imp = bindOn();
    final plain = _file('streaks.csv', _streaks);
    final q = await imp.questions(kStreaksSourceId, plain);
    expect(q.habits, ['Read']);
    final file = SourceFile(
      name: 'streaks.csv',
      bytes: plain.bytes,
      options: {loopHabitOption('Read'): 'r-read'},
    );
    final p = await imp.preview(kStreaksSourceId, file);
    expect(p.error, isNull);
    expect(p.toAdd, 2);
    expect(p.refused, {kStreaksMissed: 1, StreaksReject.notMarked: 1});
    final s = await imp.save(p);
    expect(s.saved, 2);
    final got = await logs();
    expect(
      got,
      unorderedEquals([
        ('2026-12-06', true, false),
        ('2026-12-03', false, true),
      ]),
    );
    // The missed day and the day the app filled in are no success.
    expect(
      got.where((l) => l.$1 == '2026-12-05' || l.$1 == '2026-12-04'),
      isEmpty,
    );
    final undo = await imp.undo(s);
    expect(undo!.undone, 2);
    expect(await logs(), isEmpty);
  });

  test('Day One: entries with words are journal entries of their day, '
      'attachments and an entry without words counted; undo', () async {
    final imp = bindOn();
    final zip = Archive()
      ..addFile(ArchiveFile.string('Journal.json', _dayOne(_dayOneEntries)))
      ..addFile(ArchiveFile.string('photos/aa.jpeg', 'x'))
      ..addFile(ArchiveFile.string('photos/bb.jpeg', 'y'));
    final file = SourceFile(
      name: 'dayone.zip',
      bytes: Uint8List.fromList(ZipEncoder().encode(zip)),
    );
    expect(
      recogniseSourceFile(file.name, file.bytes).sourceId,
      kDayOneSourceId,
    );
    final p = await imp.preview(kDayOneSourceId, file);
    expect(p.error, isNull);
    expect(p.toAdd, 2);
    expect(p.attachments, 2);
    expect(p.refused, {DayOneReject.emptyEntry: 1});
    final s = await imp.save(p);
    expect(s.saved, 2);
    List<String> journal() => [
      for (final e
          in readJournalListInScope(ScopeService.currentScope()) ?? const [])
        '${e['date']}'.substring(0, 10),
    ];
    expect(journal(), unorderedEquals(['2026-12-05', '2026-12-04']));
    final undo = await imp.undo(s);
    expect(undo!.undone, 2);
    expect(journal(), isEmpty);
  });

  test(
    'another account between the preview and the yes writes nothing',
    () async {
      final imp = bindOn();
      final file = SourceFile(
        name: 'Checkmarks.csv',
        bytes: Uint8List.fromList(utf8.encode(_loop)),
        options: {loopHabitOption('Read'): 'r-read'},
      );
      final base = await journalRows();
      final p = await imp.preview(kLoopSourceId, file);
      expect(p.toAdd, 2);
      ScopeService.setCurrentUserId('user-b');
      final s = await imp.save(p);
      expect(s.otherOwner, isTrue);
      expect(s.saved, 0);
      expect(await journalRows(), base);
      ScopeService.setCurrentUserId('user-a');
      expect(await logs(), isEmpty);
    },
  );

  test('an untrusted file: too large, climbing paths and deep folders are '
      'refused before any adapter reads it', () async {
    final imp = bindOn();
    final base = await journalRows();
    Uint8List zipOf(String name) => Uint8List.fromList(
      ZipEncoder().encode(Archive()..addFile(ArchiveFile.string(name, '{}'))),
    );
    for (final name in [
      '../Journal.json',
      'a/../../Journal.json',
      '/Journal.json',
      '${List.filled(12, 'd').join('/')}/Journal.json',
    ]) {
      final p = await imp.preview(
        kDayOneSourceId,
        SourceFile(name: 'x.zip', bytes: zipOf(name)),
      );
      expect(p.error, FileImportError.unsafeArchive, reason: name);
      expect(p.toAdd, 0);
    }
    final big = await imp.preview(
      kDaylioSourceId,
      SourceFile(name: 'big.csv', bytes: Uint8List(26 * 1024 * 1024)),
    );
    expect(big.error, FileReadError.tooLarge);
    final broken = await imp.preview(
      kDayOneSourceId,
      SourceFile(
        name: 'broken.zip',
        bytes: Uint8List.fromList([0x50, 0x4B, 3, 4, 1, 2, 3]),
      ),
    );
    expect(broken.error, isNotNull);
    expect(await journalRows(), base);
  });
}
