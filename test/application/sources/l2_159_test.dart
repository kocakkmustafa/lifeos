// L2-159 — the Streaks export in the strip: an unmarked day is no success.
// Only a mark the person set is a record; a row the app filled in itself is
// counted, never a success or a miss; a day without a row gives nothing. No
// kind writes a habit mark yet: every mark is counted, nothing is written.
// The sample files are made up after the public description of the format
// (columns entry_date, entry_timestamp, title, entry_type, quantity); no
// real export of a person is used.
import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/sources/adapters/adapters_159.dart';
import 'package:lifeos/application/sources/file_adapters.dart'
    show FileReadError, FileRowReject, kFileHabitCheck;
import 'package:lifeos/application/sources/source_status_store.dart';
import 'package:lifeos/application/sources/source_strip.dart';
import 'package:lifeos/application/sources/sources.dart';
import 'package:lifeos/application/sources/streaks_adapter.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/sources/journal_source_memory.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/compute/import_parsers/streaks_parser.dart';
import 'package:lifeos/domain/sources/source_adapter.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';

class _Keys implements SourceRowKeys {
  @override
  Future<List<int>> keyFor(String ownerRef) async =>
      List<int>.generate(32, (i) => ownerRef.codeUnits.last + i);
}

SourceFile _file(String text) => SourceFile(
  name: 'streaks.csv',
  bytes: Uint8List.fromList(utf8.encode(text)),
);

const _head = 'entry_date,entry_timestamp,title,entry_type,quantity\n';

/// One task over six days: marked done, missed and skipped by the person;
/// done and missed filled in by the app; one day with no row at all.
const _week =
    '${_head}20261205,2026-12-05T08:00:00.000Z,Read,completed_manually,0.0\n'
    '20261206,2026-12-06T08:00:00.000Z,Read,missed_manually,0.0\n'
    '20261207,2026-12-07T08:00:00.000Z,Read,skipped_manually,0.0\n'
    '20261208,2026-12-08T23:59:00.000Z,Read,completed_auto,0.0\n'
    '20261209,2026-12-09T23:59:00.000Z,Read,missed_auto,0.0\n';

final _from = DateTime(2026, 12, 1);
final _to = DateTime(2026, 12, 19);

