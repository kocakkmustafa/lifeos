/// L2-062 — the measure kind: water, sleep, caffeine, steps, mood and a
/// generic workout said in a story become ONE proposal each, with its value
/// in the unit the screens keep and its day. A missing value, a mood outside
/// 1 to 5 and an open day are asked; nothing is guessed.
library;

import 'dart:math' as math;

import 'package:lifeos/application/story/kinds/health_story_port.dart';
import 'package:lifeos/application/story/story_kind_support.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart'
    show CandidateKind, CaptureCandidate;
import 'package:lifeos/domain/capture/capture_candidate_days.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show CaptureType;
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// L2-156 — the stores a said measure goes to.
enum MeasureStore {
  /// One day entry ([MeasureEntryPort]).
  dayEntry,

  /// The day's one mood, 1 to 5, where the mood screen keeps it
  /// ([MoodEntryPort]).
  dayMood,
}

/// The measures of this kind, with the unit the screens keep.
enum MeasureType {
  water('ml', ValueUnit.ml, CaptureType.water),
  sleep('h', ValueUnit.hours, CaptureType.sleep),
  caffeine('count', ValueUnit.count, CaptureType.caffeine),
  steps('steps', ValueUnit.count, CaptureType.steps),
  mood('score', ValueUnit.score, CaptureType.mood),
  workout('min', ValueUnit.minutes, CaptureType.workout);

  const MeasureType(this.unit, this.valueUnit, this.captureType);
  final String unit;
  final ValueUnit valueUnit;
  final CaptureType captureType;

  static MeasureType? ofCandidate(CandidateKind k) => switch (k) {
    CandidateKind.water => water,
    CandidateKind.sleep => sleep,
    CandidateKind.caffeine => caffeine,
    CandidateKind.steps => steps,
    CandidateKind.mood => mood,
    CandidateKind.workout => workout,
    _ => null,
  };

  /// Where a said measure of this type is stored. Exhaustive on purpose: a
  /// measure the reader learns has no build until it is answered here.
  MeasureStore get store => switch (this) {
    water || sleep || caffeine || steps || workout => MeasureStore.dayEntry,
    mood => MeasureStore.dayMood,
  };

  /// The conversion that turns the written number into the kept unit when
  /// they differ.
  SourceConversion get conversion => switch (this) {
    water => SourceConversion.litresToMl,
    sleep => SourceConversion.minutesToHours,
    workout => SourceConversion.hoursToMinutes,
    _ => SourceConversion.wordsToNumber,
  };
}

class MeasureProposal extends Proposal {
  const MeasureProposal({
    required this.partIndex,
    required this.span,
    required this.type,
    required this.value,
    required this.day,
    required this.writtenAt,
    this.raw = '',
    this.dayPhrase,
    this.storyText = '',
  });

  @override
  String get kindId => MeasureKind.kindId;
  @override
  final int partIndex;
  @override
  final SourceSpan span;
  final MeasureType type;
  final SourcedField value;
  final SourcedField day;
  final DateTime writtenAt;
  final String raw;
  final String? dayPhrase;
  final String storyText;

  Quantity? get quantity => value.value as Quantity?;
  String? get dayValue => day.value as String?;

  @override
  List<SourcedField> get fields => [value, day];

  @override
  CaptureDayPart? get dayPart => raw.isEmpty
      ? null
      : (
          raw: raw,
          record: true,
          document: false,
          ahead: false,
          sleep: type == MeasureType.sleep,
        );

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
      'value' => _copy(value: fix(this.value, value is Quantity)),
      'day' => _copy(day: fix(day, value is String)),
      _ => throw ArgumentError.value(key, 'key'),
    };
  }

  MeasureProposal _copy({SourcedField? value, SourcedField? day}) =>
      MeasureProposal(
        partIndex: partIndex,
        span: span,
        type: type,
        value: value ?? this.value,
        day: day ?? this.day,
        writtenAt: writtenAt,
        raw: raw,
        dayPhrase: dayPhrase,
        storyText: storyText,
      );

  @override
  Map<String, Object?> toJson() => {
    'kind': kindId,
    'type': type.name,
    'part': partIndex,
    'span': [span.start, span.end],
    'value': quantity == null
        ? null
        : {'value': quantity!.value, 'unit': quantity!.unit},
    'day': dayValue,
  };
}

