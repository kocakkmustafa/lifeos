/// L2-077 — the body measure kind: a weight, a body fat or a circumference
/// (waist, hips, chest, neck) said in a story becomes ONE proposal per
/// measure, with the measure read from its own word, the value only when one
/// number with its unit was said, and its day. Nothing is guessed or
/// corrected: a unit not said leaves the value asked; a said foreign unit
/// (pounds, inches) is kept as said and cannot be saved until the person
/// fixes it (never a silent conversion); a value out of range is a problem.
/// A goal, a question, a change (lost, gained), a negation, someone else's
/// measure or the kilos of a thing are no record.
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
import 'package:lifeos/domain/write_gate/write_types.dart';

/// The body measures the health screens keep: weight and body fat are
/// biometrics ('weight', 'body_fat'), the circumferences are fields of a body
/// measurement record.
enum BodyMetric {
  weight('storyBodyWeight', 'weight', 'kg', 20, 400, 0.1),
  bodyFat('storyBodyFat', 'body_fat', '%', 2, 70, 0.5),
  waist('storyBodyWaist', 'waist', 'cm', 20, 250, 0.5),
  hips('storyBodyHips', 'hips', 'cm', 20, 250, 0.5),
  chest('storyBodyChest', 'chest', 'cm', 20, 250, 0.5),
  neck('storyBodyNeck', 'neck', 'cm', 20, 250, 0.5);

  const BodyMetric(
    this.option,
    this.storeKey,
    this.unit,
    this.min,
    this.max,
    this.tolerance,
  );

  /// The l10n key of the choice the strip shows.
  final String option;

  /// The key the store and a model row name it by.
  final String storeKey;

  /// The only unit it is saved in.
  final String unit;
  final double min;
  final double max;

  /// Two values this close are one measure (two sources of one weighing).
  final double tolerance;

  String get totalKey => 'body.$storeKey.day';

  bool inRange(double v) => v >= min && v <= max;

  static BodyMetric? ofOption(Object? o) {
    for (final m in values) {
      if (m.option == o) return m;
    }
    return null;
  }

  static BodyMetric? ofStoreKey(Object? k) {
    for (final m in values) {
      if (m.storeKey == k) return m;
    }
    return null;
  }

  static List<String> get options => [for (final m in values) m.option];
}

/// One body measure, as a story writes and reads it. [metric] is a
/// [BodyMetric.storeKey]; [value] is in [unit]; [day] is 'yyyy-MM-dd'. No
/// other person's data.
class BodyEntry {
  const BodyEntry({
    required this.metric,
    required this.value,
    required this.unit,
    required this.day,
    this.recordId = '',
  });

  /// '' for an entry not yet written.
  final String recordId;
  final String metric;
  final double value;
  final String unit;
  final String day;
}

abstract interface class BodyStoryPort {
  /// ONE journaled write of [e] with [c.key] as idempotency key, under the
  /// journal [c.gate] writes and undoes with (so `undo(journalId)` finds the
  /// row). The scope is taken once, at the start of the write, from
  /// [c.ownerRef] (requests/L2-038.md section 1); when the active scope is
  /// not [c.ownerRef]'s it writes nothing and answers rejected with error
  /// [kHealthForeignOwner]. [c.op] create writes record [c.recordId]; update
  /// replaces the saved measure [c.replaces] in one write, and its undo
  /// restores the old one. The result carries the journal id. A weight or a
  /// body fat goes where the health screens keep biometrics, a circumference
  /// into the body measurement record of the day. Without a bound gate it
  /// writes nothing and answers rejected with error [kHealthNoGate].
  Future<WriteResult> writeBodyEntry(KindWriteContext c, BodyEntry e);

  /// The body measures of [ownerRef]'s [day] from the store the health
  /// screens read, in the order they were written; undone ones are gone.
  /// Empty when the active scope is not [ownerRef]'s.
  Future<List<BodyEntry>> bodyEntries(String ownerRef, String day);
}

abstract final class BodyStoryPorts {
  /// Bound by the health family at start; null = no gate.
  static BodyStoryPort? current;
}

const _l = 'a-zA-ZçğıöşüÇĞİÖŞÜâîûÂÎÛ';

RegExp _words(String alternatives) =>
    RegExp('(?<![$_l])(?:$alternatives)(?![$_l])', caseSensitive: false);

