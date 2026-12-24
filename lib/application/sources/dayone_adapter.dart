/// L2-157 — the Day One journal's JSON export as a source of the strip
/// (`requests/L2-151.md` sections 3, 5 and 10): the ZIP of the export, or
/// one journal's JSON file ([parseDayOne]).
///
/// Every entry is a record of the day at its own place ([dateAtPlace]), its
/// moment as `start` and its wall time there as the field `time`. Its keyed
/// id ([fileRowIds], owner key of the secure store) is made of its moment
/// and text only, so the same entry read again is known whatever zone data
/// the phone has, and two equal entries stay two. The zone data is read
/// only while a read runs and only for the zones the file names
/// ([DayOnePorts.zones]). Attachments are counted, never read. An entry
/// with words is offered as one journal entry of its day (L2-156); one
/// without words is counted `no_target_yet`, never written. Read only; a broken, wrong or empty file changes nothing
/// and says why.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:lifeos/application/sources/bank_statement_adapter.dart'
    show BankStatementPorts;
import 'package:lifeos/application/story/kinds/journal_entry_kind.dart';
import 'package:lifeos/application/sources/file_adapters.dart'
    show FileReadError, FileRowReject;
import 'package:lifeos/domain/compute/import_parsers/dayone_parser.dart';
import 'package:lifeos/domain/sources/source_adapter.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/import/domain/import_file_guard.dart';

const kDayOneSourceId = 'file:dayone';

/// A journal entry of Day One (the same type as other journal files).
const kDayOneJournalEntry = 'journal_entry';

/// Files of an export that are no journal (photos and the like) taken by
/// name at most; a larger archive is too large.
const kDayOneMaxOtherFiles = 10000;

/// The zone data could not be read: nothing of the file is taken.
const kDayOneZoneDataUnreadable = 'zone_data_unreadable';

/// Bound where the strip opens (`bindDayOnePorts`); until then a read
/// answers [kDayOneZoneDataUnreadable].
abstract final class DayOnePorts {
  static ZoneOffsets? zones;
}

class DayOneAdapter implements SourceAdapter {
  const DayOneAdapter({this.release = KindRelease.off, this.keys, this.zones});

  @override
  final KindRelease release;

  /// Tests give their own; else the owner keys bound for the statements.
  final SourceRowKeys? keys;

  /// Tests give their own; else [DayOnePorts.zones].
  final ZoneOffsets? zones;

  @override
  SourceId get sourceId => kDayOneSourceId;

  @override
  Set<String> get types => const {kDayOneJournalEntry};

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
    final opened = _unpack(file.bytes);
    if (opened.error != null) return failed(opened.error!);
    final parse = parseDayOne(opened.json, others: opened.others);
    if (parse.error != null) return failed(parse.error!);
    if (cancel.cancelled) return cancelled();

    final zonePort = zones ?? DayOnePorts.zones;
    final ZoneTable table;
    final names = parse.zoneNames;
    if (names.isEmpty) {
      table = const _NoZones();
    } else {
      if (zonePort == null) return failed(kDayOneZoneDataUnreadable);
      try {
        table = await zonePort.load(names);
      } on ZoneDataUnreadable {
        return failed(kDayOneZoneDataUnreadable);
      }
    }
    if (cancel.cancelled) return cancelled();
    final keyPort = keys ?? BankStatementPorts.keys;
    if (keyPort == null) return failed(FileReadError.keyUnavailable);
    final key = await keyPort.keyFor(r.ownerRef);
    if (cancel.cancelled) return cancelled();

