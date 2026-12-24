// L2-157 — the Day One journal export in the strip: the day of an entry is
// the day at its own place (its zone at that moment, or an offset it writes
// itself), never the phone's and never guessed; times, texts, attachments
// and rejects are counted; a failed or cancelled read changes nothing and a
// retry reads everything. No kind writes a journal entry yet: every entry is
// counted, nothing is written. The sample files are made up after Day One's
// public description of its JSON export (`entries` with `creationDate` in
// UTC, `timeZone`, `text`, `tags` and the attachment lists); no real export
// of a person is used.
import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/dayone_binding.dart';
import 'package:lifeos/application/sources/adapters/adapters_157.dart';
import 'package:lifeos/application/sources/dayone_adapter.dart';
import 'package:lifeos/application/sources/file_adapters.dart'
    show FileReadError, FileRowReject;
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
import 'package:lifeos/data/sources/tz_zone_offsets.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/compute/import_parsers/dayone_parser.dart';
import 'package:lifeos/domain/sources/source_adapter.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';

import '../../data/sources/tz_zone_offsets_test.dart' show packageZoneData;

class _Keys implements SourceRowKeys {
  @override
  Future<List<int>> keyFor(String ownerRef) async =>
      List<int>.generate(32, (i) => ownerRef.codeUnits.last + i);
}

/// The real zone data of the package, with the zones every load asked for.
class _Zones implements ZoneOffsets {
  final asked = <Set<String>>[];
  final _real = const TzZoneOffsets(bytes: packageZoneData);
  @override
  Future<ZoneTable> load(Set<String> zones) {
    asked.add(zones);
    return _real.load(zones);
  }
}

class _Broken implements ZoneOffsets {
  @override
  Future<ZoneTable> load(Set<String> zones) async =>
      throw const ZoneDataUnreadable('gone');
}

Map<String, Object?> _entry(
  String at,
  String text, {
  String? zone = 'Europe/Istanbul',
  List<String>? tags,
  int photos = 0,
  int audios = 0,
  bool allDay = false,
}) => {
  'uuid': 'U${at.hashCode}',
  'creationDate': at,
  'modifiedDate': at,
  'timeZone': ?zone,
  'text': text,
  'starred': false,
  'tags': ?tags,
  if (photos > 0)
    'photos': [
      for (var i = 0; i < photos; i++)
        {'identifier': 'P$i', 'md5': 'm$i', 'type': 'jpeg'},
    ],
  if (audios > 0)
    'audios': [
      for (var i = 0; i < audios; i++) {'identifier': 'A$i', 'md5': 'a$i'},
    ],
  if (allDay) 'isAllDay': true,
};

String _journal(List<Object?> entries) => jsonEncode({
  'metadata': {'version': '1.0'},
  'entries': entries,
});

SourceFile _json(String text, {String name = 'Journal.json'}) =>
    SourceFile(name: name, bytes: Uint8List.fromList(utf8.encode(text)));

SourceFile _zip(Map<String, String> files) {
  final a = Archive();
  for (final e in files.entries) {
    a.addFile(ArchiveFile.string(e.key, e.value));
  }
  return SourceFile(
    name: 'Export.zip',
    bytes: Uint8List.fromList(ZipEncoder().encode(a)),
  );
}

/// Late at night in Istanbul: still the 5th in UTC, already the 6th there.
final _late = _entry(
  '2026-12-05T22:30:00Z',
  'Walked home \\- the city was quiet\\.\n\n![](dayone-moment://P0)\n',
  tags: ['walk', ' '],
  photos: 1,
);
final _noon = _entry(
  '2026-12-07T17:00:00Z',
  '# Plan\nThree things for tomorrow.',
  zone: 'America/New_York',
);

final _from = DateTime(2026, 12, 1);
final _to = DateTime(2026, 12, 19);

