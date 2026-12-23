/// L2-075 — the workout kind: a workout said in a story becomes ONE proposal
/// per activity, with its kind (cardio, stretch, strength or other) read from
/// the activity's own words, its minutes only when a time was said, and its
/// day. Cardio and stretch are separate proposals and separate day entries;
/// on the same words it replaces the generic workout of the measure kind.
/// Two sources of the same workout (typed and a watch) become one item.
/// Nothing is guessed: no time said = minutes asked; a number without a time
/// unit is not minutes.
library;

import 'dart:math' as math;

import 'package:lifeos/application/story/kinds/health_story_port.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_kind_support.dart';
import 'package:lifeos/domain/capture/capture_candidate_days.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show splitCaptureSegments;
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';

/// The kinds of a workout the health screens keep apart.
enum WorkoutCategory {
  cardio('storyWorkoutCardio', 'cardio_minutes', 'cardio.day'),
  stretch('storyWorkoutStretch', 'stretch_minutes', 'stretch.day'),
  strength('storyWorkoutStrength', 'workout_minutes', 'workout.day'),
  other('storyWorkoutOther', 'workout_minutes', 'workout.day');

  const WorkoutCategory(this.option, this.entryType, this.totalKey);

  /// The l10n key of the choice the strip shows.
  final String option;

  /// The day entry type it is kept as (Today counts cardio and stretch
  /// minutes by these types).
  final String entryType;
  final String totalKey;

  static WorkoutCategory? ofOption(Object? o) {
    for (final c in values) {
      if (c.option == o) return c;
    }
    return null;
  }

  static List<String> get options => [for (final c in values) c.option];
}

const _l = 'a-zA-ZçğıöşüÇĞİÖŞÜâîûÂÎÛ';

RegExp _words(String alternatives) =>
    RegExp('(?<![$_l])(?:$alternatives)(?![$_l])', caseSensitive: false);

/// Activity words per kind, Turkish and English, checked in this order (a
/// stretch word wins over a generic one in the same words).
final _activities = <(WorkoutCategory, RegExp)>[
  (
    WorkoutCategory.stretch,
    _words('esne[$_l]*|stretch(?:ed|es|ing)?|yoga|pilates|mobilite|mobility'),
  ),
  (
    WorkoutCategory.cardio,
    _words(
      'koş[$_l]*|kos(?:tum|tu|mak|u|ma)|run|ran|running|runs|jog|jogged|'
      'jogging|yürü[$_l]*|yuru(?:dum|du|yus|me)|walk|walked|walking|'
      'yüz(?:dü|düm|me|meye|üş|erek)[$_l]*|yuz(?:dum|du|me)|swim|swam|'
      'swimming|bisiklet[$_l]*|bike|biked|biking|bike ride|cycled|cycling|'
      'kardiyo|cardio|hike|hiked|hiking|rowed|rowing|treadmill|elliptical|'
      'eliptik|spinning|spin class|zumba|ip atla[$_l]*|jump(?:ed|ing)? rope|'
      'skipping rope|hiit|tabata|boks|boxing|kick ?boks|kickboxing',
    ),
  ),
  (
    WorkoutCategory.strength,
    _words(
      'a[ğg][ıi]rl[ıi]k(?: [cç]al[ıi][sş]t[ıi]m| antrenman[ıi])?|'
      'lifted weights|weights|weight training|strength training|'
      'kuvvet antrenman[ıi]|crossfit|plank|squats?|deadlifts?|'
      'bench press|push-?ups|[şs][ıi]nav',
    ),
  ),
  (
    WorkoutCategory.other,
    _words(
      'spor|antrenman|workout|worked out|egzersiz|exercise|exercised|gym|'
      'fitness|tenis|tennis|basketbol|basketball|futbol|football|soccer|'
      'voleybol|volleyball|hal[ıi] saha',
    ),
  ),
];

/// Steps and money stay with their own kinds.
final _steps = _words(r'adım[$_l]*|adim[$_l]*|steps?');
final _money = RegExp(
  '(?:₺|\\\$|€|£)|(?<![$_l])(?:tl|lira|usd|eur|euro|dollars?|pounds?)(?![$_l])',
  caseSensitive: false,
);

