/// L2-158 — the Mindsera journal's Markdown export as a source of the strip
/// (`requests/L2-151.md` sections 3, 5 and 10): one Markdown file with all
/// entries, or the ZIP with a folder per entry ([parseMindsera]).
///
/// Every dated entry is a record with its keyed id ([fileRowIds], owner key
/// of the secure store) made of its day and text only, so the same entry is
/// known whichever export form it came in, and two equal entries of one day
/// stay two. No kind writes a journal entry yet (L2-041): every record is
/// counted `no_target_yet`, never written. Read only; a broken, wrong or
/// empty file changes nothing and says why.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:lifeos/application/sources/bank_statement_adapter.dart'
    show BankStatementPorts;
import 'package:lifeos/application/sources/file_adapters.dart'
    show FileReadError, FileRowReject;
import 'package:lifeos/domain/compute/import_parsers/mindsera_parser.dart';
import 'package:lifeos/domain/sources/source_adapter.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/import/domain/import_file_guard.dart';

const kMindseraSourceId = 'file:mindsera';

/// A journal entry of a file.
const kFileJournalEntry = 'journal_entry';

class MindseraAdapter implements SourceAdapter {
  const MindseraAdapter({this.release = KindRelease.off, this.keys});

  @override
  final KindRelease release;

  /// Tests give their own; else the owner keys bound for the statements.
  final SourceRowKeys? keys;

  @override
  SourceId get sourceId => kMindseraSourceId;

  @override
  Set<String> get types => const {kFileJournalEntry};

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
    final b = file.bytes;
    final Map<String, String> files;
    if (b.length >= 2 && b[0] == 0x50 && b[1] == 0x4B) {
      try {
        files = ImportFileGuard.readArchiveTextEntries(b);
      } on ImportFileRejected catch (e) {
        return failed(
          e.reason == ImportRejectReason.malformedArchive
              ? FileReadError.unreadable
              : FileReadError.tooLarge,
        );
      }
    } else {
      final t = _text(b);
      if (t == null) return failed(FileReadError.notText);
      // A single file is read as Markdown whatever its name ends with.
      files = {'entries.md': t};
    }
    final parse = parseMindsera(files);
    if (parse.error != null) return failed(parse.error!);
    if (cancel.cancelled) return cancelled();
    final keyPort = keys ?? BankStatementPorts.keys;
    if (keyPort == null) return failed(FileReadError.keyUnavailable);
    final key = await keyPort.keyFor(r.ownerRef);
    if (cancel.cancelled) return cancelled();

    final ids = fileRowIds([
      for (final e in parse.entries) [e.day, e.text],
    ], key: key);
    final from = _dayOf(r.from);
    final to = _dayOf(r.to);
    final records = <SourceRecord>[];
    final rejects = [
      for (final x in parse.rejects)
        SourceReject(
          x.line,
          x.reason,
          detail: x.detail ?? (x.file.isEmpty ? null : x.file),
        ),
    ];
    for (var i = 0; i < parse.entries.length; i++) {
      final e = parse.entries[i];
      if (e.day.compareTo(from) < 0 || e.day.compareTo(to) > 0) {
        rejects.add(
          SourceReject(
            e.line,
            FileRowReject.outsidePeriod,
            detail: e.file.isEmpty ? null : e.file,
          ),
        );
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
          type: kFileJournalEntry,
          day: e.day,
          value: null,
          text: e.text,
          fields: {if (e.file.isNotEmpty) 'file': e.file},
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

  /// No kind writes a journal entry yet (L2-041).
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
