/// L2-082 — the routine kind: "sabah yürüyüşümü yaptım", "I meditated for 20
/// minutes", "skipped yoga today" become ONE log of a routine the owner has,
/// on the story's day; "her sabah 10 dakika meditasyon yapacağım", "every
/// evening stretch" become ONE new routine.
///
/// The routine of a log is found by its name's words ([KindPrepare]): every
/// word of exactly one routine's name stands in the sentence (same word or
/// same stem), else every naming word of the sentence stands in exactly one
/// routine's name. No routine or two: the routine field is asked (the person
/// names it on the strip, matched again by its whole name); a log is never
/// written to a guessed routine and no routine is made from a log sentence.
///
/// Meditation: a meditation is a log of the owner's meditation routine (the
/// routines store; the meditation and breathing screens store nothing). Its
/// minutes are the log's value, only when the words say them; a duration
/// without digits is asked, never guessed.
///
/// One tap, one event: one choose writes one log row; the same day of the
/// same routine already done (or, for a skip, logged at all) is answered as
/// the existing log, never a second row. The day is read from the story's
/// own time ([StoryInput.writtenAt]), never from the time of the choose.
///
/// Notifications are not part of the write: a reminder time in the words is
/// kept as the routine's own `metadata.reminderTime` (the reminder service
/// schedules it at its next rehydrate); nothing in this kind, its port or its
/// writes asks for a permission or schedules a notice, so a refused
/// permission can never block or roll back a write.
library;

export 'package:lifeos/application/story/kinds/routine_reading.dart';

import 'package:lifeos/application/story/circumflex.dart';
import 'package:lifeos/application/story/kinds/routine_reading.dart';
import 'package:lifeos/application/story/kinds/saved_row_change.dart';
import 'package:lifeos/application/story/story_history.dart' show savedField;
import 'package:lifeos/application/story/story_kind_support.dart';
import 'package:lifeos/domain/capture/capture_candidate_days.dart';
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// Longest routine name kept.
const kRoutineNameMax = 80;

/// One log is at most a day long, in whole minutes.
const kRoutineMinutesMax = 1440;

/// Error of the port when the active scope is not the write's owner.
const kRoutineForeignOwner = 'owner';

const _askedRoutine = SourcedField(
  key: 'routine',
  spec: TextSpec(maxLength: kRoutineNameMax),
);
const _minutesSpec = QuantitySpec(['min']);
const _stateSpec = ChoiceSpec([
  'storyRoutineStateDone',
  'storyRoutineStateSkipped',
]);
const _freqSpec = ChoiceSpec([
  'storyRoutineFreqDaily',
  'storyRoutineFreqWeekdays',
  'storyRoutineFreqDays',
]);

SourcedField _fix(SourcedField f, Object? value, bool ok) => SourcedField(
  key: f.key,
  spec: f.spec,
  value: ok ? value : null,
  conversion: SourceConversion.confirmed,
  checkFields: f.checkFields,
);

bool _minutesOk(Object? v) => v is Quantity && v.unit == 'min';

/// The minutes field of [m] in the story ([o] = start of the part); null
/// when no duration is said.
SourcedField? _minutesField(RoutineMinutes? m, int o) {
  if (m == null) return null;
  final s = m.span;
  return SourcedField(
    key: 'minutes',
    spec: _minutesSpec,
    value: m.minutes == null ? null : Quantity(m.minutes!.toDouble(), 'min'),
    span: s == null ? null : SourceSpan(o + s.$1, o + s.$2),
    conversion: m.fromHours
        ? SourceConversion.hoursToMinutes
        : SourceConversion.asWritten,
    checkFields: const {SourceField.amount},
  );
}

SourcedField? _savedMinutes(int? n) => n == null
    ? null
    : savedField('minutes', _minutesSpec, Quantity(n.toDouble(), 'min'));

int? _wholeMinutes(SourcedField? f) {
  final q = f?.value;
  if (q is! Quantity || q.unit != 'min' || q.value != q.value.roundToDouble()) {
    return null;
  }
  return q.value.toInt();
}

// --- proposals ---------------------------------------------------------------

