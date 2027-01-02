import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'package:lifeos/core/export/doctor_report_service.dart';
import 'package:lifeos/core/export/export_value_codec.dart';
import 'package:lifeos/core/export/records_pdf_kinds.dart';
import 'package:lifeos/domain/migration/legacy_copy_codec.dart';
import 'package:lifeos/domain/migration/legacy_copy_plan.dart'
    show legacyHiveKeyRef;
import 'package:lifeos/domain/migration/legacy_record_convert.dart'
    show kLegacyBoxOfTable, rowIdOfSource;
import 'package:lifeos/domain/registry/record_forms.dart';

/// L2-049 · Words of the PDF; the screen fills them from the app language.
class RecordsPdfLabels {
  const RecordsPdfLabels({
    required this.title,
    required this.intro,
    required this.exportedOn,
    required this.contents,
    required this.recordCount,
    required this.group,
    required this.noDate,
    required this.deleted,
    required this.notInExport,
    required this.binary,
    required this.unreadableValue,
    required this.unmapped,
    required this.incomplete,
    required this.yes,
    required this.no,
    required this.scriptNote,
  });

  final String title;
  final String intro;
  final String Function(String date) exportedOn;
  final String contents;
  final String Function(int count) recordCount;
  final String Function(RecordsPdfGroup group) group;
  final String noDate;
  final String deleted;
  final String notInExport;
  final String binary;
  final String unreadableValue;
  final String unmapped;
  final String incomplete;
  final String yes;
  final String no;
  final String scriptNote;

  /// English words; for tests and for app languages whose script the
  /// embedded font cannot draw.
  static final RecordsPdfLabels english = RecordsPdfLabels(
    title: 'My records',
    intro:
        'This file holds your own records from LifeOS. It is not encrypted: '
        'keep it somewhere safe.',
    exportedOn: (d) => 'Created $d',
    contents: 'Contents',
    recordCount: (n) => n == 1 ? '1 record' : '$n records',
    group: (g) => switch (g) {
      RecordsPdfGroup.profile => 'Profile',
      RecordsPdfGroup.today => 'Days, notes and summaries',
      RecordsPdfGroup.routines => 'Routines and habits',
      RecordsPdfGroup.goals => 'Goals',
      RecordsPdfGroup.health => 'Health',
      RecordsPdfGroup.nutrition => 'Nutrition',
      RecordsPdfGroup.education => 'Learning',
      RecordsPdfGroup.finance => 'Money',
      RecordsPdfGroup.belongings => 'Belongings and vehicles',
      RecordsPdfGroup.memory => 'Memory',
      RecordsPdfGroup.records => 'Records',
      RecordsPdfGroup.settings => 'Settings',
      RecordsPdfGroup.history => 'History and kept copies',
      RecordsPdfGroup.unmapped => 'Other records',
    },
    noDate: 'No date',
    deleted: 'Deleted',
    notInExport: 'not in this file',
    binary: 'file content (in the ZIP export)',
    unreadableValue: 'could not be read (in the ZIP export)',
    unmapped:
        'These kinds have no place yet; their records are under '
        '"Other records":',
    incomplete: 'These kinds could not be read and are not in this file:',
    yes: 'yes',
    no: 'no',
    scriptNote:
        'Some text uses a script this PDF cannot draw. The readable ZIP '
        'export holds it exactly.',
  );
}

/// One record as the PDF shows it.
class RecordsPdfEntry {
  RecordsPdfEntry({
    required this.number,
    required this.day,
    required this.deleted,
    required this.fields,
  });

  /// Position inside its kind, from 1; relations point at it.
  final int number;

  /// `YYYY-MM-DD`, or null when the record has no date.
  final String? day;
  final bool deleted;
  final List<(String label, String value)> fields;
}

/// All records of one kind (table or box).
class RecordsPdfKind {
  RecordsPdfKind(this.kind, this.group, this.entries);
  final String kind;
  final RecordsPdfGroup group;
  final List<RecordsPdfEntry> entries;
  String get title => RecordsPdfService.humanize(kind);
}

/// What goes into the PDF; built from the readable export without drawing.
class RecordsPdfContent {
  RecordsPdfContent({
    required this.kinds,
    required this.unmapped,
    required this.unreadable,
    required this.exportedAt,
  });

  /// In group order, then in the order of [recordsPdfKinds].
  final List<RecordsPdfKind> kinds;

  /// Kinds of the export that have no group (printed under "Other").
  final List<String> unmapped;

