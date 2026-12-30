/// L2-074 — the study kind: "Python kursuna 45 dakika çalıştım", "read Dune
/// for 30 minutes" become ONE proposal of a study session: the course or book
/// as the person named it, the minutes as written and the day. The session
/// is the only record of that time: no timer row, no second entry of the
/// same minutes (focus time is written once). When the owner has no course
/// of that name, the course and its first session are one record.
///
/// Nothing is guessed: a name the words do not give, minutes that are not
/// written as a number, two times in one sentence and an open day are asked.
library;

import 'package:lifeos/application/story/circumflex.dart';
import 'package:lifeos/application/story/kinds/saved_row_change.dart';
import 'package:lifeos/application/story/story_history.dart' show savedField;
import 'package:lifeos/application/story/story_kind_support.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart'
    show CandidateKind;
import 'package:lifeos/domain/capture/capture_candidate_days.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// What was studied: a course (lesson, class) or a book.
enum StudyType {
  course('storyStudyTypeCourse'),
  book('storyStudyTypeBook');

  const StudyType(this.option);

  /// The l10n key of the option in the strip.
  final String option;

  static StudyType? ofOption(Object? v) {
    for (final t in values) {
      if (t.option == v) return t;
    }
    return null;
  }
}

/// Longest name kept; a longer one is a problem, never cut.
const kStudyNameMax = 80;

/// One session is at most a day long, in whole minutes (the store keeps
/// whole minutes).
const kStudyMinutesMax = 1440;

/// The name as the store compares it: trimmed, one space, lower case, every
/// dotted or dotless i the same, the circumflex aside.
String studyNameKey(String name) => _fold(
  withoutCircumflex(name).trim().replaceAll(RegExp(r'\s+'), ' '),
).replaceAll('ı', 'i');

/// Lower case of [s] with the same length (spans stay valid).
String _fold(String s) {
  final b = StringBuffer();
  for (final r in s.runes) {
    final c = String.fromCharCode(r);
    final l = switch (c) {
      'İ' => 'i',
      'I' => 'i',
      _ => c.toLowerCase(),
    };
    b.write(l.length == c.length ? l : c);
  }
  return b.toString();
}

class StudyProposal extends Proposal {
  const StudyProposal({
    required this.partIndex,
    required this.span,
    required this.course,
    required this.type,
    required this.minutes,
    required this.day,
    required this.writtenAt,
    this.raw = '',
    this.dayPhrase,
    this.storyText = '',
    this.ownCourse = false,
  });

  /// A saved session as the history corrects it.
  factory StudyProposal.saved(SavedStudy s, DateTime now) => StudyProposal(
    partIndex: 0,
    span: const SourceSpan(0, 0),
    course: savedField(
      'course',
      const TextSpec(maxLength: kStudyNameMax),
      s.course,
    ),
    type: savedField(
      'type',
      const ChoiceSpec(['storyStudyTypeCourse', 'storyStudyTypeBook']),
      s.type.option,
    ),
    minutes: savedField(
      'minutes',
      const QuantitySpec(['min']),
      Quantity(s.minutes.toDouble(), 'min'),
    ),
    day: savedField('day', const DaySpec(), s.day),
    writtenAt: now,
    ownCourse: s.ownCourse,
  );

  /// A saved session whose course the story made too ([SavedStudy]).
  final bool ownCourse;

  @override
  String get kindId => StudyKind.kindId;
  @override
  final int partIndex;
  @override
  final SourceSpan span;

  /// The course or book as written (value: String).
  final SourcedField course;

  /// Course or book (value: the option key of [StudyType]).
  final SourcedField type;

  /// Minutes of the session (value: [Quantity] in 'min').
  final SourcedField minutes;
  final SourcedField day;
  final DateTime writtenAt;
  final String raw;
  final String? dayPhrase;
  final String storyText;

  String? get courseName => course.value as String?;
  StudyType? get studyType => StudyType.ofOption(type.value);
  Quantity? get quantity => minutes.value as Quantity?;
  String? get dayValue => day.value as String?;

  /// Whole minutes, or null when asked or not whole.
  int? get wholeMinutes {
    final q = quantity;
    if (q == null || q.unit != 'min' || !q.value.isFinite) return null;
    return q.value == q.value.truncateToDouble() ? q.value.toInt() : null;
  }

  @override
  List<SourcedField> get fields => [course, type, minutes, day];

  @override
  CaptureDayPart? get dayPart => raw.isEmpty
      ? null
      : (raw: raw, record: true, document: false, ahead: false, sleep: false);

  @override
  Proposal withDay(ResolvedDay day) => _copy(
    day: storyDayField(
      day,
      writtenAt: writtenAt,
      text: storyText,
      near: span.start,
      phrase: dayPhrase,
    ),
  );

  @override
  Proposal withField(String key, Object? value) {
    // A value of the wrong type is never kept: the field is asked again.
    SourcedField fix(SourcedField f, bool ok) => SourcedField(
      key: f.key,
      spec: f.spec,
      value: ok ? value : null,
      conversion: SourceConversion.confirmed,
      checkFields: f.checkFields,
    );
    return switch (key) {
      'course' => _copy(
        course: fix(course, value is String && value.trim().isNotEmpty),
      ),
      'type' => _copy(type: fix(type, StudyType.ofOption(value) != null)),
      'minutes' => _copy(minutes: fix(minutes, value is Quantity)),
      'day' => _copy(day: fix(day, value is String)),
      _ => throw ArgumentError.value(key, 'key'),
    };
  }

