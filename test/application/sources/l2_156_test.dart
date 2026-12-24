// L2-156 — files of other apps in the strip: Daylio moods (preview, then
// one write per entry, known on the next read), Loop and Fuelio read and
// counted while no kind writes them, the general money table as one run.
// Every sample file is made up after the public description of its format;
// no real export of a person is used.
import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/sources/adapters/adapters_156.dart';
import 'package:lifeos/application/sources/bank_statement_adapter.dart';
import 'package:lifeos/application/sources/bank_statement_run.dart';
import 'package:lifeos/application/sources/file_adapters.dart';
import 'package:lifeos/application/sources/source_status_store.dart';
import 'package:lifeos/application/sources/source_strip.dart';
import 'package:lifeos/application/sources/sources.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/write/finance_import_run_store.dart';
import 'package:lifeos/data/sources/journal_source_memory.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/sources/source_adapter.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';

class _Keys implements SourceRowKeys {
  @override
  Future<List<int>> keyFor(String ownerRef) async =>
      List<int>.generate(32, (i) => ownerRef.codeUnits.last + i);
}

/// Mood entries behind the gate (the real day entry writer is not bound
/// yet in the app: this row is built against this fake, as L2-152).
class _Moods implements TxFamily, MeasureEntryPort {
  final rows = <String, Map<String, Object?>>{};
  @override
  String get kind => 'test_file_mood';
  @override
  Future<Map<String, Object?>?> read(String recordId) async => rows[recordId];
  @override
  Future<void> restore(String recordId, Map<String, Object?>? state) async {
    if (state == null) {
      rows.remove(recordId);
    } else {
      rows[recordId] = state;
    }
  }

  @override
  Future<WriteResult> writeEntry(
    KindWriteContext c, {
    required MeasureType type,
    required Quantity value,
    required String day,
  }) => c.gate.run(
    TxWrite(
      kind: kind,
      op: c.op,
      recordId: c.recordId,
      ownerRef: c.ownerRef,
      source: c.source,
      occurredAt: c.occurredAt.millisecondsSinceEpoch,
      idempotencyKey: c.key,
    ),
    () async => rows[c.recordId] = {
      'owner': c.ownerRef,
      'type': type.name,
      'value': value.value,
      'day': day,
    },
  );

  @override
  Future<Map<String, num>> total(String o, String d, MeasureType t) async =>
      const {};
}

class _NoMovements implements ExpenseMovementPort {
  @override
  Future<List<ExistingRecord>> movementsOn(String ownerRef, String day) async =>
      const [];
  @override
  Future<WriteResult> writeMovement(
    KindWriteContext c, {
    required Money amount,
    required String day,
    required bool income,
    required String note,
  }) async => throw UnimplementedError('a table writes through its run');
  @override
  Future<void> settle(String ownerRef, String day) async {}
  @override
  Future<Map<String, num>> spend(
    String ownerRef,
    String day,
    TotalPeriod p,
  ) async => const {};
}

SourceFile _file(String text, {Map<String, String> options = const {}}) =>
    SourceFile(
      name: 'export.csv',
      bytes: Uint8List.fromList(utf8.encode(text)),
      options: options,
    );

/// Daylio's columns as its export describes them; made-up entries.
const _daylio =
    'full_date,date,weekday,time,mood,activities,note_title,note\n'
    '2026-12-05,5 Dec,Saturday,21:00,rad,friends | cooking,Good day,"long walk, then dinner"\n'
    '2026-12-05,5 Dec,Saturday,08:10,meh,,,\n'
    '2026-12-06,6 Dec,Sunday,22:30,sleepy,work,,\n'
    '2026-11-31,31 Nov,Monday,10:00,good,,,\n'
    '2026-12-04,4 Dec,Friday,19:45,Good,reading,,\n';

/// Loop's root Checkmarks.csv: one column per habit, a trailing comma.
const _loopWide =
    'Date,Read,Run,Water (ml),\n'
    '2026-12-06,YES_MANUAL,NO,1500,\n'
    '2026-12-05,SKIP,YES_AUTO,UNKNOWN,\n'
    '2026-12-04,UNKNOWN,2,0,\n';