    final ids = fileRowIds([
      for (final e in parse.entries) [e.utc.toIso8601String(), e.text],
    ], key: key);
    final from = _dayOf(r.from);
    final to = _dayOf(r.to);
    final records = <SourceRecord>[];
    final rejects = [
      for (final x in parse.rejects)
        SourceReject(
          x.index,
          x.reason,
          detail: x.detail ?? (x.file.isEmpty ? null : x.file),
        ),
    ];
    for (var i = 0; i < parse.entries.length; i++) {
      final e = parse.entries[i];
      final dated = dateAtPlace(e, table);
      if (dated == null) {
        rejects.add(
          SourceReject(e.index, DayOneReject.unknownZone, detail: e.zone),
        );
        continue;
      }
      if (dated.day.compareTo(from) < 0 || dated.day.compareTo(to) > 0) {
        rejects.add(
          SourceReject(
            e.index,
            FileRowReject.outsidePeriod,
            detail: e.file.isEmpty ? null : e.file,
          ),
        );
        continue;
      }
      String two(int n) => n.toString().padLeft(2, '0');
      records.add(
        SourceRecord(
          ref: SourceRecordRef(
            sourceId: sourceId,
            externalId: ids[i],
            readAt: readAt,
            line: e.index,
          ),
          type: kDayOneJournalEntry,
          day: dated.day,
          start: e.utc,
          value: null,
          text: e.text,
          fields: {
            if (!e.allDay)
              'time': '${two(dated.local.hour)}:${two(dated.local.minute)}',
            if (e.zone.isNotEmpty) 'zone': e.zone,
            if (e.tags.isNotEmpty) 'tags': List<String>.unmodifiable(e.tags),
            for (final a in e.attachments.entries)
              'attached_${a.key}': '${a.value}',
            if (e.file.isNotEmpty) 'file': e.file,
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

  /// An entry with words is one journal entry of its day (L2-156).
  @override
  Proposal? toProposal(SourceRecord rec, List<StoryKind> kinds) {
    final text = rec.text ?? '';
    if (rec.type != kDayOneJournalEntry ||
        text.trim().isEmpty ||
        !kinds.any((k) => k.id == JournalEntryKind.kindId)) {
      return null;
    }
    final time = rec.fields['time'];
    final tags = rec.fields['tags'];
    return JournalEntryProposal(
      ref: rec.ref,
      day: rec.day,
      text: text,
      time: time is String ? time : null,
      tags: tags is List ? [for (final t in tags) '$t'] : const [],
    );
  }

  @override
  String rejectReason(SourceRecord rec) => FileRowReject.noTarget;
}

class _NoZones implements ZoneTable {
  const _NoZones();
  @override
  Duration? offsetAt(String zone, DateTime utc) => null;
}

typedef _Opened = ({
  Map<String, Object?> json,
  List<String> others,
  String? error,
});

/// The JSON files of the export (decoded) and the names of its other files.
/// Only the JSON files are unpacked; photos and other attachments are
/// listed by name and never read.
_Opened _unpack(Uint8List b) {
  _Opened err(String e) => (json: const {}, others: const [], error: e);
  try {
    ImportFileGuard.checkFileSize(b.lengthInBytes);
  } on ImportFileRejected {
    return err(FileReadError.tooLarge);
  }
  if (b.length >= 2 && b[0] == 0x50 && b[1] == 0x4B) {
    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(b);
    } on Object {
      return err(FileReadError.unreadable);
    }
    final json = <String, Object?>{};
    final others = <String>[];
    var total = 0;
    for (final f in archive.where((f) => f.isFile)) {
      if (!f.name.toLowerCase().endsWith('.json') ||
          f.name.startsWith('__MACOSX/') ||
          f.name.substring(f.name.lastIndexOf('/') + 1).startsWith('.')) {
        // Listed by name only, never unpacked; their number is bounded too.
        if (others.length >= kDayOneMaxOtherFiles) {
          return err(FileReadError.tooLarge);
        }
        others.add(f.name);
        continue;
      }
      if (json.length >= ImportFileGuard.maxArchiveEntries) {
        return err(FileReadError.tooLarge);
      }
      // Declared and real sizes both count: a size written too small is
      // caught when the file is unpacked.
      if (total + f.size > ImportFileGuard.maxTotalUncompressedBytes) {
        return err(FileReadError.tooLarge);
      }
      final List<int> data;
      try {
        data = f.content;
      } on Object {
        return err(FileReadError.unreadable);
      }
      total += data.length > f.size ? data.length : f.size;
      if (total > ImportFileGuard.maxTotalUncompressedBytes) {
        return err(FileReadError.tooLarge);
      }
      json[f.name] = _decode(data);
    }
    if (json.isEmpty && others.isEmpty) return err(FileReadError.unreadable);
    return (json: json, others: others, error: null);
  }
  final v = _decode(b);
  if (v is _NotJson) {
    return err(v.text ? FileReadError.wrongFormat : FileReadError.notText);
  }
  return (json: {'': v}, others: const [], error: null);
}

/// A file that is no JSON; [text] when it was text at least.
class _NotJson {
  const _NotJson(this.text);
  final bool text;
}

Object? _decode(List<int> bytes) {
  final String t;
  try {
    t = utf8.decode(bytes);
  } on FormatException {
    return const _NotJson(false);
  }
  if (t.contains('\u0000')) return const _NotJson(false);
  try {
    return jsonDecode(t.startsWith('﻿') ? t.substring(1) : t);
  } on FormatException {
    return const _NotJson(true);
  }
}

String _dayOf(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${two(d.month)}-${two(d.day)}';
}