/// The one journaled write of a day entry (health and tracker family). The
/// Hive store needs `GateWrites.hive` with an idempotency key that returns
/// the journal id (wish W1 of requests/L2-038.md); until it is bound the
/// writer answers noGate.
abstract interface class MeasureEntryPort {
  /// ONE journaled write with [c.key] as idempotency key into the scope of
  /// [c.ownerRef]; the result carries the journal id. Refused with error
  /// [kMeasureForeignOwner] when the active scope is not [c.ownerRef]'s and
  /// [kMeasureNoGate] when no gate is bound.
  Future<WriteResult> writeEntry(
    KindWriteContext c, {
    required MeasureType type,
    required Quantity value,
    required String day,
  });

  /// Water of the day (ml) or sleep of the night (h), read by the functions
  /// the Today health tiles use.
  Future<Map<String, num>> total(String ownerRef, String day, MeasureType t);
}

/// The error of a write refused because the active scope is not the owner's.
const kMeasureForeignOwner = 'owner';

/// The error of a write refused because no gate is bound.
const kMeasureNoGate = 'no_gate';

/// L2-154 — the day entry type of a workout read from a health source (the
/// type of a workout without a kind) and the mark in its meta.
const kSourceWorkoutEntryType = 'workout_minutes';
const kHealthEntryFromSource = 'fromSource';

/// The day entry types of a workout (cardio, stretch, the rest); the same
/// as `WorkoutCategory` keeps them (a test holds it).
const kWorkoutEntryTypes = {
  'cardio_minutes',
  'stretch_minutes',
  'workout_minutes',
};

/// A proposal of a source record with its times (a platform workout).
abstract interface class TimedProposal {
  DateTime? get start;
  DateTime? get end;
}

/// A saved workout day entry, as the measure kind compares a workout read
/// from a health source with it.
class SavedWorkoutRecord extends ExistingRecord {
  SavedWorkoutRecord(this.entry)
    : super(
        recordId: entry.recordId,
        kindId: MeasureKind.kindId,
        summary: '${_fmt(entry.value)} min',
      );
  final HealthDayEntry entry;

  static String _fmt(double? v) => v == null
      ? '?'
      : v == v.truncateToDouble()
      ? v.toInt().toString()
      : v.toStringAsFixed(1);
}

/// Two records of one workout rarely agree to the minute (a watch counts
/// from its start): within 2 minutes or a tenth of the longer one.
bool closeWorkoutMinutes(double a, double b) =>
    (a - b).abs() <= math.max(2, math.max(a, b) / 10);

abstract final class MeasureEntryPorts {
  static MeasureEntryPort? current;
}

/// L2-156 — the day's mood, one per day, where the mood screen reads it: of
/// a source record (a Daylio entry) or said in the chat.
abstract interface class MoodEntryPort {
  /// ONE journaled write with [c.key] as idempotency key into the scope of
  /// [c.ownerRef]. A create on a day that has a mood already is refused
  /// (error [kMoodDayTaken]); an update ([c.op]) replaces its value. Errors
  /// as [MeasureEntryPort.writeEntry]. [source] null: the person said it.
  Future<WriteResult> writeMood(
    KindWriteContext c, {
    required int value,
    required String day,
    SourceRecordRef? source,
    String? note,
  });

  /// ONE journaled deletion of a said mood of [day], undoable; the mood it
  /// took the place of stands again. A mood that was changed on the mood
  /// screen since is not the said one: refused.
  Future<WriteResult> removeMood(KindWriteContext c, {required String day});

  /// The mood saved for [ownerRef] on [day]; null when none (or another
  /// owner is active).
  Future<SavedMood?> moodOn(String ownerRef, String day);
}