  StudyProposal _copy({
    SourcedField? course,
    SourcedField? type,
    SourcedField? minutes,
    SourcedField? day,
  }) => StudyProposal(
    partIndex: partIndex,
    span: span,
    course: course ?? this.course,
    type: type ?? this.type,
    minutes: minutes ?? this.minutes,
    day: day ?? this.day,
    writtenAt: writtenAt,
    raw: raw,
    dayPhrase: dayPhrase,
    storyText: storyText,
    ownCourse: ownCourse,
  );

  @override
  Map<String, Object?> toJson() => {
    'kind': kindId,
    'part': partIndex,
    'span': [span.start, span.end],
    'course': courseName,
    'type': studyType?.name,
    'minutes': quantity?.value,
    'day': dayValue,
  };
}

/// A study session already saved, as the education screens read it.
class StudySession extends ExistingRecord {
  const StudySession({
    required super.recordId,
    required this.courseName,
    required this.minutes,
  }) : super(kindId: StudyKind.kindId, summary: '$minutes min · $courseName');

  /// The course's name as the person keeps it (their own words).
  final String courseName;
  final int minutes;
}

/// The education family of L2-042 seen from the story: one journaled Drift
/// write of a session through [KindWriteContext.gate], and the screens' reads.
abstract interface class StudyStoryPort {
  /// ONE journaled write with [c.key] as idempotency key into the scope of
  /// [c.ownerRef]: a session on the owner's active course of that name, or,
  /// when there is none, the course and its first session as one record.
  /// For [WriteOp.update] ([c.replaces]) the minutes and day of that saved
  /// session. Rejected with error 'owner' when the active scope differs.
  Future<WriteResult> writeSession(
    KindWriteContext c, {
    required String course,
    required StudyType type,
    required int minutes,
    required String day,
  });

  /// Minutes of [day] by the education screens' own sum ({'min': n}); empty
  /// for an owner who is not the active one.
  Future<Map<String, num>> minutesOn(String ownerRef, String day);

  /// Saved sessions of [ownerRef] on [day] (empty for another owner).
  Future<List<StudySession>> sessionsOn(String ownerRef, String day);
}

/// A saved session as the history reads it. [ownCourse]: the record is the
/// course the story made with its first session, so its name and type are the
/// story's own too; else the session alone, on a course kept elsewhere.
typedef SavedStudy = ({
  String course,
  StudyType type,
  int minutes,
  String day,
  bool ownCourse,
});

/// What an education store offers the history beside its port. A port
/// without it takes no correction and no deletion.
abstract interface class StudyStoryEditor {
  /// The standing session, or the course a story made, [recordId] of
  /// [ownerRef]; null when there is none.
  Future<SavedStudy?> saved(String ownerRef, String recordId);

  /// The record [c.recordId] with these values; the name and the type change
  /// only a course the story made. Rejected 'exists' when another active
  /// course has the name.
  Future<WriteResult> amend(
    KindWriteContext c, {
    required String course,
    required StudyType type,
    required int minutes,
    required String day,
  });

  /// Marks the session deleted; the course a story made goes with it only
  /// when nothing else was kept on it.
  Future<WriteResult> remove(KindWriteContext c);

  /// False when the course of the deleted session [recordId] is gone: it
  /// would come back into no list.
  Future<bool> canReturn(String ownerRef, String recordId);
}

/// The port the app binds when the kind is turned on (release step).
abstract final class StudyStoryPorts {
  static StudyStoryPort? current;
}

class StudyWriter implements KindWriter {
  StudyWriter([this._port]);
  final StudyStoryPort? _port;

  @override
  Future<KindWriteResult> write(Proposal p, KindWriteContext c) async {
    final port = _port ?? StudyStoryPorts.current;
    if (port == null) return const KindWriteResult(StoryWriteStatus.noGate);
    if (p is! StudyProposal) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'kind');
    }
    final Object asked = port;
    final editor = asked is StudyStoryEditor ? asked : null;
    if (c.op == WriteOp.delete || c.correction) {
      if (editor == null || !namesStandingRow(c)) {
        return const KindWriteResult(StoryWriteStatus.rejected, error: 'op');
      }
      if (c.op == WriteOp.delete) return _answer(await editor.remove(c), c);
    }
    final name = p.courseName?.trim(), type = p.studyType;
    final mins = p.wholeMinutes, day = p.dayValue;
    if (name == null ||
        name.isEmpty ||
        name.length > kStudyNameMax ||
        type == null ||
        mins == null ||
        mins <= 0 ||
        mins > kStudyMinutesMax ||
        day == null ||
        parseStoryDay(day) == null) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'asked');
    }
    if (c.correction) {
      return _answer(
        await editor!.amend(
          c,
          course: name,
          type: type,
          minutes: mins,
          day: day,
        ),
        c,
      );
    }
    final r = await port.writeSession(
      c,
      course: name,
      type: type,
      minutes: mins,
      day: day,
    );
    if (r.status == WriteStatus.rejected && r.error == kStudyForeignOwner) {
      return const KindWriteResult(StoryWriteStatus.foreignOwner);
    }
    // The main database gate rolls a failed write back whole and keeps no
    // journal row: the same key may be tried again.
    return storyResultOf(r, c.recordId, failedLeavesNoRow: true);
  }

  static KindWriteResult _answer(WriteResult r, KindWriteContext c) =>
      savedRowResult(r, c, foreignOwner: kStudyForeignOwner);

  /// A session has no derived rows.
  @override
  Future<void> settle(String ownerRef, String day) async {}
}