/// The words of each measure, Turkish and English, with the unit a word
/// itself says ("kilom 72": kilo is the kilogram).
final _metricWords = <(BodyMetric, RegExp, String?)>[
  (
    BodyMetric.weight,
    _words(
      'kilo(?:m|mu|yum|yım|dayım|ydum|ym)|kilo geldim|'
      'vücut ağırlığım|vucut agirligim',
    ),
    'kg',
  ),
  (
    BodyMetric.weight,
    _words(
      'tart[ıi]l(?:d[ıi]m|d[ıi]k|m[ıi]ş[ıi]m)|tart[ıi](?:da|ya|m)?|'
      'ağırlığım|agirligim|weigh(?:ed|ing|t)?|weigh-in|body weight|scale',
    ),
    null,
  ),
  (
    BodyMetric.bodyFat,
    _words(
      'ya[ğg] oran[ıi](?:m|m[ıi]z)?|v[üu]cut ya[ğg][ıi]m?|'
      'ya[ğg] y[üu]zde(?:m|si)?|ya[ğg][ıi]m|body ?fat(?: percentage)?|'
      'body-fat|fat percentage',
    ),
    null,
  ),
  (
    BodyMetric.waist,
    _words(
      'bel(?:im|imi|ime)?(?:\\s+(?:çevrem|çevresi|çevre|cevrem|ölçüm|'
      'ölçüsü|olcum))?|waist(?:line)?(?: circumference)?',
    ),
    null,
  ),
  (
    BodyMetric.hips,
    _words(
      'kal[çc]a(?:m|mı|mın)?(?:\\s+(?:çevrem|çevresi|ölçüm))?|basen(?:im)?|'
      'hips?(?: circumference)?',
    ),
    null,
  ),
  (
    BodyMetric.chest,
    _words('göğüs(?:\\s+(?:çevrem|çevresi|ölçüm))?|göğsüm|gogus|gogsum|chest'),
    null,
  ),
  (
    BodyMetric.neck,
    _words('boyun(?:um)?(?:\\s+(?:çevrem|çevresi|ölçüm))?|boynum|neck'),
    null,
  ),
];

/// A goal, a wish or a plan: never a measure taken.
final _plan = _words(
  'hedef[$_l]*|istiyorum|istiyordum|isterim|inmek|inmeye|inmeliyim|'
  'düşmek|olmak|olsun|olmalı[$_l]*|[$_l]+(?:aca[ğk]|ece[ğk])(?:ım|im|ız|iz)|'
  'plan[$_l]*|wants?|wanted|wanna|goal|target|aim(?:ing)?|hope|hoping|will|'
  'going to|gonna|should|would like|wish|reach|get to|need to|try(?:ing)? to|'
  // an ideal, a wish or a condition: "ideal kilom 70", "keşke 70 olsa",
  // "70'e indirmem lazım", "70 kiloya düşersem", "if I weigh 70 kg"
  'ideal[$_l]*|normal|keşke|keske|lazım|lazim|gerek[$_l]*|indir[$_l]*|'
  'düşür[$_l]*|dusur[$_l]*|olsa[$_l]*|olursa[$_l]*|[$_l]+(?:sem|sam)|if|'
  'dream|ideally|hope[$_l]*|must|might|shall|have to|umar[$_l]*|inşallah|'
  'insallah|olur|olacak[$_l]*',
);

/// "I'll weigh", "I'd like to": a plan in short.
final _planShort = RegExp("['’](?:ll|d)(?![$_l])", caseSensitive: false);

/// A question about a measure.
final _question = RegExp(
  '\\?|(?<![$_l])(?:kaç|kac|mı|mi|mu|mü|mıyım|miyim|ne kadar|nedir|'
  'how much|how many|what|do i|am i|did i|does|is my)(?![$_l])',
  caseSensitive: false,
);

/// A change, not a measure ("2 kilo verdim", "lost 2 kg"): no value.
final _change = RegExp(
  '(?<![$_l])(?:verdim|aldım|aldim|vermişim|almışım|vermiştim|almıştım|'
  'kaybettim|azaldı|arttı|düştü|yükseldi|fazla|eksik|lost|lose|losing|'
  'gained|gain|gaining|put on|dropped|more|less|increased|decreased|'
  'düşmüş|artmış|azalmış|inmiş|gitti|incel[$_l]*|zayıfla[$_l]*|fell|shed|'
  'went down|went up|shrank|shrunk|indi|geriledi|küçüldü|reduc[$_l]*|rose|'
  'rise|loss|decreas[$_l]*|dropping|improved)'
  '(?![$_l])|(?<![$_l])(?:down|up)\\s+(?:by\\s+)?\\d',
  caseSensitive: false,
);

