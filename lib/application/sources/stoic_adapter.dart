/// L2-158 — the backup of the "stoic." journal as a source of the strip
/// (`requests/L2-151.md` sections 3, 5 and 10): a ZIP of JSON tables
/// ([parseStoic], which also says where the format is known from).
///
/// Every entry is a record with a keyed id ([fileRowIds]) made of its uuid in
/// the backup, so a newer backup gives the same entry the same id. The backup
/// names no time zone: an entry counts for the day it was on this phone's
/// clock. No kind writes a journal entry yet: every record is counted
/// `no_target_yet`, never written. Read only; a broken, wrong or empty file
/// changes nothing and says why.
library;

import 'package:lifeos/application/sources/bank_statement_adapter.dart'
    show BankStatementPorts;
import 'package:lifeos/application/sources/file_adapters.dart'
    show FileReadError, FileRowReject;
import 'package:lifeos/application/sources/mindsera_adapter.dart'
    show kFileJournalEntry;
import 'package:lifeos/domain/compute/import_parsers/stoic_parser.dart';
import 'package:lifeos/domain/sources/source_adapter.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/import/domain/import_file_guard.dart';

const kStoicSourceId = 'file:stoic';

class StoicAdapter implements SourceAdapter {
  const StoicAdapter({
    this.release = KindRelease.off,
    this.keys,
    this.clock = _phoneClock,
  });

  @override
  final KindRelease release;

  /// Tests give their own; else the owner keys bound for the statements.
  final SourceRowKeys? keys;

  /// A moment (UTC milliseconds) as this phone's clock shows it.
  final DateTime Function(int ms) clock;

  @override
  SourceId get sourceId => kStoicSourceId;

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
    SourceRead nothing({String? error}) => SourceRead(
      sourceId: sourceId,
      readAt: readAt,
      records: const [],
      error: error,
      cancelled: error == null,
    );
    final file = r.file;
    if (file == null) return nothing(error: FileReadError.noFile);
    final Map<String, String> files;
    try {
      files = ImportFileGuard.readArchiveTextEntries(file.bytes);
    } on ImportFileRejected catch (e) {
      return nothing(
        error: e.reason == ImportRejectReason.malformedArchive
            ? FileReadError.unreadable
            : FileReadError.tooLarge,
      );
    }
    final parse = parseStoic(files);
    if (parse.error != null) return nothing(error: parse.error);
    if (cancel.cancelled) return nothing();
    final keyPort = keys ?? BankStatementPorts.keys;
    if (keyPort == null) return nothing(error: FileReadError.keyUnavailable);
    final key = await keyPort.keyFor(r.ownerRef);
    if (cancel.cancelled) return nothing();

    final ids = fileRowIds([
      for (final e in parse.entries) [e.id],
    ], key: key);
    final from = _dayOf(r.from);
    final to = _dayOf(r.to);
    final records = <SourceRecord>[];
    final rejects = [
      for (final x in parse.rejects)
        SourceReject(x.row, x.reason, detail: x.file),
    ];
    for (final (i, e) in parse.entries.indexed) {
      final at = clock(e.ms);
      final day = _dayOf(at);
      if (day.compareTo(from) < 0 || day.compareTo(to) > 0) {
        rejects.add(
          SourceReject(e.row, FileRowReject.outsidePeriod, detail: e.file),
        );
        continue;
      }
      records.add(
        SourceRecord(
          ref: SourceRecordRef(
            sourceId: sourceId,
            externalId: ids[i],
            readAt: readAt,
            line: e.row,
          ),
          type: kFileJournalEntry,
          day: day,
          start: at,
          text: e.text,
          fields: {'file': e.file, if (e.tags.isNotEmpty) 'tags': e.tags},
        ),
      );
    }
    return SourceRead(
      sourceId: sourceId,
      readAt: readAt,
      records: records,
      access: await access(r.types),
      rejects: rejects,
    );
  }

  /// No kind writes a journal entry yet.
  @override
  Proposal? toProposal(SourceRecord rec, List<StoryKind> kinds) => null;

  @override
  String rejectReason(SourceRecord rec) => FileRowReject.noTarget;
}

DateTime _phoneClock(int ms) => DateTime.fromMillisecondsSinceEpoch(ms);

String _dayOf(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year.toString().padLeft(4, '0')}-${two(d.month)}-${two(d.day)}';
}