/// Error of the port when the active scope is not the write's owner.
const kStudyForeignOwner = 'owner';

/// Study minutes of a day, as the education screens sum them.
class StudyMinutesTotal implements KindTotal {
  StudyMinutesTotal([this._port]);
  final StudyStoryPort? _port;

  @override
  String get key => 'study.day';

  @override
  Future<Map<String, num>> read(TotalQuery q) async {
    final port = _port ?? StudyStoryPorts.current;
    return port == null ? const {} : port.minutesOn(q.ownerRef, q.day);
  }
}

class StudyKind implements StoryKind, KindDuplicates {
  StudyKind({this._port, this.release = KindRelease.off});

  static const kindId = 'study';
  final StudyStoryPort? _port;

  @override
  String get id => kindId;
  @override
  int get version => 1;
  @override
  final KindRelease release;
  @override
  Set<MessageRoute> get routes => const {MessageRoute.record};

  /// Nothing is replaced: where the words read as a workout this kind
  /// proposes nothing ([propose]), so the same time is never two records,
  /// and a measure of other things in the part (water, sleep) stays.
  @override
  Set<String> get replaces => const {};

  @override
  late final KindWriter writer = StudyWriter(_port);

  @override
  late final List<KindTotal> totals = [StudyMinutesTotal(_port)];

  @override
  List<Proposal> propose(StoryPart part, StoryContext ctx) {
    final r = readStudy(part.text);
    if (r == null) return const [];
    // A yoga class or a gym lesson is a workout: the workout kinds take it,
    // the same minutes are never a study session too.
    final workout = parseCaptureCandidates(
      part.text,
      now: ctx.now,
      dayFirst: ctx.input.dayFirst,
      languageCode: part.language,
    ).any((c) => c.kind == CandidateKind.workout);
    if (workout) return const [];
    final input = ctx.input;
    if (part.start < 0) {
      // Words not found in the story: every field is asked.
      return [
        StudyProposal(
          partIndex: part.index,
          span: const SourceSpan(0, 0),
          course: _askedCourse,
          type: _askedType,
          minutes: _askedMinutes,
          day: const SourcedField(
            key: 'day',
            spec: DaySpec(),
            checkFields: {SourceField.day},
          ),
          writtenAt: input.writtenAt,
        ),
      ];
    }
    final o = part.start;
    SourceSpan at((int, int) s) => SourceSpan(o + s.$1, o + s.$2);
    var mins = r.minutes;
    var minSpan = r.minutesSpan == null ? null : at(r.minutesSpan!);
    var converted = r.converted;
    final after = _timeAfter(part, ctx);
    if (after != null) {
      final whole = after.n == after.n.roundToDouble();
      if (r.durations == 0 && (after.hours || after.plain)) {
        // "finished my statistics lesson, 40 minutes".
        final v = after.hours ? after.n * 60 : after.n;
        final ok = v > 0 && v <= kStudyMinutesMax && v == v.roundToDouble();
        mins = ok ? v.toInt() : null;
        minSpan = ok ? SourceSpan(after.start, after.end) : null;
        converted = after.hours;
      } else if (r.durations == 1 &&
          r.endsInHours &&
          r.minutes != null &&
          !after.hours &&
          after.plain &&
          whole &&
          r.minutes! + after.n <= kStudyMinutesMax) {
        // "1 hour and 20 minutes".
        mins = r.minutes! + after.n.toInt();
        minSpan = SourceSpan(minSpan!.start, after.end);
        converted = true;
      } else {
        // Two times for one session: asked, never one of them.
        mins = null;
        minSpan = null;
      }
    }
    return [
      StudyProposal(
        partIndex: part.index,
        span: part.span!,
        course: r.name == null
            ? _askedCourse
            : SourcedField(
                key: 'course',
                spec: const TextSpec(maxLength: kStudyNameMax),
                value: r.name,
                span: at(r.nameSpan!),
                checkFields: const {SourceField.type},
              ),
        type: SourcedField(
          key: 'type',
          spec: _typeSpec,
          value: r.type.option,
          span: at(r.typeSpan),
        ),
        minutes: mins == null
            ? _askedMinutes
            : SourcedField(
                key: 'minutes',
                spec: const QuantitySpec(['min']),
                value: Quantity(mins.toDouble(), 'min'),
                span: minSpan,
                conversion: converted
                    ? SourceConversion.hoursToMinutes
                    : SourceConversion.asWritten,
                checkFields: const {SourceField.amount},
              ),
        day: storyDayField(
          (date: null, ask: false, named: false),
          writtenAt: input.writtenAt,
          text: input.text,
          near: o,
        ),
        writtenAt: input.writtenAt,
        raw: part.text,
        dayPhrase: ctx.dayOf(part.text).phrase,
        storyText: input.text,
      ),
    ];
  }

