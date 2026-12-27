// L2-158 — the Mindsera journal export in the strip: both export forms
// (one Markdown file, or a ZIP with a folder per entry) give the same
// entries with the same ids; bad data is counted with its reason; a failed
// or cancelled read changes nothing and a retry reads everything. No kind
// writes a journal entry yet: every entry is counted, nothing is written.
// The sample files are made up after Mindsera's public description of its
// Markdown layout (`# MM/DD/YYYY` heading, then the text); no real export of
// a person is used.
import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/sources/adapters/adapters_158.dart';
import 'package:lifeos/application/sources/file_adapters.dart'
    show FileReadError, FileRowReject;
import 'package:lifeos/application/sources/mindsera_adapter.dart';
import 'package:lifeos/application/sources/source_status_store.dart';
import 'package:lifeos/application/sources/source_strip.dart';
import 'package:lifeos/application/sources/sources.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/sources/journal_source_memory.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/compute/import_parsers/mindsera_parser.dart';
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

SourceFile _text(String text, {String name = 'Mindsera.md'}) =>
    SourceFile(name: name, bytes: Uint8List.fromList(utf8.encode(text)));

SourceFile _zip(Map<String, String> files) {
  final a = Archive();
  for (final e in files.entries) {
    a.addFile(ArchiveFile.string(e.key, e.value));
  }
  return SourceFile(
    name: 'Mindsera.zip',
    bytes: Uint8List.fromList(ZipEncoder().encode(a)),
  );
}

const _walk = 'A long walk by the river.\n\nThe cold helped me think.';
const _plan = '## Plan\nThree things for tomorrow.';

/// "Entries only": all entries in one file.
const _single =
    '# 12/05/2026\n$_walk\n\n'
    '# 12/06/2026\n$_plan\n\n'
    '# 12/07/2026\n# Morning\nSlept well.\n';

/// "Entries + analysis": a folder per entry.
final _folders = {
  '2026-12-05/entry.md': '# 12/05/2026\n$_walk\n',
  '2026-12-05/analysis.md': '# Analysis\nCalm, reflective.\n',
  '2026-12-06/entry.md': '# 12/06/2026\n$_plan\n',
  '2026-12-07/entry.md': '# 12/07/2026\n# Morning\nSlept well.\n',
  '2026-12-07/photo.jpg': 'not text really',
  '__MACOSX/2026-12-07/._entry.md': 'system file',
};

final _from = DateTime(2026, 12, 1);
final _to = DateTime(2026, 12, 19);

