/// L2-076 — the meal kind: a meal said in a story becomes ONE proposal with
/// what was eaten in the person's own words, the meal (breakfast, lunch,
/// dinner, snack) only when it was named, the calories and grams only when a
/// number with that unit was said, and its day. Nothing is estimated: no
/// calorie said = no calorie kept (never a portion taken as calories).
/// A picture of a meal and the words about it become one item (two sources,
/// one record); a picture alone never says that the person ate it (asked).
library;

import 'dart:math' as math;

import 'package:lifeos/application/story/kinds/health_story_port.dart';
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

/// The meals a day has; the option is the l10n key the strip shows.
enum MealTime {
  breakfast('storyMealBreakfast'),
  lunch('storyMealLunch'),
  dinner('storyMealDinner'),
  snack('storyMealSnack');

  const MealTime(this.option);
  final String option;

  static MealTime? ofOption(Object? o) {
    for (final m in values) {
      if (m.option == o) return m;
    }
    return null;
  }

  static MealTime? ofName(Object? o) {
    for (final m in values) {
      if (m.name == o) return m;
    }
    return null;
  }

  static List<String> get options => [for (final m in values) m.option];
}

const _l = 'a-zA-ZçğıöşüÇĞİÖŞÜâîûÂÎÛ';

RegExp _words(String alternatives) =>
    RegExp('(?<![$_l])(?:$alternatives)(?![$_l])', caseSensitive: false);

/// The meal named in the words; a time of day alone ("akşam") names none.
final _mealWords = <(MealTime, RegExp)>[
  (MealTime.breakfast, _words('kahvalt[ıi][$_l]*|breakfast|brunch')),
  (MealTime.lunch, _words('öğle yemeğ[$_l]*|ogle yemeg[$_l]*|lunch')),
  (
    MealTime.dinner,
    _words('akşam yemeğ[$_l]*|aksam yemeg[$_l]*|dinner|supper'),
  ),
  (MealTime.snack, _words('ara öğün[$_l]*|atıştır[$_l]*|snack[$_l]*')),
];

Set<MealTime> _mealsIn(String s) => {
  for (final (m, re) in _mealWords)
    if (re.hasMatch(s)) m,
};

/// That the person ate: a past verb of eating, or a named meal they had.
final _ate = _words(
  'yedim|yedik|yemiştim|yedikten|atıştırdım|atıştırdık|'
  'ate|eaten|snacked|had (?:a |an |some )?(?:breakfast|brunch|lunch|dinner|'
  'supper|snack)',
);
final _hadMeal = RegExp(
  '(?<![$_l])(?:kahvalt[ıi]|öğle yemeği|akşam yemeği)\\s+'
  '(?:yaptım|yaptık|ettim|ettik)(?![$_l])',
  caseSensitive: false,
);

/// Not a meal of the person now: a plan, a wish, a question, a negation, or
/// someone else's.
final _notNow = _words(
  'yiyeceğim|yiyecegim|yiyeceğiz|yemeyi|yemek istiyorum|yemedim|yemedik|'
  'yemeyeceğim|yer misin|yedin mi|yedi mi|will eat|going to eat|'
  "didn't eat|did not eat|haven't eaten|haven't had|have not eaten|"
  "has not eaten|hadn't eaten|had not eaten|didn't have|did not have|"
  'never ate|never had|ate nothing|had nothing|skipped|should have eaten|'
  "should've eaten|should have had|"
  "wish i|i'd eaten|have i|did i|did we|"
  'yedim mi|yedik mi|yaptım mı|yaptık mı|yemedim mi|'
  // Someone else ate: a subject that is not the person.
  '(?:he|she|they|my [$_l]+|his [$_l]+|her [$_l]+|our [$_l]+) '
  '(?:ate|had|has eaten|snacked)',
);

/// Calories burned, not eaten: no calorie of the meal is read beside them.
final _burned = _words(
  'yak(?:tım|tık|tı|tıktan|arak|ıp|tıkdan)|harca[$_l]*|'
  'burn(?:ed|t|ing|s)?|spent',
);

/// Words that belong to other kinds; such a segment adds no food words.
final _otherKinds = _words(
  'su|suyu|water|litre[$_l]*|liter[$_l]*|kahve[$_l]*|coffees?|'
  'adım[$_l]*|steps?|uyu[$_l]*|slept|sleep|'
  'koş[$_l]*|yürü[$_l]*|ran|run|walked|dakika[$_l]*|dk|minutes?|saat[$_l]*|'
  'hours?|tl|lira|usd|eur|euro|dollars?|'
  'workouts?|exercis[$_l]*|training|gym|egzersiz[$_l]*|antrenman[$_l]*|'
  'spor[$_l]*',
);