  static const _typeSpec = ChoiceSpec([
    'storyStudyTypeCourse',
    'storyStudyTypeBook',
  ]);
  static const _askedCourse = SourcedField(
    key: 'course',
    spec: TextSpec(maxLength: kStudyNameMax),
    checkFields: {SourceField.type},
  );
  static const _askedType = SourcedField(key: 'type', spec: _typeSpec);
  static const _askedMinutes = SourcedField(
    key: 'minutes',
    spec: QuantitySpec(['min']),
    checkFields: {SourceField.amount},
  );

  @override
  ModelRow toModelRow(Proposal p) {
    final s = p as StudyProposal;
    final q = s.quantity;
    final name = s.courseName;
    return ModelRow(
      values: [?_minutesValue(q)],
      names: {'course': ?name},
      missing: {
        if (name == null) 'course': SourceField.type,
        if (q == null) 'minutes': SourceField.amount,
      },
      day: parseStoryDay(s.dayValue),
      dayKey: 'day',
    );
  }

  static ModelValue? _minutesValue(Quantity? q) =>
      q == null ? null : ModelValue('minutes', q.value, ValueUnit.minutes);

  @override
  List<FieldProblem> validate(Proposal p, StoryContext ctx) {
    final s = p as StudyProposal;
    final name = s.courseName?.trim();
    final q = s.quantity;
    final day = parseStoryDay(s.dayValue);
    final today = DateTime(ctx.now.year, ctx.now.month, ctx.now.day);
    return [
      if (name == null || name.isEmpty) const FieldProblem('course', 'asked'),
      if (name != null && name.length > kStudyNameMax)
        const FieldProblem('course', 'tooLong'),
      if (s.studyType == null) const FieldProblem('type', 'asked'),
      if (q == null) const FieldProblem('minutes', 'asked'),
      if (q != null && q.unit != 'min') const FieldProblem('minutes', 'unit'),
      if (q != null && q.unit == 'min' && (!q.value.isFinite || q.value <= 0))
        const FieldProblem('minutes', 'notPositive'),
      if (q != null &&
          q.unit == 'min' &&
          q.value.isFinite &&
          q.value > 0 &&
          (s.wholeMinutes == null || q.value > kStudyMinutesMax))
        const FieldProblem('minutes', 'range'),
      if (s.dayValue == null) const FieldProblem('day', 'asked'),
      if (s.dayValue != null && day == null)
        const FieldProblem('day', 'notADay'),
      if (day != null && day.isAfter(today))
        const FieldProblem('day', 'future'),
    ];
  }

  /// Model rows of the AI path (`education_log`). A name or minutes the
  /// part's words do not hold are asked.
  @override
  Proposal? fromModel(
    Map<String, Object?> row,
    int partIndex,
    StoryContext ctx,
  ) {
    if (row['type'] != 'education_log') return null;
    final data = row['data'];
    if (data is! Map) return null;
    final input = ctx.input;
    final part = partIndex >= 0 ? ctx.parts[partIndex] : null;
    final placed = part != null && part.start >= 0;
    final read = placed ? readStudy(part.text) : null;

    // The course counts only when the part's words hold it.
    final name = data['course_name'];
    SourcedField course = _askedCourse;
    if (placed && name is String && name.trim().isNotEmpty) {
      final free = circumflexFree(part.text);
      final n = withoutCircumflex(name.trim());
      final found = placeNaming(part.text, name.trim(), [
        for (final at in _wordsAt(_fold(free.text), _fold(n)))
          (free.at[at], free.at[at + n.length]),
      ]);
      if (found != null) {
        final (at, end) = found;
        course = SourcedField(
          key: 'course',
          spec: const TextSpec(maxLength: kStudyNameMax),
          value: part.text.substring(at, end),
          span: SourceSpan(part.start + at, part.start + end),
          checkFields: const {SourceField.type},
        );
      }
    }
    // Minutes only as the rule path reads them in the same words.
    final m = data['minutes_studied'];
    final minutes =
        read != null &&
            read.minutes != null &&
            m is num &&
            m.toDouble() == read.minutes!.toDouble()
        ? SourcedField(
            key: 'minutes',
            spec: const QuantitySpec(['min']),
            value: Quantity(m.toDouble(), 'min'),
            span: SourceSpan(
              part!.start + read.minutesSpan!.$1,
              part.start + read.minutesSpan!.$2,
            ),
            conversion: read.converted
                ? SourceConversion.hoursToMinutes
                : SourceConversion.asWritten,
            checkFields: const {SourceField.amount},
          )
        : _askedMinutes;
    final type = read == null
        ? _askedType
        : SourcedField(
            key: 'type',
            spec: _typeSpec,
            value: read.type.option,
            span: SourceSpan(
              part!.start + read.typeSpan.$1,
              part.start + read.typeSpan.$2,
            ),
          );
    final date = row['date'];
    final day = date is String && parseStoryDay(date) != null ? date : null;
    return StudyProposal(
      partIndex: partIndex,
      span: part?.span ?? const SourceSpan(0, 0),
      course: course,
      type: type,
      minutes: minutes,
      day: day != null
          ? SourcedField(
              key: 'day',
              spec: const DaySpec(),
              value: day,
              conversion: SourceConversion.dayWords,
              checkFields: const {SourceField.day},
            )
          : placed
          ? storyDayField(
              (date: null, ask: false, named: false),
              writtenAt: input.writtenAt,
              text: input.text,
              near: part.start,
            )
          : const SourcedField(
              key: 'day',
              spec: DaySpec(),
              checkFields: {SourceField.day},
            ),
      writtenAt: input.writtenAt,
      raw: day == null && placed ? part.text : '',
      dayPhrase: day == null && placed ? ctx.dayOf(part.text).phrase : null,
      storyText: input.text,
    );
  }

