/// L2-157 — the JSON export of the Day One journal, read as journal entries.
///
/// The export is a ZIP with one JSON file per journal (and folders of the
/// attached photos, videos, audio and PDF files), or one such JSON file.
/// A journal file is an object with an `entries` list; an entry has its
/// moment as `creationDate` (an ISO 8601 time, written in UTC) and the
/// place's zone as `timeZone` (an IANA name such as `Europe/Istanbul`),
/// its Markdown `text`, its `tags` and the lists of its attachments
/// (`photos`, `videos`, `audios`, `pdfAttachments`).
///
/// The day of an entry is the day at its own place, never the phone's: the
/// zone's offset at that moment ([ZoneTable]), else an offset the entry
/// writes itself (`GMT+03:00` as its zone, or `+03:00` in its time). A zone
/// that is neither known nor an offset is counted `unknown_zone`; the day is
/// never guessed.
///
/// Nothing is lost in silence: an entry without a readable time is counted
/// `bad_date`, one without text `empty_entry`, every attachment
/// `attachment_not_read`, an entry that is no object `not_an_entry`, a JSON
/// file that is no journal `not_a_journal`, any other file of the export
/// that is no attachment `not_read`.
library;

/// Whole-file errors: nothing of the file is taken.
abstract final class DayOneError {
  static const empty = 'empty_file';
  static const wrongFormat = 'wrong_format';
}

abstract final class DayOneReject {
  static const badDate = 'bad_date';
  static const unknownZone = 'unknown_zone';
  static const emptyEntry = 'empty_entry';
  static const attachmentNotRead = 'attachment_not_read';
  static const notAnEntry = 'not_an_entry';
  static const notAJournal = 'not_a_journal';
  static const notRead = 'not_read';
}

/// The lists of an entry that hold attachments, and the word counted for
/// each.
const kDayOneAttachmentLists = {
  'photos': 'photo',
  'videos': 'video',
  'audios': 'audio',
  'pdfAttachments': 'pdf',
};

/// The offsets of the zones an import names. Loaded for one import only.
abstract interface class ZoneTable {
  /// The offset from UTC of [zone] at [utc]; null when the zone is unknown.
  Duration? offsetAt(String zone, DateTime utc);
}

/// Loads the offsets of exactly the zones named; read only while an import
/// runs. Throws [ZoneDataUnreadable] when the zone data cannot be read.
abstract interface class ZoneOffsets {
  Future<ZoneTable> load(Set<String> zones);
}

class ZoneDataUnreadable implements Exception {
  const ZoneDataUnreadable(this.message);
  final String message;
  @override
  String toString() => 'ZoneDataUnreadable: $message';
}

class DayOneEntry {
  const DayOneEntry({
    required this.file,
    required this.index,
    required this.utc,
    required this.zone,
    required this.text,
    this.writtenOffset,
    this.tags = const [],
    this.attachments = const {},
    this.allDay = false,
  });

  /// The journal file it came from ('' for a single file).
  final String file;

  /// Its place in the file's `entries`, from 1.
  final int index;

  /// Its moment.
  final DateTime utc;

  /// Its zone as written ('' when none).
  final String zone;

  /// An offset the entry wrote itself (in its zone or its time).
  final Duration? writtenOffset;

  /// The text, Markdown escapes and attachment links taken out, trimmed.
  final String text;
  final List<String> tags;

  /// Attachment word -> count.
  final Map<String, int> attachments;
  final bool allDay;
}

class DayOneRowReject {
  const DayOneRowReject(this.file, this.index, this.reason, {this.detail});
  final String file;
  final int? index;
  final String reason;
  final String? detail;
}

class DayOneParse {
  const DayOneParse({
    this.entries = const [],
    this.rejects = const [],
    this.error,
  });
  final List<DayOneEntry> entries;
  final List<DayOneRowReject> rejects;
  final String? error;

  /// The zone names to load: those of the entries that are not offsets.
  Set<String> get zoneNames => {
    for (final e in entries)
      if (e.zone.isNotEmpty && writtenZoneOffset(e.zone) == null) e.zone,
  };
}

/// An entry with its day at its own place.
class DayOneDated {
  const DayOneDated(this.entry, this.day, this.local);
  final DayOneEntry entry;