/// A log of a routine the owner has.
class RoutineLogProposal extends Proposal {
  const RoutineLogProposal({
    required this.partIndex,
    required this.span,
    required this.routine,
    required this.state,
    required this.day,
    required this.writtenAt,
    this.minutes,
    this.routineId,
    this.words = const [],
    this.raw = '',
    this.dayPhrase,
    this.storyText = '',
    this.wordsAt,
  });

  /// A saved log as the history corrects it; [minutes] only when the log
  /// holds a whole number of them.
  factory RoutineLogProposal.saved(SavedRoutineLog log, DateTime now) =>
      RoutineLogProposal(
        partIndex: 0,
        span: const SourceSpan(0, 0),
        routine: savedField(
          'routine',
          const TextSpec(maxLength: kRoutineNameMax),
          log.routine,
        ),
        state: savedField('state', _stateSpec, log.state?.option),
        day: savedField('day', const DaySpec(), log.day),
        minutes: _savedMinutes(log.minutes),
        routineId: log.routineId,
        writtenAt: now,
      );

  @override
  String get kindId => RoutineKind.kindId;
  @override
  final int partIndex;
  @override
  final SourceSpan span;

  /// The naming words in the story.
  final SourceSpan? wordsAt;

  /// The routine (value: its saved name), its span the naming words.
  final SourcedField routine;
  final SourcedField state;
  final SourcedField day;
  final DateTime writtenAt;

  /// Only when the words said a duration.
  final SourcedField? minutes;

  /// The owner's routine found by [KindPrepare].
  final String? routineId;

  /// Naming words (folded).
  final List<String> words;
  final String raw;
  final String? dayPhrase;
  final String storyText;

  RoutineLogState? get logState => RoutineLogState.ofOption(state.value);
  String? get dayValue => day.value as String?;
  String? get routineName => routine.value as String?;

  /// The routine was named by hand (matched by its whole name).
  bool get namedByHand => routine.conversion == SourceConversion.confirmed;

  @override
  List<SourcedField> get fields => [routine, state, day, ?minutes];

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
  Proposal withField(String key, Object? value) => switch (key) {
    'routine' => _copy(
      routine: _fix(routine, value, value is String && value.trim().isNotEmpty),
      clearRoutine: true,
    ),
    'state' => _copy(
      state: _fix(state, value, RoutineLogState.ofOption(value) != null),
    ),
    'day' => _copy(day: _fix(day, value, value is String)),
    'minutes' => _copy(
      minutes: _fix(
        minutes ?? const SourcedField(key: 'minutes', spec: _minutesSpec),
        value,
        _minutesOk(value),
      ),
    ),
    _ => throw ArgumentError.value(key, 'key'),
  };

  /// The same proposal on routine [id] named [name] (null: none found).
  RoutineLogProposal matched(String? id, String? name) => _copy(
    routine: id == null
        ? (namedByHand ? routine : _askedRoutine)
        : SourcedField(
            key: 'routine',
            spec: routine.spec,
            value: name,
            span: namedByHand ? null : _wordsSpan,
            conversion: namedByHand
                ? SourceConversion.confirmed
                : SourceConversion.asWritten,
          ),
    routineId: id,
    clearRoutine: true,
  );

  /// The words that named the routine (kept from propose).
  SourceSpan? get _wordsSpan => wordsAt;

  RoutineLogProposal _copy({
    SourcedField? routine,
    SourcedField? state,
    SourcedField? day,
    SourcedField? minutes,
    String? routineId,
    bool clearRoutine = false,
  }) => RoutineLogProposal(
    partIndex: partIndex,
    span: span,
    routine: routine ?? this.routine,
    state: state ?? this.state,
    day: day ?? this.day,
    writtenAt: writtenAt,
    minutes: minutes ?? this.minutes,
    routineId: clearRoutine ? routineId : (routineId ?? this.routineId),
    words: words,
    raw: raw,
    dayPhrase: dayPhrase,
    storyText: storyText,
    wordsAt: _wordsSpan,
  );

  @override
  Map<String, Object?> toJson() => {
    'kind': kindId,
    'mode': 'log',
    'part': partIndex,
    'span': [span.start, span.end],
    'routineId': routineId,
    'state': logState?.name,
    'day': dayValue,
    'minutes': _wholeMinutes(minutes),
  };
}

/// A new routine.
class RoutinePlanProposal extends Proposal {
  const RoutinePlanProposal({
    required this.partIndex,
    required this.span,
    required this.name,
    required this.frequency,
    this.days,
    this.minutes,
    this.time,
    this.keepsFrequency = false,
  });