/// Someone else's measure.
final _others = _words(
  'annem[$_l]*|babam[$_l]*|oğlum[$_l]*|oglum[$_l]*|kızım[$_l]*|kizim[$_l]*|'
  'eşim[$_l]*|esim[$_l]*|kardeşim[$_l]*|arkadaşım[$_l]*|çocuğum[$_l]*|'
  'bebeğim[$_l]*|kedim[$_l]*|köpeğim[$_l]*|kocam[$_l]*|karım[$_l]*|onun|o|'
  'abim[$_l]*|ablam[$_l]*|dedem[$_l]*|nenem[$_l]*|ninem[$_l]*|'
  'anneannem[$_l]*|babaannem[$_l]*|teyzem[$_l]*|amcam[$_l]*|dayım[$_l]*|'
  'dayim[$_l]*|halam[$_l]*|yeğenim[$_l]*|yegenim[$_l]*|kuzenim[$_l]*|'
  'sevgilim[$_l]*|eniştem[$_l]*|yengem[$_l]*|biz|bizim|tart[ıi]ld[ıi]k|'
  'he|she|they|we|you|his|her|their|your|mom|mum|dad|grandpa|grandma|'
  'the (?:dog|cat|baby|kid|child|boy|girl|puppy)|'
  '(?:my|our) (?:son|daughter|wife|husband|mother|mom|mum|father|dad|'
  'brother|sister|friend|kids?|child|baby|dog|cat|partner|boyfriend|'
  'girlfriend|grandpa|grandma|grandfather|grandmother|granny|aunt|uncle|'
  'cousin|niece|nephew|roommate|colleague)',
);

/// A weighing of a thing or of another one, in English: "weighed the dog",
/// "Ali weighed 80 kg" (a capital name before the verb that is no day or
/// filler word).
final _enOther = RegExp(
  '(?<![$_l])(?!(?:Today|Yesterday|This|Then|Just|Finally|Also|And|So|'
  'Morning|Tonight|Again|Only|Last|Bugün|Dün|Sabah|Akşam|Öğlen|Gece|Yine|'
  'Tartıda|Tartıldım|Tartı|Kilom|Belim)(?![$_l]))[A-ZÇĞİÖŞÜ][$_l]+\\s+'
  '(?:weigh(?:s|ed)|tart)|'
  // a capital name in the genitive: "Ayşe'nin beli"
  '(?<![$_l])[A-ZÇĞİÖŞÜ][$_l]*[\'’]n?[ıiuü]n(?![$_l])',
);

/// A weighing of a thing ("weighed the dog", "Weighing the parcel") or the
/// measure of another one ("Ali's weight"), any case.
final _enObject = RegExp(
  '(?<![$_l])weigh(?:s|ed|ing)?\\s+(?:the|a|an|his|her|their|my|our|your|'
  'it)\\s|(?<![$_l])(?!(?:today|yesterday|tonight|morning|evening|night|week|day)[\'’])'
  '[$_l]+[\'’]s(?![$_l])',
  caseSensitive: false,
);

/// A state of the past, not a measure taken: "eskiden 90 kg'dı", "I used to
/// weigh 90 kg", "20 yaşındayken".
final _past = RegExp(
  '(?<![$_l])(?:eskiden|önceden|onceden|used to|back then|when i was|'
  'years ago|yıllar önce|yillar once|kiloydum|kiloydu|'
  'geçen (?:yıl|sene|ay|hafta)|gecen (?:yil|sene|ay|hafta)|'
  '(?:yıl|sene|ay) önce|(?:last|past) (?:year|month)|'
  '(?:an?|\\d+) (?:years?|months?) ago|months ago)(?![$_l])|'
  '[$_l]{2,}(?<!er|ta|o|a|ic)ken(?![$_l])|'
  '\\d\\s*(?:kg|kilo|cm|%)?\\s*[\'’]\\s*(?:y?d|t)[ıiuü](?:m|k)?(?![$_l])',
  caseSensitive: false,
);

/// A negation: no measure taken.
final _negation = _words(
  'tart[ıi]lmad[ıi][mk]|tartmad[ıi]m|ölçmedim|ölçülmedim|olcmedim|'
  'bakmadım|değil|degil|yok|didn\'t|did not|haven\'t|have not|hasn\'t|not|'
  'never|no|don\'t|forgot',
);