/// Someone else's words before the person's own meal ("Oğlum kahvaltıda
/// pizza, ben ..."): never the person's food.
final _others = _words(
  'oğlum|oğlumuz|kızım|kızımız|eşim|annem|babam|kardeşim|arkadaşım|'
  'arkadaşlarım|çocuğum|çocuklar[$_l]*|ben değil',
);

/// An English eating verb whose subject is not the person ("Ali ate", "the
/// kids ate", "you ate"): a pronoun of another, a noun after a determiner,
/// or a name. Any other word before the verb ("I really ate", "we both
/// ate", "a burger that had") leaves the person the subject.
final _enEat = RegExp(
  "(?:([a-zA-Z']+)\\s+)?([a-zA-Z']+)\\s+(?:ate|had|snacked|eaten)(?![a-zA-Z])",
);
const _otherPronoun = {
  'he',
  'she',
  'they',
  'you',
  'everyone',
  'everybody',
  'someone',
  'somebody',
  'nobody',
  "he's",
  "she's",
  "they've",
  "you've",
};
const _determiner = {'the', 'my', 'his', 'her', 'our', 'their', 'your', 'a'};
const _ownHead = {
  'i',
  'we',
  'yesterday',
  'today',
  'tonight',
  'then',
  'finally',
  'also',
  'just',
  'first',
  'later',
  'so',
  'and',
  'already',
  'only',
  'never',
};
bool _otherSubject(String seg) {
  // The first eating verb says whose meal it is ("I had a salad, the burger
  // had cheese" stays the person's).
  for (final m in _enEat.allMatches(seg).take(1)) {
    final word = m.group(2)!, low = word.toLowerCase();
    final before = m.group(1)?.toLowerCase();
    if (_ownHead.contains(low) || low.endsWith('ly')) continue;
    if (_otherPronoun.contains(low)) return true;
    if (before != null && _determiner.contains(before)) return true;
    // A name: a capital word that is no word of the person's own.
    if (word[0] != word[0].toLowerCase()) return true;
  }
  return false;
}

/// A time of the day that names no meal but is another eating time.
final _dayTime = _words(
  'öğlen|ogle|öğleyin|akşam|aksam|sabah|gece|noon|evening|morning|night',
);

/// Words that say no meal ("kahvaltı yok", "no breakfast").
final _none = _words('yok|değil|hiç|no|not|none|never|nothing|without');
final _money = RegExp(r'(?:₺|\$|€|£)\s*\d|\d\s*(?:₺|\$|€|£)');

/// A verb of its own ends a run of food words ("30 dk koştum ve tavuk
/// yedim": the run is not food).
final _verb = RegExp(
  '(?<![$_l])[$_l]+[dt][ıiuü][mk](?![$_l])|(?<![$_l])[a-zA-Z]+ed(?![$_l])',
  caseSensitive: false,
);

const _num = r'\d+(?:[.,]\d+)?';
final _kcal = RegExp(
  '(?<![\\d.,])($_num)\\s*(?:kcal|kkal|kalori[$_l]*|calories|calorie|cal)'
  '(?![$_l])',
  caseSensitive: false,
);
final _grams = RegExp(
  '(?<![\\d.,])($_num)\\s*(?:gram[$_l]*|gr|g)(?![$_l])'
  // Grams of a nutrient are no portion ("40 g protein").
  '(?!\\s*(?:of\\s+)?(?:proteins?|karbonhidrat|carbs?|carbohydrates?|yağ|'
  'fat|şeker|sugars?|lif|fiber|fibre)(?![$_l]))',
  caseSensitive: false,
);

/// A segment that is only a calorie or gram amount.
final _amountOnly = RegExp(
  '^\\s*$_num\\s*(?:kcal|kkal|kalori[$_l]*|calories|calorie|cal|gram[$_l]*|'
  'gr|g)\\s*\$',
  caseSensitive: false,
);

double? _parse(String? s) =>
    s == null ? null : double.tryParse(s.replaceAll(',', '.'));

