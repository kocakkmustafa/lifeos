/// L2-159 — the Streaks habit app's CSV export as a source of the strip
/// (`requests/L2-151.md` sections 3, 5 and 10).
///
/// An unmarked day is no success: only a mark the person set is a record
/// ([parseStreaks]); a row the app filled in itself is counted `not_marked`,
/// a day without a row gives nothing. Every mark is a record with its keyed
/// id ([fileRowIds], owner key of the secure store), so a file read again is
/// known and two equal marks of one day stay two. No kind writes a habit
/// mark yet: every record is counted `no_target_yet`, never written. Read
/// only; a broken, wrong or empty file changes nothing and says why.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:lifeos/application/sources/bank_statement_adapter.dart'
    show BankStatementPorts;
import 'package:lifeos/application/sources/file_adapters.dart'
    show FileReadError, FileRowReject, kFileHabitCheck;
import 'package:lifeos/domain/compute/import_parsers/streaks_parser.dart';
import 'package:lifeos/domain/sources/source_adapter.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_types.dart';

const kStreaksSourceId = 'file:streaks';

class StreaksAdapter implements SourceAdapter {
  const StreaksAdapter({this.release = KindRelease.off, this.keys});

  @override
  final KindRelease release;

  /// Tests give their own; else the owner keys bound for the statements.
  final SourceRowKeys? keys;

  @override
  SourceId get sourceId => kStreaksSourceId;

  @override
  Set<String> get types => const {kFileHabitCheck};

  @override
  Future<Map<String, TypeAccess>> access(Set<String> asked) async => {
    for (final t in asked)
      t: types.contains(t) ? TypeAccess.granted : TypeAccess.unavailable,
  };

  @override
  Future<Map<String, TypeAccess>> askAccess(Set<String> asked) => access(asked);

  @override
  Future<SourceRead> read(SourceReadRequest r, SourceCancel cancel) async {
    final readAt = DateTime.now();
    SourceRead failed(String code) => SourceRead(
      sourceId: sourceId,
      readAt: readAt,
      records: const [],
      error: code,
    );
    SourceRead cancelled() => SourceRead(
      sourceId: sourceId,
      readAt: readAt,
      records: const [],
      cancelled: true,
    );
    final file = r.file;
    if (file == null) return failed(FileReadError.noFile);
    final text = _text(file.bytes);
    if (text == null) return failed(FileReadError.notText);
    final parse = parseStreaks(text);
    if (parse.error != null) return failed(parse.error!);
    if (cancel.cancelled) return cancelled();
    final keyPort = keys ?? BankStatementPorts.keys;
    if (keyPort == null) return failed(FileReadError.keyUnavailable);
    final key = await keyPort.keyFor(r.ownerRef);
    if (cancel.cancelled) return cancelled();

    final ids = fileRowIds([
      for (final e in parse.entries)
        // The task's id names the task when the file has one, so a task
        // renamed in the app keeps its marks known.
        [
          e.taskId.isEmpty ? 'title' : 'task',
          e.taskId.isEmpty ? e.task : e.taskId,
          e.day,
          e.mark,
          e.quantity,
          e.timestamp,
        ],
    ], key: key);
    final from = _dayOf(r.from);
    final to = _dayOf(r.to);
    final records = <SourceRecord>[];
    // A row of a day outside the period is counted as such, whatever else
    // it is.
    bool outside(String day) =>
        day.compareTo(from) < 0 || day.compareTo(to) > 0;
    final rejects = [
      for (final x in parse.rejects)
        x.day != null && outside(x.day!)
            ? SourceReject(x.line, FileRowReject.outsidePeriod)
            : SourceReject(x.line, x.reason, detail: x.detail),
    ];
    for (var i = 0; i < parse.entries.length; i++) {
      final e = parse.entries[i];
      if (outside(e.day)) {
        rejects.add(SourceReject(e.line, FileRowReject.outsidePeriod));
        continue;
      }
      records.add(
        SourceRecord(
          ref: SourceRecordRef(
            sourceId: sourceId,
            externalId: ids[i],
            readAt: readAt,
            line: e.line,
          ),
          type: kFileHabitCheck,
          day: e.day,
          value: e.mark,
          text: e.task,
          fields: {
            ...e.other,
            'habit': e.task,
            if (e.taskId.isNotEmpty) 'task_id': e.taskId,
            if (e.quantity != null) 'quantity': e.quantity,
            if (e.timestamp.isNotEmpty) 'entry_timestamp': e.timestamp,
          },
        ),
      );
    }
    return SourceRead(
      sourceId: sourceId,
      readAt: readAt,
      records: records,
      access: {
        for (final t in r.types)
          t: types.contains(t) ? TypeAccess.granted : TypeAccess.unavailable,
      },
      rejects: rejects,
    );
  }

  /// No kind writes a habit mark yet (the routine or tracker kind).
  @override
  Proposal? toProposal(SourceRecord rec, List<StoryKind> kinds) => null;

  @override
  String rejectReason(SourceRecord rec) => FileRowReject.noTarget;
}

/// The text of a file that must be text; null for bytes that are not.
String? _text(Uint8List bytes) {
  if (bytes.length >= 4 && bytes[0] == 0x25 && bytes[1] == 0x50) {
    return null; // %PDF
  }
  if (bytes.length >= 2 && bytes[0] == 0x50 && bytes[1] == 0x4B) {
    return null; // a ZIP
  }
  try {
    final t = utf8.decode(bytes);
    return t.contains('\u0000') ? null : t;
  } on FormatException {
    return null;
  }
}

String _dayOf(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${two(d.month)}-${two(d.day)}';
}