  /// A saved routine as the history corrects it: minutes and time only when
  /// it has them. The days choice is offered only where days are set, there
  /// is no form for them.
  factory RoutinePlanProposal.saved(SavedRoutine r) => RoutinePlanProposal(
    partIndex: 0,
    span: const SourceSpan(0, 0),
    name: savedField(
      'name',
      const TextSpec(maxLength: kRoutineNameMax),
      r.name,
    ),
    frequency: savedField(
      'frequency',
      r.frequency == RoutineFrequency.days
          ? _freqSpec
          : const ChoiceSpec([
              'storyRoutineFreqDaily',
              'storyRoutineFreqWeekdays',
            ]),
      r.frequency?.option,
    ),
    days: r.frequency == RoutineFrequency.days
        ? savedField('days', const TextSpec(maxLength: 20), r.days)
        : null,
    minutes: _savedMinutes(r.minutes),
    time: r.time == null ? null : savedField('time', const TimeSpec(), r.time),
    keepsFrequency: r.frequency == null,
  );

  /// The saved routine repeats in a way this kind has no words for: it
  /// stays as it is until another one is chosen.
  final bool keepsFrequency;

  @override
  String get kindId => RoutineKind.kindId;
  @override
  final int partIndex;
  @override
  final SourceSpan span;
  final SourcedField name;
  final SourcedField frequency;

  /// Weekdays (value: List<int>, 1 = Monday) for the days frequency.
  final SourcedField? days;
  final SourcedField? minutes;

  /// 'HH:mm' only when said.
  final SourcedField? time;

  String? get nameValue => name.value as String?;
  RoutineFrequency? get freq => RoutineFrequency.ofOption(frequency.value);
  List<int> get dayList {
    final v = days?.value;
    return v is List<int> ? v : const [];
  }

  String? get timeValue => time?.value as String?;

  @override
  List<SourcedField> get fields => [name, frequency, ?days, ?minutes, ?time];

  @override
  Proposal withField(String key, Object? value) => switch (key) {
    'name' => _copy(
      name: _fix(name, value, value is String && value.trim().isNotEmpty),
    ),
    'frequency' => _copy(
      frequency: _fix(
        frequency,
        value,
        RoutineFrequency.ofOption(value) != null,
      ),
    ),
    'days' => _copy(
      days: _fix(
        days ?? const SourcedField(key: 'days', spec: TextSpec(maxLength: 20)),
        value,
        value is List<int> &&
            value.isNotEmpty &&
            value.every((d) => d >= 1 && d <= 7),
      ),
    ),
    'minutes' => _copy(
      minutes: _fix(
        minutes ?? const SourcedField(key: 'minutes', spec: _minutesSpec),
        value,
        _minutesOk(value),
      ),
    ),
    'time' => _copy(
      time: _fix(
        time ?? const SourcedField(key: 'time', spec: TimeSpec()),
        value,
        value is String && _hhmm(value),
      ),
    ),
    _ => throw ArgumentError.value(key, 'key'),
  };

  RoutinePlanProposal _copy({
    SourcedField? name,
    SourcedField? frequency,
    SourcedField? days,
    SourcedField? minutes,
    SourcedField? time,
  }) => RoutinePlanProposal(
    partIndex: partIndex,
    span: span,
    name: name ?? this.name,
    frequency: frequency ?? this.frequency,
    days: days ?? this.days,
    minutes: minutes ?? this.minutes,
    time: time ?? this.time,
    keepsFrequency: keepsFrequency,
  );

  @override
  Map<String, Object?> toJson() => {
    'kind': kindId,
    'mode': 'plan',
    'part': partIndex,
    'span': [span.start, span.end],
    'name': nameValue,
    'frequency': freq?.name,
    'days': dayList,
    'minutes': _wholeMinutes(minutes),
    'time': timeValue,
  };
}

bool _hhmm(String v) {
  final m = RegExp(r'^(\d{2}):(\d{2})$').firstMatch(v);
  return m != null &&
      int.parse(m.group(1)!) < 24 &&
      int.parse(m.group(2)!) < 60;
}

/// A routine of the owner, as the routines store reads it.
class RoutineRecord {
  const RoutineRecord({required this.id, required this.name});
  final String id;
  final String name;
}

