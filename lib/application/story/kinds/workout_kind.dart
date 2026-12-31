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
import 'package:lifeos/domain/compute/quick_capture_spelled.dart'
    show readSpelledNumbers;
import 'package:lifeos/domain/capture/capture_candidate_days.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show splitCaptureSegments;
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/text/circumflex_mark.dart';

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

/// Activity words per kind, Turkish and English. Verbs are listed by their
/// forms, not by a bare stem, so "koşul", "yürüttüm", "esnek" are no workout.
final _activities = <(WorkoutCategory, RegExp)>[
  (
    WorkoutCategory.stretch,
    _words(
      'esneme[$_l]*|esnet(?:me|tim|tik|im)[$_l]*|stretch(?:ed|es|ing)?|'
      'yoga|pilates|mobilite|mobility',
    ),
  ),
  (
    WorkoutCategory.cardio,
    _words(
      'koş(?:tum|tuk|tu|arak|tuktan|maya|mak|ma|up)|koşu(?:ya|da|dan|m|yu|su)?|'
      'koş(?=\\s)|kos(?:tum|tu|mak|u|ma)|'
      '(?<=^\\s*|\\bI\\s|\\bi\\s|\\bthen\\s|\\band\\s|\\bwe\\s)ran|'
      'run|running|went for a run|jog|jogged|jogging|'
      'yürü(?:düm|dük|dü|yüş[$_l]*|me[$_l]*|yerek|dükten)|'
      'yuru(?:dum|du|yus|me)|walk|walked|walking|'
      'yüz(?:düm|dük|dü|me[$_l]*|üş[$_l]*|erek)|yuz(?:dum|du|me)|swim|swam|'
      'swimming|bisiklet[$_l]*|bike|biked|biking|bike ride|cycled|cycling|'
      'kardiyo|cardio|hike|hiked|hiking|rowed|rowing|treadmill|elliptical|'
      'eliptik|spinning|spin class|zumba|ip atla[$_l]*|jump(?:ed|ing)? rope|'
      'skipping rope|climb(?:ed|ing)|bouldering|hiit|tabata|boks|boxing|kick ?boks|kickboxing',
    ),
  ),
  (
    WorkoutCategory.strength,
    _words(
      'a[ğg][ıi]rl[ıi]k(?: [cç]al[ıi][sş]t[ıi]m| antrenman[ıi])?|'
      'lifted weights|weights|weight training|strength training|'
      'kuvvet antrenman[ıi]|crossfit|plank|squats?|deadlifts?|'
      'bench press|push-?ups|ş[ıi]nav[$_l]*',
    ),
  ),
  (
    WorkoutCategory.other,
    _words(
      'spor|antrenman|workout|worked out|egzersiz|exercise|exercised|gym|'
      'fitness|tenis|tennis|basketbol|basketball|futbol|football|soccer|'
      'voleybol|volleyball|hal[ıi] saha|top oyna[$_l]*',
    ),
  ),
];

/// Words that make the segment no workout of the person: watching a game,
/// money, and the measures of other kinds (steps, water, sleep, coffee) whose
/// proposal would otherwise be replaced on the same words.
final _notMine = _words(
  'izledim|izledik|seyrettim|watched|watching|'
  'adım[$_l]*|adim[$_l]*|steps?|'
  'su|suyu|water|litre[$_l]*|liter[$_l]*|lt|ml|bardak[$_l]*|'
  'uyu[$_l]*|yattım|slept|sleep|nap|'
  'kahve[$_l]*|coffees?|çay|tea|kafein|caffeine|espresso[$_l]*|latte[$_l]*|'
  'cappuccino[$_l]*|americano[$_l]*|macchiato[$_l]*|flat white|mocha[$_l]*|'
  'mood|modum[$_l]*|moral[$_l]*|ruh h[aâ]l[$_l]*',
);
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

/// A time said in words, whole or in part ("kırk beş dakika", "1 saat yirmi
/// dakika"); "bir" and "an" alone are in [_durationWords].
const _spelledNumber =
    '(?:(?:bir|iki|üç|dört|beş|altı|yedi|sekiz|dokuz|on|yirmi|otuz|kırk|elli|'
    'altmış|yetmiş|seksen|doksan|yüz|two|three|four|five|six|seven|eight|nine|'
    'ten|eleven|twelve|fifteen|twenty|thirty|forty|fifty|sixty|seventy|'
    'eighty|ninety|one hundred|a hundred)(?:[ -]|(?![$_l])))+'
    '(?:buçuk\\s+|and a half\\s+)?';
final _spelledDuration = RegExp(
  '(?<![$_l\\d.,])(?<!\\d\\s)(?:$_num\\s*|$_spelledNumber)'
  '(?:$_hourUnit(?:\\s*(?:and\\s+|ve\\s+)?'
  '(?:$_num\\s*|$_spelledNumber)$_minUnit)?|$_minUnit)',
  caseSensitive: false,
);