  // --- the same session from another path ---

  @override
  Future<List<ExistingRecord>> existingOn(String ownerRef, String day) async {
    final port = _port ?? StudyStoryPorts.current;
    return port == null ? const [] : port.sessionsOn(ownerRef, day);
  }

  /// A saved session of the same course with the same minutes on that day
  /// (a timer session, an earlier chat) is the same time: never a second.
  @override
  bool same(Proposal p, ExistingRecord e) {
    if (p is! StudyProposal || e is! StudySession) return false;
    final name = p.courseName, mins = p.wholeMinutes;
    return name != null &&
        mins != null &&
        mins == e.minutes &&
        studyNameKey(name) == studyNameKey(e.courseName);
  }

  @override
  bool sameProposal(Proposal a, Proposal b) {
    if (a is! StudyProposal || b is! StudyProposal) return false;
    final na = a.courseName, nb = b.courseName;
    return na != null &&
        nb != null &&
        a.wholeMinutes != null &&
        a.wholeMinutes == b.wholeMinutes &&
        a.dayValue != null &&
        a.dayValue == b.dayValue &&
        studyNameKey(na) == studyNameKey(nb);
  }
}

/// What the rule path reads in one part.
class StudyReading {
  const StudyReading({
    required this.type,
    required this.typeSpan,
    this.name,
    this.nameSpan,
    this.minutes,
    this.minutesSpan,
    this.converted = false,
    this.durations = 0,
    this.endsInHours = false,
  });
  final StudyType type;
  final (int, int) typeSpan;
  final String? name;
  final (int, int)? nameSpan;
  final int? minutes;
  final (int, int)? minutesSpan;

  /// The minutes come from hours ("1,5 saat" = 90).
  final bool converted;

  /// Times written in the part (hours and minutes side by side count once).
  final int durations;

  /// The one time of the part is in hours only ("1 hour").
  final bool endsInHours;
}

/// A part that is only a time ("20 minutes"), right after [part] and joined
/// to it by nothing, a comma or "and": the router cut "1 hour and 20
/// minutes" there. Its number, unit and place in the story.
({double n, bool hours, bool plain, int start, int end})? _timeAfter(
  StoryPart part,
  StoryContext ctx,
) {
  final i = part.index + 1;
  if (part.start < 0 || i >= ctx.parts.length) return null;
  final next = ctx.parts[i];
  if (next.start < 0 || next.route != MessageRoute.record) return null;
  final between = ctx.input.text.substring(
    part.start + part.text.length,
    next.start,
  );
  if (!RegExp(r'^\s*(,|ve|and|und|y)?\s*$').hasMatch(_fold(between))) {
    return null;
  }
  final low = _fold(next.text);
  final m = _duration.firstMatch(low);
  if (m == null ||
      low.substring(0, m.start).trim().isNotEmpty ||
      low.substring(m.end).trim().isNotEmpty) {
    return null;
  }
  final n = double.tryParse(m.group(1)!.replaceAll(',', '.'));
  if (n == null) return null;
  return (
    n: n,
    hours: _hourUnits.contains(m.group(2)),
    plain: !RegExp(r'[.,]').hasMatch(m.group(1)!),
    start: next.start + m.start,
    end: next.start + m.end,
  );
}

class _Tok {
  _Tok(this.text, this.start);
  final String text;
  final int start;
  int get end => start + text.length;
}

const _letters = r'a-zçğıöşüâîûäßéèêáíóúñàìòù';

// Past forms only: a plan or a wish is no session.
// Turkish: "çalıştım" alone is also "I worked": a course or book word is
// needed next to it.
const _trVerbs = {
  'çalıştım',
  'çalıştık',
  'izledim',
  'izledik',
  'bitirdim',
  'bitirdik',
  'tamamladım',
  'tamamladık',
  'okudum',
  'okuduk',
};
const _studyVerbs = {
  ..._trVerbs,
  // English.
  'studied', 'read', 'finished', 'completed', 'did', 'took', 'attended',
  'watched', 'practiced', 'practised', 'spent', 'revised', 'reviewed',
  // German.
  'gelernt', 'gelesen', 'studiert', 'geübt',
  // Spanish.
  'estudié', 'estudie', 'leí', 'lei', 'terminé', 'repasé',
};

