/// L2-078 — the pulse and blood pressure kind: a pulse (or a resting pulse)
/// or a blood pressure said in a story becomes ONE proposal per reading, the
/// measure read from its own word and the numbers only as the person said
/// them. The two numbers of a blood pressure are one reading: proposed,
/// saved, changed and undone together, the first said number the upper one.
/// Nothing is guessed or corrected: a pair said the wrong way round or a
/// number out of the possible range is a problem the person fixes (never
/// swapped, never converted: "12/8" stays 12/8); a pressure with one number
/// leaves the unknown one asked. A goal, a limit, a question, a change, a
/// dose, a negation, someone else's reading or a past one is no record. The
/// kind never says anything about health from a number.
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

/// The readings the health screens keep: a pulse ('heart_rate'), a resting
/// pulse ('resting_hr') and a blood pressure (an upper and a lower number).
enum VitalsMetric {
  pulse('storyVitalsPulse', 'pulse', 'bpm'),
  restingPulse('storyVitalsRestingPulse', 'resting_pulse', 'bpm'),
  pressure('storyVitalsPressure', 'pressure', 'mmHg');

  const VitalsMetric(this.option, this.storeKey, this.unit);

  /// The l10n key of the choice the strip shows.
  final String option;

  /// The name the store side and a model row give it.
  final String storeKey;

  /// The only unit it is saved in.
  final String unit;

  bool get isPressure => this == pressure;

  String get totalKey => 'vitals.$storeKey.day';

  static VitalsMetric? ofOption(Object? o) {
    for (final m in values) {
      if (m.option == o) return m;
    }
    return null;
  }

  static VitalsMetric? ofStoreKey(Object? k) {
    for (final m in values) {
      if (m.storeKey == k) return m;
    }
    return null;
  }

  /// The choices of a pulse; a pressure is never turned into a pulse.
  static List<String> get pulseOptions => [pulse.option, restingPulse.option];
}

/// The possible ranges: outside is a problem, never saved.
const _pulseRange = (min: 20.0, max: 250.0);
const _upperRange = (min: 50.0, max: 260.0);
const _lowerRange = (min: 25.0, max: 160.0);

bool _inside(double v, ({double min, double max}) r) =>
    v >= r.min && v <= r.max;

/// One pulse or blood pressure reading, as a story writes and reads it.
/// [metric] is a [VitalsMetric.storeKey]; [values] are one pulse in bpm, or
/// the upper and the lower number in mmHg (either one null for a lone half
/// brought in from elsewhere); [day] is 'yyyy-MM-dd'. No other person's data.
class VitalsEntry {
  const VitalsEntry({
    required this.metric,
    required this.values,
    required this.day,
    this.recordId = '',
  });

  /// '' for an entry not yet written.
  final String recordId;
  final String metric;
  final List<double?> values;
  final String day;
}

abstract interface class VitalsStoryPort {
  /// ONE journaled write of [e] with [c.key] as idempotency key, under the
  /// journal [c.gate] writes and undoes with. The scope is taken once, at the
  /// start of the write, from [c.ownerRef]; when the active scope is not
  /// [c.ownerRef]'s it writes nothing and answers rejected with error
  /// [kHealthForeignOwner]. [c.op] create writes reading [c.recordId];
  /// update replaces the saved reading [c.replaces] (for a pressure both of
  /// its numbers) in one write, and its undo restores the old one. Without a
  /// bound gate it writes nothing and answers rejected with error
  /// [kHealthNoGate].
  Future<WriteResult> writeVitalsEntry(KindWriteContext c, VitalsEntry e);

  /// The readings of [ownerRef]'s [day] from the store the health screens
  /// read, in the order they were taken; undone ones are gone. Empty when the
  /// active scope is not [ownerRef]'s.
  Future<List<VitalsEntry>> vitalsEntries(String ownerRef, String day);
}

abstract final class VitalsStoryPorts {
  /// Bound by the health family at start; null = no gate.
  static VitalsStoryPort? current;
}

const _l = 'a-zA-ZçğıöşüÇĞİÖŞÜâîûÂÎÛ';

RegExp _words(String alternatives) =>
    RegExp('(?<![$_l])(?:$alternatives)(?![$_l])', caseSensitive: false);

/// The words of each measure, Turkish and English. A resting pulse comes
/// before the pulse, so its longer words win.
final _metricWords = <(VitalsMetric, RegExp)>[
  (
    VitalsMetric.restingPulse,
    _words(
      '(?:dinlenik|istirahat|dinlenme) '
      '(?:nab[ıi]z[$_l]*|nabz[$_l]*|kalp h[ıi]z[$_l]*)|'
      'resting (?:heart ?rate|pulse|hr)|rhr',
    ),
  ),
  (
    VitalsMetric.pulse,
    _words(
      'nab[ıi]z(?:[ıi]m)?|nabz[ıi](?:m|m[ıi])?|'
      'kalp (?:at[ıi]ş[ıi]m?|atis[ıi]m?|h[ıi]z[ıi]m?|ritmim)|'
      'pulse|heart ?rate|heartbeat',
    ),
  ),
  (
    VitalsMetric.pressure,
    _words(
      '(?:büyük |buyuk |küçük |kucuk )?tansiyon(?:um|u|umu|uma|umun|unu)?|'
      'kan bas[ıi]nc[ıi](?:m|m[ıi])?|blood pressure|bp|'
      '(?:sistolik|diastolik|systolic|diastolic)(?: (?:bp|pressure|basınç))?',
    ),
  ),
];