final _durationWords = <(RegExp, double)>[
  // The part before the whole: "three quarters of an hour" is no hour.
  (_words("three[ -]quarters? of an hour|üç çeyrek saat"), 45),
  (_words('(?:a )?quarter of an hour|çeyrek saat|ceyrek saat'), 15),
  (_words('an hour and a quarter|one and a quarter hours?'), 75),
  (_words('an hour and three quarters'), 105),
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

final _thenWord = RegExp(
  '(?<![$_l])(?:and then|then|(?:ondan |bundan )?sonra|ard[ıi]ndan)(?![$_l])',
  caseSensitive: false,
);
final _partBefore = RegExp(
  '(?:thirds?|half|quarters?|part|most)\\s+of\\s+\$',
  caseSensitive: false,
);

/// A time followed by these words is a point in time ("2 saat önce", "an
/// hour ago"), not the length of the workout.
final _pointInTime = RegExp(
  '^\\s*(?:önce|evvel|sonra|ago|before|later|earlier)(?![$_l])',
  caseSensitive: false,
);

/// The longest a time may stand from its activity and still be its length.
const _near = 20;

/// Words between a time and an activity that make the time another thing's:
/// a sign, a word that orders or joins two doings, or a verb of its own
/// ("2 saat çalıştım sonra koştum", "worked 8 hours then ran").
final _apart = RegExp(
  '[,;.!?]|(?<![$_l])(?:sonra|ardından|ardindan|önce|ama|fakat|ve|then|and|'
  'after|afterwards|before|but)(?![$_l])|'
  '(?<![$_l])[$_l]+[dt][ıiuü][mk](?![$_l])|(?<![$_l])[a-zA-Z]+ed(?![$_l])',
  caseSensitive: false,
);

double? _parse(String? s) =>
    s == null ? null : double.tryParse(s.replaceAll(',', '.'));

typedef _Duration = ({
  double minutes,
  int start,
  int end,
  SourceConversion conversion,
});

/// Every length of time said in [s], in the order of the words; a point in
/// time is left out.
List<_Duration> _durationsIn(String s) {
  final out = <_Duration>[];
  bool free(int a, int b) => !out.any((d) => a < d.end && d.start < b);
  for (final m in _spelledDuration.allMatches(s)) {
    final read = readSpelledNumbers(m.group(0)!);
    if (read.unclear || read.text == m.group(0)) continue;
    final d = _duration.firstMatch(read.text);
    if (d == null || d.group(0)!.length != read.text.trim().length) continue;
    final h = _parse(d.group(1)), mm = _parse(d.group(2));
    out.add((
      minutes: _parse(d.group(3)) ?? h! * 60 + (mm ?? 0),
      start: m.start,
      end: m.end,
      conversion: SourceConversion.wordsToNumber,
    ));
  }
  for (final m in _duration.allMatches(s)) {
    if (!free(m.start, m.end)) continue;
    final h = _parse(m.group(1)), mm = _parse(m.group(2));
    final onlyMin = _parse(m.group(3));
    final minutes = onlyMin ?? (h == null ? null : h * 60 + (mm ?? 0));
    if (minutes == null) continue;
    out.add((
      minutes: minutes,
      start: m.start,
      end: m.end,
      conversion: onlyMin != null
          ? SourceConversion.asWritten
          : SourceConversion.hoursToMinutes,
    ));
  }
  for (final (re, minutes) in _durationWords) {
    for (final w in re.allMatches(s)) {
      // "a third of an hour", "nearly an hour and ten": not the whole time.
      if (_partBefore.hasMatch(s.substring(0, w.start))) continue;
      if (!free(w.start, w.end)) continue;
      out.add((
        minutes: minutes,
        start: w.start,
        end: w.end,
        conversion: SourceConversion.wordsToNumber,
      ));
    }
  }
  out.removeWhere((d) => _pointInTime.hasMatch(s.substring(d.end)));
  out.sort((a, b) => a.start.compareTo(b.start));
  return out;
}

/// Every activity of [s], in the order of the words; a general word ("spor",
/// "workout") only when no named activity is there, and never two over the
/// same words.
List<(WorkoutCategory, RegExpMatch)> _activitiesIn(String s) {
  final out = <(WorkoutCategory, RegExpMatch)>[];
  for (final (c, re) in _activities) {
    if (c == WorkoutCategory.other && out.isNotEmpty) break;
    for (final m in re.allMatches(s)) {
      if (out.any((o) => m.start < o.$2.end && o.$2.start < m.end)) continue;
      out.add((c, m));
    }
  }
  out.sort((a, b) => a.$2.start.compareTo(b.$2.start));
  return out;
}

int _gap(RegExpMatch a, _Duration d) => d.start >= a.end
    ? d.start - a.end
    : a.start >= d.end
    ? a.start - d.end
    : 0;

bool _apartIn(String s, RegExpMatch a, _Duration d) {
  final from = math.min(a.end, d.end), to = math.max(a.start, d.start);
  return from < to && _apart.hasMatch(s.substring(from, to));
}

/// Each activity with the time said next to it (at most [_near] characters
/// away, with no sign, joining word or other verb between, each time used
/// once, the closest pair first; on equal distance the order of the language:
/// in Turkish [durationFirst] the time before its activity, in English
/// after); null = no time of its own, its minutes are asked.
List<(WorkoutCategory, RegExpMatch, _Duration?)> _workoutsIn(
  String s, {
  required bool durationFirst,
}) {
  final acts = _activitiesIn(s);
  final durs = _durationsIn(s);
  int order(RegExpMatch a, _Duration d) =>
      (d.start < a.start) == durationFirst ? 0 : 1;
  final pairs =
      <(int, int, int, int)>[
        for (final (i, a) in acts.indexed)
          for (final (j, d) in durs.indexed)
            if (_gap(a.$2, d) <= _near && !_apartIn(s, a.$2, d))
              (_gap(a.$2, d), order(a.$2, d), i, j),
      ]..sort((x, y) {
        final c = x.$1.compareTo(y.$1);
        return c != 0 ? c : x.$2.compareTo(y.$2);
      });
  final timeOf = <int, _Duration>{};
  final used = <int>{};
  for (final (_, _, i, j) in pairs) {
    if (timeOf.containsKey(i) || used.contains(j)) continue;
    timeOf[i] = durs[j];
    used.add(j);
  }
  return [for (final (i, a) in acts.indexed) (a.$1, a.$2, timeOf[i])];
}

/// "boxing class, 55 minutes, arms are dead": the clause behind a short
/// activity is only its time. Places are those of the segment [s], which
/// stands at [at] in [text].
_Duration? _timeBehind(String s, String text, int at) {
  if (s.trim().split(RegExp(r'\s+')).length > 4) return null;
  final m = _clauseBehind.firstMatch(text.substring(at + s.length));
  if (m == null) return null;
  final time = _durationsIn(m.group(2)!);
  if (time.length != 1 ||
      time.single.start != 0 ||
      time.single.end != m.group(2)!.length) {
    return null;
  }
  final from = s.length + m.group(1)!.length;
  return (
    minutes: time.single.minutes,
    start: from,
    end: from + time.single.end,
    conversion: time.single.conversion,
  );
}

final _clauseBehind = RegExp(
  r'^(\s*,\s*)([^,.;!?]*[^\s,.;!?])\s*(?=[,.;!?]|$)',
);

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
    this.inputId = '',
  });

  /// The input it was read from: two items of one input are two workouts,
  /// never two sources of one.
  final String inputId;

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
    inputId: inputId,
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
        // The family merges an update's meta: a said workout that replaces
        // one of a source is no longer marked as from it (L2-154).
        meta: {
          'category': cat.name,
          // A correction may also take the words away.
          if (c.correction || p.activityValue != null)
            'activity': p.activityValue,
          kHealthEntryFromSource: false,
        },
      ),
    );
    return healthResultOf(r, c.recordId);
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