/// The kilos of a thing, a lift, food, a workout or money: another kind's or
/// no record at all.
final _notBody = RegExp(
  '${_words('elma[$_l]*|patates[$_l]*|domates[$_l]*|et|bavul[$_l]*|valiz[$_l]*|'
  'çanta[$_l]*|canta[$_l]*|paket[$_l]*|kutu[$_l]*|kargo[$_l]*|'
  'kaldır[$_l]*|bench|squat[$_l]*|deadlift[$_l]*|press|curl[$_l]*|set|'
  'sets|tekrar[$_l]*|halter[$_l]*|dumbbell[$_l]*|dambıl[$_l]*|barbell|'
  'lift(?:ed|ing|s)?|carr(?:y|ied)|bags?|suitcase[$_l]*|luggage|'
  'box(?:es)?|package[$_l]*|bought|apples?|potato(?:es)?|'
  '[$_l]+(?:lık|lik|luk|lük)|'
  'kcal|kalori[$_l]*|calor[$_l]*|gram[$_l]*|gr|yedim|yedik|ate|eaten|'
  'içtim|drank|protein|karbonhidrat|carbs?|'
  'koş[$_l]*|kostum|yürü[$_l]*|ran|run[$_l]*|walked|km|dakika[$_l]*|dk|'
  'minutes?|mins?|saat|hours?|antrenman[$_l]*|workout|gym|spor|'
  'egzersiz[$_l]*|exercised?|çalıştım|'
  'tl|lira|usd|eur|euro|dollars?|try|pirinç|pirinc|un|şeker|seker|'
  'çuval[$_l]*|cuval[$_l]*|yük|yükü|yüküm|parcels?|rice|flour|sugar|'
  'sacks?|load').pattern}|(?:kg|kilos?|pounds?|lbs?)\\s+of(?![$_l])|[₺\$€£]',
  caseSensitive: false,
);

/// The units a body value may be said in; the canonical code is kept as
/// said, never converted.
String _unitOf(String raw) {
  final u = raw.toLowerCase();
  if (u.startsWith('kg') || u.startsWith('kilo')) return 'kg';
  if (u.startsWith('cm') || u.startsWith('santim')) return 'cm';
  if (u.startsWith('lb') || u.startsWith('pound')) return 'lb';
  if (u == '%') return '%';
  return 'in';
}

const _unitAlt =
    '(?:kg|kilogram[$_l]*|kilo(?!met)[$_l]*|cm|santim[$_l]*|lbs?|pounds?|'
    'inch(?:es)?|inç|in)(?![$_l])|"|″|%';

final _number = RegExp(
  '(?<![\\d.,%])(?:(%)\\s*)?(\\d+(?:[.,]\\d+)?)(?![\\d])'
  '(?:\\s*($_unitAlt))?',
  caseSensitive: false,
);

/// A number of a day, a time or an age is no body value.
final _dayAfter = RegExp(
  '^\\s*(?:[:/]\\d|(?:ocak|şubat|subat|mart|nisan|mayıs|mayis|haziran|'
  'temmuz|ağustos|agustos|eylül|eylul|ekim|kasım|kasim|aralık|aralik|'
  'january|february|march|april|may|june|july|august|september|october|'
  'november|december|jan|feb|mar|apr|jun|jul|aug|sept?|oct|nov|dec|gün|gun|'
  'days?|hafta|weeks?|ay|months?|yıl|yil|years?|yaş[$_l]*|yas[$_l]*|am|pm|'
  'st|nd|rd|th)(?![$_l]))',
  caseSensitive: false,
);
final _monthBefore = RegExp(
  '(?<![$_l])(?:january|february|march|april|may|june|july|august|'
  'september|october|november|december|jan|feb|mar|apr|jun|jul|aug|sept?|'
  'oct|nov|dec)\\.?\\s*\$',
  caseSensitive: false,
);

typedef _Num = ({double value, String? unit, int start, int end});

List<_Num> _numbersIn(String s) => [
  for (final m in _number.allMatches(s))
    if (!_dayAfter.hasMatch(s.substring(m.end)) &&
        !_monthBefore.hasMatch(s.substring(0, m.start)) &&
        double.tryParse(m.group(2)!.replaceAll(',', '.')) != null)
      (
        value: double.parse(m.group(2)!.replaceAll(',', '.')),
        unit: m.group(3) != null
            ? _unitOf(m.group(3)!)
            : (m.group(1) != null ? '%' : null),
        start: m.start,
        end: m.end,
      ),
];

typedef _Metric = ({BodyMetric metric, RegExpMatch word, String? implied});

/// Every measure word of [s], in the order of the words, never two over the
/// same words.
List<_Metric> _metricsIn(String s) {
  final out = <_Metric>[];
  for (final (m, re, implied) in _metricWords) {
    for (final w in re.allMatches(s)) {
      if (out.any((o) => w.start < o.word.end && o.word.start < w.end)) {
        continue;
      }
      out.add((metric: m, word: w, implied: implied));
    }
  }
  out.sort((a, b) => a.word.start.compareTo(b.word.start));
  return out;
}