/// Labels of the two numbers of a pressure.
final _upperLabel = _words('büyük|buyuk|üst|ust|sistolik|systolic|upper|top');
final _lowerLabel = _words('küçük|kucuk|alt|diastolik|diastolic|lower|bottom');

/// A goal, a wish, a plan or a limit: never a reading taken.
final _plan = _words(
  'hedef[$_l]*|istiyorum|istiyordum|isterim|inmek|inmeye|inmeliyim|'
  'düşmek|olmak|olsun|olmalı[$_l]*|[$_l]+(?:aca[ğk]|ece[ğk])(?:ım|im|ız|iz)|'
  'plan[$_l]*|wants?|wanted|wanna|goal|target|aim(?:ing)?|hope|hoping|will|'
  'going to|gonna|should|would like|wish|reach|get to|needs? to|has to|'
  'ought to|supposed to|try(?:ing)? to|[$_l]+(?:meli|malı)[$_l]*|'
  '[$_l]+(?:acak|ecek)[$_l]*|'
  'ideal[$_l]*|normal[$_l]*|keşke|keske|lazım|lazim|gerek[$_l]*|indir[$_l]*|'
  'düşür[$_l]*|dusur[$_l]*|olsa[$_l]*|olursa[$_l]*|(?!aksam)[$_l]+(?:sem|sam)|if|'
  'ideally|must|might|shall|have to|umar[$_l]*|inşallah|insallah|olur|'
  'olacak[$_l]*|'
  // a limit or a range is no reading: "130'un altında", "below 140"
  'alt[ıi]nda|alt[ıi]na|üstünde|ustunde|üzerinde|uzerinde|aş(?:ma|mamal)[$_l]*|'
  'below|under|less than|more than|above|en fazla|en az|at most|at least|'
  'aras[ıi](?:nda)?|between|range|max[$_l]*|min',
);

/// "I'll measure", "I'd like to": a plan in short.
final _planShort = RegExp("['’](?:ll|d)(?![$_l])", caseSensitive: false);

/// A question about a reading.
final _question = RegExp(
  '\\?|(?<![$_l])(?:kaç|kac|mı|mi|mu|mü|mıyım|miyim|ne kadar|nedir|'
  'how much|how many|what|do i|am i|did i|does|is my|is it|is that)'
  '(?![$_l])',
  caseSensitive: false,
);

/// A change, not a reading ("nabzım 10 düştü", "my bp went up"): no value.
final _change = RegExp(
  '(?<![$_l])(?:azaldı|arttı|düştü|yükseldi|fırladı|firladi|fazla|eksik|'
  'dropped|increased|decreased|düşmüş|artmış|azalmış|inmiş|indi|geriledi|'
  'fell|went down|went up|rose|rise|decreas[$_l]*|increas[$_l]*|dropping|'
  'improved|more|less|daha)'
  '(?![$_l])|(?<![$_l])(?:down|up)\\s+(?:by\\s+)?\\d',
  caseSensitive: false,
);

/// Someone else's reading.
final _others = _words(
  'annem[$_l]*|babam[$_l]*|oğlum[$_l]*|oglum[$_l]*|kızım[$_l]*|kizim[$_l]*|'
  'eşim[$_l]*|esim[$_l]*|kardeşim[$_l]*|arkadaşım[$_l]*|çocuğum[$_l]*|'
  'bebeğim[$_l]*|kedim[$_l]*|köpeğim[$_l]*|kocam[$_l]*|karım[$_l]*|onun|o|'
  'abim[$_l]*|ablam[$_l]*|dedem[$_l]*|nenem[$_l]*|ninem[$_l]*|'
  'anneannem[$_l]*|babaannem[$_l]*|teyzem[$_l]*|amcam[$_l]*|dayım[$_l]*|'
  'dayim[$_l]*|halam[$_l]*|yeğenim[$_l]*|yegenim[$_l]*|kuzenim[$_l]*|'
  'sevgilim[$_l]*|eniştem[$_l]*|yengem[$_l]*|hasta[$_l]*|biz|bizim|'
  'komşum[$_l]*|komsum[$_l]*|patronum[$_l]*|müşterim[$_l]*|musterim[$_l]*|'
  'misafirim[$_l]*|danışanım[$_l]*|danisanim[$_l]*|'
  'sen|senin|siz|sizin|'
  // another one's reading in the genitive: "komşumun tansiyonu"
  '[$_l]+n?[ıiuü]n (?:tansiyonu|nabz[ıi]|kan bas[ıi]nc[ıi]|kalp h[ıi]z[ıi])|'
  'he|she|they|we|you|his|her (?:pulse|heart|blood|bp|resting)|their|your|'
  'mom|mum|dad|grandpa|grandma|'
  'patient[$_l]*|the (?:dog|cat|baby|kid|child|boy|girl|puppy)|'
  '(?:my|our) (?:son|daughter|wife|husband|mother|mom|mum|father|dad|'
  'brother|sister|friend|kids?|child|baby|dog|cat|partner|boyfriend|'
  'girlfriend|grandpa|grandma|grandfather|grandmother|granny|aunt|uncle|'
  'cousin|niece|nephew|roommate|colleague|neighbou?r|boss|client|customer|'
  'guest|coworker|co-worker)|'
  // a person checked who is not the own reading: "checked my neighbor"
  '(?:checked|measured|took) (?:my|our) '
  '(?!(?:own|pulse|heart|blood|bp|resting|pressure)(?![$_l]))[$_l]+',
);