class WorkoutKind implements StoryKind, KindDuplicates, KindLeads {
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

  /// "yarım saat ip atladım": the workout is told in full, which routine it
  /// was is not; the routine stays behind "Other reading".
  @override
  bool leads(Proposal own, Proposal other, StoryInput input) =>
      other.kindId == 'routine' &&
      (other.field('routine')?.asked ?? false) &&
      own is WorkoutProposal &&
      own.minutes.value != null &&
      own.activity.value != null;

  @override
  List<Proposal> propose(StoryPart part, StoryContext ctx) {
    if (part.language != 'tr' && part.language != 'en') return const [];
    final out = <Proposal>[];
    var from = 0;
    for (final (seg, timed) in [
      for (final s in splitCaptureSegments(part.text, englishAnd: true))
        // "45 dakika koştum sonra 2 bardak su içtim": the water is no reason
        // to drop a run told with its own time.
        if (_notMine.hasMatch(joinedCircumflex(s).text))
          for (final c in s.split(_thenWord)) (c, true)
        else
          (s, false),
    ]) {
      final at = part.text.indexOf(seg, from);
      if (at >= 0) from = at + seg.length;
      // Money, a watched game and the words of another measure (steps,
      // water, sleep, coffee, mood) stay with their own kinds.
      final read = joinedCircumflex(seg).text;
      if (_money.hasMatch(seg) || _notMine.hasMatch(read)) continue;
      final found = _workoutsIn(seg, durationFirst: part.language == 'tr');
      if (found.isEmpty) continue;
      if (part.start < 0 || at < 0) {
        out.add(_unplaced(part, ctx));
        continue;
      }
      final behind = found.length == 1 && found.single.$3 == null && !timed
          ? _timeBehind(seg, ctx.input.text, part.start + at)
          : null;
      for (final (cat, act, own) in found) {
        final dur = own ?? behind;
        if (timed && dur == null) continue;
        out.add(_proposal(seg, part.start + at, cat, act, dur, part, ctx));
      }
    }
    return out;
  }