/// Food words of [s]: words of three letters or more that are no eating,
/// meal, unit or joining word; for comparing two sources of one meal.
Set<String> foodWords(String s) {
  final stop = RegExp(
    '^(?:yedim|yedik|yemek|yemeği|yemeğinde|yemekte|kahvalt[ıi][$_l]*|'
    'öğle|öğlen|akşam|sabah|ara|öğün|atıştırdım|bir|biraz|ile|için|'
    'ate|had|have|for|the|and|with|some|breakfast|lunch|dinner|supper|'
    'snack|kcal|kalori|calories|gram|gr|bugün|dün|today|yesterday|'
    'dilim|tabak|porsiyon|kase|kâse|bardak|adet|tane|plate|slice|slices|'
    'bowl|cup|piece|pieces|serving)\$',
    caseSensitive: false,
  );
  return {
    for (final m in RegExp('[$_l]{3,}').allMatches(s.toLowerCase()))
      if (!stop.hasMatch(m.group(0)!)) m.group(0)!,
  };
}

/// Two food words are one food when one is the other with an ending
/// ("tavuk", "tavuklu").
bool _oneFood(String a, String b) {
  final s = a.length <= b.length ? a : b, l = identical(s, a) ? b : a;
  return s.length >= 3 && l.startsWith(s.substring(0, math.min(s.length, 5)));
}

bool sharesFood(Set<String> a, Set<String> b) =>
    a.any((x) => b.any((y) => _oneFood(x, y)));

class MealProposal extends Proposal {
  const MealProposal({
    required this.partIndex,
    required this.span,
    required this.meal,
    required this.foods,
    required this.kcal,
    required this.grams,
    required this.day,
    required this.writtenAt,
    this.raw = '',
    this.dayPhrase,
    this.storyText = '',
    this.inputId = '',
    this.picture = false,
  });

  /// The input it was read from: two meals of one input are two meals,
  /// never two sources of one.
  final String inputId;

  /// Read from a picture: one source of a meal the words may name.
  final bool picture;

  @override
  String get kindId => MealKind.kindId;
  @override
  final int partIndex;
  @override
  final SourceSpan span;

  /// Value: a [MealTime.option]; null when no meal was named (kept without).
  final SourcedField meal;

  /// Value: what was eaten, the person's own words.
  final SourcedField foods;

  /// Value: [Quantity] in 'kcal', only when said; null = none kept.
  final SourcedField kcal;

  /// Value: [Quantity] in 'g', only when said; null = none kept.
  final SourcedField grams;
  final SourcedField day;
  final DateTime writtenAt;
  final String raw;
  final String? dayPhrase;
  final String storyText;

  MealTime? get mealValue => MealTime.ofOption(meal.value);
  String? get foodsValue => foods.value as String?;
  Quantity? get kcalValue => kcal.value as Quantity?;
  Quantity? get gramsValue => grams.value as Quantity?;
  String? get dayValue => day.value as String?;

  @override
  List<SourcedField> get fields => [meal, foods, kcal, grams, day];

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
      'meal' => _copy(meal: fix(meal)),
      'foods' => _copy(foods: fix(foods)),
      'kcal' => _copy(kcal: fix(kcal)),
      'grams' => _copy(grams: fix(grams)),
      'day' => _copy(day: fix(day)),
      _ => throw ArgumentError.value(key, 'key'),
    };
  }

  MealProposal _copy({
    SourcedField? meal,
    SourcedField? foods,
    SourcedField? kcal,
    SourcedField? grams,
    SourcedField? day,
  }) => MealProposal(
    partIndex: partIndex,
    span: span,
    meal: meal ?? this.meal,
    foods: foods ?? this.foods,
    kcal: kcal ?? this.kcal,
    grams: grams ?? this.grams,
    day: day ?? this.day,
    writtenAt: writtenAt,
    raw: raw,
    dayPhrase: dayPhrase,
    storyText: storyText,
    inputId: inputId,
    picture: picture,
  );

  @override
  Map<String, Object?> toJson() => {
    'kind': kindId,
    'part': partIndex,
    'span': [span.start, span.end],
    'meal': mealValue?.name,
    'kcal': kcalValue?.value,
    'day': dayValue,
  };
}

/// A saved meal as the health screens read it.
class MealRecord extends ExistingRecord {
  MealRecord(this.entry)
    : super(
        recordId: entry.recordId,
        kindId: MealKind.kindId,
        summary: entry.value == null
            ? '${entry.meta['meal'] ?? ''}'
            : '${entry.value!.round()} kcal',
      );
  final HealthDayEntry entry;

  MealTime? get meal => MealTime.ofName(entry.meta['meal']);
  Set<String> get foods => foodWords('${entry.meta['foods'] ?? ''}');
}

