/// L2-158 — the backup of the "stoic." journal, read as journal entries.
///
/// The maker publishes no description of the file. What is known comes from
/// readers other people published, not from a real backup: a ZIP with JSON
/// tables, each a list of rows with a `uuid`; times are milliseconds since
/// 1970 without a zone. `journal-entries.json` holds the free entries and
/// names their answers by uuid; `answers.json` holds every answer with its
/// question; an answer no entry names belongs to a check-in (`routine`).
/// So a file that looks different is refused as a whole, never guessed at, and
/// a time that may be of another unit ([_minMs]) is no time.
///
/// Every entry, answer or file that is not taken is counted with its reason,
/// and so is a text of which a part could not be read. Not kept and not
/// counted: formatting, the ids of questions and tags the backup does not
/// explain, and the rows of the tables in [_helpers].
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

/// Tables that hold no words of a journal: tag names (used), the list of
/// pictures (each picture file is counted itself) and check-in plans.
const _helpers = {_tagsFile, 'assets.json', 'routines.json'};

/// A check-in repeats every day under one `routine`. Answers of one routine
/// further apart than this belong to different check-ins.
const _checkInGapMs = 12 * 60 * 60 * 1000;

/// So do answers of two days, unless the check-in goes on over midnight: no
/// longer pause than this, and all of it within [_checkInGapMs].
const _overMidnightGapMs = 60 * 60 * 1000;

/// Every smaller number may be a time in seconds (up to the year 9999). Read
/// as milliseconds these are the years 1970 to 1978, which no backup of this
/// app is about; what is written there is refused, not dated.
const _minMs = 253402300800;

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
  _Answer({
    required this.uuid,
    required this.row,
    required this.ms,
    required this.routine,
    required this.tags,
    required this.text,
    required this.reason,
  });
  final String uuid;
  final int row;

  /// Null for a time that is none; an entry that names the answer has its own.
  final int? ms;
  final String? routine;
  final List<String> tags;

  /// The question and the answer; null when it says nothing.
  final String? text;

  /// Why [text] is null; null too when that is counted already.
  final String? reason;
}