bool _blocked(String seg) =>
    _plan.hasMatch(seg) ||
    _question.hasMatch(seg) ||
    _change.hasMatch(seg) ||
    _others.hasMatch(seg) ||
    _enOther.hasMatch(seg) ||
    _enObject.hasMatch(seg) ||
    _planShort.hasMatch(seg) ||
    _past.hasMatch(seg) ||
    _negation.hasMatch(seg) ||
    _notBody.hasMatch(seg);

/// A segment whose goal or other person reaches the segments after it in
/// one part ("hedefim 70 kilo ve 80 cm bel", "Oğlumu götürdüm, tartıda 28
/// kg"), until one says the measure is the person's own.
bool _carries(String seg) =>
    _plan.hasMatch(seg) ||
    _planShort.hasMatch(seg) ||
    _others.hasMatch(seg) ||
    _enOther.hasMatch(seg) ||
    _enObject.hasMatch(seg);

/// The part before [index] ends with a goal or another person whose words
/// reach this part ("hedefim 70 kilo ve 80 cm bel").
bool _carriedInto(int index, StoryContext ctx) {
  if (index <= 0 || index > ctx.parts.length) return false;
  final segs = splitCaptureSegments(
    ctx.parts[index - 1].text,
    englishAnd: true,
  );
  return segs.isNotEmpty && segs.any(_carries);
}

final _ownMarker = _words(
  'kilo(?:m|mu|yum)|tart[ıi]ld[ıi]m|belim|kal[çc]am|göğsüm|gogsum|boynum|'
  'ya[ğg] oran[ıi]m|ağırlığım|agirligim|i weigh(?:ed)?|my (?:weight|waist|'
  'hips|chest|neck|body fat)',
);

typedef _Found = ({_Metric metric, List<_Num> numbers});

int _gap(RegExpMatch w, _Num n) => n.start >= w.end
    ? n.start - w.end
    : w.start >= n.end
    ? w.start - n.end
    : 0;

/// Each measure of [s] with the numbers nearest to its word (one measure
/// named twice is one); a measure with no number is none.
List<_Found> _measuresIn(String s) {
  final metrics = _metricsIn(s);
  if (metrics.isEmpty) return const [];
  final byMetric = <BodyMetric, _Metric>{};
  for (final m in metrics) {
    byMetric.putIfAbsent(m.metric, () => m);
  }
  final numbers = <BodyMetric, List<_Num>>{};
  for (final n in _numbersIn(s)) {
    _Metric? best;
    for (final m in metrics) {
      if (best == null || _gap(m.word, n) < _gap(best.word, n)) best = m;
    }
    numbers.putIfAbsent(best!.metric, () => []).add(n);
  }
  return [
    for (final MapEntry(key: metric, value: nums) in numbers.entries)
      (metric: byMetric[metric]!, numbers: nums),
  ]..sort((a, b) => a.metric.word.start.compareTo(b.metric.word.start));
}

class BodyProposal extends Proposal {
  const BodyProposal({
    required this.partIndex,
    required this.span,
    required this.metric,
    required this.value,
    required this.day,
    required this.writtenAt,
    this.metricWords,
    this.raw = '',
    this.dayPhrase,
    this.storyText = '',
    this.inputId = '',
  });

  /// The input it was read from: two items of one input are two measures,
  /// never two sources of one.
  final String inputId;

  @override
  String get kindId => BodyKind.kindId;
  @override
  final int partIndex;
  @override
  final SourceSpan span;

  /// Value: a [BodyMetric.option].
  final SourcedField metric;

  /// Value: [Quantity] in the unit said (the metric's unit to be saved).
  final SourcedField value;
  final SourcedField day;
  final DateTime writtenAt;

  /// The words that named the measure; null when the person chose it.
  final String? metricWords;
  final String raw;
  final String? dayPhrase;
  final String storyText;

  BodyMetric? get metricValue => BodyMetric.ofOption(metric.value);
  Quantity? get quantity => value.value as Quantity?;
  String? get dayValue => day.value as String?;

  @override
  List<SourcedField> get fields => [metric, value, day];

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
      'metric' => _copy(metric: fix(metric), chosen: true),
      'value' => _copy(value: fix(this.value)),
      'day' => _copy(day: fix(day)),
      _ => throw ArgumentError.value(key, 'key'),
    };
  }

  BodyProposal _copy({
    SourcedField? metric,
    SourcedField? value,
    SourcedField? day,
    bool chosen = false,
  }) => BodyProposal(
    partIndex: partIndex,
    span: span,
    metric: metric ?? this.metric,
    value: value ?? this.value,
    day: day ?? this.day,
    writtenAt: writtenAt,
    metricWords: chosen ? null : metricWords,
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
    'metric': metricValue?.storeKey,
    'value': quantity?.value,
    'unit': quantity?.unit,
    'day': dayValue,
  };
}