class MealWriter implements KindWriter {
  MealWriter([this._port]);
  final HealthStoryPort? _port;

  @override
  Future<KindWriteResult> write(Proposal p, KindWriteContext c) async {
    final port = _port ?? HealthStoryPorts.current;
    if (port == null) return const KindWriteResult(StoryWriteStatus.noGate);
    if (p is! MealProposal) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'kind');
    }
    final foods = p.foodsValue?.trim(), day = p.dayValue;
    if (foods == null || foods.isEmpty || day == null) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'asked');
    }
    final k = p.kcalValue, g = p.gramsValue;
    if (k != null && (k.unit != MealKind.kcalUnit || !_validKcal(k.value))) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'value');
    }
    if (g != null && (g.unit != MealKind.gramUnit || !_validGrams(g.value))) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'value');
    }
    if (p.meal.value != null && p.mealValue == null) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'value');
    }
    final r = await port.writeDayEntry(
      c,
      HealthDayEntry(
        type: MealKind.entryType,
        // No calorie said: none kept, never an estimate.
        value: k?.value,
        unit: MealKind.kcalUnit,
        day: day,
        // Every key the meal owns is sent, also unsaid (null): a replace
        // never keeps an old meal or grams the new words did not say.
        // The family merges an update's meta into the saved one: that the
        // value is absent is said both ways, and the keys an older diet entry
        // may hold (plan item, macros) are cleared, never kept from it. A
        // correction from the history is of the same meal: they stay.
        meta: {
          'meal': p.mealValue?.name,
          'foods': foods,
          'grams': g?.value,
          kHealthValueAbsent: k == null,
          if (!c.correction) ...{
            'itemId': null,
            'protein': null,
            'carbs': null,
            'fat': null,
          },
        },
      ),
    );
    return healthResultOf(r, c.recordId);
  }

  /// A day entry has no derived rows.
  @override
  Future<void> settle(String ownerRef, String day) async {}
}

bool _validKcal(double v) => v.isFinite && v > 0 && v <= 10000;
bool _validGrams(double v) => v.isFinite && v > 0 && v <= 10000;

/// Calories said on a day, as Today sums its 'diet_kcal' day entries; a meal
/// kept without calories adds nothing.
class MealKcalTotal implements KindTotal {
  MealKcalTotal([this._port]);
  final HealthStoryPort? _port;

  @override
  String get key => 'kcal.day';

  @override
  Future<Map<String, num>> read(TotalQuery q) => healthDaySum(
    _port ?? HealthStoryPorts.current,
    q.ownerRef,
    q.day,
    MealKind.entryType,
    MealKind.kcalUnit,
  );
}

class MealKind implements StoryKind, KindDuplicates {
  MealKind({HealthStoryPort? port, this.release = KindRelease.off})
    : _port = port;

  static const kindId = 'meal';

  /// Today's day entry of eaten calories (`TrackerTypes.dietKcal`).
  static const entryType = 'diet_kcal';
  static const kcalUnit = 'kcal';
  static const gramUnit = 'g';
  final HealthStoryPort? _port;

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
  late final KindWriter writer = MealWriter(_port);

  @override
  late final List<KindTotal> totals = [MealKcalTotal(_port)];

  HealthStoryPort? get _bound => _port ?? HealthStoryPorts.current;

