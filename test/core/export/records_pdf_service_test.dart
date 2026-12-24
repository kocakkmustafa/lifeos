// L2-049: the readable PDF of the person's own records, read from the
// readable export ZIP: grouped by kind and day, field labels, relations as
// references, no technical key and no secret, nothing dropped silently.
import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/export/records_pdf_kinds.dart';
import 'package:lifeos/core/export/records_pdf_service.dart';

Uint8List _zip({
  Map<String, List<Map<String, Object?>>> tables = const {},
  Map<String, List<Map<String, Object?>>> boxes = const {},
  List<Map<String, Object?>> errors = const [],
}) {
  final archive = Archive();
  void add(String path, Object json) {
    final bytes = utf8.encode(jsonEncode(json));
    archive.addFile(ArchiveFile(path, bytes.length, bytes));
  }

  final files = <Map<String, Object?>>[];
  tables.forEach((name, rows) {
    add('db/$name.json', rows);
    files.add({'path': 'db/$name.json', 'type': 'drift_table'});
  });
  boxes.forEach((name, items) {
    add('boxes/$name.json', items);
    files.add({'path': 'boxes/$name.json', 'type': 'hive_box'});
  });
  add('manifest.json', {
    'format': 'lifeos_readable_export',
    'exported_at': '2026-12-24T09:00:00.000Z',
    'files': files,
    'errors': errors,
  });
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

Map<String, String> _fields(RecordsPdfEntry e) => {
  for (final f in e.fields) f.$1: f.$2,
};

void main() {
  const service = RecordsPdfService();

  test('kinds come in group order, records by day, days without a date '
      'last', () {
    final c = service.read(
      _zip(
        tables: {
          'finance_transactions': [
            {'id': 't2', 'date': '2026-12-20', 'amount': 5},
            {'id': 't1', 'date': '2026-12-01', 'amount': 3},
          ],
          'user_profiles': [
            {'id': 'u1', 'display_name': 'Ada'},
          ],
        },
        boxes: {
          'daily_log_entries': [
            {
              'key': 'k1',
              'value': {'text': 'late', 'createdAt': 1766400000000},
            },
            {
              'key': 'k2',
              'value': {'text': 'no day'},
            },
          ],
        },
      ),
    );
    expect(c.kinds.map((k) => k.kind), [
      'user_profiles',
      'daily_log_entries',
      'finance_transactions',
    ]);
    final money = c.kinds.last.entries;
    expect(money.map((e) => e.day), ['2026-12-01', '2026-12-20']);
    expect(money.map((e) => e.number), [1, 2]);
    final log = c.kinds[1].entries;
    expect(log.first.day, isNotNull);
    expect(log.last.day, isNull);
    expect(c.recordCount, 5);
  });

  test('field labels instead of column names; technical keys and secrets '
      'are not shown', () {
    final c = service.read(
      _zip(
        tables: {
          'records': [
            {
              'id': 'rec-uuid-1',
              'owner_ref': 'u:OWNER',
              'source_ref': 'hive/x/1',
              'kind': 'note',
              'kind_version': 1,
              'revision': 3,
              'utc_offset_minutes': 180,
              'local_day': '2026-12-21',
              'payload': '{"text":"walk","api_key":"AKIA-1","idToken":"t"}',
              'content_hash': 'abc',
            },
          ],
        },
      ),
    );
    final e = c.kinds.single.entries.single;
    final f = _fields(e);
    expect(f.keys, containsAll(['Kind', 'Local day', 'Payload']));
    expect(f['Payload'], 'Text: walk');
    final text = c.allText.join('\n');
    for (final leak in [
      'rec-uuid-1',
      'OWNER',
      'hive/x/1',
      'AKIA-1',
      'abc',
      'Owner ref',
      'Revision',
    ]) {
      expect(text, isNot(contains(leak)), reason: leak);
    }
  });

  test('a relation is a reference to the entry of its kind, never the raw '
      'id; small ids of two kinds do not mix', () {
    final c = service.read(
      _zip(
        tables: {
          'courses': [
            {'id': 1, 'title': 'Piano'},
            {'id': 2, 'title': 'Math'},
          ],
          'routines': [
            {'id': 2, 'title': 'Run'},
          ],
          'study_daily_logs': [
            {'id': 9, 'course_id': 2, 'minutes': 30, 'date': '2026-12-02'},
            {'id': 10, 'course_id': 77, 'minutes': 5, 'date': '2026-12-03'},
          ],
        },
      ),
    );
    final logs = c.kinds.firstWhere((k) => k.kind == 'study_daily_logs');
    expect(_fields(logs.entries[0])['Course id'], '→ Courses #2');
    expect(_fields(logs.entries[1])['Course id'], '77 (→ not in this file)');
  });

  test('deleted records stay and are marked; file content is named', () {
    final c = service.read(
      _zip(
        tables: {
          'courses': [
            {'id': 1, 'title': 'Old', 'deleted': 1},
            {
              'id': 2,
              'title': 'Pic',
              'cover': {r'$blob_base64': 'AQID'},
              'odd': {r'$unserializable': 'Foo'},
            },
          ],
        },
      ),
    );
    final e = c.kinds.single.entries;
    expect(e[0].deleted, isTrue);
    expect(_fields(e[0]).containsKey('Deleted'), isFalse);
    expect(_fields(e[1])['Cover'], RecordsPdfLabels.english.binary);
    expect(_fields(e[1])['Odd'], RecordsPdfLabels.english.unreadableValue);
    expect(c.allText.join(), isNot(contains('AQID')));
  });

  test('a kind without a place is printed under Other records and named; '
      'a kind the export could not read is named', () async {
    final zip = _zip(
      tables: {
        'a_table_of_tomorrow': [
          {'id': 'x', 'note': 'kept'},
        ],
      },
      errors: [
        {'name': 'health_inventory', 'type': 'hive_box'},
      ],
    );
    final c = service.read(zip);
    expect(c.unmapped, ['a_table_of_tomorrow']);
    expect(c.kinds.single.group, RecordsPdfGroup.unmapped);
    expect(_fields(c.kinds.single.entries.single)['Note'], 'kept');
    expect(c.unreadable, ['health_inventory']);

    final pdf = await service.build(zip, theme: () async => null);
    expect(ascii.decode(pdf.sublist(0, 5)), '%PDF-');
  });

  test('box values that are not maps are one field named by their key', () {
    final c = service.read(
      _zip(
        boxes: {
          'app_meta': [
            {'key': 'theme_mode', 'value': 'dark'},
            {'key': 'notifications_on', 'value': true},
          ],
        },
      ),
    );
    final e = c.kinds.single.entries;
    expect(_fields(e[0]), {'Theme mode': 'dark'});
    expect(_fields(e[1]), {'Notifications on': 'yes'});
  });

  test('labels of the app language are used; a script the font cannot '
      'draw is told', () async {
    final words = RecordsPdfLabels(
      title: 'Kayıtlarım',
      intro: 'i',
      exportedOn: (d) => 'Oluşturuldu $d',
      contents: 'İçindekiler',
      recordCount: (n) => '$n kayıt',
      group: (g) => g.name,
      noDate: 'Tarih yok',
      deleted: 'Silindi',
      notInExport: 'bu dosyada yok',
      binary: 'b',
      unreadableValue: 'u',
      unmapped: 'm',
      incomplete: 'c',
      yes: 'evet',
      no: 'hayır',
      scriptNote: 's',
    );
    final c = service.read(
      _zip(
        tables: {
          'courses': [
            {'id': 1, 'title': '日本語', 'active': false, 'parent_id': 42},
          ],
        },
      ),
      labels: words,
    );
    final f = _fields(c.kinds.single.entries.single);
    expect(f['Active'], 'hayır');
    expect(f['Parent id'], '42 (→ bu dosyada yok)');
    expect(c.allText.every(RecordsPdfService.drawable), isFalse);
    expect(RecordsPdfService.drawable('Çağrı Ölçü Жизнь €'), isTrue);

    final pdf = await service.build(
      _zip(
        tables: {
          'courses': [
            {'id': 1, 'title': 'x' * 6000},
          ],
        },
      ),
      labels: words,
      theme: () async => null,
    );
    expect(pdf.length, greaterThan(1000));
  });

  test('bytes that are not a readable export are refused, never drawn as '
      'an empty PDF', () async {
    expect(
      () => service.read(Uint8List.fromList([1, 2, 3])),
      throwsFormatException,
    );
    await expectLater(
      service.build(Uint8List.fromList([1, 2, 3]), theme: () async => null),
      throwsFormatException,
    );
  });
}