  /// `yyyy-MM-dd` at the entry's place.
  final String day;

  /// Its wall time at that place (a UTC [DateTime] holding local fields).
  final DateTime local;
}

final _offsetZone = RegExp(
  r'^(?:GMT|UTC)?\s*([+-])(\d{1,2})(?::?(\d{2}))?$',
  caseSensitive: false,
);

/// The offset a zone writes itself (`GMT+03:00`, `UTC-5`, `+0530`, `GMT`,
/// `UTC`), or null for a zone name.
Duration? writtenZoneOffset(String zone) {
  final z = zone.trim();
  final u = z.toUpperCase();
  if (u == 'GMT' || u == 'UTC' || u == 'Z') return Duration.zero;
  final m = _offsetZone.firstMatch(z);
  if (m == null) return null;
  final h = int.parse(m.group(2)!);
  final mi = int.parse(m.group(3) ?? '0');
  if (h > 14 || mi > 59) return null;
  final d = Duration(hours: h, minutes: mi);
  return m.group(1) == '-' ? -d : d;
}

/// An ISO time with its written offset: `Z` or `±hh:mm`. Null when the time
/// names no offset (it would be a guess) or is no real time.
({DateTime utc, Duration? offset})? _instant(Object? raw) {
  if (raw is! String) return null;
  final m = RegExp(
    r'^(\d{4})-(\d{2})-(\d{2})T(\d{2}):(\d{2})(?::(\d{2})(?:\.\d+)?)?'
    r'(Z|[+-]\d{2}:?\d{2})$',
  ).firstMatch(raw.trim());
  if (m == null) return null;
  final y = int.parse(m.group(1)!);
  final mo = int.parse(m.group(2)!);
  final d = int.parse(m.group(3)!);
  final h = int.parse(m.group(4)!);
  final mi = int.parse(m.group(5)!);
  final s = int.parse(m.group(6) ?? '0');
  if (mo < 1 || mo > 12 || d < 1 || d > 31 || h > 23 || mi > 59 || s > 59) {
    return null;
  }
  final wall = DateTime.utc(y, mo, d, h, mi, s);
  if (wall.month != mo || wall.day != d) return null;
  final z = m.group(7)!;
  // `-00:00` says the place's offset is unknown (RFC 3339): no offset.
  if (z == 'Z' || z == '-00:00' || z == '-0000') {
    return (utc: wall, offset: null);
  }
  final off = writtenZoneOffset(z);
  if (off == null) return null;
  return (utc: wall.subtract(off), offset: off);
}

final _moment = RegExp(r'!\[[^\]]*\]\(dayone-moment:/*[^)]*\)');
final _escape = RegExp(r'\\([\\`*_{}\[\]()#+\-.!>|~])');

String _cleanText(String raw) {
  final lines = raw
      .replaceAll('\r\n', '\n')
      .replaceAll('\r', '\n')
      .replaceAll(_moment, '')
      .replaceAllMapped(_escape, (m) => m.group(1)!)
      .split('\n')
      .map((l) => l.trimRight());
  return lines.join('\n').replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
}

/// Files a system adds to an archive; no part of the export.
bool _systemFile(String name) {
  final base = name.substring(name.lastIndexOf('/') + 1);
  return name.startsWith('__MACOSX/') ||
      name.contains('/__MACOSX/') ||
      base.startsWith('.');
}