/// Another one by name: "Ali's pulse", "Ayşe'nin tansiyonu", "Ali measured".
final _byName = RegExp(
  '(?<![$_l])[A-ZÇĞİÖŞÜ][$_l]*[\'’]n?[ıiuü]n(?![$_l])|'
  '(?<![$_l])(?!(?:today|yesterday|tonight|morning|evening|night|week|day|'
  'it|that|what|there|here|let)[\'’])[$_l]+[\'’]s(?![$_l])',
  caseSensitive: false,
);

/// A reading of the past, not one taken now: "eskiden tansiyonum 150/95'ti",
/// "my pulse used to be 90".
final _past = RegExp(
  '(?<![$_l])(?:eskiden|önceden|onceden|used to|back then|when i was|'
  'years ago|yıllar önce|yillar once|'
  'geçen (?:yıl|sene|ay|hafta)|gecen (?:yil|sene|ay|hafta)|'
  '(?:yıl|sene|ay) önce|(?:last|past) (?:year|month)|'
  '(?:an?|\\d+) (?:years?|months?) ago|months ago|yaş[$_l]*ken|'
  'gençken|gencken|çocukken|cocukken)(?![$_l])|'
  '\\d\\s*(?:bpm|mmhg)?\\s*[\'’]\\s*(?:y?d|t)[ıiuü](?:m|k)?(?![$_l])',
  caseSensitive: false,
);

/// A negation: no reading taken.
final _negation = _words(
  'ölçmedim|olcmedim|ölçemedim|olcemedim|ölçmeyi unuttum|bakmadım|bakmadim|'
  'bakamadım|değil|degil|yok|didn\'t|did not|haven\'t|have not|hasn\'t|not|'
  'never|no|don\'t|forgot|unuttum',
);

/// A dose, a medicine, money or a workout figure: never a reading.
final _notVitals = RegExp(
  '${_words('mg|miligram[$_l]*|mcg|µg|ml|ilaç[$_l]*|ilac[$_l]*|hap[$_l]*|'
  'tablet[$_l]*|doz[$_l]*|dose[$_l]*|dosage|pills?|medication[$_l]*|'
  'aldım|aldim|içtim|ictim|took|takes?|taken|taking|bought|blockers?|'
  'aleti|ölçer[$_l]*|olcer[$_l]*|cihaz[$_l]*|kullan[$_l]*|başla[$_l]*|'
  'basla[$_l]*|started|starting|start|beta|bloker[$_l]*|için|icin|'
  'oximeter[$_l]*|oksimetre[$_l]*|strap[$_l]*|costs?|paid|pay|price[$_l]*|'
  'priced|bucks|fiyat[$_l]*|ödedim|odedim|purchased|satın|satin|'
  'medicine[$_l]*|drugs?|iğne[$_l]*|igne[$_l]*|injection[$_l]*|'
  'ins[üu]lin[$_l]*|units?|ünite[$_l]*|reçete[$_l]*|recete[$_l]*|'
  'prescri[$_l]*|kutu[$_l]*|tl|lira|usd|eur|euro|dollars?|'
  'kcal|kalori[$_l]*|calor[$_l]*|adım[$_l]*|adim[$_l]*|steps?|km|'
  'kg|kilo[$_l]*|cm|%|watt[s]?|rpm|devir').pattern}|[₺\$€£%]',
  caseSensitive: false,
);

/// A unit as the person said it: kept, never converted.
String _unitOf(String raw) {
  final u = raw.toLowerCase().replaceAll(' ', '');
  if (u.startsWith('mm')) return 'mmHg';
  if (u.startsWith('cm')) return 'cmHg';
  return 'bpm';
}

const _unitAlt =
    '(?:bpm|at[ıi]m(?:/dk|/dakika)?|vuru[şs]|beats?(?: per minute| a minute|'
    '/min)?|mm ?hg|cm ?hg)(?![$_l])';

/// Two numbers said as one pressure: "120/80", "120 / 80", "120-80",
/// "120'ye 80", "12'ye 8", "120 over 80", "120 80"; a unit after them.
final _pair = RegExp(
  '(?<![\\d.,/$_l])(\\d{1,3})\\s*'
  '(?:[/\\\\-]\\s*|[\'’]\\s*y?[ea](?![$_l])\\s*|\\s+(?:over|üzerine)\\s+|\\s+)'
  '(\\d{1,3})(?![\\d/]|[.,]\\d)(?:\\s*($_unitAlt))?',
  caseSensitive: false,
);

final _number = RegExp(
  '(?<![\\d.,/$_l])(\\d{1,3}(?:[.,]\\d+)?)(?![\\d]|[.,]\\d)'
  '(?:\\s*($_unitAlt))?',
  caseSensitive: false,
);

/// A number of a day, a time or an age is no reading.
final _dayAfter = RegExp(
  '^\\s*(?:[:./]\\d|[\'’]?\\s*(?:de|da|te|ta|den|dan|ten|tan)(?![$_l])|'
  '(?:ocak|şubat|subat|mart|nisan|mayıs|mayis|haziran|'
  'temmuz|ağustos|agustos|eylül|eylul|ekim|kasım|kasim|aralık|aralik|'
  'january|february|march|april|may|june|july|august|september|october|'
  'november|december|jan|feb|mar|apr|jun|jul|aug|sept?|oct|nov|dec|gün|gun|'
  'days?|hafta|weeks?|ay|months?|yıl|yil|years?|yaş[$_l]*|yas[$_l]*|am|pm|'
  'st|nd|rd|th|saat[$_l]*|hours?|dakika[$_l]*|dk|min(?:ute)?s?|sn|'
  'saniye[$_l]*|seconds?|kez|kere|times?|defa)(?![$_l]))',
  caseSensitive: false,
);
final _before = RegExp(
  '(?<![$_l])(?:january|february|march|april|may|june|july|august|'
  'september|october|november|december|jan|feb|mar|apr|jun|jul|aug|sept?|'
  'oct|nov|dec|saat)\\.?\\s*\$',
  caseSensitive: false,
);