const _num = r'\d+(?:[.,]\d+)?';
const _minUnit = '(?:dakika[$_l]*|dakka|dak|dk|minutes?|mins?)(?![$_l])';
const _hourUnit = '(?:saat[$_l]*|sa|hours?|hrs?|h)(?![$_l])';
final _duration = RegExp(
  '(?<![\\d.,])(?:($_num)\\s*$_hourUnit(?:\\s*(?:and\\s+|ve\\s+)?($_num)'
  '\\s*$_minUnit)?|($_num)\\s*$_minUnit)',
  caseSensitive: false,
);
final _durationWords = <(RegExp, double)>[
  (
    _words(
      'bir buçuk saat|bir bucuk saat|an hour and a half|'
      'one and a half hours?',
    ),
    90,
  ),
  (_words('yarım saat|yarim saat|half an hour'), 30),
  (_words('bir saat|an hour|one hour'), 60),
];

double? _parse(String? s) =>
    s == null ? null : double.tryParse(s.replaceAll(',', '.'));

/// The time said in [s]: minutes, the words' place in [s] and how the number
/// became minutes. Null when no time with a unit is said.
({double minutes, int start, int end, SourceConversion conversion})?
_durationIn(String s) {
  final m = _duration.firstMatch(s);
  if (m != null) {
    final h = _parse(m.group(1)), mm = _parse(m.group(2));
    final onlyMin = _parse(m.group(3));
    if (onlyMin != null) {
      return (
        minutes: onlyMin,
        start: m.start,
        end: m.end,
        conversion: SourceConversion.asWritten,
      );
    }
    if (h != null) {
      return (
        minutes: h * 60 + (mm ?? 0),
        start: m.start,
        end: m.end,
        conversion: SourceConversion.hoursToMinutes,
      );
    }
  }
  for (final (re, minutes) in _durationWords) {
    final w = re.firstMatch(s);
    if (w != null) {
      return (
        minutes: minutes,
        start: w.start,
        end: w.end,
        conversion: SourceConversion.wordsToNumber,
      );
    }
  }
  return null;
}

/// The first activity of [s] and its kind.
(WorkoutCategory, RegExpMatch)? _activityIn(String s) {
  for (final (c, re) in _activities) {
    final m = re.firstMatch(s);
    if (m != null) return (c, m);
  }
  return null;
}

class WorkoutProposal extends Proposal {
  const WorkoutProposal({
    required this.partIndex,
    required this.span,
    required this.category,
    required this.activity,
    required this.minutes,
    required this.day,
    required this.writtenAt,
    this.raw = '',
    this.dayPhrase,
    this.storyText = '',
  });

  @override
  String get kindId => WorkoutKind.kindId;
  @override
  final int partIndex;
  @override
  final SourceSpan span;

  /// Value: a [WorkoutCategory.option].
  final SourcedField category;

  /// Value: the activity's own words.
  final SourcedField activity;

  /// Value: [Quantity] in 'min'.
  final SourcedField minutes;
  final SourcedField day;
  final DateTime writtenAt;
  final String raw;
  final String? dayPhrase;
  final String storyText;

  WorkoutCategory? get categoryValue =>
      WorkoutCategory.ofOption(category.value);
  Quantity? get quantity => minutes.value as Quantity?;
  String? get dayValue => day.value as String?;
  String? get activityValue => activity.value as String?;

  @override
  List<SourcedField> get fields => [category, activity, minutes, day];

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
    SourcedField fix(SourcedField f) => SourcedField(
      key: f.key,
      spec: f.spec,
      value: value,
      conversion: SourceConversion.confirmed,
      checkFields: f.checkFields,
    );
    return switch (key) {
      'category' => _copy(category: fix(category)),
      'activity' => _copy(activity: fix(activity)),
      'minutes' => _copy(minutes: fix(minutes)),
      'day' => _copy(day: fix(day)),
      _ => throw ArgumentError.value(key, 'key'),
    };
  }

  WorkoutProposal _copy({
    SourcedField? category,
    SourcedField? activity,
    SourcedField? minutes,
    SourcedField? day,
  }) => WorkoutProposal(
    partIndex: partIndex,
    span: span,
    category: category ?? this.category,
    activity: activity ?? this.activity,
    minutes: minutes ?? this.minutes,
    day: day ?? this.day,
    writtenAt: writtenAt,
    raw: raw,
    dayPhrase: dayPhrase,
    storyText: storyText,
  );

  @override
  Map<String, Object?> toJson() => {
    'kind': kindId,
    'part': partIndex,
    'span': [span.start, span.end],
    'category': categoryValue?.name,
    'minutes': quantity?.value,
    'day': dayValue,
  };
}