/// A log of a day, as the routines store reads it.
class RoutineLogRecord extends ExistingRecord {
  const RoutineLogRecord({
    required super.recordId,
    required this.routineId,
    required this.routineName,
    required this.day,
    required this.completed,
    required this.skipped,
  }) : super(kindId: RoutineKind.kindId, summary: routineName);
  final String routineId;
  final String routineName;
  final String day;
  final bool completed;
  final bool skipped;
}

// --- port, writer, totals ----------------------------------------------------

/// The routines store seen from the story: one journaled write through
/// [KindWriteContext.gate] and the reads the routines screens use. It has no
/// notification scheduler: nothing here asks for a permission.
abstract interface class RoutineStoryPort {
  /// ONE journaled log row of routine [routineId] of [c.ownerRef] on [day]
  /// (`completed` for done, `skipped` for skipped, [minutes] as its value).
  /// The same day already done (a skip: logged at all) is answered as that
  /// log (applied, duplicate). Rejected 'owner' when the scope differs.
  Future<RoutineWriteAnswer> writeLog(
    KindWriteContext c, {
    required String routineId,
    required String day,
    required RoutineLogState state,
    int? minutes,
  });

  /// ONE journaled new routine. An active routine of that name is answered
  /// as itself (applied, duplicate).
  Future<RoutineWriteAnswer> createRoutine(
    KindWriteContext c, {
    required String name,
    required RoutineFrequency frequency,
    List<int> days = const [],
    int? minutes,
    String? time,
  });

  /// Active routines of [ownerRef]; empty for an owner who is not active.
  Future<List<RoutineRecord>> routines(String ownerRef);

  /// Logs of [day] (not deleted) of [ownerRef].
  Future<List<RoutineLogRecord>> logsOn(String ownerRef, String day);

  /// The screens' numbers of [day]: 'done' (distinct routines done, the
  /// day summary's count), 'skipped', 'min' (log values), 'active'.
  Future<Map<String, num>> numbersOn(String ownerRef, String day);
}

/// A saved log as the history reads it; [minutes] null when it has none or
/// not a whole number of them.
typedef SavedRoutineLog = ({
  String routineId,
  String routine,
  RoutineLogState? state,
  String day,
  int? minutes,
});

/// A saved routine as the history reads it; [frequency] null when this kind
/// has no word for how it repeats.
typedef SavedRoutine = ({
  String name,
  RoutineFrequency? frequency,
  List<int> days,
  int? minutes,
  String? time,
});

/// What a routines store offers the history beside its port. A port without
/// it takes no correction and no deletion.
abstract interface class RoutineStoryEditor {
  /// The standing log [logId] of a standing routine of [ownerRef], or null.
  Future<SavedRoutineLog?> savedLog(String ownerRef, String logId);

  /// The standing routine [routineId] of [ownerRef], or null.
  Future<SavedRoutine?> savedRoutine(String ownerRef, String routineId);

  /// The log [c.recordId] with these values; its note stays, and its
  /// minutes when [minutes] is null. Rejected 'exists' when its routine has
  /// another log on the new day.
  Future<WriteResult> amendLog(
    KindWriteContext c, {
    required String day,
    required RoutineLogState state,
    int? minutes,
  });

  /// The routine [c.recordId] with these values; a null one stays as saved.
  /// Rejected 'exists' when another active routine has the name.
  Future<WriteResult> amendRoutine(
    KindWriteContext c, {
    required String name,
    RoutineFrequency? frequency,
    List<int> days = const [],
    int? minutes,
    String? time,
  });

  /// Marks the log or the routine [c.recordId] deleted.
  Future<WriteResult> removeLog(KindWriteContext c);
  Future<WriteResult> removeRoutine(KindWriteContext c);
}

/// The port's answer: the gate's result, and for a day already logged (a
/// routine of that name already there) the saved record met; then nothing
/// was written and the item gets no journal id of its own.
class RoutineWriteAnswer {
  const RoutineWriteAnswer(this.result, {this.existing});
  final WriteResult result;
  final String? existing;
}

/// The port the app binds when the kind is turned on (release step).
abstract final class RoutineStoryPorts {
  static RoutineStoryPort? current;
}

class RoutineWriter implements KindWriter {
  RoutineWriter([this._port]);
  final RoutineStoryPort? _port;

