// L2-158 — the backup of the "stoic." journal: entries, answers and check-ins
// become entries with a steady id; bad data is counted with its reason; a
// failed or cancelled read changes nothing. The samples are made up after the
// format other people's readers describe; no real backup is used, so these
// tests do not show that a real one can be read.
import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/sources/adapters/adapters_158.dart';
import 'package:lifeos/application/sources/file_adapters.dart'
    show FileReadError, FileRowReject;
import 'package:lifeos/application/sources/mindsera_adapter.dart'
    show kFileJournalEntry;
import 'package:lifeos/application/sources/sources.dart';
import 'package:lifeos/application/sources/stoic_adapter.dart';
import 'package:lifeos/domain/compute/import_parsers/stoic_parser.dart';
import 'package:lifeos/domain/sources/source_adapter.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_types.dart';

class _Keys implements SourceRowKeys {
  @override
  Future<List<int>> keyFor(String ownerRef) async =>
      List<int>.generate(32, (i) => ownerRef.codeUnits.last + i);
}

SourceFile _zip(Map<String, Object?> files) {
  final a = Archive();
  for (final e in files.entries) {
    final v = e.value;
    a.addFile(ArchiveFile.string(e.key, v is String ? v : jsonEncode(v)));
  }
  return SourceFile(
    name: 'stoic.zip',
    bytes: Uint8List.fromList(ZipEncoder().encode(a)),
  );
}

int _ms(int day, int hour) =>
    DateTime.utc(2026, 12, day, hour).millisecondsSinceEpoch;

const _q = 'c0000000-0000-4000-8000-000000000001';

Map<String, Object?> _backup() => {
  'journal-entries.json': [
    {
      'uuid': 'e1',
      'timestamp': _ms(5, 9),
      'text': 'A long walk.\r\nCold air.',
      'answers': ['a1'],
      'tags': ['t1'],
    },
    {'uuid': 'e2', 'timestamp': _ms(6, 23), 'text': 'Late.', 'answers': null},
  ],
  'answers.json': [
    {
      'uuid': 'a1',
      'timestamp': _ms(5, 9),
      'question': 'What helped?',
      'text': 'The river.',
    },
    {
      'uuid': 'a3',
      'timestamp': _ms(7, 8),
      'routine': 'r1',
      'question': _q,
      'text': 'Second.',
    },
    {
      'uuid': 'a2',
      'timestamp': _ms(7, 7),
      'routine': 'r1',
      'question': 'How did you sleep?',
      'attributedText': {
        'runs': [
          {'text': 'Very '},
          {'text': 'well.'},
        ],
      },
    },
    {'uuid': 'a4', 'timestamp': _ms(8, 7), 'text': 'On its own.'},
  ],
  'tags.json': [
    {'uuid': 't1', 'name': 'Nature'},
  ],
  'routines.json': [
    {'uuid': 'r1'},
  ],
};

