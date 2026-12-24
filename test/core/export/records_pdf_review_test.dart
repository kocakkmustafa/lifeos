// L2-049, review round 1: each case is red without its repair.
import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:lifeos/core/export/records_pdf_service.dart';

Uint8List _zip({
  Map<String, List<Map<String, Object?>>> tables = const {},
  Map<String, List<Map<String, Object?>>> boxes = const {},
  List<String> listedButMissing = const [],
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
  for (final name in listedButMissing) {
    files.add({'path': 'db/$name.json', 'type': 'drift_table'});
  }
  add('manifest.json', {'files': files, 'errors': const []});
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

Map<String, String> _f(RecordsPdfEntry e) => {
  for (final f in e.fields) f.$1: f.$2,
};

void main() {
  const service = RecordsPdfService();

  test('box keys: the account prefix and machine ids never become a label; '
      'a secret-named key is left out; file content and empty values are '
      'named; a day-keyed box gets its day', () {
    final c = service.read(
      _zip(
        boxes: {
          'app_meta': [
            {'key': 'acct-5f2c9a1e-77aa::theme_mode', 'value': 'dark'},
            {
              'key':
                  '9b1f0c2e-4d3a-'
                  '4f6b-8e7d-1a2b3c4d5e6f',
              'value': 'kept',
            },
            // Made up, in two parts so no scanner takes it for a credential.
            {
              'key':
                  'api'
                  '_key',
              'value':
                  'made-up-'
                  'value',
            },
            {
              'key': 'photo',
              'value': {r'$blob_base64': 'QUJDREVG'},
            },
            {'key': 'empty_one', 'value': null},
          ],
          'daily_summaries': [
            {
              'key': 'acct-5f2c9a1e-77aa::2026-12-03',
              'value': {'mood': 'calm'},
            },
          ],
        },
      ),
    );
    final meta = c.kinds.firstWhere((k) => k.kind == 'app_meta').entries;
    expect(_f(meta[0]), {'Theme mode': 'dark'});
    expect(_f(meta[1]), {'App meta': 'kept'});
    expect(meta[2].fields, isEmpty);
    expect(_f(meta[3]), {'Photo': RecordsPdfLabels.english.binary});
    expect(_f(meta[4]), {'Empty one': '—'});
    final text = c.allText.join('\n');
    for (final leak in ['acct-5f2c', '9b1f0c2e', 'made-up-value', 'QUJDREVG']) {
      expect(text, isNot(contains(leak)), reason: leak);
    }
    final day = c.kinds.firstWhere((k) => k.kind == 'daily_summaries');
    expect(day.entries.single.day, '2026-12-03');
  });

  test('bookkeeping fields by suffix are not shown; a day in a key field '
      'is', () {
    final c = service.read(
      _zip(
        tables: {
          'courses': [
            {
              'title': 'Piano',
              'finance_owner_ref': 'OWN-1',
              'client_uuid': 'UU-1',
              'dedupe_key': 'DK-1',
              'date_key': '2026-12-01',
              'meta': {'source_ref': 'SR-1'},
            },
          ],
        },
      ),
    );
    final f = _f(c.kinds.single.entries.single);
    expect(f, {'Title': 'Piano', 'Date key': '2026-12-01'});
  });

  test('relations: a list in JSON text, a value that is no id, a short id '
      'whose kind does not fit, a long id found in one kind', () {
    final c = service.read(
      _zip(
        tables: {
          'routines': [
            {'id': 2, 'title': 'Run'},
          ],
          'cells': [
            {'id': 'cell-0001-aaaa-bbbb', 'text': 'idea'},
          ],
          'courses': [
            {
              'id': 1,
              'suggested_template_ids': '["morning walk","evening read"]',
              'external_id': 'ABC',
              'category_id': 2,
              'linked_id': 'cell-0001-aaaa-bbbb',
            },
          ],
        },
      ),
    );
    final f = _f(c.kinds.firstWhere((k) => k.kind == 'courses').entries[0]);
    expect(f['Suggested template ids'], 'morning walk, evening read');
    expect(f['External id'], 'ABC');
    expect(f['Category id'], '2 (→ not in this file)');
    expect(f['Linked id'], '→ Cells #1');
  });

  test('a moment is put on the day of the person\'s zone; a plain date '
      'stays; a huge number does not break the reading', () {
    const moment = '2026-05-01T22:30:00Z';
    final c = service.read(
      _zip(
        tables: {
          'courses': [
            {'id': 1, 'created_at': moment},
            {'id': 2, 'date': '2026-05-01'},
            {'id': 3, 'ts': 9007199254740991},
          ],
        },
      ),
    );
    final days = c.kinds.single.entries.map((e) => e.day).toList();
    final local = DateFormat(
      'yyyy-MM-dd',
    ).format(DateTime.parse(moment).toLocal());
    expect(days, containsAll([local, '2026-05-01', null]));
  });

  test('a file the manifest lists but the ZIP lacks is named as not read; '
      'a note that looks like JSON stays the text it is', () {
    final c = service.read(
      _zip(
        tables: {
          'courses': [
            {'id': 1, 'note': '[2024]', 'other': '{}'},
          ],
        },
        listedButMissing: ['study_programs'],
      ),
    );
    expect(c.unreadable, ['study_programs']);
    expect(_f(c.kinds.single.entries.single), {
      'Note': '[2024]',
      'Other': '{}',
    });
  });

  test('a value taller than a page breaks across pages instead of failing '
      'the whole PDF', () async {
    final long = List.filled(4000, 'word').join(' ');
    final pdf = await service.build(
      _zip(
        tables: {
          'courses': [
            {'id': 1, 'note': long},
          ],
        },
      ),
      theme: () async => null,
    );
    expect(ascii.decode(pdf.sublist(0, 5)), '%PDF-');
  });

  test('round 2: a key field with a value stays, nested bookkeeping keys '
      'go; box rows are found by their key without the account prefix; a '
      'record in two kinds names both; a field that fits no kind points '
      'into its own; an unknown uuid is not printed; a map in a list is '
      'read', () {
    const uuid = '9b1f0c2e-4d3a-4f6b-8e7d-1a2b3c4d5e6f';
    final c = service.read(
      _zip(
        tables: {
          'programs': [
            {'id': 5, 'title': 'Base'},
          ],
          'workout_programs': [
            {'id': 5, 'title': 'Lift'},
          ],
          'courses': [
            {'id': 1, 'title': 'A'},
            {
              'id': 2,
              'metric_key': 'weight',
              'payload': '{"dedupe_key":"DK-9","title":"x"}',
              'parent_id': 1,
              'program_id': 5,
              'lost_id': uuid,
              'item_ids': [
                {'label': 'one'},
              ],
              'focus_id': 'focus-item-000000001',
            },
          ],
        },
        boxes: {
          'today_focus': [
            {
              'key': 'acct-5f2c9a1e-77aa::focus-item-000000001',
              'value': {'text': 'deep work'},
            },
          ],
        },
      ),
    );
    final f = _f(c.kinds.firstWhere((k) => k.kind == 'courses').entries[1]);
    expect(f['Metric key'], 'weight');
    expect(f['Payload'], 'Title: x');
    expect(f['Parent id'], '→ Courses #1');
    expect(f['Program id'], '→ Programs #1 / Workout programs #1');
    expect(f['Lost id'], '→ not in this file');
    expect(f['Item ids'], 'Label: one');
    expect(f['Focus id'], '→ Today focus #1');
    expect(c.allText.join(), isNot(contains(uuid)));
    expect(c.allText.join(), isNot(contains('DK-9')));
  });
}