void main() {
  final keys = _Keys();
  final adapter = StreaksAdapter(keys: keys);

  Future<SourceRead> readAs(String text, {String owner = 'owner-a'}) =>
      adapter.read(
        SourceReadRequest(
          ownerRef: owner,
          types: const {kFileHabitCheck},
          from: _from,
          to: _to,
          file: _file(text),
        ),
        SourceCancelFlag(),
      );

  group('an unmarked day is no success', () {
    test('only the person\'s own marks are records; a row the app filled in '
        'is counted not_marked; a day without a row gives nothing', () async {
      final r = await readAs(_week);
      expect(r.error, isNull);
      expect(
        [for (final x in r.records) (x.day, x.value)],
        [
          ('2026-12-05', StreaksMark.done),
          ('2026-12-06', StreaksMark.missed),
          ('2026-12-07', StreaksMark.skipped),
        ],
      );
      expect(
        [
          for (final x in r.rejects)
            if (x.reason == StreaksReject.notMarked) x.detail,
        ],
        ['Read: completed_auto', 'Read: missed_auto'],
      );
      // No success and no miss on the 8th, 9th or 10th.
      expect(
        r.records.where((x) => x.day.compareTo('2026-12-07') > 0),
        isEmpty,
      );
      expect(r.records.where((x) => x.value == StreaksMark.done), hasLength(1));
    });

    test(
      'the day is the file\'s own day, never made from the UTC time '
      'stamp; an ISO day is read too; columns found by their names',
      () async {
        final r = await readAs(
          'quantity,entry_type,title,entry_timestamp,entry_date,task_id,'
          'category\n'
          '0,completed_manually,Walk,2026-12-09T12:00:00.000Z,20261205,t-1,\n'
          '"1,5",completed_manually,Water,2026-12-02T12:00:00.000Z,2026-12-07,'
          't-2,Health\n',
        );
        expect(r.error, isNull);
        expect(
          [for (final x in r.records) (x.day, x.text)],
          [('2026-12-05', 'Walk'), ('2026-12-07', 'Water')],
        );
        // A comma decimal is read; every column is kept.
        expect(r.records.last.fields['quantity'], 1.5);
        expect(r.records.last.fields['task_id'], 't-2');
        expect(r.records.last.fields['category'], 'Health');
        expect(
          r.records.last.fields['entry_timestamp'],
          '2026-12-02T12:00:00.000Z',
        );
      },
    );
  });

  group('ids', () {
    test('two marks of one task on one day are one record, the other '
        'counted; the same file read again has the same ids; another owner '
        'has other ids', () async {
      const twice =
          '${_head}20261205,2026-12-05T08:00:00.000Z,Water,completed_manually,1\n'
          '20261205,2026-12-05T09:00:00.000Z,Water,completed_manually,1\n';
      final a = await readAs(twice);
      final ids = [for (final x in a.records) x.ref.externalId];
      expect(ids, hasLength(1));
      expect([for (final x in a.rejects) x.reason], [kStreaksSameDay]);
      final again = await readAs(twice);
      expect([for (final x in again.records) x.ref.externalId], ids);
      final b = await readAs(twice, owner: 'owner-b');
      expect(
        {for (final x in b.records) x.ref.externalId}.intersection(ids.toSet()),
        isEmpty,
      );
    });

    test('a skipped before a done of the same day: done is the record, the '
        'skipped counted; missed never wins over skipped', () async {
      const day =
          '${_head}20261205,2026-12-05T08:00:00.000Z,Water,skipped_manually,0\n'
          '20261205,2026-12-05T20:00:00.000Z,Water,completed_manually,1\n'
          '20261206,2026-12-06T08:00:00.000Z,Water,missed_manually,0\n'
          '20261206,2026-12-06T09:00:00.000Z,Water,skipped_manually,0\n'
          '20261206,2026-12-06T09:00:00.000Z,Tea,missed_manually,0\n';
      final r = await readAs(day);
      expect(
        [for (final x in r.records) (x.day, x.text, x.value)],
        [
          ('2026-12-05', 'Water', StreaksMark.done),
          ('2026-12-06', 'Water', StreaksMark.skipped),
          ('2026-12-06', 'Tea', StreaksMark.missed),
        ],
      );
      expect(
        [for (final x in r.rejects) (x.line, x.reason)],
        [(2, kStreaksSameDay), (4, kStreaksSameDay)],
      );
    });

    test('a mark changed in the app (done to missed) is another record, not '
        'the same one', () async {
      final a = await readAs(_week);
      final b = await readAs(
        _week.replaceFirst('completed_manually', 'missed_manually'),
      );
      expect(
        a.records.first.ref.externalId,
        isNot(b.records.first.ref.externalId),
      );
    });
  });

  test('a task renamed in the app keeps its marks known when the file has '
      'its id', () async {
    const before =
        'entry_date,entry_type,title,task_id,quantity\n'
        '20261205,completed_manually,Run,t-9,0\n';
    final a = await readAs(before);
    final b = await readAs(before.replaceFirst(',Run,', ',Running,'));
    expect(b.records.single.ref.externalId, a.records.single.ref.externalId);
    expect(b.records.single.text, 'Running');
  });

  group('rows that are no mark, files that are no export', () {
    test('every row that is no mark is counted with its reason', () async {
      final r = await readAs(
        '${_head}20261131,x,Read,completed_manually,0\n'
        '20261205,x,Read,paused,0\n'
        '20261205,x,Read,completed_by_friend_manually,0\n'
        '20261205,x,,completed_manually,0\n'
        '20261205,x,Read,completed_manually,-3\n'
        '20261205,x,Read\n'
        '20261120,x,Read,completed_manually,0\n'
        '20261205,x,Read,skipped_auto,0\n'
        '20261205,x,Read 2, 10,completed_manually,0\n'
        '20261120,x,Read,completed_auto,0\n',
      );
      expect(r.records, isEmpty);
      expect(
        [for (final x in r.rejects) (x.line, x.reason)],
        [
          (2, StreaksReject.badDate),
          (3, StreaksReject.unknownValue),
          (4, StreaksReject.unknownValue),
          (5, StreaksReject.noTask),
          (6, StreaksReject.badQuantity),
          (7, StreaksReject.tooFewColumns),
          (9, StreaksReject.notMarked),
          (10, StreaksReject.tooManyColumns),
          // A row the app filled in outside the period counts as outside.
          (11, FileRowReject.outsidePeriod),
          (8, FileRowReject.outsidePeriod),
        ],
      );
    });

    test('a file that is not a Streaks export, a PDF, an empty file: the read '
        'says why and gives nothing', () async {
      final wrong = await readAs('date,habit,done\n2026-12-05,Read,1\n');
      expect(wrong.error, FileReadError.wrongFormat);
      expect(wrong.records, isEmpty);
      expect((await readAs('')).error, FileReadError.empty);
      final pdf = await adapter.read(
        SourceReadRequest(
          ownerRef: 'owner-a',
          types: const {kFileHabitCheck},
          from: _from,
          to: _to,
          file: SourceFile(
            name: 's.pdf',
            bytes: Uint8List.fromList(utf8.encode('%PDF-1.7 ...')),
          ),
        ),
        SourceCancelFlag(),
      );
      expect(pdf.error, FileReadError.notText);
      const noKeys = StreaksAdapter();
      final r = await noKeys.read(
        SourceReadRequest(
          ownerRef: 'owner-a',
          types: const {kFileHabitCheck},
          from: _from,
          to: _to,
          file: _file(_week),
        ),
        SourceCancelFlag(),
      );
      expect(r.error, FileReadError.keyUnavailable);
    });

    test('a cancelled read gives nothing and says cancelled', () async {
      final r = await adapter.read(
        SourceReadRequest(
          ownerRef: 'owner-a',
          types: const {kFileHabitCheck},
          from: _from,
          to: _to,
          file: _file(_week),
        ),
        SourceCancelFlag()..cancelled = true,
      );
      expect(r.cancelled, isTrue);
      expect(r.records, isEmpty);
    });
  });

  group('in the strip', () {
    late AppDatabase db;
    late SourceStrip strip;
    late MemorySourceStatusStore store;

    setUp(() {
      AccountSwitchBarrier.debugReset();
      ScopeService.setCurrentUserId('synthetic-a');
      db = AppDatabase.forTesting(NativeDatabase.memory());
      final gate = DriftJournaledWriter(db, families: writeFamilies(db));
      JournaledWriters.current = gate;
      store = MemorySourceStatusStore();
      final kinds = StoryKinds.forTest(const []);
      strip = SourceStrip(
        sources: Sources.forTest([adapter]),
        kinds: kinds,
        status: store,
        commit: StoryCommit(
          kinds: kinds,
          gate: () => gate,
          activeOwner: () => FinanceOwner.capture().ref,
          isUndone: (_) async => false,
        ),
        memory: JournalSourceMemory(db),
        keys: keys,
      );
    });
    tearDown(() async {
      JournaledWriters.current = null;
      ScopeService.setCurrentUserId(null);
      await db.close();
    });

    test('without a habit kind and a matched routine no mark is written: '
        'done and skipped counted no_target_yet, a missed one missed, none '
        'shown', () async {
      final b = await strip.read(
        kStreaksSourceId,
        SourceReadRequest(
          ownerRef: FinanceOwner.capture().ref,
          types: const {kFileHabitCheck},
          from: _from,
          to: _to,
          file: _file(_week),
        ),
        SourceCancelFlag(),
      );
      expect(b.items, isEmpty);
      expect(
        b.rejects.where((r) => r.reason == FileRowReject.noTarget),
        hasLength(2),
      );
      // A missed mark is never a success: counted as missed (L2-159).
      expect(b.rejects.where((r) => r.reason == kStreaksMissed), hasLength(1));
      expect(
        b.rejects.where((r) => r.reason == StreaksReject.notMarked),
        hasLength(2),
      );
      expect(b.status.newCount, 0);
      final journals = await db
          .customSelect('SELECT COUNT(*) AS n FROM write_journals')
          .getSingle();
      expect(journals.read<int>('n'), 0);
    });
  });

  test('off: the list file holds the Streaks adapter with release off; the '
      'live registry gives none while the switch is off', () {
    expect([for (final a in adapters159) a.sourceId], [kStreaksSourceId]);
    expect(adapters159.every((a) => a.release == KindRelease.off), isTrue);
    expect(Sources.live().byId(kStreaksSourceId), isNull);
  });
}