const _fuelio =
    '## Vehicle\n'
    'Name,Type\n'
    'Sample car,Gasoline\n'
    '## Log\n'
    'Data,Odo (km),Fuel (L),Price (optional),VolumePrice,Notes (optional)\n'
    '2026-12-03,45000,35.5,,1.85,Fill-up\n'
    '## CostCategories\n'
    'CostTypeID,Name\n'
    '1,Service\n'
    '## Costs\n'
    'CostTitle,Date,Odo,CostTypeID,Notes,Cost,isTemplate\n'
    'Oil change,2026-12-05,45100,1,routine,250.0,0\n';

late AppDatabase db;

void main() {
  late DriftJournaledWriter gate;
  late _Moods moods;
  late MemorySourceStatusStore store;
  late SourceStrip strip;
  late BankStatementRun run;
  late FinanceImportRunStore runs;
  final keys = _Keys();

  String owner() => FinanceOwner.capture().ref;

  setUp(() {
    AccountSwitchBarrier.debugReset();
    ScopeService.setCurrentUserId('synthetic-a');
    db = AppDatabase.forTesting(NativeDatabase.memory());
    moods = _Moods();
    gate = DriftJournaledWriter(
      db,
      families: {...writeFamilies(db), moods.kind: moods},
    );
    JournaledWriters.current = gate;
    runs = FinanceImportRunStore(db, () {
      final o = FinanceOwner.capture();
      return (ref: o.ref, check: o.check);
    });
    store = MemorySourceStatusStore();
    final kinds = StoryKinds.forTest([
      MeasureKind(port: moods),
      ExpenseKind(port: _NoMovements()),
    ]);
    strip = SourceStrip(
      sources: Sources.forTest([
        DaylioAdapter(keys: keys),
        LoopAdapter(keys: keys),
        FuelioAdapter(keys: keys),
        BankStatementAdapter(sourceId: kTableSourceId, keys: keys),
      ]),
      kinds: kinds,
      status: store,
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
      memory: RunHeldSourceMemory(
        JournalSourceMemory(db),
        runs,
        status: store,
        undone: (o, ids) => undoneJournalIds(db, o, ids),
      ),
      keys: keys,
    );
    run = BankStatementRun(
      writer: runs,
      keys: keys,
      profileCurrency: (_) async => 'EUR',
      status: store,
      clock: () => DateTime.utc(2026, 12, 20, 9),
    );
  });
  tearDown(() async {
    JournaledWriters.current = null;
    ScopeService.setCurrentUserId(null);
    await db.close();
  });

  Future<SourceBatch> read(
    String id,
    SourceFile f, {
    Set<String>? types,
    String? as,
  }) => strip.read(
    id,
    SourceReadRequest(
      ownerRef: as ?? owner(),
      types:
          types ??
          switch (id) {
            kDaylioSourceId => const {kFileMood},
            kLoopSourceId => const {kFileHabitCheck},
            kFuelioSourceId => const {kFileFuel, kFileCost},
            _ => const {kBankMovement},
          },
      from: DateTime(2026, 12, 1),
      to: DateTime(2026, 12, 19),
      file: f,
    ),
    SourceCancelFlag(),
  );

  MeasureProposal mood(StripItem i) => i.proposal as MeasureProposal;

  group('Daylio', () {
    test('preview: every entry is an item with its mood, two of one day stay '
        'two; a custom mood and a day that does not exist are counted with '
        'their reason; nothing is written by a read', () async {
      final b = await read(kDaylioSourceId, _file(_daylio));
      expect(
        [for (final i in b.items) (mood(i).dayValue, mood(i).quantity!.value)],
        [('2026-12-05', 5.0), ('2026-12-05', 3.0), ('2026-12-04', 4.0)],
      );
      expect(
        {for (final r in b.rejects) r.line: (r.reason, r.detail)},
        {
          4: (FileRowReject.unknownMood, 'sleepy'),
          5: (FileRowReject.badDate, '2026-11-31'),
        },
      );
      expect([b.status.newCount, b.status.rejectCount], [3, 2]);
      expect(moods.rows, isEmpty);
    });

    test('the person maps a custom mood; chosen entries are written once each; '
        'the next read knows them; a newer export offers only its new '
        'entry', () async {
      final f = _file(_daylio, options: {daylioMoodOption('Sleepy'): '2'});
      final b = await read(kDaylioSourceId, f);
      expect(b.items, hasLength(4));
      final c = await strip.chooseAll(b, ownerRefNow: owner());
      expect({for (final i in c.items) i.state}, {StripItemState.saved});
      expect(moods.rows.values.map((r) => r['value']).toList()..sort(), [
        2.0,
        3.0,
        4.0,
        5.0,
      ]);
      expect({for (final r in moods.rows.values) r['owner']}, {owner()});

      final again = await read(kDaylioSourceId, f);
      expect([again.items.length, again.known], [0, 4]);

      final newer = _file(
        '$_daylio'
        '2026-12-07,7 Dec,Monday,20:00,good,,,\n',
        options: {daylioMoodOption('sleepy'): '2'},
      );
      final n = await read(kDaylioSourceId, newer);
      expect([n.items.length, n.known], [1, 4]);
      expect(mood(n.items.single).dayValue, '2026-12-07');
    });

    test('undo of an entry: the next read knows it as undone; asked, it '
        'comes back', () async {
      final f = _file(
        'full_date,date,weekday,time,mood,activities,note_title,note\n'
        '2026-12-05,5 Dec,Saturday,21:00,rad,,,\n',
      );
      final c = await strip.chooseAll(
        await read(kDaylioSourceId, f),
        ownerRefNow: owner(),
      );
      await strip.undoAll(c, ownerRefNow: owner());
      expect(moods.rows, isEmpty);
      final again = await read(kDaylioSourceId, f);
      expect([again.items.length, again.status.undoneCount], [0, 1]);
    });

    test('a file that is not a Daylio export, a PDF, an empty file: the read '
        'says why and changes nothing', () async {
      final wrong = await read(
        kDaylioSourceId,
        _file('date,feeling\n2026-12-05,good\n'),
      );
      expect(wrong.status.errorCode, FileReadError.wrongFormat);
      final pdf = await read(
        kDaylioSourceId,
        SourceFile(
          name: 'x.pdf',
          bytes: Uint8List.fromList(utf8.encode('%PDF-1.7')),
        ),
      );
      expect(pdf.status.errorCode, FileReadError.notText);
      final empty = await read(kDaylioSourceId, _file('\n\n'));
      expect(empty.status.errorCode, FileReadError.empty);
      expect(moods.rows, isEmpty);
    });

    test('owners: each owner has its own keyed ids and its own known '
        'entries', () async {
      final f = _file(_daylio);
      final a = await read(kDaylioSourceId, f);
      await strip.chooseAll(a, ownerRefNow: owner());
      ScopeService.setCurrentUserId('synthetic-b');
      final b = await read(kDaylioSourceId, f);
      expect(b.items, hasLength(3), reason: 'not known for the other owner');
      expect(
        b.items
            .map((i) => i.itemId)
            .toSet()
            .intersection(a.items.map((i) => i.itemId).toSet()),
        isEmpty,
      );
    });
  });

  group('Loop', () {
    test('the root Checkmarks.csv: a done or skipped day is a record, no and '
        'unknown are none, a number of a measurable habit is a reject with '
        'its value; no kind writes a check yet: all counted, none '
        'shown', () async {
      final b = await read(kLoopSourceId, _file(_loopWide));
      expect(b.items, isEmpty);
      final reasons = [for (final r in b.rejects) (r.reason, r.detail)];
      expect(
        reasons.where((r) => r.$1 == FileRowReject.noTarget),
        hasLength(4), // Read done, Read skip, Run done (twice)
      );
      expect(
        reasons.where((r) => r.$1 == FileRowReject.unknownValue).toList(),
        [(FileRowReject.unknownValue, 'Water (ml): 1500')],
      );
      expect(b.status.newCount, 0);
    });

    test('the ZIP with one folder per habit (long form) reads the same way; '
        'a ZIP without checkmarks is the wrong format', () async {
      final zip = Archive()
        ..addFile(
          ArchiveFile.string(
            '001 Read/Checkmarks.csv',
            'Date,Value,Notes\n'
                '2026-12-06,YES_MANUAL,two chapters\n'
                '2026-12-05,NO,\n'
                'later,YES_MANUAL,\n',
          ),
        );
      final f = SourceFile(
        name: 'Loop.zip',
        bytes: Uint8List.fromList(ZipEncoder().encode(zip)),
      );
      final b = await read(kLoopSourceId, f);
      expect([for (final r in b.rejects) r.reason]..sort(), [
        FileRowReject.badDate,
        FileRowReject.noTarget,
      ]);
      final other = Archive()
        ..addFile(ArchiveFile.string('Habits.csv', 'Position,Name\n'));
      final none = await read(
        kLoopSourceId,
        SourceFile(
          name: 'x.zip',
          bytes: Uint8List.fromList(ZipEncoder().encode(other)),
        ),
      );
      expect(none.status.errorCode, FileReadError.wrongFormat);
    });
  });

  group('Fuelio', () {
    test('refuels and costs are read and counted until the vehicle kind '
        'writes them; a file with two vehicles asks which', () async {
      final b = await read(kFuelioSourceId, _file(_fuelio));
      expect(b.items, isEmpty);
      expect(
        [for (final r in b.rejects) r.reason],
        [FileRowReject.noTarget, FileRowReject.noTarget],
      );
      final two = await read(kFuelioSourceId, _file('$_fuelio$_fuelio'));
      expect(two.status.errorCode, FileReadError.severalVehicles);
      final not = await read(kFuelioSourceId, _file(_daylio));
      expect(not.status.errorCode, FileReadError.wrongFormat);
    });
  });

  group('general money table', () {
    const table =
        'Date,Description,Amount,Type,Currency\n'
        '2026-12-02,Groceries,42.10,expense,EUR\n'
        '2026-12-03,Salary,1500.00,income,EUR\n'
        '2026-12-03,Groceries,42.10,expense,EUR\n';
    const options = {BankOption.account: 'wallet'};

    test('preview with direction and currency from the file; chosen as one '
        'run; read again it is known; equal rows stay two', () async {
      final f = _file(table, options: options);
      final b = await read(kTableSourceId, f);
      expect(
        [
          for (final i in b.items)
            (
              (i.proposal as ExpenseProposal).money!.minor,
              (i.proposal as ExpenseProposal).income,
            ),
        ],
        [(4210, false), (150000, true), (4210, false)],
      );
      final c = await run.choose(b, f, ownerRefNow: owner());
      expect({for (final i in c.items) i.state}, {StripItemState.saved});
      expect({for (final i in c.items) i.journalId}, hasLength(1));
      final again = await read(kTableSourceId, f);
      expect([again.items.length, again.known], [0, 3]);
    });

    test('without the account the table asks and changes nothing', () async {
      final b = await read(kTableSourceId, _file(table));
      expect(b.status.errorCode, 'account_needed');
      expect(b.items, isEmpty);
    });
  });

  test('off: the list file holds the four adapters with release off; the '
      'live registry gives none while the switch is off', () {
    expect(
      [for (final a in adapters156) a.sourceId],
      [kDaylioSourceId, kLoopSourceId, kFuelioSourceId, kTableSourceId],
    );
    expect(adapters156.every((a) => a.release == KindRelease.off), isTrue);
    for (final a in adapters156) {
      expect(Sources.live().byId(a.sourceId), isNull);
    }
  });
}