bool _dayOrTime(String s, int start, int end) =>
    _dayAfter.hasMatch(s.substring(end)) ||
    _before.hasMatch(s.substring(0, start));

typedef _Num = ({double value, String? unit, int start, int end});
typedef _Pair = ({_Num upper, _Num lower, int start, int end});

List<_Pair> _pairsIn(String s) => [
  for (final m in _pair.allMatches(s))
    if (!_dayOrTime(s, m.start, m.end)) _pairOf(m),
];

_Pair _pairOf(RegExpMatch m) {
  final a = m.group(1)!, b = m.group(2)!;
  final unit = m.group(3) == null ? null : _unitOf(m.group(3)!);
  final at = m.start + m.group(0)!.indexOf(b, a.length);
  return (
    upper: (
      value: double.parse(a),
      unit: unit,
      start: m.start,
      end: m.start + a.length,
    ),
    lower: (value: double.parse(b), unit: unit, start: at, end: m.end),
    start: m.start,
    end: m.end,
  );
}

List<_Num> _numbersIn(String s) => [
  for (final m in _number.allMatches(s))
    if (!_dayOrTime(s, m.start, m.end) &&
        double.tryParse(m.group(1)!.replaceAll(',', '.')) != null)
      (
        value: double.parse(m.group(1)!.replaceAll(',', '.')),
        unit: m.group(2) == null ? null : _unitOf(m.group(2)!),
        start: m.start,
        end: m.end,
      ),
];

typedef _Word = ({VitalsMetric metric, RegExpMatch word});

/// Every measure word of [s], in the order of the words, never two over the
/// same words.
List<_Word> _wordsIn(String s) {
  final out = <_Word>[];
  for (final (m, re) in _metricWords) {
    for (final w in re.allMatches(s)) {
      if (out.any((o) => w.start < o.word.end && o.word.start < w.end)) {
        continue;
      }
      out.add((metric: m, word: w));
    }
  }
  out.sort((a, b) => a.word.start.compareTo(b.word.start));
  return out;
}

/// A measure word of a third person ("tansiyonu", "nabzı"): whose reading it
/// is the segment does not say, so it gives a value only with own words
/// ("tansiyonu ölçtüm 120/80").
final _third = _words(
  'tansiyonu|nabz[ıi]|kan bas[ıi]nc[ıi]|kalp h[ıi]z[ıi]|kalp at[ıi]ş[ıi]|'
  'kalp atisi',
);

bool _blocked(String seg) =>
    (_third.hasMatch(seg) && !_ownMarker.hasMatch(seg)) ||
    _plan.hasMatch(seg) ||
    _planShort.hasMatch(seg) ||
    _question.hasMatch(seg) ||
    _change.hasMatch(seg) ||
    _others.hasMatch(seg) ||
    _byName.hasMatch(seg) ||
    _past.hasMatch(seg) ||
    _negation.hasMatch(seg) ||
    _notVitals.hasMatch(seg);

/// A segment whose goal or other person reaches the segments after it in one
/// part ("annemin tansiyonu yüksek, 150/95"), until one says the reading is
/// the person's own.
bool _carries(String seg) =>
    _plan.hasMatch(seg) ||
    _planShort.hasMatch(seg) ||
    _others.hasMatch(seg) ||
    _byName.hasMatch(seg);

bool _carriedInto(int index, StoryContext ctx) {
  if (index <= 0 || index > ctx.parts.length) return false;
  // Every earlier part: "Annemi götürdüm. Çok bekledik. Tansiyonu 150/95."
  for (var i = index - 1; i >= 0; i--) {
    final segs = splitCaptureSegments(ctx.parts[i].text, englishAnd: true);
    if (segs.any(_carries)) return true;
  }
  return false;
}

final _ownMarker = _words(
  'nabz[ıi]m|nab[ıi]z[ıi]m|tansiyonum|kan bas[ıi]nc[ıi]m|ölçtüm|olctum|'
  'kalp h[ıi]z[ıi]m|my (?:pulse|heart ?rate|blood pressure|bp|resting heart '
  'rate)|i measured|i checked',
);

/// One reading read from the words: the measure, its word and the numbers
/// the words give it (null = asked; for a pressure [upper] and [lower] each).
typedef _Read = ({
  VitalsMetric metric,
  RegExpMatch word,
  _Num? value,
  _Num? upper,
  _Num? lower,
  int start,
  int end,
});

int _gap(int ws, int we, int s, int e) => s >= we
    ? s - we
    : ws >= e
    ? ws - e
    : 0;