  static const _asked = KindWriteResult(
    StoryWriteStatus.rejected,
    error: 'asked',
  );

  @override
  Future<KindWriteResult> write(Proposal p, KindWriteContext c) async {
    final port = _port ?? RoutineStoryPorts.current;
    if (port == null) return const KindWriteResult(StoryWriteStatus.noGate);
    // Only the history changes a saved log or routine; the strip's replace
    // is no part of this kind.
    if (c.op != WriteOp.create) {
      return c.correction ? _change(port, p, c) : _asked;
    }
    final RoutineWriteAnswer a;
    if (p is RoutineLogProposal) {
      final id = p.routineId, state = p.logState, day = p.dayValue;
      final mins = _wholeMinutes(p.minutes);
      if (id == null ||
          state == null ||
          parseStoryDay(day) == null ||
          (p.minutes != null &&
              (mins == null || mins <= 0 || mins > kRoutineMinutesMax))) {
        return _asked;
      }
      a = await port.writeLog(
        c,
        routineId: id,
        day: day!,
        state: state,
        minutes: mins,
      );
    } else if (p is RoutinePlanProposal) {
      final name = p.nameValue?.trim(), freq = p.freq;
      final mins = _wholeMinutes(p.minutes);
      if (name == null ||
          name.isEmpty ||
          name.length > kRoutineNameMax ||
          freq == null ||
          (freq == RoutineFrequency.days && p.dayList.isEmpty) ||
          (p.minutes != null &&
              (mins == null || mins <= 0 || mins > kRoutineMinutesMax)) ||
          (p.time != null && p.timeValue == null)) {
        return _asked;
      }
      a = await port.createRoutine(
        c,
        name: name,
        frequency: freq,
        days: switch (freq) {
          RoutineFrequency.daily => const [],
          RoutineFrequency.weekdays => const [1, 2, 3, 4, 5],
          RoutineFrequency.days => p.dayList,
        },
        minutes: mins,
        time: p.timeValue,
      );
    } else {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'kind');
    }
    final existing = a.existing;
    if (existing != null) {
      // Already logged (or there): the saved record, with no journal id of
      // this item's own, so its undo changes nothing.
      return KindWriteResult(StoryWriteStatus.duplicate, recordId: existing);
    }
    final r = a.result;
    if (r.status == WriteStatus.rejected && r.error == kRoutineForeignOwner) {
      return const KindWriteResult(StoryWriteStatus.foreignOwner);
    }
    // The main database gate rolls a failed write back whole.
    final out = storyResultOf(r, c.recordId, failedLeavesNoRow: true);
    return out;
  }

  /// A correction or a deletion of the record [c] names.
  Future<KindWriteResult> _change(
    Object port,
    Proposal p,
    KindWriteContext c,
  ) async {
    if (port is! RoutineStoryEditor || !namesStandingRow(c)) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'op');
    }
    final delete = c.op == WriteOp.delete;
    final WriteResult r;
    if (p is RoutineLogProposal) {
      final state = p.logState, day = p.dayValue;
      if (delete) {
        r = await port.removeLog(c);
      } else if (state == null ||
          day == null ||
          parseStoryDay(day) == null ||
          !_minutesFit(p.minutes)) {
        return _asked;
      } else {
        r = await port.amendLog(
          c,
          day: day,
          state: state,
          minutes: _wholeMinutes(p.minutes),
        );
      }
    } else if (p is RoutinePlanProposal) {
      final name = p.nameValue?.trim(), freq = p.freq;
      if (delete) {
        r = await port.removeRoutine(c);
      } else if (name == null ||
          name.isEmpty ||
          name.length > kRoutineNameMax ||
          (freq == null && !p.keepsFrequency) ||
          (freq == RoutineFrequency.days && p.dayList.isEmpty) ||
          !_minutesFit(p.minutes) ||
          (p.time != null && p.timeValue == null)) {
        return _asked;
      } else {
        r = await port.amendRoutine(
          c,
          name: name,
          frequency: freq,
          days: p.dayList,
          minutes: _wholeMinutes(p.minutes),
          time: p.timeValue,
        );
      }
    } else {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'kind');
    }
    return savedRowResult(r, c, foreignOwner: kRoutineForeignOwner);
  }

  static bool _minutesFit(SourcedField? f) {
    final m = _wholeMinutes(f);
    return f == null || (m != null && m > 0 && m <= kRoutineMinutesMax);
  }

  /// A routine log has no derived rows.
  @override
  Future<void> settle(String ownerRef, String day) async {}
}