  @override
  List<Proposal> propose(StoryPart part, StoryContext ctx) {
    if (part.language != 'tr' && part.language != 'en') return const [];
    final picture = ctx.input.origin == StoryOrigin.picture;
    if (picture) return _picture(part, ctx);
    final placed = part.start >= 0;
    // Segments with their place in the story (-1: not found).
    final segs = <(String, int)>[];
    var from = 0;
    for (final seg in splitCaptureSegments(part.text, englishAnd: true)) {
      final at = part.text.indexOf(seg, from);
      if (at >= 0) from = at + seg.length;
      segs.add((seg, placed && at >= 0 ? part.start + at : -1));
    }
    final out = <Proposal>[];
    // Food words before the verb in segments or parts of their own ("tavuk
    // ve pilav yedim") belong to the meal; a verb or another kind's words end
    // the run.
    var run = <(String, int)>[];
    for (var i = 0; i < segs.length; i++) {
      var (seg, at) = segs[i];
      final eats =
          (_ate.hasMatch(seg) || _hadMeal.hasMatch(seg)) &&
          !_notNow.hasMatch(seg) &&
          !(part.language == 'en' && _otherSubject(seg));
      if (eats) {
        (seg, at) = _ownWords(seg, at);
        if (at < 0) {
          out.add(_unplaced(part, ctx));
        } else {
          var head = run.isNotEmpty || i == 0
              ? [
                  ..._foodBefore(part, ctx, (run.firstOrNull ?? (seg, at)).$2),
                  ...run,
                ]
              : run;
          // Eating words with a day of their own ("Dün pizza, bugün salata
          // yedim"): foods of another day before them are not this meal's.
          if (_dayWords.hasMatch(seg)) {
            final last = head.lastIndexWhere((h) => _dayWords.hasMatch(h.$1));
            if (last >= 0) head = head.sublist(last + 1);
          }
          // "yumurta yedim, 350 kalori": an amount alone after it is its.
          final tail = <(String, int)>[];
          while (i + 1 < segs.length &&
              segs[i + 1].$2 >= 0 &&
              _amountOnly.hasMatch(segs[i + 1].$1)) {
            tail.add(segs[++i]);
          }
          if (i == segs.length - 1) {
            tail.addAll(
              _amountsAfter(part, ctx, (tail.lastOrNull ?? (seg, at))),
            );
          }
          // "kahvaltıda yumurta ve öğle yemeğinde tavuk yedim": a run that
          // names another meal than the eating words is that meal.
          // The head is split where the named meal changes ("kahvaltıda
          // yumurta, öğle yemeğinde tavuk ve pilav yedim": two meals); words
          // between them belong to the meal named before (peynir in
          // "kahvaltıda yumurta, peynir ve öğle yemeğinde tavuk yedim"). The
          // last group joins the eating words unless those name another meal
          // or, naming none, another time of the day ("kahvaltıda yumurta,
          // öğlen tavuk yedim").
          final groups = <List<(String, int)>>[];
          Set<MealTime>? named;
          for (final h in head) {
            final m = _mealsIn(h.$1);
            if (groups.isNotEmpty &&
                m.isNotEmpty &&
                named != null &&
                !named.containsAll(m)) {
              groups.add([h]);
              named = m;
            } else {
              if (groups.isEmpty) groups.add([]);
              groups.last.add(h);
              if (m.isNotEmpty) named ??= m;
            }
          }
          final own = _mealsIn(seg);
          final joins =
              groups.isEmpty ||
              named == null ||
              (own.isNotEmpty
                  ? named.containsAll(own)
                  : !_dayTime.hasMatch(seg));
          final last = joins && groups.isNotEmpty
              ? groups.removeLast()
              : const <(String, int)>[];
          for (final g in groups) {
            out.add(_proposal(g, part, ctx));
          }
          out.add(_proposal([...last, (seg, at), ...tail], part, ctx));
        }
        run = [];
        continue;
      }
      run = at >= 0 && _foodLike(seg) ? [...run, (seg, at)] : [];
    }
    return out;
  }

  /// A picture is one meal: all its placed lines are its foods, read once
  /// (by its first placed part). That the person ate it stays asked.
  List<Proposal> _picture(StoryPart part, StoryContext ctx) {
    final placed = [
      for (final p in ctx.parts)
        if (p.start >= 0 && p.part.text.trim().isNotEmpty) p,
    ];
    if (placed.isEmpty || placed.first.index != part.index) return const [];
    if (placed.any((p) => _notNow.hasMatch(p.part.text))) return const [];
    // A receipt (money) or another kind's picture (steps, water, sleep)
    // shows no meal.
    if (placed.any(
      (p) => _money.hasMatch(p.part.text) || _otherKinds.hasMatch(p.part.text),
    )) {
      return const [];
    }
    return [
      _proposal([for (final p in placed) (p.part.text, p.start)], part, ctx),
    ];
  }

  static final _joint = RegExp(
    r'^[\s,;]*(?:(?:ve|and|ile|with)[\s,;]*)?$',
    caseSensitive: false,
  );

  /// A past day at the head of the meal's first words ("Dün tavuk ve pilav
  /// yedim") is the meal's day, not another doing.
  static final _pastDayHead = RegExp(
    '^\\s*(?:dün|dun|bugün|bugun|yesterday|today)(?![$_l])',
    caseSensitive: false,
  );

  /// Day words start another doing or a plan ("yarın spor salonu").
  static final _dayWords = _words(
    'yarın|yarin|bugün|bugun|dün|dun|tomorrow|today|yesterday|tonight',
  );

