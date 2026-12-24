/// L2-156 — the files of other apps as sources of the strip
/// (`requests/L2-151.md` sections 3, 5, 10 and 11): Daylio (moods), Loop
/// (habit checks) and Fuelio (fuel and costs). The general money table is
/// the statement reader of L2-155 under its own id ([kTableSourceId]).
///
/// Read only: the file is never changed; a broken or wrong file changes
/// nothing and says why. The strip is the preview: nothing is written before
/// the person chooses. Every row is a record with its keyed id
/// ([fileRowIds], owner key of the secure store), so a row read again is
/// known and two equal rows stay two. A row that is no record is counted
/// with its reason. Rows of a kind that has no writer yet (fuel and costs)
/// and habits the person has not matched to a routine are read and counted
/// as `no_target_yet`, never written.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:lifeos/application/sources/bank_statement_adapter.dart'
    show BankStatementPorts;
import 'package:lifeos/application/story/kinds/habit_check_kind.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/domain/capture/capture_candidate_days.dart'
    show ResolvedDay;
import 'package:lifeos/domain/compute/import_model.dart';
import 'package:lifeos/domain/compute/import_parsers/csv_reader.dart';
import 'package:lifeos/domain/compute/import_parsers/fuelio_parser.dart';
import 'package:lifeos/domain/sources/source_adapter.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/import/domain/import_file_guard.dart';

const kDaylioSourceId = 'file:daylio';
const kLoopSourceId = 'file:loop';
const kFuelioSourceId = 'file:fuelio';

/// Types the files give.
const kFileMood = 'mood';
const kFileHabitCheck = 'habit_check';
const kFileFuel = 'fuel';
const kFileCost = 'cost';

/// Error codes of a whole read: nothing of the file is taken.
abstract final class FileReadError {
  static const noFile = 'no_file';
  static const notText = 'not_text';
  static const wrongFormat = 'wrong_format';
  static const empty = 'empty_file';
  static const tooLarge = 'too_large';
  static const unreadable = 'unreadable';
  static const keyUnavailable = 'key_unavailable';

  /// A Fuelio file with more than one vehicle: which one is asked.
  static const severalVehicles = 'several_vehicles';
}

/// Reasons of one row that is not taken.
abstract final class FileRowReject {
  static const tooFewColumns = 'too_few_columns';
  static const tooManyColumns = 'too_many_columns';
  static const badDate = 'bad_date';
  static const unknownMood = 'unknown_mood';
  static const unknownValue = 'unknown_value';
  static const outsidePeriod = 'outside_period';
  static const noTarget = 'no_target_yet';

  /// A mood is offered only when its kind can tell a mood already saved
  /// that day (rule 2); until then it is counted, never written twice.
  static const noDoublesCheck = 'no_doubles_check_yet';

  /// A day keeps one mood: the latest entry of the day; an earlier entry of
  /// that day is counted with this reason (L2-156).
  static const earlierMoodOfDay = 'earlier_mood_of_day';
}

/// The person's answer for a Daylio mood the app does not know:
/// `mood:<label in lower case>` -> '1' to '5'.
String daylioMoodOption(String label) => 'mood:${label.trim().toLowerCase()}';

/// The person's match of a Loop habit to one of their routines:
/// `habit:<name in lower case>` -> the routine's id. A habit without it is
/// counted (`no_target_yet`), never matched by a guess (L2-156).
String loopHabitOption(String habit) => 'habit:${habit.trim().toLowerCase()}';

/// One row of a file before its keyed id: the parts that make it what it is.
class _Row {
  _Row({
    required this.line,
    required this.type,
    required this.day,
    required this.value,
    required this.idParts,
    this.text,
    this.fields = const {},
  });
  final int line;
  final String type;
  final String day;
  final Object? value;
  final List<Object?> idParts;
  final String? text;
  final Map<String, Object?> fields;
}

class _Parsed {
  _Parsed({this.rows = const [], this.rejects = const [], this.error});
  final List<_Row> rows;
  final List<SourceReject> rejects;
  final String? error;
}