/// The readings of one segment: each pair goes to the nearest measure word,
/// then each loose number. A pulse with exactly one number has it; a pressure
/// has its numbers only from exactly one pair or from both labels, a lone
/// labelled number gives only its half; anything else leaves them asked.
List<_Read> _readingsIn(String s) {
  final words = _wordsIn(s);
  if (words.isEmpty) return const [];
  // The numbers of a measure named twice ("systolic 131 diastolic 84") go
  // to its first word: one measure of a segment is one reading.
  final firstOf = <VitalsMetric, _Word>{};
  for (final w in words) {
    firstOf.putIfAbsent(w.metric, () => w);
  }
  _Word nearest(int start, int end) =>
      firstOf[words
          .reduce(
            (a, b) =>
                _gap(b.word.start, b.word.end, start, end) <
                    _gap(a.word.start, a.word.end, start, end)
                ? b
                : a,
          )
          .metric]!;
  final pairs = _pairsIn(s);
  final pairsOf = <_Word, List<_Pair>>{};
  for (final p in pairs) {
    pairsOf.putIfAbsent(nearest(p.start, p.end), () => []).add(p);
  }
  final loose = [
    for (final n in _numbersIn(s))
      if (!pairs.any((p) => n.start < p.end && p.start < n.end)) n,
  ];
  final looseOf = <_Word, List<_Num>>{};
  for (final n in loose) {
    looseOf.putIfAbsent(nearest(n.start, n.end), () => []).add(n);
  }
  final out = <_Read>[];
  final seen = <VitalsMetric>{};
  for (final w in words) {
    final ps = pairsOf[w] ?? const <_Pair>[];
    final ns = looseOf[w] ?? const <_Num>[];
    // One measure named twice in a segment is one reading.
    if (!seen.add(w.metric)) continue;
    if (ps.isEmpty && ns.isEmpty) continue;
    final spans = [
      (w.word.start, w.word.end),
      for (final p in ps) (p.start, p.end),
      for (final n in ns) (n.start, n.end),
    ];
    final start = spans.map((x) => x.$1).reduce(math.min);
    final end = spans.map((x) => x.$2).reduce(math.max);
    if (!w.metric.isPressure) {
      final one = ps.isEmpty && ns.length == 1 ? ns.single : null;
      out.add((
        metric: w.metric,
        word: w.word,
        value: one,
        upper: null,
        lower: null,
        start: start,
        end: end,
      ));
      continue;
    }
    _Num? upper, lower;
    if (ps.length == 1 && ns.isEmpty) {
      upper = ps.single.upper;
      lower = ps.single.lower;
    } else if (ps.isEmpty && ns.length <= 2) {
      // Labelled numbers: "büyük 130 küçük 85", "diastolic 85".
      for (final n in ns) {
        final before = s.substring(0, n.start);
        final up = _upperLabel.allMatches(before).lastOrNull;
        final low = _lowerLabel.allMatches(before).lastOrNull;
        final label = switch ((up, low)) {
          (null, null) => null,
          (_?, null) => 'u',
          (null, _?) => 'l',
          (final u?, final l?) => u.start > l.start ? 'u' : 'l',
        };
        if (label == 'u' && upper == null) {
          upper = n;
        } else if (label == 'l' && lower == null) {
          lower = n;
        } else {
          upper = lower = null;
          break;
        }
      }
    }
    out.add((
      metric: w.metric,
      word: w.word,
      value: null,
      upper: upper,
      lower: lower,
      start: start,
      end: end,
    ));
  }
  return out;
}

class VitalsProposal extends Proposal {
  const VitalsProposal({
    required this.partIndex,
    required this.span,
    required this.pressure,
    required this.metric,
    required this.value,
    required this.upper,
    required this.lower,
    required this.day,
    required this.writtenAt,
    this.metricWords,
    this.raw = '',
    this.dayPhrase,
    this.storyText = '',
    this.inputId = '',
  });

  /// The input it was read from: two items of one input are two readings,
  /// never two sources of one.
  final String inputId;

  @override
  String get kindId => VitalsKind.kindId;
  @override
  final int partIndex;
  @override
  final SourceSpan span;

  /// A blood pressure (fields [upper], [lower]) or a pulse (fields [metric],
  /// [value]); fixed by the words, never changed by a choice.
  final bool pressure;

  /// Pulse only. Value: a pulse [VitalsMetric.option].
  final SourcedField metric;

  /// Pulse only. Value: [Quantity] in bpm.
  final SourcedField value;

  /// Pressure only. Value: [Quantity] in mmHg, the first said number.
  final SourcedField upper;

  /// Pressure only. Value: [Quantity] in mmHg, the second said number.
  final SourcedField lower;
  final SourcedField day;
  final DateTime writtenAt;

  /// The words that named the measure; null when the person chose it.
  final String? metricWords;
  final String raw;
  final String? dayPhrase;
  final String storyText;

  VitalsMetric? get metricValue {
    if (pressure) return VitalsMetric.pressure;
    final m = VitalsMetric.ofOption(metric.value);
    return m == null || m.isPressure ? null : m;
  }

  Quantity? get quantity => value.value as Quantity?;
  Quantity? get upperValue => upper.value as Quantity?;
  Quantity? get lowerValue => lower.value as Quantity?;
  String? get dayValue => day.value as String?;

  @override
  List<SourcedField> get fields =>
      pressure ? [upper, lower, day] : [metric, value, day];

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
      'metric' when !pressure => _copy(metric: fix(metric), chosen: true),
      'value' when !pressure => _copy(value: fix(this.value)),
      'upper' when pressure => _copy(upper: fix(upper)),
      'lower' when pressure => _copy(lower: fix(lower)),
      'day' => _copy(day: fix(day)),
      _ => throw ArgumentError.value(key, 'key'),
    };
  }

  VitalsProposal _copy({
    SourcedField? metric,
    SourcedField? value,
    SourcedField? upper,
    SourcedField? lower,
    SourcedField? day,
    bool chosen = false,
  }) => VitalsProposal(
    partIndex: partIndex,
    span: span,
    pressure: pressure,
    metric: metric ?? this.metric,
    value: value ?? this.value,
    upper: upper ?? this.upper,
    lower: lower ?? this.lower,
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
    if (pressure) ...{
      'upper': upperValue?.value,
      'lower': lowerValue?.value,
      'unit': upperValue?.unit ?? lowerValue?.unit,
    } else ...{
      'value': quantity?.value,
      'unit': quantity?.unit,
    },
    'day': dayValue,
  };
}