/// A saved workout as the health screens read it.
class WorkoutRecord extends ExistingRecord {
  WorkoutRecord(this.entry)
    : super(
        recordId: entry.recordId,
        kindId: WorkoutKind.kindId,
        summary: '${_fmt(entry.value)} min',
      );
  final HealthDayEntry entry;

  static String _fmt(double? v) => v == null
      ? '?'
      : v == v.truncateToDouble()
      ? v.toInt().toString()
      : v.toStringAsFixed(1);
}

class WorkoutWriter implements KindWriter {
  WorkoutWriter([this._port]);
  final HealthStoryPort? _port;

  @override
  Future<KindWriteResult> write(Proposal p, KindWriteContext c) async {
    final port = _port ?? HealthStoryPorts.current;
    if (port == null) return const KindWriteResult(StoryWriteStatus.noGate);
    if (p is! WorkoutProposal) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'kind');
    }
    final cat = p.categoryValue, q = p.quantity, day = p.dayValue;
    if (cat == null || q == null || day == null) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'asked');
    }
    if (q.unit != WorkoutKind.unit || !_validMinutes(q.value)) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'value');
    }
    final r = await port.writeDayEntry(
      c,
      HealthDayEntry(
        type: cat.entryType,
        value: q.value,
        unit: WorkoutKind.unit,
        day: day,
        meta: {'category': cat.name, 'activity': ?p.activityValue},
      ),
    );
    return storyResultOf(r, c.recordId);
  }

  /// A day entry has no derived rows.
  @override
  Future<void> settle(String ownerRef, String day) async {}
}

bool _validMinutes(double v) => v.isFinite && v > 0 && v <= 24 * 60;

/// Minutes of one kind of workout on a day, as Today sums its day entries
/// (`TodayComputeService.computeCardio` and `computeStretch` add the
/// minutes of 'cardio_minutes' and 'stretch_minutes').
class WorkoutTotal implements KindTotal {
  WorkoutTotal(this.category, [this._port]);
  final WorkoutCategory category;
  final HealthStoryPort? _port;

  @override
  String get key => category.totalKey;

  @override
  Future<Map<String, num>> read(TotalQuery q) => healthDaySum(
    _port ?? HealthStoryPorts.current,
    q.ownerRef,
    q.day,
    category.entryType,
    WorkoutKind.unit,
  );
}

class WorkoutKind implements StoryKind, KindDuplicates {
  WorkoutKind({HealthStoryPort? port, this.release = KindRelease.off})
    : _port = port;

  static const kindId = 'workout';
  static const unit = 'min';
  final HealthStoryPort? _port;

  @override
  String get id => kindId;
  @override
  int get version => 1;
  @override
  final KindRelease release;
  @override
  Set<MessageRoute> get routes => const {MessageRoute.record};

  /// The generic workout of the measure kind on the same words.
  @override
  Set<String> get replaces => const {MeasureKind.kindId};

  @override
  late final KindWriter writer = WorkoutWriter(_port);

  @override
  late final List<KindTotal> totals = [
    WorkoutTotal(WorkoutCategory.cardio, _port),
    WorkoutTotal(WorkoutCategory.stretch, _port),
    WorkoutTotal(WorkoutCategory.strength, _port),
  ];

  HealthStoryPort? get _bound => _port ?? HealthStoryPorts.current;

  @override
  List<Proposal> propose(StoryPart part, StoryContext ctx) {
    if (part.language != 'tr' && part.language != 'en') return const [];
    final out = <Proposal>[];
    var from = 0;
    for (final seg in splitCaptureSegments(part.text, englishAnd: true)) {
      final at = part.text.indexOf(seg, from);
      if (at >= 0) from = at + seg.length;
      final p = _fromSegment(seg, at, part, ctx);
      if (p != null) out.add(p);
    }
    return out;
  }