/// Reads the journal files of an export: [json] holds the decoded JSON of
/// each journal file (name -> decoded value; any value that is no journal
/// object when it was no JSON); [others] the names of the other files of the
/// archive. A single JSON file is given with the name ''.
///
/// A file of a media folder (`photos/`, `videos/`, `audios/`, `pdfs/`, also
/// inside one top folder) is counted with its entry when an entry names it
/// (its `md5` or `identifier` is the file's name without extension); every
/// other file is counted `not_read`, so no file of the export goes unseen.
DayOneParse parseDayOne(
  Map<String, Object?> json, {
  List<String> others = const [],
}) {
  final entries = <DayOneEntry>[];
  final rejects = <DayOneRowReject>[];
  final named = <String>{};
  var journals = 0;
  final names = json.keys.where((n) => !_systemFile(n)).toList()..sort();
  for (final name in names) {
    final v = json[name];
    final list = v is Map ? v['entries'] : null;
    if (list is! List) {
      if (names.length == 1) {
        return const DayOneParse(error: DayOneError.wrongFormat);
      }
      rejects.add(
        DayOneRowReject(name, null, DayOneReject.notAJournal, detail: name),
      );
      continue;
    }
    journals++;
    for (var i = 0; i < list.length; i++) {
      _readEntry(name, i + 1, list[i], entries, rejects, named);
    }
  }
  if (journals == 0) {
    return const DayOneParse(error: DayOneError.wrongFormat);
  }
  for (final o in others.where((n) => !_systemFile(n) && !n.endsWith('/'))) {
    final parts = o.split('/');
    final folder = parts.length >= 2 ? parts[parts.length - 2] : '';
    final base = parts.last;
    final dot = base.lastIndexOf('.');
    final stem = dot > 0 ? base.substring(0, dot) : base;
    // An attachment file an entry names is counted with that entry.
    if (_mediaFolders.contains(folder) && named.contains(stem)) continue;
    rejects.add(DayOneRowReject(o, null, DayOneReject.notRead, detail: o));
  }
  if (entries.isEmpty && rejects.isEmpty) {
    return const DayOneParse(error: DayOneError.empty);
  }
  return DayOneParse(entries: entries, rejects: rejects);
}

const _mediaFolders = {'photos', 'videos', 'audios', 'pdfs'};

void _readEntry(
  String file,
  int index,
  Object? raw,
  List<DayOneEntry> entries,
  List<DayOneRowReject> rejects,
  Set<String> named,
) {
  if (raw is! Map) {
    rejects.add(DayOneRowReject(file, index, DayOneReject.notAnEntry));
    return;
  }
  final attachments = <String, int>{};
  for (final a in kDayOneAttachmentLists.entries) {
    final l = raw[a.key];
    if (l is List && l.isNotEmpty) attachments[a.value] = l.length;
    if (l is List) {
      for (final x in l) {
        if (x is! Map) continue;
        for (final k in const ['md5', 'identifier']) {
          if (x[k] is String && (x[k] as String).isNotEmpty) {
            named.add(x[k] as String);
          }
        }
      }
    }
  }
  for (final a in attachments.entries) {
    for (var k = 0; k < a.value; k++) {
      rejects.add(
        DayOneRowReject(
          file,
          index,
          DayOneReject.attachmentNotRead,
          detail: a.key,
        ),
      );
    }
  }
  final at = _instant(raw['creationDate']);
  if (at == null) {
    final d = raw['creationDate'];
    rejects.add(
      DayOneRowReject(
        file,
        index,
        DayOneReject.badDate,
        detail: d is String ? d : null,
      ),
    );
    return;
  }
  final text = raw['text'] is String ? _cleanText(raw['text'] as String) : '';
  if (text.isEmpty) {
    rejects.add(DayOneRowReject(file, index, DayOneReject.emptyEntry));
    return;
  }
  final zone = raw['timeZone'] is String
      ? (raw['timeZone'] as String).trim()
      : '';
  final tags = raw['tags'] is List
      ? [
          for (final t in raw['tags'] as List)
            if (t is String && t.trim().isNotEmpty) t.trim(),
        ]
      : const <String>[];
  entries.add(
    DayOneEntry(
      file: file,
      index: index,
      utc: at.utc,
      zone: zone,
      writtenOffset: at.offset,
      text: text,
      tags: tags,
      attachments: attachments,
      allDay: raw['isAllDay'] == true,
    ),
  );
}

/// The day of [e] at its own place; null when neither its zone is known in
/// [zones] nor an offset is written (counted `unknown_zone`, never
/// guessed). A known zone wins over an offset written in the time.
DayOneDated? dateAtPlace(DayOneEntry e, ZoneTable zones) {
  Duration? off;
  if (e.zone.isNotEmpty) {
    off = writtenZoneOffset(e.zone) ?? zones.offsetAt(e.zone, e.utc);
  }
  off ??= e.writtenOffset;
  if (off == null) return null;
  final local = e.utc.add(off);
  String two(int n) => n.toString().padLeft(2, '0');
  final day =
      '${local.year.toString().padLeft(4, '0')}-${two(local.month)}-'
      '${two(local.day)}';
  return DayOneDated(e, day, local);
}