/// A [MoodEntryPort] that also keeps what is derived from the day's mood.
abstract interface class MoodSettler {
  /// After a write or an undo of the mood of [day]; never throws the write
  /// away.
  Future<void> settleMood(String ownerRef, String day);
}

/// A create refused because the day has a mood already.
const kMoodDayTaken = 'mood_day_taken';

/// A correction or a deletion refused: the day's mood is no longer the one
/// said in the chat.
const kMoodNotSaid = 'mood_not_said';

class SavedMood {
  const SavedMood({
    required this.recordId,
    required this.day,
    required this.value,
    this.source,
    this.said = false,
  });

  /// The day's mood is the one said in the chat, not changed since on the
  /// mood screen or by a file.
  final bool said;
  final String recordId;
  final String day;
  final int value;

  /// The source row it was written from; null for one the person gave.
  final SourceRecordRef? source;
}

abstract final class MoodEntryPorts {
  static MoodEntryPort? current;
}

/// A proposal that carries the words of its record (a Daylio entry's note).
abstract interface class NotedProposal {
  String? get note;
}

/// The day's saved mood as the measure kind compares a source mood with it.
class SavedMoodRecord extends ExistingRecord {
  SavedMoodRecord(this.mood)
    : super(
        recordId: mood.recordId,
        kindId: MeasureKind.kindId,
        summary: 'mood ${mood.value}',
        sourceRef: mood.source,
      );
  final SavedMood mood;
}

class MeasureWriter implements KindWriter {
  MeasureWriter([this._port, this._moods]);
  final MeasureEntryPort? _port;
  final MoodEntryPort? _moods;

  @override
  Future<KindWriteResult> write(Proposal p, KindWriteContext c) async {
    if (p is MeasureProposal && p.type.store == MeasureStore.dayMood) {
      return _writeMood(p, c);
    }
    final port = _port ?? MeasureEntryPorts.current;
    if (port == null) return const KindWriteResult(StoryWriteStatus.noGate);
    if (p is! MeasureProposal) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'kind');
    }
    final q = p.quantity, day = p.dayValue;
    if (q == null || day == null) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'asked');
    }
    final r = await port.writeEntry(c, type: p.type, value: q, day: day);
    if (r.status == WriteStatus.rejected) {
      if (r.error == kMeasureForeignOwner) {
        return const KindWriteResult(StoryWriteStatus.foreignOwner);
      }
      if (r.error == kMeasureNoGate) {
        return const KindWriteResult(StoryWriteStatus.noGate);
      }
    }
    return storyResultOf(r, c.recordId);
  }

  /// The day's mood of the mood screen.
  Future<KindWriteResult> _writeMood(
    MeasureProposal p,
    KindWriteContext c,
  ) async {
    final port = _moods ?? MoodEntryPorts.current;
    if (port == null) return const KindWriteResult(StoryWriteStatus.noGate);
    final q = p.quantity, day = p.dayValue;
    if (q == null || day == null || !MeasureKind._inRange(p.type, q.value)) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'asked');
    }
    final r = c.op == WriteOp.delete
        ? await port.removeMood(c, day: day)
        : await port.writeMood(
            c,
            value: q.value.toInt(),
            day: day,
            source: p.source,
            note: p is NotedProposal ? (p as NotedProposal).note : null,
          );
    if (r.status == WriteStatus.rejected) {
      // A said mood on a day that got one meanwhile: the strip looks again
      // and asks keep or replace.
      if (r.error == kMoodDayTaken && p.source == null) {
        return const KindWriteResult(
          StoryWriteStatus.rejected,
          error: 'exists',
        );
      }
      if (r.error == kMeasureForeignOwner) {
        return const KindWriteResult(StoryWriteStatus.foreignOwner);
      }
      if (r.error == kMeasureNoGate) {
        return const KindWriteResult(StoryWriteStatus.noGate);
      }
    }
    return storyResultOf(r, c.recordId);
  }

  /// A day entry has no derived rows; the day's mood has its place in the
  /// search by meaning.
  @override
  Future<void> settle(String ownerRef, String day) async {
    final Object? port = _moods ?? MoodEntryPorts.current;
    if (port is MoodSettler) await port.settleMood(ownerRef, day);
  }
}