  /// Kinds the export could not read (from its manifest `errors`).
  final List<String> unreadable;
  final DateTime? exportedAt;

  int get recordCount => kinds.fold(0, (n, k) => n + k.entries.length);

  /// Every label and value, for leak tests.
  Iterable<String> get allText sync* {
    for (final k in kinds) {
      yield k.kind;
      for (final e in k.entries) {
        for (final f in e.fields) {
          yield f.$1;
          yield f.$2;
        }
      }
    }
  }
}

/// L2-049 · The person's own records as a readable PDF.
///
/// The source is the readable ZIP of [FullExportService]: it already holds
/// only the rows of the current owner, leaves out secret boxes and tables
/// and strips secret-named fields. This class reads that ZIP and draws it,
/// grouped by kind and by day, with field labels instead of column names,
/// relations as references to other entries of the same file and no
/// technical key (ids, owner and source marks, revisions). No record is
/// dropped: a kind without a group is printed under "Other records" and
/// named on the first page; a kind the export could not read is named too.
class RecordsPdfService {
  const RecordsPdfService();

  /// Field names that are bookkeeping, never shown (snake case).
  static const hiddenFields = <String>{
    'id',
    'uuid',
    'owner_ref',
    'source_ref',
    'scope',
    'scope_id',
    'scope_key',
    'account_id',
    'account_scope',
    'user_id',
    'owner_id',
    'owner',
    'revision',
    'kind_version',
    'schema_version',
    'utc_offset_minutes',
    'device_id',
    'idempotency_key',
    'journal_id',
    'sync_status',
    'synced_at',
    'sync_version',
    'hlc',
    'local_id',
    'remote_id',
    'server_id',
    'checksum',
    'hash',
    'content_hash',
    'payload_hash',
    'deleted',
    'is_deleted',
    'dedupe_key',
    'import_key',
    'cache_key',
    'sync_key',
    'client_key',
  };

  static final _snakeBoundary = RegExp(r'([a-z0-9])([A-Z])');

  static String snake(String name) => name
      .replaceAllMapped(_snakeBoundary, (m) => '${m[1]}_${m[2]}')
      .toLowerCase();

  /// `finance_transactions` / `createdAt` -> `Finance transactions` /
  /// `Created at`.
  static String humanize(String name) {
    final words = snake(name).split(RegExp(r'[_\s]+')).where((w) => w != '');
    final text = words.join(' ');
    if (text.isEmpty) return name;
    return text[0].toUpperCase() + text.substring(1);
  }

  static bool isHidden(String field) {
    final s = snake(field);
    if (hiddenFields.contains(s)) return true;
    if (s.endsWith('_hash') ||
        s.endsWith('_checksum') ||
        s.endsWith('_ref') ||
        s.endsWith('_uuid')) {
      return true;
    }
    return ExportValueCodec().isSensitiveKey(field);
  }

  static const _dayFields = [
    'local_day',
    'date',
    'date_key',
    'day',
    'day_key',
    'occurred_at',
    'logged_at',
    'created_at',
    'timestamp',
    'ts',
    'updated_at',
    'held_at',
  ];

  static final _isoDay = RegExp(r'^\d{4}-\d{2}-\d{2}');

  static final _idLike = RegExp(
    r'^(\d+|[0-9a-fA-F]{8}-[0-9a-fA-F-]{27,}|(?=.*\d)[A-Za-z0-9_\-:.]{16,})$',
  );

  /// A value that looks like a machine id (a number, a uuid, a long token
  /// without spaces), never shown as it is.
  static bool idLike(Object? v) =>
      v is int || (v is String && _idLike.hasMatch(v));

