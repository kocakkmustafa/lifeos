/// L2-158 — the backup of the "stoic." journal, read as journal entries.
///
/// The maker publishes no description of the file. What is known comes from
/// readers other people published, not from a real backup: a ZIP with JSON
/// tables, each a list of rows with a `uuid`; times are milliseconds since
/// 1970 without a zone. `journal-entries.json` holds the free entries and
/// names their answers by uuid; `answers.json` holds every answer with its
/// question; an answer no entry names belongs to a check-in (`routine`).
/// So a file that looks different is refused as a whole, never guessed at.
///
/// Nothing is lost in silence: every row or file that is not taken is counted
/// with its reason. Pictures and formatting are not read.
library;

import 'dart:convert';

abstract final class StoicError {
  static const empty = 'empty_file';
  static const wrongFormat = 'wrong_format';
}

abstract final class StoicReject {
  static const badRow = 'bad_row';
  static const badDate = 'bad_date';
  static const repeated = 'repeated';
  static const emptyEntry = 'empty_entry';
  static const missingAnswer = 'missing_answer';
  static const numberWithoutQuestion = 'number_without_question';
  static const pictureNotRead = 'picture_not_read';
  static const notRead = 'not_read';
}

class StoicEntry {
  const StoicEntry({
    required this.id,
    required this.file,
    required this.row,
    required this.ms,
    required this.text,
    this.tags = const [],
  });

  /// What it is and its uuid in the backup; the same in every later backup.
  final String id;
  final String file;

  /// Place of the row in its table, from 1.
  final int row;

  /// Milliseconds since 1970 (UTC). The backup names no zone.
  final int ms;
  final String text;
  final List<String> tags;
}

class StoicRowReject {
  const StoicRowReject(this.file, this.row, this.reason);
  final String file;
  final int? row;
  final String reason;
}

class StoicParse {
  const StoicParse({
    this.entries = const [],
    this.rejects = const [],
    this.error,
  });
  final List<StoicEntry> entries;
  final List<StoicRowReject> rejects;
  final String? error;
}

const _entriesFile = 'journal-entries.json';
const _answersFile = 'answers.json';
const _tagsFile = 'tags.json';

/// Named so that nothing of the export is dropped without a word; what they
/// hold is used elsewhere (the picture itself is counted, not its row).
const _helpers = {_tagsFile, 'assets.json', 'routines.json'};

/// The end of the year 9999.
const _maxMs = 253402300799999;

final _uuid = RegExp(
  r'^[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}$',
  caseSensitive: false,
);
final _bareNumber = RegExp(r'^[+-]?\d+(?:[.,]\d+)?$');
final _picture = RegExp(
  r'\.(?:jpe?g|png|heic|heif|webp|gif)$',
  caseSensitive: false,
);

class _Answer {
  _Answer(this.uuid, this.row, this.ms, this.routine, this.tags, this.text);
  final String uuid;
  final int row;
  final int ms;
  final String? routine;
  final List<String> tags;

  /// The question and the answer; null when it says nothing.
  final String? text;
}