/// A saved reading as the health screens read it.
class VitalsRecord extends ExistingRecord {
  VitalsRecord(this.entry)
    : super(
        recordId: entry.recordId,
        kindId: VitalsKind.kindId,
        summary: _summary(entry),
      );
  final VitalsEntry entry;

  static String _fmt(double? v) => v == null
      ? '–'
      : v == v.truncateToDouble()
      ? v.toInt().toString()
      : v.toStringAsFixed(1);

  static String _summary(VitalsEntry e) => e.metric == kVitalsPressureKey
      ? '${_fmt(e.values.first)}/${_fmt(e.values.last)} mmHg'
      : '${_fmt(e.values.first)} bpm';
}

const kVitalsPressureKey = 'pressure';

class VitalsWriter implements KindWriter {
  VitalsWriter([this._port]);
  final VitalsStoryPort? _port;

  @override
  Future<KindWriteResult> write(Proposal p, KindWriteContext c) async {
    final port = _port ?? VitalsStoryPorts.current;
    if (port == null) return const KindWriteResult(StoryWriteStatus.noGate);
    if (p is! VitalsProposal) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'kind');
    }
    final m = p.metricValue, day = p.dayValue;
    final qs = p.pressure ? [p.upperValue, p.lowerValue] : [p.quantity];
    if (m == null || day == null || qs.any((q) => q == null)) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'asked');
    }
    // Never saved in another unit, out of range or the wrong way round: the
    // person fixes it.
    if (qs.any((q) => q!.unit != m.unit || !q.value.isFinite) ||
        !_possible(m, [for (final q in qs) q!.value])) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'value');
    }
    final r = await port.writeVitalsEntry(
      c,
      VitalsEntry(
        metric: m.storeKey,
        values: [for (final q in qs) q!.value],
        day: day,
      ),
    );
    return healthResultOf(r, c.recordId);
  }

  /// A reading has no derived rows.
  @override
  Future<void> settle(String ownerRef, String day) async {}
}

bool _possible(VitalsMetric m, List<double> v) => m.isPressure
    ? v.length == 2 &&
          _inside(v[0], _upperRange) &&
          _inside(v[1], _lowerRange) &&
          v[0] > v[1]
    : v.length == 1 && _inside(v.single, _pulseRange);

/// The latest reading of one measure on a day, as the health screens show
/// it; empty when there is none (a pressure only when both numbers are
/// there).
class VitalsTotal implements KindTotal {
  VitalsTotal(this.metric, [this._port]);
  final VitalsMetric metric;
  final VitalsStoryPort? _port;

  @override
  String get key => metric.totalKey;

  @override
  Future<Map<String, num>> read(TotalQuery q) async {
    final port = _port ?? VitalsStoryPorts.current;
    if (port == null) return const {};
    VitalsEntry? last;
    for (final e in await port.vitalsEntries(q.ownerRef, q.day)) {
      if (e.metric == metric.storeKey && e.values.every((v) => v != null)) {
        last = e;
      }
    }
    if (last == null) return const {};
    return metric.isPressure
        ? {'upper': last.values.first!, 'lower': last.values.last!}
        : {metric.unit: last.values.first!};
  }
}

class VitalsKind implements StoryKind, KindDuplicates {
  VitalsKind({this._port, this.release = KindRelease.off});

  static const kindId = 'vitals';
  final VitalsStoryPort? _port;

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
  late final KindWriter writer = VitalsWriter(_port);

  @override
  late final List<KindTotal> totals = [
    for (final m in VitalsMetric.values) VitalsTotal(m, _port),
  ];

  VitalsStoryPort? get _bound => _port ?? VitalsStoryPorts.current;

  /// The segments of [text] with their place, each with whether its words
  /// may give a reading (not blocked, not reached by a goal or another one).
  static Iterable<(String, int, bool)> _segments(
    String text,
    int index,
    StoryContext ctx,
  ) sync* {
    var from = 0;
    var carried = _carriedInto(index, ctx);
    for (final seg in splitCaptureSegments(text, englishAnd: true)) {
      final at = text.indexOf(seg, from);
      if (at >= 0) from = at + seg.length;
      if (_blocked(seg)) {
        carried = carried || _carries(seg);
        yield (seg, at, false);
        continue;
      }
      yield (seg, at, !carried || _ownMarker.hasMatch(seg));
    }
  }

  @override
  List<Proposal> propose(StoryPart part, StoryContext ctx) {
    if (part.language != 'tr' && part.language != 'en') return const [];
    final out = <Proposal>[];
    for (final (seg, at, kept) in _segments(part.text, part.index, ctx)) {
      if (!kept) continue;
      final found = _readingsIn(seg);
      if (found.isEmpty) continue;
      if (part.start < 0 || at < 0) {
        // Placed nowhere: nothing to read the numbers from.
        continue;
      }
      for (final f in found) {
        out.add(_proposal(seg, part.start + at, f, part, ctx));
      }
    }
    return out;
  }

  static SourcedField _q(String key, _Num? n, int base, VitalsMetric m) =>
      n == null
      ? _asked(key, m)
      : SourcedField(
          key: key,
          spec: QuantitySpec([m.unit]),
          value: Quantity(n.value, n.unit ?? m.unit),
          span: SourceSpan(base + n.start, base + n.end),
          checkFields: const {SourceField.amount, SourceField.unit},
        );