class MeasureTotal implements KindTotal {
  MeasureTotal(this.type, [this._port]);
  final MeasureType type;
  final MeasureEntryPort? _port;

  @override
  String get key => type == MeasureType.water ? 'water.day' : 'sleep.night';

  @override
  Future<Map<String, num>> read(TotalQuery q) async {
    final port = _port ?? MeasureEntryPorts.current;
    return port == null ? const {} : port.total(q.ownerRef, q.day, type);
  }
}

class MeasureKind implements StoryKind, KindDuplicates {
  MeasureKind({
    this._port,
    this.release = KindRelease.off,
    this._entries,
    this._moods,
  });

  static const kindId = 'measure';
  final MeasureEntryPort? _port;

  /// The day's mood of a source record; else [MoodEntryPorts.current].
  final MoodEntryPort? _moods;

  /// Reads the saved day entries; else [HealthStoryPorts.current].
  final HealthStoryPort? _entries;

  @override
  String get id => kindId;
  @override
  int get version => 1;
  @override
  final KindRelease release;
  @override
  Set<MessageRoute> get routes => const {MessageRoute.record};
  @override
  Set<String> get replaces => const {};

  @override
  late final KindWriter writer = MeasureWriter(_port, _moods);

  @override
  late final List<KindTotal> totals = [
    MeasureTotal(MeasureType.water, _port),
    MeasureTotal(MeasureType.sleep, _port),
  ];

  @override
  List<Proposal> propose(StoryPart part, StoryContext ctx) {
    final cands = parseCaptureCandidates(
      part.text,
      now: ctx.now,
      dayFirst: ctx.input.dayFirst,
      languageCode: part.language,
    );
    final out = <Proposal>[];
    var from = 0;
    for (final c in cands) {
      final type = MeasureType.ofCandidate(c.kind);
      if (type == null) continue;
      final at = part.start < 0 ? -1 : placeOf(part.text, c.raw, from);
      if (at >= 0) from = at + c.raw.length;
      // A reading the context put in doubt is never placed: every field is
      // asked.
      final low = c.provenance.confidence <= CaptureCandidate.contextDoubt;
      out.add(_fromCandidate(c, type, part, low ? -1 : at, ctx));
    }
    return out;
  }

  MeasureProposal _fromCandidate(
    CaptureCandidate c,
    MeasureType type,
    StoryPart part,
    int at,
    StoryContext ctx,
  ) {
    final input = ctx.input;
    final placed = part.start >= 0 && at >= 0;
    if (!placed) {
      return MeasureProposal(
        partIndex: part.index,
        span: const SourceSpan(0, 0),
        type: type,
        value: _askedValue(type),
        day: const SourcedField(
          key: 'day',
          spec: DaySpec(),
          checkFields: {SourceField.day},
        ),
        writtenAt: input.writtenAt,
      );
    }
    final start = part.start + at;
    final span = SourceSpan(start, start + c.raw.length);
    final v = captureAmountSure(c, languageCode: part.language, now: ctx.now)
        ? c.amount
        : null;
    final ok = v != null && v.isFinite && v > 0 && _inRange(type, v);
    // A converted value points at the number as written ("2" of "2 litre"
    // for 2000 ml); a value no number reads as gets the whole words.
    final w = ok ? _writtenAs(type, v) : null;
    final place = !ok
        ? null
        : w != null && !readsAsWritten(c.raw, v) && readsAsWritten(c.raw, w)
        ? (numberSpan(c.raw, start, w)!.$1, type.conversion)
        : numberSpan(c.raw, start, v, otherwise: type.conversion);
    return MeasureProposal(
      partIndex: part.index,
      span: span,
      type: type,
      value: ok
          ? SourcedField(
              key: 'value',
              spec: QuantitySpec([type.unit]),
              value: Quantity(v, type.unit),
              span: place?.$1 ?? span,
              conversion: place?.$2 ?? SourceConversion.wordsToNumber,
              checkFields: const {SourceField.amount, SourceField.type},
            )
          : _askedValue(type),
      day: storyDayField(
        (date: null, ask: false, named: false),
        writtenAt: input.writtenAt,
        text: input.text,
        near: start,
      ),
      writtenAt: input.writtenAt,
      raw: c.raw,
      dayPhrase: ctx.dayOf(c.raw, sleep: type == MeasureType.sleep).phrase,
      storyText: input.text,
    );
  }