/// Reads the backup's files (name -> text).
StoicParse parseStoic(Map<String, String> files) {
  final rejects = <StoicRowReject>[];
  final tables = <String, List<Object?>>{};
  for (final name in files.keys.toList()..sort()) {
    final base = name.substring(name.lastIndexOf('/') + 1);
    if (name.startsWith('__MACOSX/') ||
        name.contains('/__MACOSX/') ||
        base.startsWith('.')) {
      continue; // added by the system, no part of the backup
    }
    if (base == _entriesFile || base == _answersFile || base == _tagsFile) {
      final rows = _rows(files[name]!);
      // Not a list, or two tables of one name: another format than the known.
      if (rows == null || tables.containsKey(base)) {
        return const StoicParse(error: StoicError.wrongFormat);
      }
      tables[base] = rows;
    } else if (_picture.hasMatch(base)) {
      rejects.add(StoicRowReject(name, null, StoicReject.pictureNotRead));
    } else if (!_helpers.contains(base)) {
      rejects.add(StoicRowReject(name, null, StoicReject.notRead));
    }
  }
  if (!tables.containsKey(_answersFile) && !tables.containsKey(_entriesFile)) {
    return const StoicParse(error: StoicError.wrongFormat);
  }

  final tagNames = <String, String>{
    for (final t in tables[_tagsFile] ?? const [])
      if (t is Map && t['uuid'] is String)
        if (_string(t['name']) ?? _string(t['title']) case final String n)
          t['uuid'] as String: n,
  };
  List<String> tagsOf(Object? v) => [
    if (v is List)
      for (final t in v)
        if (t is String) tagNames[t] ?? (_uuid.hasMatch(t) ? null : t),
  ].nonNulls.toList();

  final answers = <String, _Answer>{};
  final numbers = <String>{};
  _eachRow(_answersFile, tables[_answersFile], rejects, (row, uuid, ms, r) {
    final answer = _string(r['text']) ?? _runs(r['attributedText']);
    var question = _string(r['question']);
    if (question != null && _uuid.hasMatch(question)) question = null;
    final number =
        answer != null && question == null && _bareNumber.hasMatch(answer);
    if (number) numbers.add(uuid);
    answers[uuid] = _Answer(
      uuid,
      row,
      ms,
      _string(r['routine']),
      tagsOf(r['tags']),
      answer == null || number
          ? null
          : question == null
          ? answer
          : '$question\n$answer',
    );
  });

  final entries = <StoicEntry>[];
  final used = <String>{};
  void emptyAnswer(_Answer a) => rejects.add(
    StoicRowReject(
      _answersFile,
      a.row,
      numbers.contains(a.uuid)
          ? StoicReject.numberWithoutQuestion
          : StoicReject.emptyEntry,
    ),
  );

  _eachRow(_entriesFile, tables[_entriesFile], rejects, (row, uuid, ms, r) {
    final parts = <String>[?_string(r['text'])];
    final tags = {...tagsOf(r['tags'])};
    final named = r['answers'];
    for (final id in named is List ? named : const []) {
      final a = answers[id];
      if (a == null) {
        rejects.add(
          StoicRowReject(_entriesFile, row, StoicReject.missingAnswer),
        );
        continue;
      }
      if (!used.add(a.uuid)) continue;
      tags.addAll(a.tags);
      if (a.text case final String t) {
        parts.add(t);
      } else {
        emptyAnswer(a);
      }
    }
    if (parts.isEmpty) {
      rejects.add(StoicRowReject(_entriesFile, row, StoicReject.emptyEntry));
      return;
    }
    entries.add(
      StoicEntry(
        id: 'entry:$uuid',
        file: _entriesFile,
        row: row,
        ms: ms,
        text: parts.join('\n\n'),
        tags: tags.toList(),
      ),
    );
  });

  // What no entry names: one entry per check-in, or per answer without one.
  final groups = <String, List<_Answer>>{};
  for (final a in answers.values) {
    if (used.contains(a.uuid)) continue;
    if (a.text == null) {
      emptyAnswer(a);
      continue;
    }
    final id = a.routine == null ? 'answer:${a.uuid}' : 'routine:${a.routine}';
    (groups[id] ??= []).add(a);
  }
  for (final MapEntry(key: id, value: group) in groups.entries) {
    group.sort((a, b) {
      final c = a.ms.compareTo(b.ms);
      return c != 0 ? c : a.row.compareTo(b.row);
    });
    entries.add(
      StoicEntry(
        id: id,
        file: _answersFile,
        row: group.first.row,
        ms: group.first.ms,
        text: [for (final a in group) a.text!].join('\n\n'),
        tags: {for (final a in group) ...a.tags}.toList(),
      ),
    );
  }
  if (entries.isEmpty && rejects.isEmpty) {
    return const StoicParse(error: StoicError.empty);
  }
  return StoicParse(entries: entries, rejects: rejects);
}

List<Object?>? _rows(String text) {
  final t = text.startsWith('﻿') ? text.substring(1) : text;
  try {
    final v = jsonDecode(t);
    return v is List ? v : null;
  } on FormatException {
    return null;
  }
}

/// Calls [take] for every row with a new uuid and a real time; counts others.
void _eachRow(
  String file,
  List<Object?>? rows,
  List<StoicRowReject> rejects,
  void Function(int row, String uuid, int ms, Map<Object?, Object?> r) take,
) {
  final seen = <String>{};
  for (final (i, r) in (rows ?? const []).indexed) {
    void reject(String why) => rejects.add(StoicRowReject(file, i + 1, why));
    if (r is! Map) {
      reject(StoicReject.badRow);
      continue;
    }
    final uuid = _string(r['uuid']);
    final time = r['timestamp'];
    if (uuid == null) {
      reject(StoicReject.badRow);
    } else if (time is! num || !time.isFinite || time < 0 || time > _maxMs) {
      reject(StoicReject.badDate);
    } else if (!seen.add(uuid)) {
      reject(StoicReject.repeated);
    } else {
      take(i + 1, uuid, time.toInt(), r);
    }
  }
}

/// The text of a formatted answer without its formatting.
String? _runs(Object? v) {
  final runs = v is Map ? v['runs'] : null;
  if (runs is! List) return null;
  return _string(
    [
      for (final r in runs)
        if (r is Map && r['text'] is String) r['text'] as String,
    ].join(),
  );
}

/// Trimmed, line ends as `\n`; null for no or empty text.
String? _string(Object? v) {
  if (v is! String) return null;
  final t = v.replaceAll('\r\n', '\n').replaceAll('\r', '\n').trim();
  return t.isEmpty ? null : t;
}