  static final _uuid = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-'
    r'[0-9a-fA-F]{12}$',
  );

  /// A uuid: a machine id with no meaning to the person.
  static bool uuidLike(String v) => _uuid.hasMatch(v);

  /// A box key without its account prefix (`<scope>::name` -> `name`).
  static String plainKey(Object? key) {
    final k = '${key ?? ''}';
    final i = k.lastIndexOf('::');
    return i < 0 ? k : k.substring(i + 2);
  }

  /// The day of a date value in the person's zone: a plain `YYYY-MM-DD`
  /// stays as it is; a moment (ISO with time, epoch) is turned local.
  static String? dayOfValue(Object? v) {
    if (v is String && _isoDay.hasMatch(v) && !v.contains('T')) {
      return v.substring(0, 10);
    }
    final t = _time(v);
    return t == null ? null : DateFormat('yyyy-MM-dd').format(t.toLocal());
  }

  /// A date from a value: ISO text or epoch milliseconds or seconds.
  static DateTime? _time(Object? v) {
    if (v is String && _isoDay.hasMatch(v)) {
      return DateTime.tryParse(v) ?? DateTime.tryParse(v.substring(0, 10));
    }
    if (v is int && v.abs() < 8640000000000000) {
      if (v > 100000000000) {
        return DateTime.fromMillisecondsSinceEpoch(v, isUtc: true);
      }
      if (v > 1000000000) {
        return DateTime.fromMillisecondsSinceEpoch(v * 1000, isUtc: true);
      }
    }
    return null;
  }

  static String? _dayOf(Map<String, Object?> row) {
    final bySnake = {for (final e in row.entries) snake(e.key): e.value};
    for (final f in _dayFields) {
      final day = dayOfValue(bySnake[f]);
      if (day != null) return day;
    }
    // A box keyed by day (`2026-12-21` or `<scope>::2026-12-21`).
    final key = plainKey(row[r'$key']);
    return _isoDay.hasMatch(key) && key.length == 10 ? key : null;
  }

  static bool _isDeleted(Map<String, Object?> row) {
    for (final e in row.entries) {
      final s = snake(e.key);
      if ((s == 'deleted' || s == 'is_deleted') &&
          (e.value == true || e.value == 1)) {
        return true;
      }
      if (s == 'deleted_at' && e.value != null) return true;
    }
    return false;
  }

  /// Reads the readable export ZIP into what the PDF shows.
  RecordsPdfContent read(Uint8List zip, {RecordsPdfLabels? labels}) {
    final words = labels ?? RecordsPdfLabels.english;
    final archive = ZipDecoder().decodeBytes(zip);
    Object? json(String path) {
      final f = archive.findFile(path);
      if (f == null) return null;
      return jsonDecode(utf8.decode(f.content));
    }

    // No manifest: not a readable export. Refuse instead of drawing an
    // empty PDF that would look like "no records".
    final manifest = json('manifest.json');
    if (manifest is! Map) {
      throw const FormatException('not a readable export: no manifest');
    }
    final files = (manifest['files'] as List?) ?? const [];
    final rowsByKind = <String, List<Map<String, Object?>>>{};
    final missing = <String>[];
    for (final f in files) {
      final path = (f as Map)['path'] as String;
      var kind = path.split('/').last.replaceAll('.json', '');
      // A table and a box of one name never overwrite each other; the
      // second has no group, so it is named as unmapped.
      if (rowsByKind.containsKey(kind)) kind = '$kind (${f['type']})';
      final list = json(path);
      if (list is! List) {
        missing.add(kind);
        continue;
      }
      rowsByKind[kind] = [
        for (final item in list)
          if (f['type'] == 'hive_box')
            _boxRow((item as Map)['key'], item['value'])
          else
            Map<String, Object?>.from(item as Map),
      ];
    }

    // L2-229: a record whose row is printed with its own table is not
    // printed a second time as a record; one without such a row stays.
    final printedIds = <String, Set<Object?>>{};
    final asRecords = {
      for (final f in files)
        if ((f as Map)['read_from'] == 'records')
          '${f['path']}'.split('/').last.replaceAll('.json', ''),
    };
    final standing = {
      for (final r in rowsByKind['records'] ?? const [])
        if (asRecords.contains(recordFormNamed('${r['form']}')?.table))
          r['source_ref'],
      // Also one no record holds: it is printed with its table.
      for (final table in asRecords)
        for (final r in rowsByKind[table] ?? const [])
          for (final ref in [
            for (final store in const ['drift', 'import'])
              '$store/$table/${legacyEncode([r['id']])}',
            if (kLegacyBoxOfTable[table] case final box?)
              '$box${legacyHiveKeyRef(r['id'])}',
          ])
            ref,
    };
    // The copy of the old row kept in the protected area: its record stands
    // for it now, and the person may have changed it since.
    rowsByKind['legacy_holds']?.removeWhere(
      (r) => standing.contains(r['source_ref']),
    );
    rowsByKind['records']?.removeWhere((r) {
      final table = recordFormNamed('${r['form']}')?.table;
      if (table == null || SingleStoreFamily.ofTable(table) == null) {
        return false;
      }
      // Of an undone creation nothing but the id is left: nothing to print.
      if (_isDeleted(r) && r['payload'] == '{}') return true;
      return printedIds
          .putIfAbsent(
            table,
            () => {for (final x in rowsByKind[table] ?? const []) x['id']},
          )
          .contains(rowIdOfSource(table, '${r['source_ref']}'));
    });

    // Kind order: by group, then as listed; unmapped kinds by name.
    final order = recordsPdfKinds.keys.toList();
    final kinds = rowsByKind.keys.toList()
      ..sort((a, b) {
        final ga = recordsPdfGroupOf(a).index, gb = recordsPdfGroupOf(b).index;
        if (ga != gb) return ga.compareTo(gb);
        final ia = order.indexOf(a), ib = order.indexOf(b);
        return ia == ib ? a.compareTo(b) : ia.compareTo(ib);
      });

    // Entries are numbered after sorting by day, so a reference names the
    // number the reader sees.
    final sorted = <String, List<Map<String, Object?>>>{};
    for (final k in kinds) {
      final rows = [...rowsByKind[k]!];
      final days = {for (final r in rows) r: _dayOf(r)};
      rows.sort((a, b) {
        final da = days[a], db = days[b];
        if (da == db) return 0;
        if (da == null) return 1;
        if (db == null) return -1;
        return da.compareTo(db);
      });
      sorted[k] = rows;
    }
    // Reference targets per kind: id -> number in the PDF.
    final refs = <String, Map<String, int>>{};
    for (final k in kinds) {
      final m = refs[k] = <String, int>{};
      for (final (i, r) in sorted[k]!.indexed) {
        final id = r['id'] ?? RecordsPdfService.plainKey(r[r'$key']);
        if ('$id'.isNotEmpty) m.putIfAbsent('$id', () => i + 1);
      }
    }
    final ctx = _Ctx(words, refs);

    return RecordsPdfContent(
      kinds: [
        for (final k in kinds)
          RecordsPdfKind(k, recordsPdfGroupOf(k), [
            for (final (i, r) in sorted[k]!.indexed)
              RecordsPdfEntry(
                number: i + 1,
                day: _dayOf(r),
                deleted: _isDeleted(r),
                fields: ctx.fields(r, k),
              ),
          ]),
      ],
      unmapped: [
        for (final k in kinds)
          if (recordsPdfGroupOf(k) == RecordsPdfGroup.unmapped) k,
      ],
      unreadable: [
        for (final e in (manifest['errors'] as List?) ?? const [])
          '${(e as Map)['name']}',
        ...missing,
      ],
      exportedAt: DateTime.tryParse('${manifest['exported_at']}'),
    );
  }

  /// A box item: a map value keeps its fields (the key is bookkeeping, kept
  /// as a reference target and as the day of a day-keyed box); any other
  /// value, file content included, is one field named by its key.
  static Map<String, Object?> _boxRow(Object? key, Object? value) {
    if (value is Map &&
        !value.containsKey(r'$blob_base64') &&
        !value.containsKey(r'$unserializable')) {
      return {r'$key': key, ...Map<String, Object?>.from(value)};
    }
    return {r'$key': key, r'$value': value};
  }

  /// Code points the embedded font draws: Latin, Greek, Cyrillic and common
  /// punctuation, currency and letter-like signs.
  static bool drawable(String s) {
    for (final r in s.runes) {
      if (r <= 0x052F) continue;
      if (r >= 0x1E00 && r <= 0x1FFF) continue;
      if (r >= 0x2000 && r <= 0x214F) continue;
      if (r == 0x2192) continue;
      return false;
    }
    return true;
  }

  /// Draws the PDF of [zip] in the words of [labels].
  Future<Uint8List> build(
    Uint8List zip, {
    RecordsPdfLabels? labels,
    Future<pw.ThemeData?> Function()? theme,
  }) async {
    final words = labels ?? RecordsPdfLabels.english;
    return draw(read(zip, labels: words), words, theme: theme);
  }

  static const _ink = PdfColor.fromInt(0xFF1F1E1B);
  static const _inkSoft = PdfColor.fromInt(0xFF5C5A53);
  static const _accent = PdfColor.fromInt(0xFFC86B3C);
  static const _line = PdfColor.fromInt(0xFFE2DFD7);

  Future<Uint8List> draw(
    RecordsPdfContent content,
    RecordsPdfLabels words, {
    Future<pw.ThemeData?> Function()? theme,
  }) async {
    final t = await (theme ?? DoctorReportService.unicodeTheme)();
    final doc = t != null ? pw.Document(theme: t) : pw.Document();
    final soft = const pw.TextStyle(fontSize: 9, color: _inkSoft);
    final body = const pw.TextStyle(fontSize: 10, color: _ink);
    final exported = content.exportedAt == null
        ? null
        : DateFormat('yyyy-MM-dd HH:mm').format(content.exportedAt!.toLocal());
    final scriptMissing = !content.allText.every(drawable);

    final widgets = <pw.Widget>[
      pw.Text(
        words.title,
        style: const pw.TextStyle(fontSize: 24, color: _ink),
      ),
      if (exported != null) pw.Text(words.exportedOn(exported), style: soft),
      pw.SizedBox(height: 6),
      pw.Text(words.intro, style: body),
      if (scriptMissing) ...[
        pw.SizedBox(height: 6),
        pw.Text(words.scriptNote, style: body),
      ],
      if (content.unreadable.isNotEmpty) ...[
        pw.SizedBox(height: 6),
        pw.Text(words.incomplete, style: body),
        for (final k in content.unreadable)
          pw.Text('• ${humanize(k)} ($k)', style: soft),
      ],
      if (content.unmapped.isNotEmpty) ...[
        pw.SizedBox(height: 6),
        pw.Text(words.unmapped, style: body),
        for (final k in content.unmapped)
          pw.Text('• ${humanize(k)} ($k)', style: soft),
      ],
      pw.SizedBox(height: 12),
      pw.Text(
        words.contents,
        style: const pw.TextStyle(fontSize: 14, color: _accent),
      ),
      for (final g in RecordsPdfGroup.values)
        if (content.kinds.any((k) => k.group == g)) ...[
          pw.SizedBox(height: 4),
          pw.Text(words.group(g), style: body),
          for (final k in content.kinds.where((k) => k.group == g))
            pw.Text(
              '    ${k.title} · ${words.recordCount(k.entries.length)}',
              style: soft,
            ),
        ],
    ];

    for (final g in RecordsPdfGroup.values) {
      final inGroup = content.kinds.where(
        (k) => k.group == g && k.entries.isNotEmpty,
      );
      if (inGroup.isEmpty) continue;
      widgets.add(pw.NewPage());
      widgets.add(
        pw.Text(
          words.group(g),
          style: const pw.TextStyle(fontSize: 18, color: _accent),
        ),
      );
      for (final k in inGroup) {
        widgets.add(pw.SizedBox(height: 10));
        widgets.add(
          pw.Text(
            '${k.title} · ${words.recordCount(k.entries.length)}',
            style: const pw.TextStyle(fontSize: 13, color: _ink),
          ),
        );
        String? lastDay = '';
        for (final e in k.entries) {
          if (e.day != lastDay) {
            lastDay = e.day;
            widgets.add(pw.SizedBox(height: 6));
            widgets.add(pw.Text(e.day ?? words.noDate, style: soft));
          }
          widgets.add(
            pw.Container(
              margin: const pw.EdgeInsets.only(top: 4),
              padding: const pw.EdgeInsets.only(left: 8),
              decoration: const pw.BoxDecoration(
                border: pw.Border(left: pw.BorderSide(color: _line, width: 2)),
              ),
              child: pw.Text(
                '#${e.number}${e.deleted ? ' · ${words.deleted}' : ''}',
                style: soft,
              ),
            ),
          );
          // One direct RichText per field with `span` overflow: MultiPage
          // breaks it across pages (anything else fails the whole PDF on a
          // value taller than a page).
          for (final f in e.fields) {
            widgets.add(
              pw.RichText(
                overflow: pw.TextOverflow.span,
                text: pw.TextSpan(
                  children: [
                    pw.TextSpan(text: '    ${f.$1}: ', style: soft),
                    pw.TextSpan(text: f.$2, style: body),
                  ],
                ),
              ),
            );
          }
        }
      }
    }

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(40, 40, 40, 48),
        maxPages: 100000,
        footer: (ctx) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text('${ctx.pageNumber} / ${ctx.pagesCount}', style: soft),
        ),
        build: (_) => widgets,
      ),
    );
    return doc.save();
  }
}