/// Reads the backup's JSON files (name -> text); [others] names its other
/// files, which are not read; [dayOf] is the person's day of a time.
StoicParse parseStoic(
  Map<String, String> files, {
  required String Function(int ms) dayOf,
  List<String> others = const [],
}) {
  final rejects = <StoicRowReject>[];
  final tables = <String, List<Object?>>{};
  for (final name in [...files.keys, ...others]..sort()) {
    final base = name.substring(name.lastIndexOf('/') + 1);
    if (name.startsWith('__MACOSX/') ||
        name.contains('/__MACOSX/') ||
        base.startsWith('.')) {
      continue; // added by the system, no part of the backup
    }
    if (base == _entriesFile || base == _answersFile || base == _tagsFile) {
      final rows = _rows(files[name] ?? '');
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
      if (t is Map)
        if (_id(t['uuid']) case final String id)
          if (_string(t['name']) ?? _string(t['title']) case final String n)
            id: n,
  };
  List<String> tagsOf(Object? v) => [
    if (v is List)
      for (final t in v)
        if (_string(t) case final String n)
          tagNames[_id(n)] ?? (_uuid.hasMatch(n) ? null : n),
  ].nonNulls.toList();

  final answers = <String, _Answer>{};
  _eachRow(_answersFile, tables[_answersFile], rejects, (row, uuid, ms, r) {
    final (:text, :lost) = _words(r);
    if (lost) {
      rejects.add(StoicRowReject(_answersFile, row, StoicReject.notRead));
    }
    var question = _string(r['question']);
    if (question != null && _uuid.hasMatch(question)) question = null;
    final number =
        text != null && question == null && _bareNumber.hasMatch(text);
    answers[uuid] = _Answer(
      uuid: uuid,
      row: row,
      ms: ms,
      routine: _id(r['routine']),
      tags: tagsOf(r['tags']),
      text: text == null || number
          ? null
          : question == null
          ? text
          : '$question\n$text',
      reason: number
          ? StoicReject.numberWithoutQuestion
          : lost
          ? null
          : StoicReject.emptyEntry,
    );
  });

  final entries = <StoicEntry>[];
  final used = <String>{};
  void wordless(_Answer a) {
    if (a.reason case final String why) {
      rejects.add(StoicRowReject(_answersFile, a.row, why));
    }
  }

  _eachRow(_entriesFile, tables[_entriesFile], rejects, (row, uuid, ms, r) {
    if (ms == null) {
      // Its answers stay: each has a time of its own.
      rejects.add(StoicRowReject(_entriesFile, row, StoicReject.badDate));
      return;
    }
    var counted = false;
    void reject(String why) {
      counted = true;
      rejects.add(StoicRowReject(_entriesFile, row, why));
    }

    final (:text, :lost) = _words(r);
    if (lost) reject(StoicReject.notRead);
    final parts = <String>[?text];
    final tags = {...tagsOf(r['tags'])};
    final named = r['answers'];
    if (named != null && named is! List) reject(StoicReject.notRead);
    for (final id in named is List ? named : const []) {
      final a = answers[_id(id)];
      if (a == null) {
        reject(StoicReject.missingAnswer);
      } else if (!used.add(a.uuid)) {
        reject(StoicReject.repeated); // kept where it was named first
      } else {
        tags.addAll(a.tags);
        if (a.text case final String t) {
          parts.add(t);
        } else {
          wordless(a);
        }
      }
    }
    if (parts.isEmpty) {
      if (!counted) reject(StoicReject.emptyEntry);
      return;
    }
    entries.add(
      StoicEntry(
        id: 'entry:$uuid',
        file: _entriesFile,
        row: row,
        ms: ms,
        text: parts.join('\n\n'),
        tags: List.unmodifiable(tags),
      ),
    );
  });

  // What no entry names: one entry per check-in, or per answer without one.
  final byRoutine = <String, List<(int, _Answer)>>{};
  for (final a in answers.values) {
    if (used.contains(a.uuid)) continue;
    if (a.text == null) {
      wordless(a);
    } else if (a.ms case final int ms) {
      (byRoutine[a.routine ?? 'answer ${a.uuid}'] ??= []).add((ms, a));
    } else {
      rejects.add(StoicRowReject(_answersFile, a.row, StoicReject.badDate));
    }
  }
  for (final all in byRoutine.values) {
    all.sort((a, b) {
      final c = a.$1.compareTo(b.$1);
      return c != 0 ? c : a.$2.row.compareTo(b.$2.row);
    });
    var start = 0;
    for (var i = 1; i <= all.length; i++) {
      if (i < all.length) {
        final first = all[start].$1;
        final ms = all[i].$1;
        final pause = ms - all[i - 1].$1;
        if (dayOf(ms) == dayOf(first)
            ? pause <= _checkInGapMs
            : pause <= _overMidnightGapMs && ms - first <= _checkInGapMs) {
          continue;
        }
      }
      final group = [for (final (_, a) in all.sublist(start, i)) a];
      final first = group.first;
      entries.add(
        StoicEntry(
          id: 'answer:${first.uuid}',
          file: _answersFile,
          row: first.row,
          ms: all[start].$1,
          text: [for (final a in group) a.text!].join('\n\n'),
          tags: List.unmodifiable({for (final a in group) ...a.tags}),
        ),
      );
      start = i;
    }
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

/// Calls [take] for every row with a new uuid, with its time or null when that
/// is none; counts the others.
void _eachRow(
  String file,
  List<Object?>? rows,
  List<StoicRowReject> rejects,
  void Function(int row, String uuid, int? ms, Map<Object?, Object?> r) take,
) {
  final seen = <String>{};
  for (final (i, r) in (rows ?? const []).indexed) {
    final uuid = r is Map ? _id(r['uuid']) : null;
    if (r is! Map || uuid == null) {
      rejects.add(StoicRowReject(file, i + 1, StoicReject.badRow));
    } else if (!seen.add(uuid)) {
      rejects.add(StoicRowReject(file, i + 1, StoicReject.repeated));
    } else {
      final t = r['timestamp'];
      final real = t is num && t.isFinite && t >= _minMs && t <= _maxMs;
      take(i + 1, uuid, real ? t.toInt() : null, r);
    }
  }
}

/// The words of a row without their formatting. [lost]: something else stood
/// there too (another text beside it, or a part that is no text).
({String? text, bool lost}) _words(Map<Object?, Object?> r) {
  final plain = r['text'];
  final formatted = r['attributedText'];
  final runs = formatted is Map ? formatted['runs'] : null;
  var lost =
      (plain != null && plain is! String) ||
      (formatted != null && runs is! List);
  final joined = StringBuffer();
  for (final run in runs is List ? runs : const []) {
    if (run is Map && run['text'] is String) {
      joined.write(run['text']);
    } else {
      lost = true;
    }
  }
  final a = _string(plain);
  final b = _string(joined.toString());
  if (a != null && b != null && a != b) lost = true;
  return (text: a ?? b, lost: lost);
}

/// A uuid as it is compared: the backup may write one in both cases.
String? _id(Object? v) => _string(v)?.toLowerCase();

/// Trimmed, line ends as `\n`; null for no or empty text.
String? _string(Object? v) {
  if (v is! String) return null;
  final t = v.replaceAll('\r\n', '\n').replaceAll('\r', '\n').trim();
  return t.isEmpty ? null : t;
}