/// One number of the routines screens for a day.
class RoutineTotal implements KindTotal {
  RoutineTotal(this._part, this._unit, [this._port]);
  final String _part;
  final String _unit;
  final RoutineStoryPort? _port;

  @override
  String get key => 'routine.$_part';

  @override
  Future<Map<String, num>> read(TotalQuery q) async {
    final port = _port ?? RoutineStoryPorts.current;
    if (port == null) return const {};
    final n = (await port.numbersOn(q.ownerRef, q.day))[_part] ?? 0;
    return n == 0 ? const {} : {_unit: n};
  }
}

// --- the kind ----------------------------------------------------------------

class RoutineKind implements StoryKind, KindDuplicates, KindPrepare {
  RoutineKind({RoutineStoryPort? port, this.release = KindRelease.off})
    // The parameter is public, the field is private.
    // ignore: prefer_initializing_formals
    : _port = port;

  static const kindId = 'routine';
  final RoutineStoryPort? _port;

  @override
  String get id => kindId;
  @override
  int get version => 1;
  @override
  final KindRelease release;

  /// Records (a log; "every evening stretch" is routed as a record) and
  /// plans (a new routine).
  @override
  Set<MessageRoute> get routes => const {
    MessageRoute.plan,
    MessageRoute.record,
  };

  /// Nothing replaced: on the same words a done task and a routine log are
  /// alternatives of ONE item (one write, the one the person shows).
  @override
  Set<String> get replaces => const {};

  @override
  late final KindWriter writer = RoutineWriter(_port);

  @override
  late final List<KindTotal> totals = [
    RoutineTotal('done', 'count', _port),
    RoutineTotal('skipped', 'count', _port),
    RoutineTotal('min', 'min', _port),
    RoutineTotal('active', 'count', _port),
  ];

  @override
  List<Proposal> propose(StoryPart part, StoryContext ctx) => _read(part, ctx);

  /// A new routine, or one log per clause with its own verb.
  List<Proposal> _read(StoryPart part, StoryContext ctx) {
    if (part.start < 0 || !routes.contains(part.route)) return const [];
    final plan = readRoutinePlan(part.text);
    if (plan != null) return [_plan(part, plan)];
    if (part.route != MessageRoute.record) return const [];
    return [for (final r in readRoutineLogs(part.text)) _log(part, ctx, r)];
  }

  RoutineLogProposal _log(
    StoryPart part,
    StoryContext ctx,
    RoutineLogReading r,
  ) {
    final o = part.start;
    final w = ctx.input.writtenAt;
    final words = SourceSpan(o + r.wordsSpan.$1, o + r.wordsSpan.$2);
    return RoutineLogProposal(
      partIndex: part.index,
      span: SourceSpan(o + r.clause.$1, o + r.clause.$2),
      routine: _askedRoutine,
      state: SourcedField(
        key: 'state',
        spec: _stateSpec,
        value: r.state.option,
        span: SourceSpan(o + r.stateSpan.$1, o + r.stateSpan.$2),
      ),
      day: storyDayField(
        (date: null, ask: false, named: false),
        writtenAt: w,
        text: ctx.input.text,
        near: o,
      ),
      writtenAt: w,
      minutes: _minutesField(r.minutes, o),
      words: r.words,
      raw: part.text,
      dayPhrase: ctx.dayOf(part.text).phrase,
      storyText: ctx.input.text,
      wordsAt: words,
    );
  }

  RoutinePlanProposal _plan(StoryPart part, RoutinePlanReading r) {
    final o = part.start;
    SourceSpan at(RoutineSpan s) => SourceSpan(o + s.$1, o + s.$2);
    final f = r.frequency;
    return RoutinePlanProposal(
      partIndex: part.index,
      span: part.span!,
      name: SourcedField(
        key: 'name',
        spec: const TextSpec(maxLength: kRoutineNameMax),
        value: r.name,
        span: at(r.nameSpan),
        checkFields: const {SourceField.type},
      ),
      frequency: SourcedField(
        key: 'frequency',
        spec: _freqSpec,
        value: f?.option,
        span: f == null || r.frequencySpan == null
            ? null
            : at(r.frequencySpan!),
      ),
      days: f == RoutineFrequency.days
          ? SourcedField(
              key: 'days',
              spec: const TextSpec(maxLength: 20),
              value: r.days,
              span: at(r.frequencySpan!),
            )
          : null,
      minutes: _minutesField(r.minutes, o),
      time: r.timeSpan == null
          ? null
          : SourcedField(
              key: 'time',
              spec: const TimeSpec(),
              value: r.time,
              span: r.time == null ? null : at(r.timeSpan!),
              checkFields: const {SourceField.time},
            ),
    );
  }