/// Verbs that name studying by themselves (no course word needed).
const _ownVerbs = {'studied', 'gelernt', 'studiert', 'estudié', 'estudie'};

/// Verbs of reading: the thing read is a book.
const _readVerbs = {'okudum', 'okuduk', 'read', 'gelesen', 'leí', 'lei'};

// Matched on a word with every dotless i made dotted ([_norm]). Turkish
// words with their endings only ("dershane", "eğitim departmanı" are no
// lesson).
final _courseWord = RegExp(
  '^(kurs(u|a|un|una|unda|undan|unu|um|uma|umu|umda|umdan|lar|lari|larina|'
  'larinda)?|ders(i|e|in|ine|inde|inden|ini|im|ime|imi|imde|ten|ler|leri|'
  'lerime|lerine)?|eğitim(i|e|ine|inde|ini|im|ime|imi)|course|courses|class|'
  'lesson|lessons|lecture|tutorial|unterricht|lektion|curso|clase|lección|'
  'leccion)\$',
);
final _bookWord = RegExp(
  '^(kitap|kitapta|kitaptan|kitab(i|im|imi|imdan|imda|ini|indan|ina|inda|in)|'
  'book|buch|libro)\$',
);

/// Every dotless i dotted: "ÇALIŞTIM" folds to "çaliştim" and still reads.
String _norm(String w) => w.replaceAll('ı', 'i');

final _studyVerbsN = {for (final v in _studyVerbs) _norm(v)};
final _trVerbsN = {for (final v in _trVerbs) _norm(v)};

/// A course or book word after these is a place or a time, not what was
/// studied ("after class", "on the bus to class").
const _notWhat = {
  'after',
  'before',
  'to',
  'from',
  'until',
  'since',
  'nach',
  'vor',
  'bis',
  'seit',
  'después',
  'despues',
  'antes',
  'hasta',
};

/// Every place of [word] in [text] as a whole word.
Iterable<int> _wordsAt(String text, String word) sync* {
  if (word.isEmpty) return;
  bool letter(int i) =>
      i >= 0 &&
      i < text.length &&
      RegExp('[0-9a-z$_letters]').hasMatch(text[i]);
  for (var at = text.indexOf(word); at >= 0; at = text.indexOf(word, at + 1)) {
    if (!letter(at - 1) && !letter(at + word.length)) yield at;
  }
}

// Words that end a name: days, times of day, small words, pronouns.
const _stop = {
  'bugün',
  'dün',
  'sabah',
  'akşam',
  'öğlen',
  'gece',
  'bu',
  've',
  'ile',
  'için',
  'bir',
  'biraz',
  'daha',
  'ben',
  'sonra',
  'önce',
  'toplam',
  'yine',
  'today',
  'yesterday',
  'tonight',
  'this',
  'morning',
  'evening',
  'afternoon',
  'night',
  'for',
  'of',
  'on',
  'in',
  'to',
  'and',
  'then',
  'i',
  'my',
  'the',
  'a',
  'an',
  'some',
  'about',
  'at',
  'with',
  'from',
  'during',
  'again',
  'heute',
  'gestern',
  'ich',
  'habe',
  'im',
  'mein',
  'meinem',
  'das',
  'den',
  'der',
  'die',
  'dem',
  'ein',
  'eine',
  'und',
  'mit',
  'für',
  'hoy',
  'ayer',
  'el',
  'la',
  'los',
  'las',
  'mi',
  'un',
  'una',
  'de',
  'del',
  'y',
  'con',
  'durante',
  'por',
  'en',
  // Words of how, not of what ("studied hard", "estudié mucho").
  'hard', 'late', 'early', 'well', 'much', 'more', 'all', 'long', 'alone',
  'together', 'lot', 'mucho', 'poco', 'bastante', 'lange', 'viel',
  'fleißig', 'intensiv', 'gut', 'after', 'before', 'until', 'since', 'nach',
  'vor', 'bis', 'seit', 'después', 'despues', 'antes', 'hasta',
  // Words of when or of what kind, never a name on their own ("read a new
  // book", "studied last night", "gestern Abend gelernt").
  'last', 'next', 'new', 'old', 'online', 'whole', 'entire', 'quick',
  'short', 'little', 'first', 'week', 'weekend', 'abend', 'morgen',
  'nachmittag', 'vormittag', 'nacht', 'neuen', 'neues', 'neue', 'anoche',
  'mañana', 'manana', 'tarde', 'noche', 'nuevo', 'nueva', 'yeni', 'eski',
  'geçen', 'öğleden', 'hafta', 'nouveau', 'nouvelle', 'hier', 'soir',
};

// Not a done session in these words.
final _notDone = RegExp(
  r"(^|[^a-z])(not|n't|never|will|won't|going to|'ll|want to|plan to|"
  r"nicht|kein|keine|werde|no|nunca|voy a)([^a-z]|$)",
);