/// Turns stored values into readable text for one PDF.
class _Ctx {
  _Ctx(this.words, this.refs);
  final RecordsPdfLabels words;
  final Map<String, Map<String, int>> refs;

  List<(String, String)> fields(Map<String, Object?> row, String kind) {
    final out = <(String, String)>[];
    for (final e in row.entries) {
      if (e.key == r'$key') continue;
      if (e.key == r'$value') {
        final key = RecordsPdfService.plainKey(row[r'$key']);
        // A secret-named key never comes out, nor its value.
        if (ExportValueCodec().isSensitiveKey(key)) continue;
        final label = key.isEmpty || RecordsPdfService.idLike(key)
            ? RecordsPdfService.humanize(kind)
            : RecordsPdfService.humanize(key);
        out.add((label, e.value == null ? '—' : value(key, e.value, kind)));
        continue;
      }
      if (e.value == null || RecordsPdfService.isHidden(e.key)) continue;
      final text = value(e.key, e.value, kind);
      // A map whose fields are all bookkeeping leaves nothing to show.
      if (text.isEmpty && e.value is! String) continue;
      out.add((RecordsPdfService.humanize(e.key), text));
    }
    return out;
  }

  /// The kinds a relation field can point at: `course_id` -> `courses`,
  /// `parent_cell_id` -> `cells`; when none fits, every kind (an id that
  /// is found in exactly one kind is still a clear reference).
  Iterable<String> _targets(String field, String kind) {
    final base = RecordsPdfService.snake(
      field,
    ).replaceAll(RegExp(r'_ids?$'), '');
    final fit = refs.keys.where((k) {
      for (final p in {base, base.split('_').last}) {
        if (p.isEmpty) continue;
        if (k == p || k == '${p}s' || k == '${p}es' || k.endsWith('_${p}s')) {
          return true;
        }
      }
      return false;
    });
    return fit.isEmpty && refs.containsKey(kind) ? [kind] : fit;
  }