/// What the three file adapters share: text of the file, keyed ids, the
/// period, the counts.
abstract class _FileAdapter implements SourceAdapter {
  const _FileAdapter({required this.release, this.keys});

  @override
  final KindRelease release;

  /// Tests give their own; else the owner keys bound for the statements.
  final SourceRowKeys? keys;

  @override
  Future<Map<String, TypeAccess>> access(Set<String> asked) async => {
    for (final t in asked)
      t: types.contains(t) ? TypeAccess.granted : TypeAccess.unavailable,
  };

  @override
  Future<Map<String, TypeAccess>> askAccess(Set<String> asked) => access(asked);

  _Parsed _parse(SourceFile file);

  @override
  Future<SourceRead> read(SourceReadRequest r, SourceCancel cancel) async {
    final readAt = DateTime.now();
    SourceRead failed(String code) => SourceRead(
      sourceId: sourceId,
      readAt: readAt,
      records: const [],
      error: code,
    );
    final file = r.file;
    if (file == null) return failed(FileReadError.noFile);
    final _Parsed parsed;
    try {
      parsed = _parse(file);
    } on ImportFileRejected catch (e) {
      return failed(
        e.reason == ImportRejectReason.malformedArchive
            ? FileReadError.unreadable
            : FileReadError.tooLarge,
      );
    }
    if (parsed.error != null) return failed(parsed.error!);
    if (cancel.cancelled) return _cancelled(readAt);
    final keyPort = keys ?? BankStatementPorts.keys;
    if (keyPort == null) return failed(FileReadError.keyUnavailable);
    final key = await keyPort.keyFor(r.ownerRef);
    if (cancel.cancelled) return _cancelled(readAt);

    final ids = fileRowIds([
      for (final row in parsed.rows) row.idParts,
    ], key: key);
    final from = _dayOf(r.from);
    final to = _dayOf(r.to);
    final records = <SourceRecord>[];
    final rejects = [...parsed.rejects];
    for (var i = 0; i < parsed.rows.length; i++) {
      final row = parsed.rows[i];
      // A type not chosen goes on as a record: the strip counts it.
      if (row.day.compareTo(from) < 0 || row.day.compareTo(to) > 0) {
        rejects.add(SourceReject(row.line, FileRowReject.outsidePeriod));
        continue;
      }
      records.add(
        SourceRecord(
          ref: SourceRecordRef(
            sourceId: sourceId,
            externalId: ids[i],
            readAt: readAt,
            line: row.line,
          ),
          type: row.type,
          day: row.day,
          value: row.value,
          text: row.text,
          fields: row.fields,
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

  SourceRead _cancelled(DateTime at) => SourceRead(
    sourceId: sourceId,
    readAt: at,
    records: const [],
    cancelled: true,
  );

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

final _isoDay = RegExp(r'^(\d{4})-(\d{2})-(\d{2})');

/// 'yyyy-MM-dd' of an ISO date at the start of [raw], or null when it is no
/// real day (a 31 November is none).
String? _isoDayOf(String raw) {
  final m = _isoDay.firstMatch(raw.trim());
  if (m == null) return null;
  final y = int.parse(m.group(1)!);
  final mo = int.parse(m.group(2)!);
  final d = int.parse(m.group(3)!);
  final dt = DateTime(y, mo, d);
  if (dt.year != y || dt.month != mo || dt.day != d) return null;
  return m.group(0);
}

String _dayOf(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${two(d.month)}-${two(d.day)}';
}

bool _blank(List<String> cells) => cells.every((c) => c.trim().isEmpty);

// ---- Daylio ----

/// Daylio's own five moods; a custom mood is asked ([daylioMoodOption]).
const _daylioMoods = {'awful': 1, 'bad': 2, 'meh': 3, 'good': 4, 'rad': 5};

/// Daylio's CSV (`full_date,date,weekday,time,mood,activities,note_title,
/// note`; the columns are found by their names). The app keeps one mood
/// per day: the latest entry of a day (by its time; on equal or unreadable
/// times the first in the file, as Daylio lists the newest first) is the
/// record, an earlier one is counted ([FileRowReject.earlierMoodOfDay]).
/// Only `full_date` (ISO) is read as the day: `date` and `weekday` follow
/// the phone's language.
class DaylioAdapter extends _FileAdapter {
  const DaylioAdapter({super.release = KindRelease.off, super.keys});

  @override
  SourceId get sourceId => kDaylioSourceId;

  @override
  Set<String> get types => const {kFileMood};

  @override
  _Parsed _parse(SourceFile file) {
    final text = _text(file.bytes);
    if (text == null) return _Parsed(error: FileReadError.notText);
    final lines = readCsvRows(text).where((l) => !_blank(l.cells)).toList();
    if (lines.isEmpty) return _Parsed(error: FileReadError.empty);
    final head = [for (final h in lines.first.cells) h.trim().toLowerCase()];
    final day = head.indexOf('full_date');
    final mood = head.indexOf('mood');
    if (day < 0 || mood < 0) return _Parsed(error: FileReadError.wrongFormat);
    String cell(List<String> c, String name) {
      final i = head.indexOf(name);
      return i < 0 || i >= c.length ? '' : c[i].trim();
    }

    final rows = <_Row>[];
    final rejects = <SourceReject>[];
    for (final l in lines.skip(1)) {
      final c = l.cells;
      if (c.length > head.length) {
        rejects.add(SourceReject(l.line, FileRowReject.tooManyColumns));
        continue;
      }
      if (c.length <= (day > mood ? day : mood)) {
        rejects.add(SourceReject(l.line, FileRowReject.tooFewColumns));
        continue;
      }
      final d = _isoDayOf(c[day]);
      if (d == null) {
        rejects.add(
          SourceReject(l.line, FileRowReject.badDate, detail: c[day].trim()),
        );
        continue;
      }
      final label = c[mood].trim();
      final chosen = int.tryParse(file.options[daylioMoodOption(label)] ?? '');
      final score = (chosen != null && chosen >= 1 && chosen <= 5)
          ? chosen
          : _daylioMoods[label.toLowerCase()];
      if (score == null) {
        rejects.add(
          SourceReject(l.line, FileRowReject.unknownMood, detail: label),
        );
        continue;
      }
      final activities = [
        for (final a in cell(c, 'activities').split('|'))
          if (a.trim().isNotEmpty) a.trim(),
      ];
      final title = cell(c, 'note_title');
      final note = cell(c, 'note');
      final words = [title, note].where((s) => s.isNotEmpty).join(' ');
      rows.add(
        _Row(
          line: l.line,
          type: kFileMood,
          day: d,
          value: score,
          text: words.isEmpty ? null : words,
          // Only what is written makes the id (day, time, score): a note
          // or an activity added later at the source, the order of the
          // activities or a renamed mood never make the entry new.
          idParts: [d, _clock(cell(c, 'time')), score],
          fields: {
            'time': cell(c, 'time'),
            'label': label,
            'activities': activities,
            'note_title': title,
            'note': note,
          },
        ),
      );
    }
    final latest = <String, _Row>{};
    for (final r in rows) {
      final kept = latest[r.day];
      if (kept == null || _later(r, kept)) latest[r.day] = r;
    }
    return _Parsed(
      rows: [
        for (final r in rows)
          if (identical(latest[r.day], r)) r,
      ],
      rejects: [
        ...rejects,
        for (final r in rows)
          if (!identical(latest[r.day], r))
            SourceReject(r.line, FileRowReject.earlierMoodOfDay),
      ],
    );
  }

  /// [a] was later in its day than [b]: both times read as 'HH:mm'.
  static bool _later(_Row a, _Row b) {
    final ta = _clock('${a.fields['time'] ?? ''}');
    final tb = _clock('${b.fields['time'] ?? ''}');
    final clock = RegExp(r'^\d{2}:\d{2}$');
    if (!clock.hasMatch(ta) || !clock.hasMatch(tb)) return false;
    return ta.compareTo(tb) > 0;
  }

  @override
  Proposal? toProposal(SourceRecord rec, List<StoryKind> kinds) {
    final v = rec.value;
    if (rec.type != kFileMood || v is! int || v < 1 || v > 5) return null;
    final kind = [
      for (final k in kinds)
        if (k.id == MeasureKind.kindId) k,
    ].firstOrNull;
    // A mood typed in the chat that day must be met as a conflict, not
    // written a second time: without the kind's doubles check, no item.
    if (kind is! KindDuplicates ||
        (kind is MeasureKind && !kind.checksDoubles(MeasureType.mood))) {
      return null;
    }
    return FileMeasureProposal(
      ref: rec.ref,
      note: rec.text,
      base: MeasureProposal(
        partIndex: -1,
        span: const SourceSpan(0, 0),
        type: MeasureType.mood,
        value: SourcedField(
          key: 'value',
          spec: QuantitySpec([MeasureType.mood.unit]),
          value: Quantity(v.toDouble(), MeasureType.mood.unit),
          checkFields: const {SourceField.amount, SourceField.type},
        ),
        day: SourcedField(
          key: 'day',
          spec: const DaySpec(),
          value: rec.day,
          checkFields: const {SourceField.day},
        ),
        writtenAt: rec.ref.readAt,
      ),
    );
  }

  @override
  String rejectReason(SourceRecord rec) => rec.type == kFileMood
      ? FileRowReject.noDoublesCheck
      : FileRowReject.noTarget;
}

/// '21:00' for '21:00', '9:00 PM' or '09:00 pm'; the text as it is when it
/// is no time.
String _clock(String raw) {
  final m = RegExp(
    r'^(\d{1,2}):(\d{2})(?::\d{2})?\s*([ap]\.?m\.?)?$',
    caseSensitive: false,
  ).firstMatch(raw.trim());
  if (m == null) return raw.trim();
  var h = int.parse(m.group(1)!);
  final pm = m.group(3)?.toLowerCase().startsWith('p');
  if (pm != null) {
    if (h < 1 || h > 12) return raw.trim();
    h = h % 12 + (pm ? 12 : 0);
  }
  if (h > 23) return raw.trim();
  return '${h.toString().padLeft(2, '0')}:${m.group(2)}';
}

/// A measure proposal from a file row: it names the row and keeps it
/// through a fix.
class FileMeasureProposal extends MeasureProposal implements NotedProposal {
  FileMeasureProposal({
    required this.ref,
    required MeasureProposal base,
    this.note,
  }) : super(
         partIndex: base.partIndex,
         span: base.span,
         type: base.type,
         value: base.value,
         day: base.day,
         writtenAt: base.writtenAt,
       );

  final SourceRecordRef ref;

  /// The entry's title and note, kept with the day's mood.
  @override
  final String? note;

  @override
  SourceRecordRef? get source => ref;

  @override
  Proposal withField(String key, Object? value) => FileMeasureProposal(
    ref: ref,
    note: note,
    base: super.withField(key, value) as MeasureProposal,
  );

  @override
  Proposal withDay(ResolvedDay day) => this;

  @override
  Map<String, Object?> toJson() => {
    ...super.toJson(),
    'source': '${ref.sourceId}/${ref.externalId}',
  };
}

// ---- Loop ----

/// Loop Habit Tracker: its ZIP (`Checkmarks.csv` at the root, one column
/// per habit, or `NNN <name>/Checkmarks.csv` per habit with
/// `Date,Value,Notes`) or the root `Checkmarks.csv` alone. A done or skipped
/// day is a record; "no" and "unknown" are no check and no record (an
/// unmarked day is never a success). Any other value is a reject with the
/// value: a measurable habit's number is never taken for a check.
class LoopAdapter extends _FileAdapter {
  const LoopAdapter({super.release = KindRelease.off, super.keys});

  @override
  SourceId get sourceId => kLoopSourceId;

  @override
  Set<String> get types => const {kFileHabitCheck};

  @override
  _Parsed _parse(SourceFile file) {
    final b = file.bytes;
    final Map<String, String> files;
    if (b.length >= 2 && b[0] == 0x50 && b[1] == 0x4B) {
      files = ImportFileGuard.readArchiveTextEntries(b);
    } else {
      final t = _text(b);
      if (t == null) return _Parsed(error: FileReadError.notText);
      files = {'Checkmarks.csv': t};
    }
    final rows = <_Row>[];
    final rejects = <SourceReject>[];
    final cells = <_LoopCell>[];
    final root = files['Checkmarks.csv'];
    var any = false;
    if (root != null) {
      any = true;
      final lines = readCsvRows(root).where((l) => !_blank(l.cells)).toList();
      if (lines.isEmpty) return _Parsed(error: FileReadError.empty);
      final head = lines.first.cells;
      if (head.isEmpty || head.first.trim().toLowerCase() != 'date') {
        return _Parsed(error: FileReadError.wrongFormat);
      }
      for (final l in lines.skip(1)) {
        final d = _isoDayOf(l.cells.first);
        if (d == null) {
          rejects.add(
            SourceReject(
              l.line,
              FileRowReject.badDate,
              detail: l.cells.first.trim(),
            ),
          );
          continue;
        }
        for (var i = 1; i < l.cells.length; i++) {
          final name = i < head.length ? head[i].trim() : '';
          final raw = l.cells[i].trim();
          if (name.isEmpty) {
            if (raw.isNotEmpty) {
              rejects.add(SourceReject(l.line, FileRowReject.tooManyColumns));
            }
            continue;
          }
          cells.add(_LoopCell(l.line, d, name, raw, ''));
        }
      }
    } else {
      for (final e in files.entries) {
        const suffix = '/Checkmarks.csv';
        if (!e.key.endsWith(suffix)) continue;
        any = true;
        final folder = e.key.substring(0, e.key.length - suffix.length);
        final name = folder
            .substring(folder.lastIndexOf('/') + 1)
            .replaceFirst(RegExp(r'^\d+\s+'), '');
        final lines = readCsvRows(
          e.value,
        ).where((l) => !_blank(l.cells)).toList();
        // A first line without a day is the header; a first line with a day
        // is a check (some exports have no header).
        final body =
            lines.isNotEmpty && _isoDayOf(lines.first.cells.first) == null
            ? lines.skip(1)
            : lines;
        for (final l in body) {
          if (l.cells.length < 2) {
            rejects.add(SourceReject(l.line, FileRowReject.tooFewColumns));
            continue;
          }
          final d = _isoDayOf(l.cells.first);
          if (d == null) {
            rejects.add(
              SourceReject(
                l.line,
                FileRowReject.badDate,
                detail: l.cells.first.trim(),
              ),
            );
            continue;
          }
          final note = l.cells.length > 2 ? l.cells[2].trim() : '';
          cells.add(_LoopCell(l.line, d, name, l.cells[1].trim(), note));
        }
      }
    }
    if (!any) return _Parsed(error: FileReadError.wrongFormat);
    // A habit with a value that is no check is a measurable habit: none of
    // its numbers is read as a check (a 2 may be two glasses, not "done").
    final measured = {
      for (final c in cells)
        if (!_loopValues.contains(c.raw)) c.habit,
    };
    for (final c in cells) {
      if (measured.contains(c.habit) &&
          c.raw.isNotEmpty &&
          c.raw != 'UNKNOWN') {
        rejects.add(
          SourceReject(
            c.line,
            FileRowReject.unknownValue,
            detail: '${c.habit}: ${c.raw}',
          ),
        );
        continue;
      }
      _check(
        rows,
        rejects,
        c.line,
        c.day,
        c.habit,
        c.raw,
        c.note,
        file.options[loopHabitOption(c.habit)] ?? '',
      );
    }
    return _Parsed(rows: rows, rejects: rejects);
  }

  static const _loopValues = {
    'YES_MANUAL',
    'YES_AUTO',
    'SKIP',
    'NO',
    'UNKNOWN',
    '0',
    '1',
    '2',
    '3',
    '-1',
    '',
  };

  static void _check(
    List<_Row> rows,
    List<SourceReject> rejects,
    int line,
    String day,
    String habit,
    String raw,
    String note,
    String routine,
  ) {
    final state = switch (raw) {
      'YES_MANUAL' || 'YES_AUTO' || '2' || '1' => 'done',
      'SKIP' || '3' => 'skipped',
      'NO' || 'UNKNOWN' || '0' || '-1' || '' => null,
      _ => 'unknown',
    };
    if (state == null) return;
    if (state == 'unknown') {
      rejects.add(
        SourceReject(line, FileRowReject.unknownValue, detail: '$habit: $raw'),
      );
      return;
    }
    rows.add(
      _Row(
        line: line,
        type: kFileHabitCheck,
        day: day,
        value: state,
        text: note.isEmpty ? habit : '$habit · $note',
        idParts: [habit, day, state, note],
        fields: {'habit': habit, 'note': note, 'routine': routine},
      ),
    );
  }

  /// A check of a habit the person matched to a routine is that routine's
  /// day log (done or skipped); an unmatched habit gives none.
  @override
  Proposal? toProposal(SourceRecord rec, List<StoryKind> kinds) {
    final routine = rec.fields['routine'];
    final v = rec.value;
    if (rec.type != kFileHabitCheck ||
        routine is! String ||
        routine.isEmpty ||
        (v != 'done' && v != 'skipped') ||
        !kinds.any((k) => k.id == HabitCheckKind.kindId)) {
      return null;
    }
    return HabitCheckProposal(
      ref: rec.ref,
      routineId: routine,
      habit: '${rec.fields['habit'] ?? ''}',
      day: rec.day,
      skipped: v == 'skipped',
      note: '${rec.fields['note'] ?? ''}',
    );
  }
}

class _LoopCell {
  _LoopCell(this.line, this.day, this.habit, this.raw, this.note);
  final int line;
  final String day;
  final String habit;
  final String raw;
  final String note;
}

// ---- Fuelio ----

/// Fuelio's CSV (sections `## Vehicle`, `## Log`, `## Costs`), read by the
/// parser of the import screen. A file with more than one vehicle asks
/// which; refuels and costs are records with their amount, odometer and
/// words, counted until the vehicle kind writes them.
class FuelioAdapter extends _FileAdapter {
  const FuelioAdapter({super.release = KindRelease.off, super.keys});

  @override
  SourceId get sourceId => kFuelioSourceId;

  @override
  Set<String> get types => const {kFileFuel, kFileCost};

  @override
  _Parsed _parse(SourceFile file) {
    final text = _text(file.bytes);
    if (text == null) return _Parsed(error: FileReadError.notText);
    final vehicles = readCsvRows(text)
        .where(
          (l) => l.cells.length == 1 && l.cells.first.trim() == '## Vehicle',
        )
        .length;
    if (vehicles == 0) return _Parsed(error: FileReadError.wrongFormat);
    if (vehicles > 1) return _Parsed(error: FileReadError.severalVehicles);
    final report = parseFuelio(text);
    final rows = <_Row>[];
    for (final r in report.rows) {
      final fuel = r.kind == ImportRowKind.fuelRecord;
      final day = _dayOf(r.date);
      rows.add(
        _Row(
          line: r.sourceLine,
          type: fuel ? kFileFuel : kFileCost,
          day: day,
          value: r.amount,
          text: r.note,
          idParts: [
            fuel ? 'fuel' : 'cost',
            day,
            r.amount,
            r.odometerKm,
            r.recordType,
            r.note,
          ],
          fields: {'odometer_km': r.odometerKm, 'record_type': r.recordType},
        ),
      );
    }
    return _Parsed(
      rows: rows,
      rejects: [
        for (final e in report.errors)
          SourceReject(e.line, e.reason, detail: e.detail),
      ],
    );
  }

  /// No kind writes a vehicle cost yet (L2-067).
  @override
  Proposal? toProposal(SourceRecord rec, List<StoryKind> kinds) => null;
}