/// A saved body measure as the health screens read it.
class BodyRecord extends ExistingRecord {
  BodyRecord(this.entry)
    : super(
        recordId: entry.recordId,
        kindId: BodyKind.kindId,
        summary: '${_fmt(entry.value)} ${entry.unit}',
      );
  final BodyEntry entry;

  static String _fmt(double v) =>
      v == v.truncateToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);
}

class BodyWriter implements KindWriter {
  BodyWriter([this._port]);
  final BodyStoryPort? _port;

  @override
  Future<KindWriteResult> write(Proposal p, KindWriteContext c) async {
    final port = _port ?? BodyStoryPorts.current;
    if (port == null) return const KindWriteResult(StoryWriteStatus.noGate);
    if (p is! BodyProposal) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'kind');
    }
    final q = p.quantity, day = p.dayValue;
    if (p.metric.value == null || q == null || day == null) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'asked');
    }
    final m = p.metricValue;
    // Never saved in another unit or out of range: the person fixes it.
    if (m == null ||
        q.unit != m.unit ||
        !q.value.isFinite ||
        !m.inRange(q.value)) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'value');
    }
    final r = await port.writeBodyEntry(
      c,
      BodyEntry(metric: m.storeKey, value: q.value, unit: m.unit, day: day),
    );
    return healthResultOf(r, c.recordId);
  }

  /// A body measure has no derived rows.
  @override
  Future<void> settle(String ownerRef, String day) async {}
}

/// The latest value of one measure on a day, as the health screens show the
/// day's weight, body fat or circumference; empty when there is none.
class BodyTotal implements KindTotal {
  BodyTotal(this.metric, [this._port]);
  final BodyMetric metric;
  final BodyStoryPort? _port;

  @override
  String get key => metric.totalKey;

  @override
  Future<Map<String, num>> read(TotalQuery q) async {
    final port = _port ?? BodyStoryPorts.current;
    if (port == null) return const {};
    BodyEntry? last;
    for (final e in await port.bodyEntries(q.ownerRef, q.day)) {
      if (e.metric == metric.storeKey && e.unit == metric.unit) last = e;
    }
    return last == null ? const {} : {metric.unit: last.value};
  }
}

class BodyKind implements StoryKind, KindDuplicates {
  BodyKind({this._port, this.release = KindRelease.off});

  static const kindId = 'body';
  final BodyStoryPort? _port;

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
  late final KindWriter writer = BodyWriter(_port);

  @override
  late final List<KindTotal> totals = [
    for (final m in BodyMetric.values) BodyTotal(m, _port),
  ];

  BodyStoryPort? get _bound => _port ?? BodyStoryPorts.current;

  @override
  List<Proposal> propose(StoryPart part, StoryContext ctx) {
    if (part.language != 'tr' && part.language != 'en') return const [];
    final out = <Proposal>[];
    var from = 0;
    var carried = _carriedInto(part.index, ctx);
    for (final seg in splitCaptureSegments(part.text, englishAnd: true)) {
      final at = part.text.indexOf(seg, from);
      if (at >= 0) from = at + seg.length;
      if (_blocked(seg)) {
        carried = carried || _carries(seg);
        continue;
      }
      if (carried && !_ownMarker.hasMatch(seg)) continue;
      final found = _measuresIn(seg);
      if (found.isEmpty) continue;
      if (part.start < 0 || at < 0) {
        out.add(_unplaced(part, ctx));
        continue;
      }
      for (final f in found) {
        out.add(_proposal(seg, part.start + at, f, part, ctx));
      }
    }
    return out;
  }

  BodyProposal _unplaced(StoryPart part, StoryContext ctx) => BodyProposal(
    partIndex: part.index,
    span: const SourceSpan(0, 0),
    metric: _askedMetric(),
    value: _askedValue(BodyMetric.weight),
    day: const SourcedField(
      key: 'day',
      spec: DaySpec(),
      checkFields: {SourceField.day},
    ),
    writtenAt: ctx.input.writtenAt,
    inputId: ctx.input.inputId,
  );