  /// A reference to the entry of [id]. A long id may be found in any kind,
  /// a short one (a number) only in a kind the field name fits. An id found
  /// nowhere is "not in this file"; a value that is no id is shown as is.
  String _ref(String field, Object? id, String kind) {
    if (id is Map || id is List) return value('', id, kind);
    var kinds = _targets(field, kind);
    final hits = [
      for (final k in kinds)
        if (refs[k]!['$id'] case final n?)
          '${RecordsPdfService.humanize(k)} #$n',
    ];
    if (hits.isEmpty && id is String && id.length >= 16) {
      kinds = refs.keys;
      for (final k in kinds) {
        if (refs[k]![id] case final n?) {
          hits.add('${RecordsPdfService.humanize(k)} #$n');
        }
      }
    }
    // Found in more than one kind: every place is named.
    if (hits.isNotEmpty) return '→ ${hits.join(' / ')}';
    // Not found: a uuid is a pure machine id and is not printed; any other
    // value (a number, an account number, a name) stays readable.
    if (id is String && RecordsPdfService.uuidLike(id)) {
      return '→ ${words.notInExport}';
    }
    // A value that is no id at all (a name, a phrase) is just text.
    if (!RecordsPdfService.idLike(id)) return '$id';
    return '$id (→ ${words.notInExport})';
  }