  /// Before the eating verb, words after another doing ("I ran 5 km and",
  /// "2 litre su içip"); after it, another doing ("pilav yedikten sonra 30
  /// dk yürüdüm") are not the meal's.
  static final _otherDoing = RegExp(
    '${_otherKinds.pattern}|${_verb.pattern}|\\d+(?:[.,]\\d+)?\\s*(?:km|kilometre|metre|meters?|miles?)(?![$_l])|'
    '(?<![$_l])(?:[$_l]+(?:ip|ıp|up|üp)|sonra|ardından|then|after|and)'
    '(?![$_l])',
    caseSensitive: false,
  );

  static (String, int) _ownWords(String seg, int at) {
    final eat = _ate.firstMatch(seg) ?? _hadMeal.firstMatch(seg);
    if (eat == null || at < 0) return (seg, at);
    var from = 0;
    for (final m in _otherDoing.allMatches(seg.substring(0, eat.start))) {
      from = m.end;
    }
    var to = seg.length;
    final rest = seg.substring(eat.end);
    if (_otherKinds.hasMatch(rest) || _verb.hasMatch(rest)) to = eat.end;
    while (from < eat.start && seg[from] == ' ') {
      from++;
    }
    // A number before another doing is that doing's ("300 kalori yakıp
    // salata yedim"), never the meal's: nothing before [from] is kept.
    return (seg.substring(from, to), at + from);
  }

  static bool _foodLike(String s) =>
      !_dayWords.hasMatch(s.replaceFirst(_pastDayHead, '')) &&
      !_none.hasMatch(s) &&
      !_others.hasMatch(s) &&
      !_verb.hasMatch(s) &&
      !_otherKinds.hasMatch(s) &&
      !_money.hasMatch(s) &&
      !RegExp(r'\d').hasMatch(s) &&
      !_ate.hasMatch(s) &&
      !_notNow.hasMatch(s);

  /// Parts right before [part] that are only food words, joined to it by a
  /// sign or "ve" ("tavuk ve pilav yedim" routed as two parts).
  List<(String, int)> _foodBefore(StoryPart part, StoryContext ctx, int at) {
    final out = <(String, int)>[];
    var edge = at;
    for (var j = part.index - 1; j >= 0; j--) {
      final p = ctx.parts[j];
      final end = p.start + p.part.text.length;
      if (p.start < 0 ||
          p.route != MessageRoute.record ||
          end > edge ||
          !_joint.hasMatch(ctx.input.text.substring(end, edge)) ||
          !_foodLike(p.part.text)) {
        break;
      }
      out.insert(0, (p.part.text, p.start));
      edge = p.start;
    }
    return out;
  }

  /// Parts right after [part] that are only a calorie or gram amount.
  List<(String, int)> _amountsAfter(
    StoryPart part,
    StoryContext ctx,
    (String, int) last,
  ) {
    final out = <(String, int)>[];
    var edge = last.$2 + last.$1.length;
    for (var j = part.index + 1; j < ctx.parts.length; j++) {
      final p = ctx.parts[j];
      if (p.start < 0 ||
          p.start < edge ||
          !_joint.hasMatch(ctx.input.text.substring(edge, p.start)) ||
          !_amountOnly.hasMatch(p.part.text)) {
        break;
      }
      out.add((p.part.text, p.start));
      edge = p.start + p.part.text.length;
    }
    return out;
  }

  MealProposal _unplaced(StoryPart part, StoryContext ctx) => MealProposal(
    partIndex: part.index,
    span: const SourceSpan(0, 0),
    meal: _askedMeal(),
    foods: _askedFoods(),
    kcal: _noKcal(),
    grams: _noGrams(),
    day: const SourcedField(
      key: 'day',
      spec: DaySpec(),
      checkFields: {SourceField.day},
    ),
    writtenAt: ctx.input.writtenAt,
    inputId: ctx.input.inputId,
  );