final _duration = RegExp(
  '(\\d+(?:[.,]\\d+)?)\\s*(dakikalık|dakika|dakka|dak|dk|minutes|minute|mins|'
  'min|minuten|minutos|saatlik|saat|sa|hours|hour|hrs|hr|h|stunden|stunde|'
  'std|horas|hora)(?![$_letters])',
);
const _hourUnits = {
  'saatlik',
  'saat',
  'sa',
  'hours',
  'hour',
  'hrs',
  'hr',
  'h',
  'stunden',
  'stunde',
  'std',
  'horas',
  'hora',
};

/// The study session [text] tells of, or null when it tells of none.
StudyReading? readStudy(String text) {
  final low = _fold(text);
  if (_notDone.hasMatch(low)) return null;
  final toks = <_Tok>[
    for (final m in RegExp(r'\S+').allMatches(text)) ..._trimTok(text, m),
  ];
  _Tok? verb;
  _Tok? marker;
  var markerIsBook = false;
  for (final (k, t) in toks.indexed) {
    final w = _norm(_fold(t.text));
    if (verb == null && _studyVerbsN.contains(w)) verb = t;
    final after = k > 0 && _notWhat.contains(_fold(toks[k - 1].text));
    // "dersten sonra": after the lesson, not the lesson.
    final turkishAfter =
        k + 1 < toks.length &&
        RegExp(r'(dan|den|tan|ten)$').hasMatch(w) &&
        const {'sonra', 'önce'}.contains(_fold(toks[k + 1].text));
    if (marker == null && !after && !turkishAfter) {
      final head = w.contains('-') ? w.substring(w.lastIndexOf('-') + 1) : w;
      if (_bookWord.hasMatch(head)) {
        marker = t;
        markerIsBook = true;
      } else if (_courseWord.hasMatch(head)) {
        marker = t;
      }
    }
  }
  if (verb == null) return null;
  final v = _norm(_fold(verb.text));
  final reads = _readVerbs.contains(v) || v == 'okudum' || v == 'okuduk';
  final book = markerIsBook || (marker == null && reads);

  // The name.
  (int, int)? nameSpan;
  // Double quotes only: a Turkish apostrophe ("Ali'nin") is no quote.
  final quoted = RegExp('["“«]([^"”»]{1,80})["”»]').firstMatch(text);
  if (quoted != null && quoted.group(1)!.trim().isNotEmpty) {
    final inner = quoted.group(1)!;
    final lead = inner.length - inner.trimLeft().length;
    nameSpan = (
      quoted.start + 1 + lead,
      quoted.start + 1 + inner.trimRight().length,
    );
  }
  if (nameSpan == null && marker != null) {
    final m = _fold(marker.text);
    final dash = m.lastIndexOf('-');
    if (dash > 0 && _isNameWord(marker.text.substring(0, dash))) {
      // "Python-Kurs".
      nameSpan = (marker.start, marker.start + dash);
    } else {
      nameSpan =
          _runBefore(
            text,
            toks,
            toks.indexOf(marker),
            turkish: _turkish(_norm(m)),
          ) ??
          (_turkish(_norm(m))
              ? null
              : _runAfter(text, toks, toks.indexOf(marker)));
    }
  }
  if (nameSpan == null && !_turkish(v) && !_trVerbsN.contains(v)) {
    // "studied Python", "estudié Python", "read Dune": the words after the
    // verb; a book without a book word only with a written title.
    final vi = toks.indexOf(verb);
    var after = _runAfter(text, toks, vi);
    // "read The Hobbit": a written title may begin with its article.
    if (after == null &&
        reads &&
        vi + 2 < toks.length &&
        const {'the', 'a', 'an'}.contains(_fold(toks[vi + 1].text)) &&
        _capital(text, toks[vi + 1].start) &&
        _capital(text, toks[vi + 2].start) &&
        _close(text, toks, vi + 1, vi + 2)) {
      final rest = _runAfter(text, toks, vi + 1);
      if (rest != null) after = (toks[vi + 1].start, rest.$2);
    }
    if (after != null &&
        (!reads || marker != null || _capital(text, after.$1))) {
      nameSpan = after;
    }
    // "45 Minuten Python gelernt".
    if (nameSpan == null && (v == 'gelernt' || v == 'studiert')) {
      nameSpan = _runBefore(text, toks, toks.indexOf(verb));
    }
  }

  // A Turkish "çalıştım" or an English "did" needs a course or book word; a
  // reading verb a title or a book word.
  final own = _ownVerbs.contains(v);
  if (marker == null && !own && !(reads && nameSpan != null)) return null;

  // The minutes: one duration, or hours and minutes side by side.
  final durs = _duration.allMatches(low).toList();
  int? minutes;
  (int, int)? minutesSpan;
  var converted = false;
  // "2h30", "1 saat 30": a number after a time that is no time of its own
  // is never dropped: the minutes are asked.
  final dangling = durs.any((d) {
    final m = RegExp(r'^\s*\d').firstMatch(low.substring(d.end));
    if (m == null) return false;
    final at = d.end + m.end - 1;
    return !durs.any((e) => e.start == at);
  });
  if (!dangling &&
      (durs.length == 1 ||
          (durs.length == 2 && _joined(low, durs[0], durs[1])))) {
    var total = 0.0;
    for (final d in durs) {
      final n = double.tryParse(d.group(1)!.replaceAll(',', '.'));
      if (n == null) {
        total = double.nan;
        break;
      }
      final hours = _hourUnits.contains(d.group(2));
      if (hours) converted = true;
      total += hours ? n * 60 : n;
    }
    final whole = total.isFinite && total == total.roundToDouble();
    // "1.000 dakika" or "1,25 dakika" are never read as something else.
    final plainMinutes = durs.every(
      (d) =>
          _hourUnits.contains(d.group(2)) ||
          !RegExp(r'[.,]').hasMatch(d.group(1)!),
    );
    if (whole && plainMinutes && total > 0 && total <= kStudyMinutesMax) {
      minutes = total.toInt();
      minutesSpan = (durs.first.start, durs.last.end);
    }
  }
  final typeTok = marker ?? verb;
  return StudyReading(
    type: book ? StudyType.book : StudyType.course,
    typeSpan: (typeTok.start, typeTok.end),
    name: nameSpan == null ? null : text.substring(nameSpan.$1, nameSpan.$2),
    nameSpan: nameSpan,
    minutes: minutes,
    minutesSpan: minutesSpan,
    converted: converted,
    durations: durs.length == 2 && _joined(low, durs[0], durs[1])
        ? 1
        : durs.length,
    endsInHours: durs.length == 1 && _hourUnits.contains(durs[0].group(2)),
  );
}