  static SourcedField _asked(String key, VitalsMetric m) => SourcedField(
    key: key,
    spec: QuantitySpec([m.unit]),
    checkFields: const {SourceField.amount, SourceField.unit},
  );

  static SourcedField _metricField(VitalsMetric m, SourceSpan? span) =>
      SourcedField(
        key: 'metric',
        spec: ChoiceSpec(VitalsMetric.pulseOptions),
        value: m.isPressure ? null : m.option,
        span: span,
        checkFields: const {SourceField.type},
      );

  VitalsProposal _proposal(
    String seg,
    int base,
    _Read f,
    StoryPart part,
    StoryContext ctx,
  ) {
    final input = ctx.input;
    final m = f.metric;
    final wordSpan = SourceSpan(base + f.word.start, base + f.word.end);
    return VitalsProposal(
      partIndex: part.index,
      span: SourceSpan(base + f.start, base + f.end),
      pressure: m.isPressure,
      metric: _metricField(m, wordSpan),
      value: _q('value', f.value, base, VitalsMetric.pulse),
      upper: _q('upper', f.upper, base, VitalsMetric.pressure),
      lower: _q('lower', f.lower, base, VitalsMetric.pressure),
      day: storyDayField(
        (date: null, ask: false, named: false),
        writtenAt: input.writtenAt,
        text: input.text,
        near: base + f.start,
      ),
      writtenAt: input.writtenAt,
      metricWords: f.word.group(0),
      raw: seg,
      dayPhrase: ctx.dayOf(seg).phrase,
      storyText: input.text,
      inputId: input.inputId,
    );
  }

  /// The lower number written right after a '/' or a '-' ("120/80"): the
  /// shared check never counts such a number (a date, a fraction, a range),
  /// so this kind checks it against its own words ([_writtenAsSaid]).
  static bool _afterSign(VitalsProposal v) {
    final at = v.lower.span?.start;
    if (at == null || v.lower.conversion == SourceConversion.confirmed) {
      return false;
    }
    final before = v.storyText.substring(0, at.clamp(0, v.storyText.length));
    return RegExp(r'[/\\-]\s*$').hasMatch(before);
  }

  /// A number read from the words is exactly the number its words say.
  static bool _writtenAsSaid(SourcedField f, String text) {
    final q = f.value;
    final span = f.span;
    if (q is! Quantity || span == null) return true;
    if (f.conversion == SourceConversion.confirmed) return true;
    if (span.start < 0 || span.end > text.length) return false;
    final m = RegExp(r'^\d+(?:[.,]\d+)?').firstMatch(span.of(text));
    final n = m == null ? null : double.tryParse(m[0]!.replaceAll(',', '.'));
    return n != null && (n - q.value).abs() < 1e-9;
  }

  /// The model check has no unit for bpm or mmHg: the numbers are checked as
  /// written (as counts), the unit by the validator.
  @override
  ModelRow toModelRow(Proposal p) {
    final v = p as VitalsProposal;
    final words = v.metricWords;
    final q = v.quantity, up = v.upperValue, low = v.lowerValue;
    return ModelRow(
      values: [
        if (!v.pressure && q != null)
          ModelValue('value', q.value, ValueUnit.count),
        if (v.pressure && up != null)
          ModelValue('upper', up.value, ValueUnit.count),
        if (v.pressure && low != null && !_afterSign(v))
          ModelValue('lower', low.value, ValueUnit.count),
      ],
      names: {if (words != null && words.isNotEmpty) 'metric': words},
      missing: {
        if (!v.pressure && q == null) 'value': SourceField.amount,
        if (!v.pressure && v.metric.value == null) 'metric': SourceField.type,
        if (v.pressure && up == null) 'upper': SourceField.amount,
        if (v.pressure && low == null) 'lower': SourceField.amount,
      },
      day: parseStoryDay(v.dayValue),
      dayKey: 'day',
    );
  }

  @override
  List<FieldProblem> validate(Proposal p, StoryContext ctx) {
    final v = p as VitalsProposal;
    final day = parseStoryDay(v.dayValue);
    final today = DateTime(ctx.now.year, ctx.now.month, ctx.now.day);
    List<FieldProblem> number(
      String key,
      Quantity? q,
      String unit,
      ({double min, double max}) range,
    ) {
      final sane = q != null && q.value.isFinite && q.value > 0;
      return [
        if (q == null) FieldProblem(key, 'asked'),
        if (q != null && q.unit != unit) FieldProblem(key, 'unit'),
        if (q != null && !sane) FieldProblem(key, 'notPositive'),
        if (sane && q.unit == unit && !_inside(q.value, range))
          FieldProblem(key, 'range'),
      ];
    }

    final up = v.upperValue, low = v.lowerValue;
    final m = v.metricValue;
    return [
      if (!v.pressure && v.metric.value == null)
        const FieldProblem('metric', 'asked'),
      if (!v.pressure && v.metric.value != null && m == null)
        const FieldProblem('metric', 'choice'),
      if (!v.pressure) ...number('value', v.quantity, 'bpm', _pulseRange),
      if (v.pressure) ...number('upper', up, 'mmHg', _upperRange),
      if (v.pressure) ...number('lower', low, 'mmHg', _lowerRange),
      if (v.pressure && !_writtenAsSaid(v.lower, v.storyText))
        const FieldProblem('lower', 'source'),
      if (v.pressure && !_writtenAsSaid(v.upper, v.storyText))
        const FieldProblem('upper', 'source'),
      // The first said number is the upper one: a pair the other way round is
      // asked, never swapped.
      if (v.pressure &&
          up != null &&
          low != null &&
          up.unit == low.unit &&
          up.value <= low.value)
        const FieldProblem('lower', 'order'),
      if (v.dayValue == null) const FieldProblem('day', 'asked'),
      if (v.dayValue != null && day == null)
        const FieldProblem('day', 'notADay'),
      if (day != null && day.isAfter(today))
        const FieldProblem('day', 'future'),
    ];
  }