  String value(String field, Object? v, [String kind = '']) {
    final s = RecordsPdfService.snake(field);
    if (s.endsWith('_id') || s.endsWith('_ids')) {
      var list = v;
      if (v is String && v.trimLeft().startsWith('[')) {
        try {
          list = jsonDecode(v);
        } on FormatException {
          list = v;
        }
      }
      if (list is List) {
        return list.map((x) => _ref(field, x, kind)).join(', ');
      }
      if (v is String || v is int) return _ref(field, v, kind);
    }
    if (v is bool) return v ? words.yes : words.no;
    if (v is int) {
      if (s.endsWith('_at') || s == 'ts' || s.endsWith('_time')) {
        final t = RecordsPdfService._time(v);
        if (t != null) {
          return DateFormat('yyyy-MM-dd HH:mm').format(t.toLocal());
        }
      }
      return '$v';
    }
    if (v is String) {
      // Only an object with fields is read as such (a record's payload);
      // a note like "[2024]" or "{}" stays the text it is.
      if (v.trimLeft().startsWith('{')) {
        try {
          final decoded = jsonDecode(v);
          if (decoded is Map && decoded.isNotEmpty) {
            return value(field, decoded, kind);
          }
        } on FormatException {
          return v;
        }
      }
      return v;
    }
    if (v is Map) {
      if (v.containsKey(r'$blob_base64')) return words.binary;
      if (v.containsKey(r'$unserializable')) return words.unreadableValue;
      return [
        for (final e in v.entries)
          if (!RecordsPdfService.isHidden('${e.key}') && e.value != null)
            '${RecordsPdfService.humanize('${e.key}')}: '
                '${value('${e.key}', e.value, kind)}',
      ].join('; ');
    }
    if (v is List) return v.map((x) => value('', x, kind)).join(', ');
    return '$v';
  }
}