void main() {
  final keys = _Keys();
  // Three hours ahead of UTC, whatever machine this runs on.
  DateTime clock(int ms) => DateTime.fromMillisecondsSinceEpoch(
    ms,
    isUtc: true,
  ).add(const Duration(hours: 3));
  final adapter = StoicAdapter(keys: keys, clock: clock);

  SourceReadRequest req(SourceFile f, {String owner = 'owner-a'}) =>
      SourceReadRequest(
        ownerRef: owner,
        types: const {kFileJournalEntry},
        from: DateTime(2026, 12, 1),
        to: DateTime(2026, 12, 19),
        file: f,
      );
  Future<SourceRead> readAs(SourceFile f, {String owner = 'owner-a'}) =>
      adapter.read(req(f, owner: owner), SourceCancelFlag());
  List<String> ids(SourceRead r) => [
    for (final x in r.records) x.ref.externalId,
  ];

  test('entries with their answers, a check-in in its order and an answer of '
      'its own; the day is the day on the phone\'s clock', () async {
    final r = await readAs(_zip(_backup()));
    expect(r.error, isNull);
    expect(r.rejects, isEmpty);
    expect(
      [for (final x in r.records) (x.day, x.text)],
      [
        ('2026-12-05', 'A long walk.\nCold air.\n\nWhat helped?\nThe river.'),
        ('2026-12-07', 'Late.'),
        ('2026-12-07', 'How did you sleep?\nVery well.\n\nSecond.'),
        ('2026-12-08', 'On its own.'),
      ],
    );
    expect(r.records.first.fields['tags'], ['Nature']);
    expect(r.records.first.start, clock(_ms(5, 9)));
  });

  test('the same entry has the same id in a newer backup, also in a folder, '
      'in another order and after its text was changed; another owner has '
      'other ids', () async {
    final old = ids(await readAs(_zip(_backup())));
    final b = _backup();
    final entries = b['journal-entries.json']! as List;
    (entries[0] as Map)['text'] = 'Changed.';
    entries.insert(0, {'uuid': 'e0', 'timestamp': _ms(9, 9), 'text': 'New.'});
    final now = await readAs(
      _zip({for (final e in b.entries) 'backup/${e.key}': e.value}),
    );
    expect(now.records, hasLength(5));
    expect(ids(now).skip(1), old);
    final other = ids(await readAs(_zip(_backup()), owner: 'owner-b'));
    expect(other.toSet().intersection(old.toSet()), isEmpty);
    expect(old.toSet(), hasLength(4));
  });

  test('everything that is not taken is counted with its place and '
      'reason', () async {
    final r = await readAs(
      _zip({
        'answers.json': [
          {'uuid': 'a1', 'timestamp': _ms(5, 9), 'text': '4'},
          {'uuid': 'a2', 'timestamp': _ms(5, 9), 'text': '4', 'question': 'Q'},
          {'uuid': 'a3', 'timestamp': _ms(5, 9), 'text': '  '},
          {'uuid': 'a2', 'timestamp': _ms(5, 9), 'text': 'again'},
          {'timestamp': _ms(5, 9), 'text': 'no uuid'},
          'no row',
          {'uuid': 'a7', 'timestamp': '2026-12-05', 'text': 'no time'},
          {'uuid': 'a8', 'timestamp': -1, 'text': 'before'},
        ],
        'journal-entries.json': [
          {
            'uuid': 'e1',
            'timestamp': _ms(5, 9),
            'text': 'Kept.',
            'answers': ['gone'],
          },
          {'uuid': 'e2', 'timestamp': _ms(5, 9)},
          {
            'uuid': 'e3',
            'timestamp': DateTime.utc(2026, 11, 3).millisecondsSinceEpoch,
            'text': 'Before the period.',
          },
        ],
        'assets/p.jpg': 'picture',
        'notes.json': <Object?>[],
        '__MACOSX/._answers.json': 'system file',
      }),
    );
    expect([for (final x in r.records) x.text], ['Kept.', 'Q\n4']);
    expect(
      [for (final x in r.rejects) (x.detail, x.line, x.reason)],
      unorderedEquals([
        ('assets/p.jpg', null, StoicReject.pictureNotRead),
        ('notes.json', null, StoicReject.notRead),
        ('answers.json', 1, StoicReject.numberWithoutQuestion),
        ('answers.json', 3, StoicReject.emptyEntry),
        ('answers.json', 4, StoicReject.repeated),
        ('answers.json', 5, StoicReject.badRow),
        ('answers.json', 6, StoicReject.badRow),
        ('answers.json', 7, StoicReject.badDate),
        ('answers.json', 8, StoicReject.badDate),
        ('journal-entries.json', 1, StoicReject.missingAnswer),
        ('journal-entries.json', 2, StoicReject.emptyEntry),
        ('journal-entries.json', 3, FileRowReject.outsidePeriod),
      ]),
    );
  });

  test('a check-in of every day is one entry a day, whatever the order; its id '
      'does not move when later days follow', () async {
    Map<String, Object?> a(String id, int day, int hour, [String r = 'R1']) => {
      'uuid': id,
      'timestamp': _ms(day, hour),
      'routine': r,
      'text': id,
    };
    final two = [
      a('b1', 6, 7),
      a('a2', 5, 8),
      a('a1', 5, 7),
      a('x', 5, 7, 'r2'),
    ];
    final r = await readAs(_zip({'answers.json': two}));
    expect(
      [for (final x in r.records) (x.day, x.text)],
      [('2026-12-05', 'a1\n\na2'), ('2026-12-06', 'b1'), ('2026-12-05', 'x')],
    );
    final later = await readAs(
      _zip({
        'answers.json': [a('c1', 7, 7, 'r1'), ...two],
      }),
    );
    expect(ids(later), containsAll(ids(r)));
    expect(later.records, hasLength(4));
    // Twelve hours are one check-in, a millisecond more is the next.
    for (final (more, n) in [(0, 1), (1, 2)]) {
      final edge = await readAs(
        _zip({
          'answers.json': [
            a('p', 5, 1),
            {...a('q', 5, 13), 'timestamp': _ms(5, 13) + more},
          ],
        }),
      );
      expect(edge.records, hasLength(n));
    }
  });

  test('a part that is not read, an answer named twice and an answer with a '
      'bad time are counted or kept, never dropped in silence', () async {
    Map<String, Object?> runs(List<Object?> v) => {'runs': v};
    final r = await readAs(
      _zip({
        'answers.json': [
          {
            'uuid': 'A1',
            'timestamp': _ms(5, 9),
            'text': 'plain',
            'attributedText': runs([
              {'text': 'other'},
            ]),
          },
          {'uuid': 'a2', 'timestamp': _ms(5, 9), 'text': 7},
          {
            'uuid': 'a3',
            'timestamp': _ms(5, 9),
            'attributedText': runs([
              {'text': 'words'},
              {'attachment': 1},
            ]),
          },
          {'uuid': 'a4', 'timestamp': null, 'text': 'no time'},
          {
            'uuid': 'a5',
            'timestamp': _ms(5, 9),
            'text': 'same',
            'attributedText': runs([
              {'text': 'same'},
            ]),
          },
        ],
        'journal-entries.json': [
          {
            'uuid': 'e1',
            'timestamp': _ms(5, 9),
            'answers': [' a1', 'A4'],
          },
          {
            'uuid': 'e2',
            'timestamp': _ms(5, 9),
            'answers': ['a1'],
          },
          {'uuid': 'e3', 'timestamp': _ms(5, 9), 'text': 'T', 'answers': 'a5'},
          {
            'uuid': 'e4',
            'timestamp': 'x',
            'answers': ['a5'],
          },
        ],
      }),
    );
    expect(
      [for (final x in r.records) x.text],
      ['plain\n\nno time', 'T', 'words', 'same'],
    );
    expect(
      [for (final x in r.rejects) (x.detail, x.line, x.reason)],
      unorderedEquals([
        ('answers.json', 1, StoicReject.notRead),
        ('answers.json', 2, StoicReject.notRead),
        ('answers.json', 3, StoicReject.notRead),
        ('journal-entries.json', 2, StoicReject.repeated),
        ('journal-entries.json', 3, StoicReject.notRead),
        ('journal-entries.json', 4, StoicReject.badDate),
      ]),
    );
  });

  test('times at the edges, a byte order mark, tag names and a backup with '
      'entries only', () async {
    final r = await readAs(
      _zip({
        'journal-entries.json':
            '\uFEFF${jsonEncode([
              {
                'uuid': 'e1',
                'timestamp': _ms(5, 9) + 0.5,
                'text': 'T',
                'tags': ['T1', _q, 'own'],
              },
              {'uuid': 'e2', 'timestamp': 0, 'text': 'T'},
              {'uuid': 'e3', 'timestamp': 253402300800000, 'text': 'T'},
            ])}',
        'tags.json': [
          {'uuid': 't1', 'title': 'Nature'},
        ],
        'x/__MACOSX/answers.json': 'system file',
      }),
    );
    expect(r.records.single.start, clock(_ms(5, 9)));
    final tags = r.records.single.fields['tags']! as List;
    expect(tags, ['Nature', 'own']);
    expect(() => tags.add('x'), throwsUnsupportedError);
    expect(
      [for (final x in r.rejects) (x.line, x.reason)],
      unorderedEquals([
        (2, FileRowReject.outsidePeriod),
        (3, StoicReject.badDate),
      ]),
    );
    // The clock of the machine, when no other is given.
    final own = await StoicAdapter(
      keys: keys,
    ).read(req(_zip(_backup())), SourceCancelFlag());
    expect(
      own.records.first.start,
      DateTime.fromMillisecondsSinceEpoch(_ms(5, 9)),
    );
  });

  test('many pictures do not refuse the backup; a damaged one and one with two '
      'files of one name are refused', () async {
    final many = await readAs(
      _zip({..._backup(), for (var i = 0; i < 300; i++) 'assets/$i.jpg': 'p'}),
    );
    expect(many.records, hasLength(4));
    expect(
      many.rejects.where((x) => x.reason == StoicReject.pictureNotRead),
      hasLength(300),
    );

    final good = _zip(_backup()).bytes;
    for (var cut = 1; cut < good.length; cut += 97) {
      final r = await readAs(
        SourceFile(name: 's.zip', bytes: Uint8List.sublistView(good, 0, cut)),
      );
      expect(r.records, isEmpty, reason: 'cut at $cut');
      expect(r.error, isNotNull, reason: 'cut at $cut');
    }
    // Bytes changed inside: refused or read, never thrown.
    for (var at = 0; at < good.length; at += 13) {
      final bad = Uint8List.fromList(good)..[at] ^= 0xFF;
      await readAs(SourceFile(name: 's.zip', bytes: bad));
    }

    // Two names of one length, the second renamed to the first in the bytes.
    final twice = latin1
        .decode(_zip({'answers.json': '[]', 'answerz.json': '[]'}).bytes)
        .replaceAll('answerz.json', 'answers.json');
    expect(
      (await readAs(
        SourceFile(name: 's.zip', bytes: latin1.encode(twice)),
      )).error,
      FileReadError.wrongFormat,
    );
  });

  test('a file that looks different is refused as a whole', () async {
    for (final (files, error) in [
      ({'data.csv': 'date,text'}, FileReadError.wrongFormat),
      ({'answers.json': '{"entries": []}'}, FileReadError.wrongFormat),
      ({'answers.json': '[{"uuid": '}, FileReadError.wrongFormat),
      (
        {'a/answers.json': '[]', 'b/answers.json': '[]'},
        FileReadError.wrongFormat,
      ),
      ({'answers.json': '[]'}, FileReadError.empty),
    ]) {
      final r = await readAs(_zip(files));
      expect(r.error, error, reason: '$files');
      expect(r.records, isEmpty);
    }
    final noZip = SourceFile(
      name: 'stoic.json',
      bytes: Uint8List.fromList(utf8.encode('[]')),
    );
    expect((await readAs(noZip)).error, FileReadError.unreadable);
    expect(
      (await const StoicAdapter().read(
        req(_zip(_backup())),
        SourceCancelFlag(),
      )).error,
      FileReadError.keyUnavailable,
    );
  });

  test('a cancelled read gives nothing and is no error', () async {
    final r = await adapter.read(
      req(_zip(_backup())),
      SourceCancelFlag()..cancelled = true,
    );
    expect((r.cancelled, r.error, r.records.length), (true, null, 0));
  });

  test('off: in the list with release off, not in the live registry, and '
      'nothing is offered yet', () async {
    final listed = adapters158.singleWhere((a) => a.sourceId == kStoicSourceId);
    expect(listed.release, KindRelease.off);
    expect(Sources.live().byId(kStoicSourceId), isNull);
    expect(
      Sources.liveFrom(
        stripOn: true,
        sliceOn: true,
        listed: adapters158,
      ).byId(kStoicSourceId),
      isNull,
    );
    final r = await readAs(_zip(_backup()));
    expect(adapter.toProposal(r.records.first, const []), isNull);
    expect(adapter.rejectReason(r.records.first), FileRowReject.noTarget);
  });
}