  WorkoutProposal? _fromSegment(
    String seg,
    int at,
    StoryPart part,
    StoryContext ctx,
  ) {
    final found = _activityIn(seg);
    if (found == null || _money.hasMatch(seg)) return null;
    final dur = _durationIn(seg);
    // "10000 adım yürüdüm" is a steps measure, not a workout.
    if (dur == null && _steps.hasMatch(seg)) return null;
    final (cat, act) = found;
    final input = ctx.input;
    final placed = part.start >= 0 && at >= 0;
    if (!placed) {
      return WorkoutProposal(
        partIndex: part.index,
        span: const SourceSpan(0, 0),
        category: _askedCategory(),
        activity: _askedActivity(),
        minutes: _askedMinutes(),
        day: const SourcedField(
          key: 'day',
          spec: DaySpec(),
          checkFields: {SourceField.day},
        ),
        writtenAt: input.writtenAt,
      );
    }
    final base = part.start + at;
    final actSpan = SourceSpan(base + act.start, base + act.end);
    return WorkoutProposal(
      partIndex: part.index,
      span: SourceSpan(base, base + seg.length),
      category: SourcedField(
        key: 'category',
        spec: ChoiceSpec(WorkoutCategory.options),
        value: cat.option,
        span: actSpan,
        checkFields: const {SourceField.type},
      ),
      activity: SourcedField(
        key: 'activity',
        spec: const TextSpec(maxLength: 80),
        value: act.group(0),
        span: actSpan,
        checkFields: const {SourceField.type},
      ),
      minutes: dur == null
          ? _askedMinutes()
          : SourcedField(
              key: 'minutes',
              spec: const QuantitySpec([unit]),
              value: Quantity(dur.minutes, unit),
              span: SourceSpan(base + dur.start, base + dur.end),
              conversion: dur.conversion,
              checkFields: const {SourceField.amount, SourceField.unit},
            ),
      day: storyDayField(
        (date: null, ask: false, named: false),
        writtenAt: input.writtenAt,
        text: input.text,
        near: base,
      ),
      writtenAt: input.writtenAt,
      raw: seg,
      dayPhrase: ctx.dayOf(seg).phrase,
      storyText: input.text,
    );
  }

  static SourcedField _askedCategory() => SourcedField(
    key: 'category',
    spec: ChoiceSpec(WorkoutCategory.options),
    checkFields: const {SourceField.type},
  );

  static SourcedField _askedActivity() => const SourcedField(
    key: 'activity',
    spec: TextSpec(maxLength: 80),
    checkFields: {SourceField.type},
  );

  static SourcedField _askedMinutes() => const SourcedField(
    key: 'minutes',
    spec: QuantitySpec([unit]),
    checkFields: {SourceField.amount, SourceField.unit},
  );

  @override
  ModelRow toModelRow(Proposal p) {
    final w = p as WorkoutProposal;
    final q = w.quantity;
    final act = w.activityValue;
    return ModelRow(
      values: [
        if (q != null)
          // The kind of the number is checked by the activity's words
          // ([names]); the rule parser does not read every activity.
          ModelValue('minutes', q.value, ValueUnit.minutes),
      ],
      names: {if (act != null && act.isNotEmpty) 'activity': act},
      missing: {
        if (q == null) 'minutes': SourceField.amount,
        if (w.categoryValue == null) 'category': SourceField.type,
      },
      day: parseStoryDay(w.dayValue),
      dayKey: 'day',
    );
  }

  @override
  List<FieldProblem> validate(Proposal p, StoryContext ctx) {
    final w = p as WorkoutProposal;
    final q = w.quantity;
    final day = parseStoryDay(w.dayValue);
    final today = DateTime(ctx.now.year, ctx.now.month, ctx.now.day);
    final act = w.activityValue;
    return [
      if (w.category.value == null) const FieldProblem('category', 'asked'),
      if (w.category.value != null && w.categoryValue == null)
        const FieldProblem('category', 'choice'),
      if (act != null && act.length > 80)
        const FieldProblem('activity', 'tooLong'),
      if (q == null) const FieldProblem('minutes', 'asked'),
      if (q != null && q.unit != unit) const FieldProblem('minutes', 'unit'),
      if (q != null && (!q.value.isFinite || q.value <= 0))
        const FieldProblem('minutes', 'notPositive'),
      if (q != null && q.value.isFinite && q.value > 24 * 60)
        const FieldProblem('minutes', 'range'),
      if (w.dayValue == null) const FieldProblem('day', 'asked'),
      if (w.dayValue != null && day == null)
        const FieldProblem('day', 'notADay'),
      if (day != null && day.isAfter(today))
        const FieldProblem('day', 'future'),
    ];
  }