  SourcedField _askedValue(MeasureType type) => SourcedField(
    key: 'value',
    spec: QuantitySpec([type.unit]),
    checkFields: const {SourceField.amount, SourceField.type},
  );

  static bool _inRange(MeasureType t, double v) => switch (t) {
    MeasureType.mood => v >= 1 && v <= 5 && v == v.truncateToDouble(),
    MeasureType.sleep => v <= 24,
    _ => true,
  };

  @override
  ModelRow toModelRow(Proposal p) {
    final m = p as MeasureProposal;
    final q = m.quantity;
    return ModelRow(
      values: [
        if (q != null)
          ModelValue(
            'value',
            q.value,
            m.type.valueUnit,
            kind: m.type.captureType,
          ),
      ],
      missing: {if (q == null) 'value': SourceField.amount},
      day: parseStoryDay(m.dayValue),
      dayKey: 'day',
    );
  }

  @override
  List<FieldProblem> validate(Proposal p, StoryContext ctx) {
    final m = p as MeasureProposal;
    final q = m.quantity;
    final day = parseStoryDay(m.dayValue);
    final today = DateTime(ctx.now.year, ctx.now.month, ctx.now.day);
    return [
      if (q == null) const FieldProblem('value', 'asked'),
      if (q != null && q.unit != m.type.unit)
        const FieldProblem('value', 'unit'),
      if (q != null && (!q.value.isFinite || q.value <= 0))
        const FieldProblem('value', 'notPositive'),
      if (q != null &&
          q.value.isFinite &&
          q.value > 0 &&
          !_inRange(m.type, q.value))
        FieldProblem(
          'value',
          m.type == MeasureType.mood ? 'moodRange' : 'range',
        ),
      if (m.dayValue == null) const FieldProblem('day', 'asked'),
      if (m.dayValue != null && day == null)
        const FieldProblem('day', 'notADay'),
      if (day != null && day.isAfter(today))
        const FieldProblem('day', 'future'),
    ];
  }

  /// Model rows of the AI path (`health_log` with water or sleep).
  @override
  Proposal? fromModel(
    Map<String, Object?> row,
    int partIndex,
    StoryContext ctx,
  ) {
    if (row['type'] != 'health_log') return null;
    final data = row['data'];
    if (data is! Map) return null;
    MeasureType? type;
    num? v;
    for (final (key, t) in const [
      ('water_ml', MeasureType.water),
      ('sleep_hours', MeasureType.sleep),
    ]) {
      final x = data[key];
      if (x is num) {
        type = t;
        v = x;
        break;
      }
    }
    if (type == null || v == null) return null;
    final input = ctx.input;
    final part = partIndex >= 0 ? ctx.parts[partIndex] : null;
    final value = v.toDouble();
    final placed = part != null && part.start >= 0;
    // The value counts only when the part's words hold it as written or in
    // the unit the kind converts from; otherwise it is asked.
    final written = _writtenAs(type, value);
    final SourceConversion? how = !placed || !value.isFinite || value <= 0
        ? null
        : readsAsWritten(part.text, value)
        ? SourceConversion.asWritten
        : written != null && readsAsWritten(part.text, written)
        ? type.conversion
        : null;
    final place = how == null
        ? null
        : numberSpan(
            part!.text,
            part.start,
            how == SourceConversion.asWritten ? value : written!,
          );
    final date = row['date'];
    final day = date is String && parseStoryDay(date) != null ? date : null;
    return MeasureProposal(
      partIndex: partIndex,
      span: part?.span ?? const SourceSpan(0, 0),
      type: type,
      value: how == null || !_inRange(type, value)
          ? _askedValue(type)
          : SourcedField(
              key: 'value',
              spec: QuantitySpec([type.unit]),
              value: Quantity(value, type.unit),
              span: place?.$1,
              conversion: how,
              checkFields: const {SourceField.amount, SourceField.type},
            ),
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
      dayPhrase: day == null && placed
          ? ctx.dayOf(part.text, sleep: type == MeasureType.sleep).phrase
          : null,
      storyText: input.text,
    );
  }