  @override
  ModelRow toModelRow(Proposal p) {
    if (p is RoutinePlanProposal) {
      final m = _wholeMinutes(p.minutes);
      return ModelRow(
        values: [
          if (m != null) ModelValue('minutes', m.toDouble(), ValueUnit.minutes),
        ],
        names: {'name': ?p.nameValue},
        times: {'time': ?p.timeValue},
        missing: {if (p.nameValue == null) 'name': SourceField.type},
        checkDay: false,
      );
    }
    final l = p as RoutineLogProposal;
    final m = _wholeMinutes(l.minutes);
    final at = l._wordsSpan;
    return ModelRow(
      values: [
        if (m != null) ModelValue('minutes', m.toDouble(), ValueUnit.minutes),
      ],
      // The naming words as written (the saved name may differ in endings).
      names: {
        if (at != null && at.end <= l.storyText.length)
          'routine': at.of(l.storyText),
      },
      day: parseStoryDay(l.dayValue),
      dayKey: 'day',
    );
  }

  @override
  List<FieldProblem> validate(Proposal p, StoryContext ctx) {
    final w = ctx.input.writtenAt;
    final today = DateTime(w.year, w.month, w.day);
    List<FieldProblem> minutesProblems(SourcedField? f) {
      if (f == null) return const [];
      final q = f.value;
      if (q == null) return const [FieldProblem('minutes', 'asked')];
      final m = _wholeMinutes(f);
      return [
        if (m == null || m <= 0 || m > kRoutineMinutesMax)
          const FieldProblem('minutes', 'range'),
      ];
    }

    if (p is RoutinePlanProposal) {
      final name = p.nameValue?.trim();
      return [
        if (name == null || name.isEmpty) const FieldProblem('name', 'asked'),
        if (name != null && name.length > kRoutineNameMax)
          const FieldProblem('name', 'tooLong'),
        if (p.freq == null && !p.keepsFrequency)
          const FieldProblem('frequency', 'asked'),
        if (p.freq == RoutineFrequency.days && p.dayList.isEmpty)
          const FieldProblem('days', 'asked'),
        ...minutesProblems(p.minutes),
        if (p.time != null && p.timeValue == null)
          const FieldProblem('time', 'notATime'),
      ];
    }
    final l = p as RoutineLogProposal;
    final day = parseStoryDay(l.dayValue);
    return [
      if (l.routineId == null) const FieldProblem('routine', 'asked'),
      if (l.logState == null) const FieldProblem('state', 'asked'),
      if (l.dayValue == null) const FieldProblem('day', 'asked'),
      if (l.dayValue != null && day == null)
        const FieldProblem('day', 'notADay'),
      // The story's own day, not the clock now.
      if (day != null && day.isAfter(today))
        const FieldProblem('day', 'future'),
      ...minutesProblems(l.minutes),
    ];
  }