  /// Model rows of the AI path: `health_log` with `cardio_minutes` or
  /// `stretch_minutes`. The activity and its kind come from the words of the
  /// part only; without such words the kind is asked.
  @override
  Proposal? fromModel(
    Map<String, Object?> row,
    int partIndex,
    StoryContext ctx,
  ) {
    if (row['type'] != 'health_log') return null;
    final data = row['data'];
    if (data is! Map) return null;
    num? v;
    for (final key in const ['cardio_minutes', 'stretch_minutes']) {
      final x = data[key];
      if (x is num) {
        v = x;
        break;
      }
    }
    if (v == null) return null;
    final input = ctx.input;
    final part = partIndex >= 0 ? ctx.parts[partIndex] : null;
    final value = v.toDouble();
    final placed = part != null && part.start >= 0;
    final found = placed ? _activityIn(part.text) : null;
    final place = placed
        ? numberSpan(
            part.text,
            part.start,
            value,
            otherwise: SourceConversion.hoursToMinutes,
          )
        : null;
    final actSpan = found == null
        ? null
        : SourceSpan(part!.start + found.$2.start, part.start + found.$2.end);
    final date = row['date'];
    final day = date is String && parseStoryDay(date) != null ? date : null;
    return WorkoutProposal(
      partIndex: partIndex,
      span: part?.span ?? const SourceSpan(0, 0),
      category: found == null
          ? _askedCategory()
          : SourcedField(
              key: 'category',
              spec: ChoiceSpec(WorkoutCategory.options),
              value: found.$1.option,
              span: actSpan,
              checkFields: const {SourceField.type},
            ),
      activity: found == null
          ? _askedActivity()
          : SourcedField(
              key: 'activity',
              spec: const TextSpec(maxLength: 80),
              value: found.$2.group(0),
              span: actSpan,
              checkFields: const {SourceField.type},
            ),
      minutes: SourcedField(
        key: 'minutes',
        spec: const QuantitySpec([unit]),
        value: Quantity(value, unit),
        span: place?.$1,
        conversion: place?.$2 ?? SourceConversion.hoursToMinutes,
        checkFields: const {SourceField.amount, SourceField.unit},
      ),
      day: SourcedField(
        key: 'day',
        spec: const DaySpec(),
        value: day ?? storyDay(input.writtenAt),
        conversion: SourceConversion.dayWords,
        checkFields: const {SourceField.day},
      ),
      writtenAt: input.writtenAt,
      storyText: input.text,
    );
  }

  // --- Two sources of one workout ------------------------------------------

  @override
  Future<List<ExistingRecord>> existingOn(String ownerRef, String day) async {
    final port = _bound;
    if (port == null) return const [];
    final types = {for (final c in WorkoutCategory.values) c.entryType};
    return [
      for (final e in await port.dayEntries(ownerRef, day))
        if (types.contains(e.type) && e.unit == unit) WorkoutRecord(e),
    ];
  }

  @override
  bool same(Proposal p, ExistingRecord e) {
    if (p is! WorkoutProposal || e is! WorkoutRecord) return false;
    final cat = p.categoryValue, q = p.quantity, v = e.entry.value;
    return cat != null &&
        q != null &&
        v != null &&
        cat.entryType == e.entry.type &&
        p.dayValue == e.entry.day &&
        _close(q.value, v);
  }

  @override
  bool sameProposal(Proposal a, Proposal b) {
    if (a is! WorkoutProposal || b is! WorkoutProposal) return false;
    final ca = a.categoryValue, cb = b.categoryValue;
    final qa = a.quantity, qb = b.quantity;
    return ca != null &&
        ca.entryType == cb?.entryType &&
        a.dayValue != null &&
        a.dayValue == b.dayValue &&
        qa != null &&
        qb != null &&
        _close(qa.value, qb.value);
  }

  /// Two sources rarely agree to the minute (a watch counts from its start):
  /// within 2 minutes or a tenth of the longer one.
  static bool _close(double a, double b) =>
      (a - b).abs() <= math.max(2, math.max(a, b) / 10);
}