  MealProposal _proposal(
    List<(String, int)> segs,
    StoryPart part,
    StoryContext ctx,
  ) {
    final input = ctx.input;
    final start = segs.first.$2, end = segs.last.$2 + segs.last.$1.length;
    final text = input.text.substring(start, end);
    final base = start;
    (MealTime, RegExpMatch)? named;
    var meals = 0;
    for (final (m, re) in _mealWords) {
      final hit = re.firstMatch(text);
      if (hit != null) meals++;
      if (hit != null && (named == null || hit.start < named.$2.start)) {
        named = (m, hit);
      }
    }
    // Two meals named in one meal's words: which one is asked.
    if (meals > 1) named = null;
    final k = _burned.hasMatch(input.text)
        ? const <RegExpMatch>[]
        : _kcal.allMatches(text).toList();
    final g = _grams.allMatches(text).toList();
    SourcedField number(String key, String unit, List<RegExpMatch> found) {
      // Two numbers of one unit in one meal: which is meant is not known.
      if (found.length != 1) {
        return SourcedField(key: key, spec: QuantitySpec([unit]));
      }
      final m = found.single;
      return SourcedField(
        key: key,
        spec: QuantitySpec([unit]),
        value: Quantity(_parse(m.group(1))!, unit),
        span: SourceSpan(base + m.start, base + m.end),
        checkFields: const {SourceField.amount, SourceField.unit},
      );
    }

    return MealProposal(
      partIndex: part.index,
      span: SourceSpan(start, end),
      meal: named == null
          ? _askedMeal()
          : SourcedField(
              key: 'meal',
              spec: ChoiceSpec(MealTime.options),
              value: named.$1.option,
              span: SourceSpan(base + named.$2.start, base + named.$2.end),
            ),
      foods: SourcedField(
        key: 'foods',
        spec: const TextSpec(maxLength: 200),
        value: text.trim(),
        span: SourceSpan(start, end),
        checkFields: const {SourceField.type},
      ),
      kcal: number('kcal', kcalUnit, k),
      grams: number('grams', gramUnit, g),
      day: storyDayField(
        (date: null, ask: false, named: false),
        writtenAt: input.writtenAt,
        text: input.text,
        near: start,
      ),
      writtenAt: input.writtenAt,
      raw: text,
      dayPhrase: ctx.dayOf(text).phrase,
      storyText: input.text,
      inputId: input.inputId,
      picture: input.origin == StoryOrigin.picture,
    );
  }

  static SourcedField _askedMeal() =>
      SourcedField(key: 'meal', spec: ChoiceSpec(MealTime.options));

  static SourcedField _askedFoods() => const SourcedField(
    key: 'foods',
    spec: TextSpec(maxLength: 200),
    checkFields: {SourceField.type},
  );

  static SourcedField _noKcal() =>
      const SourcedField(key: 'kcal', spec: QuantitySpec([kcalUnit]));

  static SourcedField _noGrams() =>
      const SourcedField(key: 'grams', spec: QuantitySpec([gramUnit]));

  @override
  ModelRow toModelRow(Proposal p) {
    final m = p as MealProposal;
    final k = m.kcalValue, g = m.gramsValue, foods = m.foodsValue;
    return ModelRow(
      values: [
        if (k != null) ModelValue('kcal', k.value, ValueUnit.kcal),
        if (g != null) ModelValue('grams', g.value, ValueUnit.grams),
      ],
      // That the person ate it is the foods' source: a picture never is.
      names: {if (foods != null && foods.isNotEmpty) 'foods': foods},
      missing: {if (foods == null || foods.isEmpty) 'foods': SourceField.type},
      day: parseStoryDay(m.dayValue),
      dayKey: 'day',
    );
  }

  @override
  List<FieldProblem> validate(Proposal p, StoryContext ctx) {
    final m = p as MealProposal;
    final k = m.kcalValue, g = m.gramsValue, foods = m.foodsValue;
    final day = parseStoryDay(m.dayValue);
    final today = DateTime(ctx.now.year, ctx.now.month, ctx.now.day);
    return [
      if (foods == null || foods.trim().isEmpty)
        const FieldProblem('foods', 'asked'),
      if (foods != null && foods.length > 200)
        const FieldProblem('foods', 'tooLong'),
      if (m.meal.value != null && m.mealValue == null)
        const FieldProblem('meal', 'choice'),
      if (k != null && k.unit != kcalUnit) const FieldProblem('kcal', 'unit'),
      if (k != null && (!k.value.isFinite || k.value <= 0))
        const FieldProblem('kcal', 'notPositive'),
      if (k != null && k.value.isFinite && k.value > 10000)
        const FieldProblem('kcal', 'range'),
      if (g != null && g.unit != gramUnit) const FieldProblem('grams', 'unit'),
      if (g != null && (!g.value.isFinite || g.value <= 0))
        const FieldProblem('grams', 'notPositive'),
      if (g != null && g.value.isFinite && g.value > 10000)
        const FieldProblem('grams', 'range'),
      if (m.dayValue == null) const FieldProblem('day', 'asked'),
      if (m.dayValue != null && day == null)
        const FieldProblem('day', 'notADay'),
      if (day != null && day.isAfter(today))
        const FieldProblem('day', 'future'),
    ];
  }