  BodyProposal _proposal(
    String seg,
    int base,
    _Found f,
    StoryPart part,
    StoryContext ctx,
  ) {
    final input = ctx.input;
    final (:metric, :numbers) = f;
    final m = metric.metric;
    final word = metric.word;
    final start = numbers.fold<int>(word.start, (a, n) => math.min(a, n.start));
    final end = numbers.fold<int>(word.end, (a, n) => math.max(a, n.end));
    // Two numbers of one measure: which one is meant is not known.
    final n = numbers.length == 1 ? numbers.single : null;
    final unit = n?.unit ?? metric.implied;
    return BodyProposal(
      partIndex: part.index,
      span: SourceSpan(base + start, base + end),
      metric: SourcedField(
        key: 'metric',
        spec: ChoiceSpec(BodyMetric.options),
        value: m.option,
        span: SourceSpan(base + word.start, base + word.end),
        checkFields: const {SourceField.type},
      ),
      value: n == null || unit == null
          ? _askedValue(m)
          : SourcedField(
              key: 'value',
              spec: QuantitySpec([m.unit]),
              value: Quantity(n.value, unit),
              span: SourceSpan(base + n.start, base + n.end),
              checkFields: const {SourceField.amount, SourceField.unit},
            ),
      day: storyDayField(
        (date: null, ask: false, named: false),
        writtenAt: input.writtenAt,
        text: input.text,
        near: base + start,
      ),
      writtenAt: input.writtenAt,
      metricWords: word.group(0),
      raw: seg,
      dayPhrase: ctx.dayOf(seg).phrase,
      storyText: input.text,
      inputId: input.inputId,
    );
  }

  static SourcedField _askedMetric() => SourcedField(
    key: 'metric',
    spec: ChoiceSpec(BodyMetric.options),
    checkFields: const {SourceField.type},
  );

  static SourcedField _askedValue(BodyMetric m) => SourcedField(
    key: 'value',
    spec: QuantitySpec([m.unit]),
    checkFields: const {SourceField.amount, SourceField.unit},
  );

  /// The model check has no unit for kilograms, percent or centimetres: the
  /// number is checked as written (as a count), the unit by the validator.
  @override
  ModelRow toModelRow(Proposal p) {
    final b = p as BodyProposal;
    final q = b.quantity;
    final words = b.metricWords;
    return ModelRow(
      values: [if (q != null) ModelValue('value', q.value, ValueUnit.count)],
      names: {if (words != null && words.isNotEmpty) 'metric': words},
      missing: {
        if (q == null) 'value': SourceField.amount,
        if (b.metric.value == null) 'metric': SourceField.type,
      },
      day: parseStoryDay(b.dayValue),
      dayKey: 'day',
    );
  }

  @override
  List<FieldProblem> validate(Proposal p, StoryContext ctx) {
    final b = p as BodyProposal;
    final q = b.quantity, m = b.metricValue;
    final day = parseStoryDay(b.dayValue);
    final today = DateTime(ctx.now.year, ctx.now.month, ctx.now.day);
    final sane = q != null && q.value.isFinite && q.value > 0;
    return [
      if (b.metric.value == null) const FieldProblem('metric', 'asked'),
      if (b.metric.value != null && m == null)
        const FieldProblem('metric', 'choice'),
      if (q == null) const FieldProblem('value', 'asked'),
      if (q != null && m != null && q.unit != m.unit)
        const FieldProblem('value', 'unit'),
      if (q != null && !sane) const FieldProblem('value', 'notPositive'),
      if (sane && m != null && q.unit == m.unit && !m.inRange(q.value))
        const FieldProblem('value', 'range'),
      if (b.dayValue == null) const FieldProblem('day', 'asked'),
      if (b.dayValue != null && day == null)
        const FieldProblem('day', 'notADay'),
      if (day != null && day.isAfter(today))
        const FieldProblem('day', 'future'),
    ];
  }