/// A token without the punctuation around it; nothing when it is all
/// punctuation. A token with a sentence mark at its end ends a name run
/// ([_Tok.text] keeps the word only; the mark is checked by the run).
Iterable<_Tok> _trimTok(String text, RegExpMatch m) sync* {
  var s = m.start, e = m.end;
  while (s < e && '([{"“«\''.contains(text[s])) {
    s++;
  }
  while (e > s && ',.;:!?)]}"”»\''.contains(text[e - 1])) {
    e--;
  }
  if (e > s) yield _Tok(text.substring(s, e), s);
}

bool _turkish(String w) =>
    RegExp('[çğıöşü]').hasMatch(w) ||
    w.startsWith('kurs') ||
    w.startsWith('ders') ||
    w.startsWith('kitap') ||
    w.startsWith('kitab') ||
    w.startsWith('eğitim');

bool _isNameWord(String w) {
  final f = _fold(w);
  if (_stop.contains(f) || _studyVerbsN.contains(_norm(f))) return false;
  if (_duration.hasMatch(f) || RegExp(r'^\d').hasMatch(f)) return false;
  if (_courseWord.hasMatch(_norm(f)) || _bookWord.hasMatch(_norm(f))) {
    return false;
  }
  // "Udemy'deki": a word with a Turkish ending is no part of a name.
  if (RegExp("['’]").hasMatch(w)) return false;
  if (_hourUnits.contains(f) ||
      RegExp(
        '^(dakika|dakikalık|dakka|dak|dk|minutes|minute|mins|min|minuten|'
        'minutos|saat|saatlik)\$',
      ).hasMatch(f)) {
    return false;
  }
  return RegExp('[a-z$_letters]').hasMatch(f);
}

/// A Turkish word of place, time or company ("kütüphanede", "okulda",
/// "arkadaşlarla"): no part of the name of the course after it.
final _trCase = RegExp(r'^[a-zçğıöşü]+(d|t)(a|e)n?$|^[a-zçğıöşü]+y?l(a|e)$');

/// Up to four name words right before token [i], no mark between them; in a
/// Turkish sentence a word with a case ending stops them.
(int, int)? _runBefore(
  String text,
  List<_Tok> toks,
  int i, {
  bool turkish = false,
}) {
  var j = i - 1;
  var n = 0;
  while (j >= 0 &&
      n < 4 &&
      _isNameWord(toks[j].text) &&
      !(turkish && _trCase.hasMatch(_fold(toks[j].text))) &&
      _close(text, toks, j, j + 1)) {
    j--;
    n++;
  }
  if (n == 0) return null;
  return (toks[j + 1].start, toks[i - 1].end);
}

/// Up to four name words right after token [i], no mark between them.
(int, int)? _runAfter(String text, List<_Tok> toks, int i) {
  var j = i + 1;
  var n = 0;
  while (j < toks.length &&
      n < 4 &&
      _isNameWord(toks[j].text) &&
      _close(text, toks, j - 1, j)) {
    j++;
    n++;
  }
  if (n == 0) return null;
  return (toks[i + 1].start, toks[j - 1].end);
}

/// Only spaces between token [a] and token [b] (no comma, no dot).
bool _close(String text, List<_Tok> toks, int a, int b) =>
    text.substring(toks[a].end, toks[b].start).trim().isEmpty;

bool _capital(String text, int at) {
  final c = text[at];
  return c != c.toLowerCase() && c == c.toUpperCase();
}

/// "1 saat 20 dakika", "1 hour and 20 minutes": hours then minutes, only
/// space or "and" between.
bool _joined(String low, RegExpMatch a, RegExpMatch b) =>
    _hourUnits.contains(a.group(2)) &&
    !_hourUnits.contains(b.group(2)) &&
    RegExp(r'^\s*(ve|and|und|y)?\s*$').hasMatch(low.substring(a.end, b.start));