void main() {
  final keys = _Keys();
  final adapter = MindseraAdapter(keys: keys);

  SourceReadRequest req(SourceFile f, {String owner = 'owner-a'}) =>
      SourceReadRequest(
        ownerRef: owner,
        types: const {kFileJournalEntry},
        from: _from,
        to: _to,
        file: f,
      );

  Future<SourceRead> readAs(SourceFile f, {String owner = 'owner-a'}) =>
      adapter.read(req(f, owner: owner), SourceCancelFlag());

  List<String> ids(SourceRead r) => [
    for (final x in r.records) x.ref.externalId,
  ];

  group('the two export forms', () {
    test('one file: each dated heading starts an entry with its own day; a '
        'heading that is no date stays in the text', () async {
      final r = await readAs(_text(_single));
      expect(r.error, isNull);
      expect(
        [for (final x in r.records) (x.day, x.text)],
        [
          ('2026-12-05', _walk),
          ('2026-12-06', _plan),
          ('2026-12-07', '# Morning\nSlept well.'),
        ],
      );
      expect(r.rejects, isEmpty);
    });

    test('the ZIP with a folder per entry gives the same entries with the '
        'same ids; the analysis and other files are counted; system files '
        'are no part of the export', () async {
      final one = await readAs(_text(_single));
      final zip = await readAs(_zip(_folders));
      expect(zip.error, isNull);
      expect(ids(zip), ids(one));
      expect(
        [for (final x in zip.rejects) (x.reason, x.detail)],
        [
          (MindseraReject.analysisNotRead, '2026-12-05/analysis.md'),
          (MindseraReject.notMarkdown, '2026-12-07/photo.jpg'),
        ],
      );
      expect(zip.records.first.fields['file'], '2026-12-05/entry.md');
    });

    test('Windows line ends, a byte order mark and an ISO heading give the '
        'same ids', () async {
      final one = await readAs(_text(_single));
      final crlf = await readAs(
        _text(
          '﻿${_single.replaceAll('\n', '\r\n').replaceFirst('# 12/05/2026', '# 2026-12-05')}',
        ),
      );
      expect(ids(crlf), ids(one));
      expect(crlf.records.first.text, _walk);
    });

    test('a rule line between entries is no part of the text', () async {
      final one = await readAs(_text(_single));
      final ruled = await readAs(
        _text(_single.replaceAll('\n\n# ', '\n\n---\n\n# ')),
      );
      expect(
        [for (final x in ruled.records) x.text],
        [for (final x in one.records) x.text],
      );
      expect(ids(ruled), ids(one));
    });
  });

  group('bad data', () {
    test('every part that is no entry is counted with its reason; the text '
        'of a heading that is no real day never joins the entry before '
        'it', () async {
      final r = await readAs(
        _text(
          'Written before any date.\n'
          '# 12/05/2026\nFirst.\n'
          '# 13/05/2026\nA month that does not exist.\n'
          '# 02/30/2026\nNo such day.\n'
          '# 12/06/2026\n\n   \n'
          '# 12/07/2026\nLast.\n'
          '# 11/20/2026\nBefore the period.\n',
        ),
      );
      expect(
        [for (final x in r.records) (x.day, x.text)],
        [('2026-12-05', 'First.'), ('2026-12-07', 'Last.')],
      );
      expect(
        [for (final x in r.rejects) (x.line, x.reason)],
        [
          (1, MindseraReject.noDate),
          (4, MindseraReject.badDate),
          (6, MindseraReject.badDate),
          (8, MindseraReject.emptyEntry),
          (13, FileRowReject.outsidePeriod),
        ],
      );
      expect(r.rejects[1].detail, '# 13/05/2026');
    });

    test('a file that is no export says why and gives nothing', () async {
      expect(
        (await readAs(_zip({'data.csv': 'date,content\n'}))).error,
        FileReadError.wrongFormat,
      );
      expect((await readAs(_text(''))).error, FileReadError.empty);
      expect(
        (await readAs(_text('%PDF-1.7 ...', name: 'm.pdf'))).error,
        FileReadError.notText,
      );
      expect(
        (await readAs(_text('# 12/05/2026\nA\u0000B\n'))).error,
        FileReadError.notText,
      );
      final broken = SourceFile(
        name: 'm.zip',
        bytes: Uint8List.fromList([0x50, 0x4B, 1, 2, 3, 4, 5]),
      );
      final r = await readAs(broken);
      expect(r.error, FileReadError.unreadable);
      expect(r.records, isEmpty);
      expect(
        (await const MindseraAdapter().read(
          req(_text(_single)),
          SourceCancelFlag(),
        )).error,
        FileReadError.keyUnavailable,
      );
    });
  });

  group('ids and retry', () {
    test('two equal entries of one day stay two; read again the ids are the '
        'same; another owner has other ids', () async {
      const twice = '# 12/05/2026\nSame.\n# 12/05/2026\nSame.\n';
      final a = await readAs(_text(twice));
      expect(ids(a), hasLength(2));
      expect(ids(a).toSet(), hasLength(2));
      expect(ids(await readAs(_text(twice))), ids(a));
      final b = await readAs(_text(twice), owner: 'owner-b');
      expect(ids(b).toSet().intersection(ids(a).toSet()), isEmpty);
    });

    test('a cancelled read gives nothing; the retry reads every entry with '
        'the ids of an uncut read', () async {
      final cut = await adapter.read(
        req(_text(_single)),
        SourceCancelFlag()..cancelled = true,
      );
      expect(cut.cancelled, isTrue);
      expect(cut.records, isEmpty);
      final retry = await readAs(_text(_single));
      expect(retry.records, hasLength(3));
      expect(ids(retry), ids(await readAs(_zip(_folders))));
    });
  });

  group('in the strip', () {
    late AppDatabase db;
    late SourceStrip strip;

    setUp(() {
      AccountSwitchBarrier.debugReset();
      ScopeService.setCurrentUserId('synthetic-a');
      db = AppDatabase.forTesting(NativeDatabase.memory());
      final gate = DriftJournaledWriter(db, families: writeFamilies(db));
      JournaledWriters.current = gate;
      final kinds = StoryKinds.forTest(const []);
      strip = SourceStrip(
        sources: Sources.forTest([adapter]),
        kinds: kinds,
        status: MemorySourceStatusStore(),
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

    test('no kind writes a journal entry yet: every entry counted '
        'no_target_yet, none shown, nothing written', () async {
      final b = await strip.read(
        kMindseraSourceId,
        req(_zip(_folders), owner: FinanceOwner.capture().ref),
        SourceCancelFlag(),
      );
      expect(b.items, isEmpty);
      expect(
        b.rejects.where((r) => r.reason == FileRowReject.noTarget),
        hasLength(3),
      );
      expect(b.status.newCount, 0);
      // Every part the file gave is counted: 3 entries and 2 other files.
      expect(b.status.rejectCount, 5);
      final n = await db
          .customSelect('SELECT COUNT(*) AS n FROM write_journals')
          .getSingle();
      expect(n.read<int>('n'), 0);
    });
  });

  test('off: the list file holds the Mindsera adapter with release off; the '
      'live registry gives none while the switch is off', () {
    expect([
      for (final a in adapters158) a.sourceId,
    ], contains(kMindseraSourceId));
    expect(adapters158.every((a) => a.release == KindRelease.off), isTrue);
    expect(Sources.live().byId(kMindseraSourceId), isNull);
  });
}