  // --- L2-154: a workout from a health source and one said in the chat ----

  /// The measure types whose doubles this kind tells (rule 2 of the
  /// strip). A mood of a file is told once the day's mood can be read (the
  /// mood port is bound); without it, it is not offered.
  bool checksDoubles(MeasureType t) =>
      t == MeasureType.workout ||
      (t == MeasureType.mood && (_moods ?? MoodEntryPorts.current) != null);

  /// Workouts saved for [ownerRef] on [day] that were said (not read from a
  /// source): only they can be the same as a workout of a health source.
  /// And the day's mood, when the mood port is bound (L2-156).
  @override
  Future<List<ExistingRecord>> existingOn(String ownerRef, String day) async {
    final port = _entries ?? HealthStoryPorts.current;
    final moods = _moods ?? MoodEntryPorts.current;
    final mood = moods == null ? null : await moods.moodOn(ownerRef, day);
    return [
      if (port != null)
        for (final e in await port.dayEntries(ownerRef, day))
          if (kWorkoutEntryTypes.contains(e.type) &&
              e.meta[kHealthEntryFromSource] != true)
            SavedWorkoutRecord(e),
      if (mood != null) SavedMoodRecord(mood),
    ];
  }

  /// A workout read from a source is the same as a workout said on its day
  /// with close minutes, of any kind (the source does not know the kind).
  /// Two workouts of the source are never the same here: their times tell
  /// them apart ([sameProposal] groups those that overlap).
  ///
  /// A mood (of a source or said) and the day's saved one are the same:
  /// one mood per day, so any saved mood of that day is met as a conflict
  /// (its own written row is known by its source).
  @override
  bool same(Proposal p, ExistingRecord e) {
    if (p is MeasureProposal &&
        p.type == MeasureType.mood &&
        e is SavedMoodRecord) {
      return p.dayValue == e.mood.day;
    }
    if (p is! MeasureProposal ||
        p.source == null ||
        p.type != MeasureType.workout ||
        e is! SavedWorkoutRecord) {
      return false;
    }
    final q = p.quantity, v = e.entry.value;
    return q != null &&
        v != null &&
        p.dayValue == e.entry.day &&
        closeWorkoutMinutes(q.value, v);
  }

  /// Two workouts of a source whose times overlap (the Watch and a phone
  /// app that both recorded one run) are one workout: one item, and one
  /// synced later is known with the written one. Touching is not
  /// overlapping. Measures said in the chat carry no times: never merged
  /// here (unchanged story path).
  @override
  bool sameProposal(Proposal a, Proposal b) {
    if (a is! MeasureProposal ||
        b is! MeasureProposal ||
        a.type != MeasureType.workout ||
        b.type != MeasureType.workout ||
        a is! TimedProposal ||
        b is! TimedProposal) {
      return false;
    }
    final ta = a as TimedProposal, tb = b as TimedProposal;
    final (s1, e1, s2, e2) = (ta.start, ta.end, tb.start, tb.end);
    return s1 != null &&
        e1 != null &&
        s2 != null &&
        e2 != null &&
        s1.isBefore(e2) &&
        s2.isBefore(e1);
  }
}

/// The number as the person would write it when the kept unit differs
/// (2000 ml written as 2 litres, 7 h as 420 minutes, 90 min as 1.5 hours).
double? _writtenAs(MeasureType type, double value) => switch (type) {
  MeasureType.water => value / 1000,
  MeasureType.sleep => value * 60,
  MeasureType.workout => value / 60,
  _ => null,
};