  /// Model rows: `routine` (data `routine`, `state` done|skipped, `minutes`)
  /// and `routine_new` (data `name`). A row counts only where the part's own
  /// words read the same way; its values are the words' (a name or minutes
  /// the words do not hold are asked).
  @override
  Proposal? fromModel(
    Map<String, Object?> row,
    int partIndex,
    StoryContext ctx,
  ) {
    final type = row['type'];
    if (type != 'routine' && type != 'routine_new') return null;
    final data = row['data'];
    if (data is! Map) return null;
    if (partIndex < 0) {
      final readable = [
        for (final p in ctx.parts)
          if (_read(p, ctx).isNotEmpty) p.index,
      ];
      if (readable.length != 1) return null;
      partIndex = readable.single;
    }
    if (partIndex >= ctx.parts.length) return null;
    final read = _read(ctx.parts[partIndex], ctx);
    if (type == 'routine_new') {
      final p = read.length == 1 ? read.single : null;
      if (p is! RoutinePlanProposal) return null;
      final name = data['name'];
      return name is String &&
              routineNameKey(name) == routineNameKey(p.nameValue ?? '')
          ? p
          : p._copy(
              name: const SourcedField(
                key: 'name',
                spec: TextSpec(maxLength: kRoutineNameMax),
                checkFields: {SourceField.type},
              ),
            );
    }
    final state = switch (data['state']) {
      'done' => RoutineLogState.done,
      'skipped' => RoutineLogState.skipped,
      _ => null,
    };
    // The one clause of that state; two of it: not placed, nothing.
    final logs = [
      for (final x in read)
        if (x is RoutineLogProposal && x.logState == state) x,
    ];
    if (state == null || logs.length != 1) return null;
    final p = logs.single;
    final m = data['minutes'];
    final said = _wholeMinutes(p.minutes);
    if (m != null && (m is! num || said == null || m != said)) {
      // Minutes the words do not say: asked, never the model's number.
      return p._copy(
        minutes: const SourcedField(key: 'minutes', spec: _minutesSpec),
      );
    }
    return p;
  }

  // --- the routine a log belongs to ---

  @override
  Future<Proposal> prepare(Proposal p, String ownerRef) async {
    if (p is! RoutineLogProposal) return p;
    final port = _port ?? RoutineStoryPorts.current;
    if (port == null) return p.matched(null, null);
    final all = await port.routines(ownerRef);
    // Run again (at choose): the routine the person saw stays while it is
    // still one of the owner's; gone, it is asked (never another one).
    final shown = p.routineId;
    if (shown != null) {
      return all.any((r) => r.id == shown) ? p : p.matched(null, null);
    }
    if (p.namedByHand) {
      final hits = namedBy(
        all,
        p.routineName ?? '',
        nameOf: (r) => r.name,
        key: routineNameKey,
      );
      return hits.length == 1
          ? p.matched(hits.single.id, hits.single.name)
          : p.matched(null, null);
    }
    final hit = matchRoutine(p.words, all);
    return p.matched(hit?.id, hit?.name);
  }

  // --- the same log from another path ---

  @override
  Future<List<ExistingRecord>> existingOn(String ownerRef, String day) async {
    final port = _port ?? RoutineStoryPorts.current;
    if (port == null) return const [];
    return port.logsOn(ownerRef, day);
  }

  /// A log of the same routine on that day: done meets a done log, a skip
  /// meets any log (the screens count one per day).
  @override
  bool same(Proposal p, ExistingRecord e) {
    if (p is! RoutineLogProposal || e is! RoutineLogRecord) return false;
    final state = p.logState;
    return p.routineId != null &&
        p.routineId == e.routineId &&
        p.dayValue == e.day &&
        state != null &&
        (state == RoutineLogState.skipped || e.completed);
  }

  @override
  bool sameProposal(Proposal a, Proposal b) {
    if (a is RoutineLogProposal && b is RoutineLogProposal) {
      return a.routineId != null &&
          a.routineId == b.routineId &&
          a.logState != null &&
          a.logState == b.logState &&
          a.dayValue != null &&
          a.dayValue == b.dayValue;
    }
    if (a is RoutinePlanProposal && b is RoutinePlanProposal) {
      final x = a.nameValue, y = b.nameValue;
      return x != null && y != null && routineNameKey(x) == routineNameKey(y);
    }
    return false;
  }
}

/// The ONE routine [words] name: its name has exactly these words; else
/// every naming word stands in its name ("walk" in "Evening walk"). A word
/// beyond the name ("koşu bandında yürüdüm" for "Koşu") never matches. None
/// or two: null.
RoutineRecord? matchRoutine(List<String> words, List<RoutineRecord> all) {
  final strict = [
    for (final r in all)
      if (routineWordsIn(routineWordsOf(r.name), words) &&
          routineWordsIn(words, routineWordsOf(r.name)))
        r,
  ];
  if (strict.length == 1) return strict.single;
  if (strict.length > 1) return null;
  final loose = [
    for (final r in all)
      if (routineWordsIn(words, routineWordsOf(r.name))) r,
  ];
  return loose.length == 1 ? loose.single : null;
}