  /// The measure a model row's `health_log` data names, with its numbers.
  static (VitalsMetric, List<double>)? _modelReading(Map data) {
    double? n(List<String> keys) {
      for (final k in keys) {
        final x = data[k];
        if (x is num) return x.toDouble();
      }
      return null;
    }

    final up = n(['systolic', 'systolic_bp', 'bp_systolic']);
    final low = n(['diastolic', 'diastolic_bp', 'bp_diastolic']);
    if (up != null || low != null) {
      return (VitalsMetric.pressure, [?up, ?low]);
    }
    final rest = n(['resting_hr', 'resting_heart_rate', 'resting_pulse']);
    if (rest != null) return (VitalsMetric.restingPulse, [rest]);
    final pulse = n(['heart_rate', 'pulse', 'hr', 'bpm']);
    if (pulse != null) return (VitalsMetric.pulse, [pulse]);
    return null;
  }

  /// Model rows of the AI path: `health_log` with a pulse or the numbers of a
  /// pressure. Only where the part's words name the measure, read as propose
  /// reads them; the numbers only when the words give exactly them to it
  /// (else asked, never the model's numbers). A part placed nowhere or a
  /// measure the words do not name gives nothing.
  @override
  Proposal? fromModel(
    Map<String, Object?> row,
    int partIndex,
    StoryContext ctx,
  ) {
    if (row['type'] != 'health_log') return null;
    final data = row['data'];
    if (data is! Map) return null;
    final said = _modelReading(data);
    if (said == null) return null;
    final (metric, numbers) = said;
    final part = partIndex >= 0 && partIndex < ctx.parts.length
        ? ctx.parts[partIndex]
        : null;
    if (part == null || part.start < 0) return null;
    bool same(_Num? n, double? x) =>
        n != null && x != null && (n.value - x).abs() < 1e-9;
    VitalsProposal? named;
    for (final (seg, at, kept) in _segments(part.text, partIndex, ctx)) {
      if (!kept || at < 0) continue;
      for (final f in _readingsIn(seg)) {
        // A pulse the model names as resting (or not) is the words' pulse.
        if (f.metric.isPressure != metric.isPressure) continue;
        final exact = metric.isPressure
            ? numbers.length == 2 &&
                  same(f.upper, numbers[0]) &&
                  same(f.lower, numbers[1])
            : same(f.value, numbers.single);
        final read = exact
            ? f
            : (
                metric: f.metric,
                word: f.word,
                value: null,
                upper: null,
                lower: null,
                start: f.start,
                end: f.end,
              );
        final p = _proposal(seg, part.start + at, read, part, ctx);
        if (exact) return _onModelDay(p, row, ctx);
        named ??= p;
      }
    }
    return named == null ? null : _onModelDay(named, row, ctx);
  }

  static VitalsProposal _onModelDay(
    VitalsProposal p,
    Map<String, Object?> row,
    StoryContext ctx,
  ) {
    final date = row['date'];
    final day = date is String && parseStoryDay(date) != null ? date : null;
    if (day == null) return p;
    return p._copy(
      day: SourcedField(
        key: 'day',
        spec: const DaySpec(),
        value: day,
        conversion: SourceConversion.dayWords,
        checkFields: const {SourceField.day},
      ),
    );
  }

  // --- A reading met again ---------------------------------------------------

  @override
  Future<List<ExistingRecord>> existingOn(String ownerRef, String day) async {
    final port = _bound;
    if (port == null) return const [];
    // Newest first: a reading met again meets the one the day shows, and a
    // replace changes that one.
    return [
      for (final e in (await port.vitalsEntries(ownerRef, day)).reversed)
        if (VitalsMetric.ofStoreKey(e.metric) != null) VitalsRecord(e),
    ];
  }

  /// A saved reading of the same measure and day is this one: with the same
  /// numbers the same reading (typed, or brought in from a health app), with
  /// others a conflict the person decides (keep, both, replace); never merged
  /// by itself.
  @override
  bool same(Proposal p, ExistingRecord e) {
    if (p is! VitalsProposal || e is! VitalsRecord) return false;
    final m = p.metricValue;
    final complete = p.pressure
        ? p.upperValue != null && p.lowerValue != null
        : p.quantity != null;
    return m != null &&
        complete &&
        m.storeKey == e.entry.metric &&
        p.dayValue == e.entry.day;
  }

  /// Two inputs of one reading (typed and a photo of the monitor): same
  /// measure and day, the same numbers in one unit. Two readings of one input
  /// are never one.
  @override
  bool sameProposal(Proposal a, Proposal b) {
    if (a is! VitalsProposal || b is! VitalsProposal) return false;
    if (a.inputId == b.inputId) return false;
    final m = a.metricValue;
    if (m == null || m != b.metricValue) return false;
    if (a.dayValue == null || a.dayValue != b.dayValue) return false;
    bool eq(Quantity? x, Quantity? y) =>
        x != null &&
        y != null &&
        x.unit == y.unit &&
        (x.value - y.value).abs() < 1e-9;
    return a.pressure
        ? eq(a.upperValue, b.upperValue) && eq(a.lowerValue, b.lowerValue)
        : eq(a.quantity, b.quantity);
  }
}