void main() {
  final keys = _Keys();
  late _Zones zones;
  late DayOneAdapter adapter;

  setUp(() {
    zones = _Zones();
    adapter = DayOneAdapter(keys: keys, zones: zones);
  });

  SourceReadRequest req(
    SourceFile f, {
    String owner = 'owner-a',
    DateTime? from,
  }) => SourceReadRequest(
    ownerRef: owner,
    types: const {kDayOneJournalEntry},
    from: from ?? _from,
    to: _to,
    file: f,
  );

  Future<SourceRead> readAs(SourceFile f, {String owner = 'owner-a'}) =>
      adapter.read(req(f, owner: owner), SourceCancelFlag());

  List<String> ids(SourceRead r) => [
    for (final x in r.records) x.ref.externalId,
  ];
  List<String> reasons(SourceRead r) => [for (final x in r.rejects) x.reason];

  group('the day at the entry\'s own place', () {
    test('a late entry in Istanbul is the next day there, with its local '
        'time; the moment stays the moment', () async {
      final r = await readAs(_json(_journal([_late, _noon])));
      expect(r.error, isNull);
      expect(r.records, hasLength(2));
      final a = r.records[0];
      expect(a.day, '2026-12-06');
      expect(a.fields['time'], '01:30');
      expect(a.start, DateTime.utc(2026, 12, 5, 22, 30));
      expect(a.fields['zone'], 'Europe/Istanbul');
      final b = r.records[1];
      expect(b.day, '2026-12-07');
      expect(b.fields['time'], '12:00');
    });

    test('summer time is the offset of that moment, not of today', () async {
      final r = await adapter.read(
        SourceReadRequest(
          ownerRef: 'owner-a',
          types: const {kDayOneJournalEntry},
          from: DateTime(2026, 6, 1),
          to: DateTime(2026, 7, 31),
          file: _json(
            _journal([
              _entry(
                '2026-07-01T03:30:00Z',
                'Summer.',
                zone: 'America/New_York',
              ),
            ]),
          ),
        ),
        SourceCancelFlag(),
      );
      expect(r.records.single.day, '2026-06-30');
      expect(r.records.single.fields['time'], '23:30');
    });

    test('an old alias of a zone is known', () async {
      final r = await readAs(
        _json(
          _journal([
            _entry('2026-12-05T20:00:00Z', 'Late.', zone: 'Asia/Calcutta'),
          ]),
        ),
      );
      expect(r.records.single.day, '2026-12-06');
      expect(r.records.single.fields['time'], '01:30');
    });

    test(
      'an unknown zone is counted with its name and never given a '
      'guessed day; no zone at all and a time without offset neither',
      () async {
        final r = await readAs(
          _json(
            _journal([
              _entry('2026-12-05T22:30:00Z', 'Mars.', zone: 'Mars/Olympus'),
              _entry('2026-12-05T22:30:00Z', 'Nowhere.', zone: null),
              _entry('2026-12-05T22:30:00', 'Naive.'),
              _late,
            ]),
          ),
        );
        expect(r.records, hasLength(1));
        expect(
          r.rejects
              .where((x) => x.reason == DayOneReject.unknownZone)
              .map((x) => (x.line, x.detail)),
          [(1, 'Mars/Olympus'), (2, '')],
        );
        expect(
          r.rejects.singleWhere((x) => x.reason == DayOneReject.badDate).line,
          3,
        );
      },
    );

    test('an offset the entry writes itself is its day, without loading '
        'any zone', () async {
      final r = await readAs(
        _json(
          _journal([
            _entry('2026-12-05T22:30:00Z', 'Offset zone.', zone: 'GMT+03:00'),
            _entry('2026-12-05T20:00:00+05:30', 'Offset time.', zone: 'Mars/X'),
            _entry('2026-12-05T23:30:00Z', 'Utc.', zone: 'UTC'),
          ]),
        ),
      );
      expect(
        [for (final x in r.records) x.day],
        ['2026-12-06', '2026-12-05', '2026-12-05'],
      );
      expect(r.records[1].start, DateTime.utc(2026, 12, 5, 14, 30));
      expect(r.records[1].fields['time'], '20:00');
      expect(zones.asked, [
        {'Mars/X'},
      ]);
    });

    test('a known zone wins over an offset written in the time; an inverted '
        'Etc zone goes through the zone data', () async {
      final r = await readAs(
        _json(
          _journal([
            _entry('2026-12-05T20:30:00-05:00', 'Known zone.'),
            _entry('2026-12-05T22:30:00Z', 'Etc.', zone: 'Etc/GMT-3'),
          ]),
        ),
      );
      expect(r.records[0].day, '2026-12-06');
      expect(r.records[0].fields['time'], '04:30');
      expect(r.records[1].day, '2026-12-06');
      expect(r.records[1].fields['time'], '01:30');
      expect(zones.asked, [
        {'Europe/Istanbul', 'Etc/GMT-3'},
      ]);
    });

    test('times: no real calendar day is bad; fractions are dropped; '
        '+0530 is read; -00:00 names no offset, +00:00 does', () async {
      final r = await readAs(
        _json(
          _journal([
            _entry('2026-02-30T10:00:00Z', 'No such day.'),
            _entry('2026-12-05T22:30:00.123Z', 'Fraction.'),
            _entry('2026-12-05T20:00:00+0530', 'Short.', zone: 'Mars/A'),
            _entry('2026-12-05T22:30:00-00:00', 'Unknown.', zone: 'Mars/B'),
            _entry('2026-12-05T22:30:00+00:00', 'Zero.', zone: 'Mars/C'),
          ]),
        ),
      );
      expect(
        r.rejects.singleWhere((x) => x.reason == DayOneReject.badDate).line,
        1,
      );
      expect(
        [for (final x in r.records) (x.ref.line, x.day, x.fields['time'])],
        [
          (2, '2026-12-06', '01:30'),
          (3, '2026-12-05', '20:00'),
          (5, '2026-12-05', '22:30'),
        ],
      );
      expect(
        r.rejects
            .singleWhere((x) => x.reason == DayOneReject.unknownZone)
            .detail,
        'Mars/B',
      );
    });

    test('only the zones the file names are loaded, once, and only when a '
        'read runs', () async {
      expect(zones.asked, isEmpty);
      await readAs(_json(_journal([_late, _noon, _late])));
      expect(zones.asked, [
        {'Europe/Istanbul', 'America/New_York'},
      ]);
    });

    test('the period is taken in the entry\'s own days', () async {
      final r = await adapter.read(
        req(
          _json(_journal([_entry('2026-11-30T22:00:00Z', 'First.')])),
          from: DateTime(2026, 12, 1),
        ),
        SourceCancelFlag(),
      );
      expect(r.records.single.day, '2026-12-01');
      final out = await adapter.read(
        req(
          _json(
            _journal([
              _entry(
                '2026-12-01T03:00:00Z',
                'Before.',
                zone: 'America/New_York',
              ),
            ]),
          ),
        ),
        SourceCancelFlag(),
      );
      expect(out.records, isEmpty);
      expect(reasons(out), [FileRowReject.outsidePeriod]);
    });
  });

  group('texts, attachments and rejects', () {
    test('the text loses attachment links and Markdown escapes; tags are '
        'kept; an all-day entry has no time', () async {
      final r = await readAs(
        _json(
          _journal([
            _late,
            _entry('2026-12-08T09:00:00Z', 'Holiday.', allDay: true),
          ]),
        ),
      );
      expect(r.records[0].text, 'Walked home - the city was quiet.');
      expect(r.records[0].fields['tags'], ['walk']);
      expect(r.records[1].fields.containsKey('time'), isFalse);
      expect(r.records[1].day, '2026-12-08');
    });

    test('every attachment is counted with its entry and never read; a '
        'file an entry names is not counted twice, also inside a top '
        'folder; a file no entry names is counted', () async {
      final r = await readAs(
        _zip({
          'Journal.json': _journal([
            _entry(
              '2026-12-05T10:00:00Z',
              'Two photos, one voice.',
              photos: 2,
              audios: 1,
            ),
            _entry(
              '2026-12-06T10:00:00Z',
              '![](dayone-moment://P0)',
              photos: 1,
            ),
          ]),
          'photos/m0.jpeg': 'binary',
          'Export/photos/m1.jpeg': 'binary',
          'audios/a0.m4a': 'binary',
          'photos/orphan.jpeg': 'binary',
          'ReadMe.txt': 'hello',
          '__MACOSX/._Journal.json': 'system',
        }),
      );
      expect(r.records, hasLength(1));
      expect(r.records.single.fields['attached_photo'], '2');
      expect(r.records.single.fields['attached_audio'], '1');
      final att = r.rejects
          .where((x) => x.reason == DayOneReject.attachmentNotRead)
          .map((x) => (x.line, x.detail))
          .toList();
      expect(att, [(1, 'photo'), (1, 'photo'), (1, 'audio'), (2, 'photo')]);
      expect(reasons(r), contains(DayOneReject.emptyEntry));
      expect(
        r.rejects
            .where((x) => x.reason == DayOneReject.notRead)
            .map((x) => x.detail),
        ['photos/orphan.jpeg', 'ReadMe.txt'],
      );
      expect(r.rejects, hasLength(7));
    });

    test('an archive too large in JSON files, in declared or real size, or '
        'in other files is too large and gives nothing', () async {
      final many = await readAs(
        _zip({
          for (var i = 0; i < 201; i++) 'J$i.json': _journal([_late]),
        }),
      );
      expect(many.error, FileReadError.tooLarge);
      final big = ' ' * (26 * 1024 * 1024);
      final huge = await readAs(_zip({'A.json': big, 'B.json': big}));
      expect(huge.error, FileReadError.tooLarge);
      expect(huge.records, isEmpty);
      // A header that writes a small size: only the real size catches it.
      final liar = _zip({'L.json': ' ' * (51 * 1024 * 1024)});
      final bd = ByteData.sublistView(liar.bytes);
      for (var o = 0; o + 4 <= liar.bytes.length; o++) {
        final sig = bd.getUint32(o, Endian.little);
        if (sig == 0x04034b50) bd.setUint32(o + 22, 10, Endian.little);
        if (sig == 0x02014b50) bd.setUint32(o + 24, 10, Endian.little);
      }
      // The archive reader refuses a size the header understates before the
      // real size is summed; either answer takes nothing.
      final lied = await readAs(liar);
      expect(
        lied.error,
        isIn([FileReadError.unreadable, FileReadError.tooLarge]),
      );
      expect(lied.records, isEmpty);
      final files = await readAs(
        _zip({
          'Journal.json': _journal([_late]),
          for (var i = 0; i <= kDayOneMaxOtherFiles; i++) 'photos/$i.jpeg': '',
        }),
      );
      expect(files.error, FileReadError.tooLarge);
    });

    test('several journals in one export are all read; a JSON file that is '
        'no journal and an entry that is no object are counted', () async {
      final r = await readAs(
        _zip({
          'Journal.json': _journal([_late, 'text', null]),
          'Travel.json': _journal([_noon]),
          'settings.json': '{"theme":"dark"}',
          'broken.json': '{"entries": [',
        }),
      );
      expect(r.records, hasLength(2));
      expect(
        [for (final x in r.records) x.fields['file']],
        ['Journal.json', 'Travel.json'],
      );
      expect(
        r.rejects
            .where((x) => x.reason == DayOneReject.notAnEntry)
            .map((x) => x.line),
        [2, 3],
      );
      expect(
        r.rejects
            .where((x) => x.reason == DayOneReject.notAJournal)
            .map((x) => x.detail)
            .toSet(),
        {'settings.json', 'broken.json'},
      );
    });

    test('a file that is no export says why and gives nothing', () async {
      final cases = <SourceFile, String>{
        _json('{"theme": "dark"}'): DayOneError.wrongFormat,
        _json('[1, 2]'): DayOneError.wrongFormat,
        _json('not json at all'): FileReadError.wrongFormat,
        _json(_journal([])): DayOneError.empty,
        SourceFile(
          name: 'x.json',
          bytes: Uint8List.fromList([0xFF, 0xFE, 0, 1]),
        ): FileReadError.notText,
        SourceFile(
          name: 'x.zip',
          bytes: Uint8List.fromList([0x50, 0x4B, 1, 2, 3]),
        ): FileReadError.unreadable,
        _zip({'photos/m0.jpeg': 'binary'}): DayOneError.wrongFormat,
        SourceFile(name: 'big.json', bytes: Uint8List(25 * 1024 * 1024 + 1)):
            FileReadError.tooLarge,
      };
      for (final c in cases.entries) {
        final r = await readAs(c.key);
        expect(r.error, c.value, reason: c.key.name);
        expect(r.records, isEmpty);
      }
      final none = await adapter.read(
        SourceReadRequest(
          ownerRef: 'owner-a',
          types: const {kDayOneJournalEntry},
          from: _from,
          to: _to,
        ),
        SourceCancelFlag(),
      );
      expect(none.error, FileReadError.noFile);
    });

    test('zone data that cannot be read, or is not bound, takes nothing and '
        'says why; a file of offsets only needs none', () async {
      final broken = DayOneAdapter(keys: keys, zones: _Broken());
      final r = await broken.read(
        req(_json(_journal([_late]))),
        SourceCancelFlag(),
      );
      expect(r.error, kDayOneZoneDataUnreadable);
      expect(r.records, isEmpty);
      DayOnePorts.zones = null;
      const unbound = DayOneAdapter();
      final u = await unbound.read(
        req(_json(_journal([_late]))),
        SourceCancelFlag(),
      );
      expect(u.error, kDayOneZoneDataUnreadable);
      final offsets = await DayOneAdapter(keys: keys).read(
        req(
          _json(_journal([_entry('2026-12-05T22:30:00Z', 'x', zone: 'GMT+3')])),
        ),
        SourceCancelFlag(),
      );
      expect(offsets.error, isNull);
      expect(offsets.records.single.day, '2026-12-06');
    });

    test('the binding gives the asset\'s zone data', () {
      bindDayOnePorts();
      expect(DayOnePorts.zones, isA<TzZoneOffsets>());
      bindDayOnePorts(zones: zones);
      expect(DayOnePorts.zones, same(zones));
      DayOnePorts.zones = null;
    });
  });

  group('ids and retry', () {
    test(
      'two equal entries stay two; read again the ids are the same; '
      'another owner has other ids; the ids do not hang on zone data',
      () async {
        final twice = _journal([_late, _late]);
        final a = await readAs(_json(twice));
        expect(ids(a), hasLength(2));
        expect(ids(a).toSet(), hasLength(2));
        expect(ids(await readAs(_json(twice))), ids(a));
        expect(ids(await readAs(_zip({'J.json': twice}))), ids(a));
        final b = await readAs(_json(twice), owner: 'owner-b');
        expect(ids(b).toSet().intersection(ids(a).toSet()), isEmpty);
        final moved = Map<String, Object?>.of(_late)
          ..['timeZone'] = 'GMT+05:00';
        final m = await readAs(_json(_journal([moved])));
        expect(ids(m).single, ids(a).first);
      },
    );

    test('a cancelled read gives nothing; the retry reads every entry with '
        'the ids of an uncut read', () async {
      final cut = await adapter.read(
        req(_json(_journal([_late, _noon]))),
        SourceCancelFlag()..cancelled = true,
      );
      expect(cut.cancelled, isTrue);
      expect(cut.records, isEmpty);
      final retry = await readAs(_json(_journal([_late, _noon])));
      expect(retry.records, hasLength(2));
      expect(
        ids(retry),
        ids(
          await readAs(
            _zip({
              'J.json': _journal([_late, _noon]),
            }),
          ),
        ),
      );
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
        kDayOneSourceId,
        req(_json(_journal([_late, _noon])), owner: FinanceOwner.capture().ref),
        SourceCancelFlag(),
      );
      expect(b.items, isEmpty);
      expect(
        b.rejects.where((r) => r.reason == FileRowReject.noTarget),
        hasLength(2),
      );
      expect(b.status.newCount, 0);
      // Every part the file gave is counted: 2 entries and 1 photo.
      expect(b.status.rejectCount, 3);
      final n = await db
          .customSelect('SELECT COUNT(*) AS n FROM write_journals')
          .getSingle();
      expect(n.read<int>('n'), 0);
    });
  });

  test('off: the list file holds the Day One adapter with release off; the '
      'live registry gives none while the switch is off', () {
    expect([for (final a in adapters157) a.sourceId], [kDayOneSourceId]);
    expect(adapters157.every((a) => a.release == KindRelease.off), isTrue);
    expect(Sources.live().byId(kDayOneSourceId), isNull);
  });

  test('a written offset beyond any zone on earth is no offset', () {
    expect(writtenZoneOffset('GMT+15'), isNull);
    expect(writtenZoneOffset('+05:75'), isNull);
    expect(writtenZoneOffset('-0330'), const Duration(hours: -3, minutes: -30));
    expect(writtenZoneOffset('+0530'), const Duration(hours: 5, minutes: 30));
    expect(writtenZoneOffset('Europe/Istanbul'), isNull);
  });
}
