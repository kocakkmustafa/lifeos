/// L2-093 r7 — the typed words of an old row in the form the search reads,
/// the same for the row in its old table and for its copy in the record
/// table. Pure: nothing is read or written here.
library;

import 'dart:convert';

import 'package:lifeos/data/database/app_database.dart' show RecordRow;
import 'package:lifeos/domain/migration/legacy_record_convert.dart'
    show rowIdOfSource;
import 'package:lifeos/domain/registry/record_forms.dart';

/// Fields that name, sort or point; never the person's words.
final RegExp _fieldOfTheApp = RegExp(
  r'(^|_)(id|ids|key|uuid|hash|type|kind|unit|source|status|state|scope|'
  r'owner|version|currency|color|icon|emoji|date|day|time|timestamp|'
  r'locale|timezone)$|(Id|Ids|Key|Uuid|Type|Kind|Unit|Source|Status|State|'
  r'Ref|Version|Currency|Color|Icon|Emoji|Date|Day|Time|At|Ms)$',
);

/// Fields a person types into: also a number or a date in them is theirs
/// (a book called "1984").
const Set<String> _typedFields = {
  'title',
  'name',
  'note',
  'notes',
  'label',
  'text',
  'content',
  'description',
};

/// The distinct words of a stored value, in its own order: every text of it
/// but the fields of the app, and dates and numbers outside a typed field.
List<String> archiveWords(Object? value) {
  final words = <String>{};
  void walk(Object? v, int depth, {bool typed = false}) {
    if (depth > 8) return;
    switch (v) {
      case final String s:
        final t = s.trim();
        if (t.isNotEmpty &&
            (typed ||
                (DateTime.tryParse(t) == null && num.tryParse(t) == null))) {
          words.add(t);
        }
      case final Map m:
        for (final MapEntry(:key, value: inner) in m.entries) {
          if (inner is String && _fieldOfTheApp.hasMatch('$key')) continue;
          walk(inner, depth + 1, typed: _typedFields.contains(key));
        }
      case final Iterable l:
        for (final inner in l) {
          walk(inner, depth + 1);
        }
    }
  }

  walk(value, 0);
  return [...words];
}

Object? _json(Object? text) {
  if (text is! String) return null;
  try {
    return jsonDecode(text);
  } on FormatException {
    return null;
  }
}

/// [payload] of a row of [table] with its inner words under `text` (the
/// steps of a goal, the sentence of a routine): free words, found only while
/// every area is on. And the title of an education record is its course,
/// found with the sensitive areas off; a routine or goal the person named is
/// none, so its name is free words too. A study session carries the app's
/// word for studying. Other tables are returned unchanged.
Map<String, Object?> oldRowWords(String table, Map<String, Object?> payload) {
  final List<String> inside;
  switch (table) {
    // A session may stand without its course, and then has no word at all:
    // it is found by the app's own word for studying.
    case 'study_daily_logs':
      return {'metric': 'study', ...payload};
    case 'long_term_goals':
      inside = archiveWords(_json(payload['milestonesJson']));
    case 'routines':
      final meta = _json(payload['metadataJson']);
      inside = meta is Map
          ? archiveWords({'text': meta['identityStatement']})
          : const [];
    default:
      return payload;
  }
  final education =
      payload['moduleType'] == 'education' ||
      payload['linkedModule'] == 'education';
  return {
    for (final MapEntry(:key, :value) in payload.entries)
      if (key != 'milestonesJson' && key != 'metadataJson')
        (education && key == 'title') ? 'name' : key: value,
    if (inside.isNotEmpty) 'text': inside.join('\n'),
  };
}

final RegExp _copied = RegExp(
  '^drift/(routines|long_term_goals|study_daily_logs)/',
);

/// The form of a record that stands for a plan, also of one made in the record
/// store (L2-229), which names no old table in its source.
final String _planForm = recordFormOfTable('long_term_goals')!.form;

/// [record] as the search reads it: one that stands for such an old row like
/// the row itself, any other record unchanged.
RecordRow searchedRecord(RecordRow record) {
  final table =
      _copied.firstMatch(record.sourceRef)?.group(1) ??
      (record.form == _planForm ? 'long_term_goals' : null);
  if (table == null) return record;
  final payload = _json(record.payload);
  if (payload is! Map<String, Object?>) return record;
  return record.copyWith(payload: jsonEncode(oldRowWords(table, payload)));
}

const String _planRef = 'table:long_term_goals:';
const String _planSource = 'drift/long_term_goals/';

/// The id of the plan [row] holds, or null for any other row: a row of the
/// old table names it in its own id, a record in its source ref
/// (`drift/<table>/["id"]`, `new/id`).
String? _planIdOf(RecordRow row) {
  if (row.id.startsWith(_planRef)) return row.id.substring(_planRef.length);
  if (row.form == _planForm && !row.sourceRef.startsWith(_planSource)) {
    return rowIdOfSource('long_term_goals', row.sourceRef);
  }
  if (!row.sourceRef.startsWith(_planSource)) return null;
  final key = _json(row.sourceRef.substring(_planSource.length));
  return key is List && key.length == 1 && key.single is String
      ? key.single as String
      : null;
}

/// [records] of one owner with the name of its plan on every step of a plan:
/// a step row holds only the plan's id and how far it is. The name is a free
/// name there, shown and found only while every area is on; a step whose
/// plan is not among [records] stays as it is.
List<RecordRow> withPlanNames(List<RecordRow> records) {
  Map<String, Object?>? payloadOf(RecordRow r) {
    final p = _json(r.payload);
    return p is Map<String, Object?> ? p : null;
  }

  final names = <String, String>{};
  for (final r in records) {
    final id = _planIdOf(r);
    if (id == null) continue;
    final p = payloadOf(r);
    // The plan of a study area carries its title as a name already.
    if (p?['title'] ?? p?['name'] case final String name) {
      names[id] = name;
    }
  }
  if (names.isEmpty) return records;
  return [
    for (final r in records)
      if (payloadOf(r)
          case {'goalId': final String goal, 'progressPercent': _} && final p
          when p['name'] == null && names[goal] != null)
        r.copyWith(payload: jsonEncode({...p, 'name': names[goal]}))
      else
        r,
  ];
}
