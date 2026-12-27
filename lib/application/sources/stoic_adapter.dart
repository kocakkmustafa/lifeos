/// L2-158 — the backup of the "stoic." journal as a source of the strip
/// (`requests/L2-151.md` sections 3, 5 and 10): a ZIP of JSON tables
/// ([parseStoic], which also says where the format is known from).
///
/// Every entry is a record with a keyed id ([fileRowIds]) made of its uuid in
/// the backup, so a newer backup gives the same entry the same id. The backup
/// names no time zone: an entry counts for the day it was on this phone's
/// clock, a check-in that goes on over midnight for the day it began. The
/// reader was tried on no real backup, so it offers no journal entry yet:
/// every record is counted `no_target_yet`, never written. Read only; a
/// broken, wrong or empty file changes nothing and says why.
///
/// To switch it on, `recogniseSourceFile` has to tell this backup from a Day
/// One export first: today it takes every ZIP with a JSON file for one.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:lifeos/application/sources/bank_statement_adapter.dart'
    show BankStatementPorts;
import 'package:lifeos/application/sources/dayone_adapter.dart'
    show kDayOneMaxOtherFiles;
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
    final opened = _unpack(file.bytes);
    if (opened.error != null) return nothing(error: opened.error);
    final parse = parseStoic(
      opened.json,
      others: opened.others,
      dayOf: (ms) => _dayOf(clock(ms)),
    );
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

  /// Nothing is offered before a real backup was read once.
  @override
  Proposal? toProposal(SourceRecord rec, List<StoryKind> kinds) => null;

  @override
  String rejectReason(SourceRecord rec) => FileRowReject.noTarget;
}

/// The JSON files of the backup and the names of its other files, which are
/// never unpacked: a journal may hold thousands of pictures.
({Map<String, String> json, List<String> others, String? error}) _unpack(
  Uint8List bytes,
) {
  ({Map<String, String> json, List<String> others, String? error}) failed(
    String e,
  ) => (json: const {}, others: const [], error: e);
  if (bytes.lengthInBytes > ImportFileGuard.maxFileBytes) {
    return failed(FileReadError.tooLarge);
  }
  final decoder = ZipDecoder();
  final Archive archive;
  try {
    archive = decoder.decodeBytes(bytes);
  } on Object {
    return failed(FileReadError.unreadable);
  }
  // Of two files with one name the archive keeps one without a word.
  final names = [for (final h in decoder.directory.fileHeaders) h.filename];
  if (names.toSet().length != names.length) {
    return failed(FileReadError.wrongFormat);
  }
  final json = <String, String>{};
  final others = <String>[];
  var total = 0;
  for (final f in archive.where((f) => f.isFile)) {
    final base = f.name.substring(f.name.lastIndexOf('/') + 1);
    if (!base.toLowerCase().endsWith('.json') || base.startsWith('.')) {
      if (others.length >= kDayOneMaxOtherFiles) {
        return failed(FileReadError.tooLarge);
      }
      others.add(f.name);
      continue;
    }
    // The size the archive names and the real one both count.
    if (json.length >= ImportFileGuard.maxArchiveEntries ||
        total + f.size > ImportFileGuard.maxTotalUncompressedBytes) {
      return failed(FileReadError.tooLarge);
    }
    final List<int> data;
    try {
      data = f.content;
    } on Object {
      return failed(FileReadError.unreadable);
    }
    total += data.length > f.size ? data.length : f.size;
    if (total > ImportFileGuard.maxTotalUncompressedBytes) {
      return failed(FileReadError.tooLarge);
    }
    json[f.name] = utf8.decode(data, allowMalformed: true);
  }
  if (json.isEmpty && others.isEmpty) return failed(FileReadError.unreadable);
  return (json: json, others: others, error: null);
}

DateTime _phoneClock(int ms) => DateTime.fromMillisecondsSinceEpoch(ms);

String _dayOf(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year.toString().padLeft(4, '0')}-${two(d.month)}-${two(d.day)}';
}