  WorkoutProposal _unplaced(StoryPart part, StoryContext ctx) =>
      WorkoutProposal(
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
        writtenAt: ctx.input.writtenAt,
        inputId: ctx.input.inputId,
      );

  WorkoutProposal _proposal(
    String seg,
    int base,
    WorkoutCategory cat,
    RegExpMatch act,
    _Duration? dur,
    StoryPart part,
    StoryContext ctx,
  ) {
    final input = ctx.input;
    final actSpan = SourceSpan(base + act.start, base + act.end);
    final start = dur == null ? act.start : math.min(act.start, dur.start);
    final end = dur == null ? act.end : math.max(act.end, dur.end);
    return WorkoutProposal(
      partIndex: part.index,
      // Only the activity and its time: other words of the segment are not
      // this proposal's (an overlap there would hide another kind).
      span: SourceSpan(base + start, base + end),
      category: SourcedField(
        key: 'category',
        spec: ChoiceSpec(WorkoutCategory.options),
        value: cat.option,
        span: actSpan,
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
        near: base + start,
      ),
      writtenAt: input.writtenAt,
      raw: seg,
      dayPhrase: ctx.dayOf(seg).phrase,
      storyText: input.text,
      inputId: input.inputId,
    );
  }

  /// The kind follows the activity's words, which the model check reads
  /// ('activity'); the kind itself is no field of the check.
  static SourcedField _askedCategory() =>
      SourcedField(key: 'category', spec: ChoiceSpec(WorkoutCategory.options));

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
    WorkoutCategory? said;
    for (final (key, c) in const [
      ('cardio_minutes', WorkoutCategory.cardio),
      ('stretch_minutes', WorkoutCategory.stretch),
    ]) {
      final x = data[key];
      if (x is num) {
        v = x;
        said = c;
        break;
      }
    }
    if (v == null) return null;
    final input = ctx.input;
    final part = partIndex >= 0 ? ctx.parts[partIndex] : null;
    final value = v.toDouble();
    final placed = part != null && part.start >= 0;
    // The first activity of the kind the model named; another kind's words
    // are no source of it.
    final found = placed
        ? _activitiesIn(part.text).where((a) => a.$1 == said).firstOrNull
        : null;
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
    // Only the activity and its number: the other words of the part are
    // another row's.
    final own = [?actSpan, ?place?.$1];
    return WorkoutProposal(
      partIndex: partIndex,
      span: own.isEmpty
          ? part?.span ?? const SourceSpan(0, 0)
          : SourceSpan(
              own.map((x) => x.start).reduce(math.min),
              own.map((x) => x.end).reduce(math.max),
            ),
      category: found == null
          ? _askedCategory()
          : SourcedField(
              key: 'category',
              spec: ChoiceSpec(WorkoutCategory.options),
              value: found.$1.option,
              span: actSpan,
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
      inputId: input.inputId,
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
        if (types.contains(e.type)) WorkoutRecord(e),
    ];
  }

  @override
  bool same(Proposal p, ExistingRecord e) {
    if (p is! WorkoutProposal || e is! WorkoutRecord) return false;
    final cat = p.categoryValue, q = p.quantity, v = e.entry.value;
    // L2-154: a workout read from a health source does not know its kind;
    // one said with close minutes on its day is the same workout, of any
    // kind (counted once).
    final fromSource =
        e.entry.meta[kHealthEntryFromSource] == true &&
        e.entry.type == kSourceWorkoutEntryType;
    return cat != null &&
        q != null &&
        v != null &&
        (fromSource || cat.entryType == e.entry.type) &&
        p.dayValue == e.entry.day &&
        _close(q.value, v);
  }

  @override
  bool sameProposal(Proposal a, Proposal b) {
    if (a is! WorkoutProposal || b is! WorkoutProposal) return false;
    final ca = a.categoryValue, cb = b.categoryValue;
    final qa = a.quantity, qb = b.quantity;
    // "30 dk koştum, akşam 30 dk bisiklet": two workouts of one input.
    if (a.inputId == b.inputId) return false;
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
  static bool _close(double a, double b) => closeWorkoutMinutes(a, b);
}