  /// Model rows of the AI path: `health_log` with `weight`, `body_fat`,
  /// `waist`, `hips`, `chest` or `neck`. The measure only when the part's
  /// words name it; the value only when its number and its unit are written
  /// there (else asked, never the model's number).
  @override
  Proposal? fromModel(
    Map<String, Object?> row,
    int partIndex,
    StoryContext ctx,
  ) {
    if (row['type'] != 'health_log') return null;
    final data = row['data'];
    if (data is! Map) return null;
    BodyMetric? said;
    num? v;
    for (final m in BodyMetric.values) {
      final x = data[m.storeKey];
      if (x is num) {
        said = m;
        v = x;
        break;
      }
    }
    if (said == null || v == null) return null;
    final modelValue = v.toDouble();
    final input = ctx.input;
    final part = partIndex >= 0 ? ctx.parts[partIndex] : null;
    final placed = part != null && part.start >= 0;
    final text = placed ? part.text : '';
    // Read the words as propose reads them: a segment with a goal, a
    // question, a change, another person or a thing gives nothing; the
    // number counts only when the words give exactly it to this measure.
    ({int start, int end, String words, String? implied})? word;
    ({int start, int end, double value, String? unit})? number;
    var onlyBlocked = false;
    if (placed) {
      var from = 0;
      var carried = _carriedInto(partIndex, ctx);
      for (final seg in splitCaptureSegments(text, englishAnd: true)) {
        final at = text.indexOf(seg, from);
        if (at < 0) continue;
        from = at + seg.length;
        final blocked = _blocked(seg);
        final kept = !blocked && (!carried || _ownMarker.hasMatch(seg));
        if (blocked) carried = carried || _carries(seg);
        final own = _metricsIn(seg).where((m) => m.metric == said).firstOrNull;
        if (own == null) continue;
        if (!kept) {
          onlyBlocked = word == null;
          continue;
        }
        onlyBlocked = false;
        word ??= (
          start: at + own.word.start,
          end: at + own.word.end,
          words: own.word.group(0)!,
          implied: own.implied,
        );
        for (final f in _measuresIn(seg)) {
          if (f.metric.metric != said || f.numbers.length != 1) continue;
          final n = f.numbers.single;
          if ((n.value - modelValue).abs() >= 1e-9) continue;
          word = (
            start: at + f.metric.word.start,
            end: at + f.metric.word.end,
            words: f.metric.word.group(0)!,
            implied: f.metric.implied,
          );
          number = (
            start: at + n.start,
            end: at + n.end,
            value: n.value,
            unit: n.unit,
          );
        }
        if (number != null) break;
      }
    }
    // The measure is named only where it is no measure taken: none.
    if (word == null && onlyBlocked) return null;
    final unit = number?.unit ?? word?.implied;
    final base = placed ? part.start : 0;
    final own = [
      if (word != null) SourceSpan(base + word.start, base + word.end),
      if (number != null) SourceSpan(base + number.start, base + number.end),
    ];
    final date = row['date'];
    final day = date is String && parseStoryDay(date) != null ? date : null;
    return BodyProposal(
      partIndex: partIndex,
      span: own.isEmpty
          ? part?.span ?? const SourceSpan(0, 0)
          : SourceSpan(
              own.map((x) => x.start).reduce(math.min),
              own.map((x) => x.end).reduce(math.max),
            ),
      metric: word == null
          ? _askedMetric()
          : SourcedField(
              key: 'metric',
              spec: ChoiceSpec(BodyMetric.options),
              value: said.option,
              span: own.first,
              checkFields: const {SourceField.type},
            ),
      value: number == null || unit == null
          ? _askedValue(said)
          : SourcedField(
              key: 'value',
              spec: QuantitySpec([said.unit]),
              value: Quantity(number.value, unit),
              span: own.last,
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
      metricWords: word?.words,
      storyText: input.text,
      inputId: input.inputId,
    );
  }

  // --- A measure met again ---------------------------------------------------

  @override
  Future<List<ExistingRecord>> existingOn(String ownerRef, String day) async {
    final port = _bound;
    if (port == null) return const [];
    // Newest first: a measure met again meets the value the day shows
    // ([BodyTotal] reads the last), and a replace changes that one.
    return [
      for (final e in (await port.bodyEntries(ownerRef, day)).reversed)
        if (BodyMetric.ofStoreKey(e.metric) != null) BodyRecord(e),
    ];
  }

  /// A saved measure of the same metric and day is this one: with a close
  /// value the same weighing, with another value a conflict the person
  /// decides (keep, both, replace); never merged by itself.
  @override
  bool same(Proposal p, ExistingRecord e) {
    if (p is! BodyProposal || e is! BodyRecord) return false;
    final m = p.metricValue;
    return m != null &&
        p.quantity != null &&
        m.storeKey == e.entry.metric &&
        p.dayValue == e.entry.day;
  }

  /// Two inputs of one weighing (typed and a scale): same metric and day, a
  /// close value in one unit. Two measures of one input are never one.
  @override
  bool sameProposal(Proposal a, Proposal b) {
    if (a is! BodyProposal || b is! BodyProposal) return false;
    if (a.inputId == b.inputId) return false;
    final m = a.metricValue, qa = a.quantity, qb = b.quantity;
    return m != null &&
        m == b.metricValue &&
        a.dayValue != null &&
        a.dayValue == b.dayValue &&
        qa != null &&
        qb != null &&
        qa.unit == qb.unit &&
        (qa.value - qb.value).abs() <= m.tolerance + 1e-9;
  }
}