  /// Model rows of the AI path: `meal_log` with `foods` and, only when the
  /// model read them, `calories` and `grams`. A number the words do not hold
  /// is refused by the check; foods are the part's own words.
  @override
  Proposal? fromModel(
    Map<String, Object?> row,
    int partIndex,
    StoryContext ctx,
  ) {
    if (row['type'] != 'meal_log') return null;
    final data = row['data'];
    if (data is! Map) return null;
    final input = ctx.input;
    final part = partIndex >= 0 ? ctx.parts[partIndex] : null;
    final placed = part != null && part.start >= 0;
    SourcedField number(String key, String unit, Object? v) {
      if (v is! num) return SourcedField(key: key, spec: QuantitySpec([unit]));
      final value = v.toDouble();
      final place = placed
          ? numberSpan(
              part.text,
              part.start,
              value,
              otherwise: SourceConversion.asWritten,
            )
          : null;
      return SourcedField(
        key: key,
        spec: QuantitySpec([unit]),
        value: Quantity(value, unit),
        span: place?.$1,
        conversion: place?.$2 ?? SourceConversion.asWritten,
        checkFields: const {SourceField.amount, SourceField.unit},
      );
    }

    // The meal only when the part's words name that meal.
    final said = MealTime.ofName(data['meal']);
    final hit = said == null || !placed
        ? null
        : _mealWords.firstWhere((w) => w.$1 == said).$2.firstMatch(part.text);
    final meal = hit == null ? null : said;
    final foods = data['foods'];
    final date = row['date'];
    final day = date is String && parseStoryDay(date) != null ? date : null;
    return MealProposal(
      partIndex: partIndex,
      span: part?.span ?? const SourceSpan(0, 0),
      meal: meal == null
          ? _askedMeal()
          : SourcedField(
              key: 'meal',
              spec: ChoiceSpec(MealTime.options),
              value: meal.option,
              span: SourceSpan(part!.start + hit!.start, part.start + hit.end),
            ),
      foods: foods is String && foods.trim().isNotEmpty
          ? SourcedField(
              key: 'foods',
              spec: const TextSpec(maxLength: 200),
              value: foods.trim(),
              checkFields: const {SourceField.type},
            )
          : _askedFoods(),
      kcal: number('kcal', kcalUnit, data['calories']),
      grams: number('grams', gramUnit, data['grams']),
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

  // --- A picture and the words of one meal ----------------------------------

  @override
  Future<List<ExistingRecord>> existingOn(String ownerRef, String day) async {
    final port = _bound;
    if (port == null) return const [];
    return [
      for (final e in await port.dayEntries(ownerRef, day))
        if (e.type == entryType) MealRecord(e),
    ];
  }

  /// A saved meal is this one: same day, same named meal, a food in common,
  /// and no other calorie said.
  @override
  bool same(Proposal p, ExistingRecord e) {
    if (p is! MealProposal || e is! MealRecord) return false;
    final m = p.mealValue, k = p.kcalValue?.value, v = e.entry.value;
    // A picture names no meal: its day and food meet the saved words.
    final meals = p.picture
        ? (m == null || e.meal == null || m == e.meal)
        : (m != null && m == e.meal);
    return meals &&
        p.dayValue == e.entry.day &&
        sharesFood(foodWords(p.foodsValue ?? ''), e.foods) &&
        (k == null || v == null || k == v);
  }

  /// A picture and words of two inputs about one meal: same day, no two
  /// different meals named, a food in common, no two different calories.
  @override
  bool sameProposal(Proposal a, Proposal b) {
    if (a is! MealProposal || b is! MealProposal) return false;
    if (a.inputId == b.inputId) return false;
    // Two sources of one meal are a picture and words; two typed meals of a
    // day are two meals.
    if (a.picture == b.picture) return false;
    final ma = a.mealValue, mb = b.mealValue;
    final ka = a.kcalValue?.value, kb = b.kcalValue?.value;
    return a.dayValue != null &&
        a.dayValue == b.dayValue &&
        (ma == null || mb == null || ma == mb) &&
        (ka == null || kb == null || ka == kb) &&
        sharesFood(
          foodWords(a.foodsValue ?? ''),
          foodWords(b.foodsValue ?? ''),
        );
  }
}
