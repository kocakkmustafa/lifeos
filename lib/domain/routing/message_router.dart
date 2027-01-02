// L2-053 — the ONE place that decides what each part of a typed message is:
// a question, a plan, a record, a change of an earlier record or a negation.
//
// Quick entry (Nehir) and chat ask this router BEFORE any part becomes a
// record candidate. Only parts routed as [MessageRoute.record] go on to the
// capture parser; a question never writes, a plan never becomes a spent
// amount, a negation never saves, a change goes to the path that names the
// one record it means or asks. Each part is judged by the rules of its own
// language, also when the app language is another one.
//
// Pure Dart: no network, no AI, no storage.
library;

import 'package:lifeos/domain/capture/capture_candidate.dart'
    show CandidateKind;
import 'package:lifeos/domain/capture/capture_candidate_parser.dart'
    show parseCaptureCandidates;
import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show captureDayOf, splitCaptureSegments;
import 'package:lifeos/domain/routing/route_language.dart';
import 'package:lifeos/domain/routing/route_rules.dart';

export 'package:lifeos/domain/routing/route_language.dart'
    show routeBaseLanguage, routeLanguageOf;

enum MessageRoute {
  /// Something of the user's own that happened: goes to the capture parser.
  record,

  /// Asks something: answered, never written.
  question,

  /// Future, wish, condition, budget, goal: never a done record.
  plan,

  /// Corrects, changes, deletes or undoes an earlier record.
  change,

  /// Says something did not happen: never saved.
  negation,
}

class RoutedPart {
  const RoutedPart(this.text, this.route, this.language, {this.day});

  final String text;
  final MessageRoute route;

  /// The day words of the sentence when they stand in another part before
  /// this record ("Dün kahve içmedim ama çay aldım 20 lira": "Dün").
  final String? day;

  /// Language whose rules judged this part ('tr', 'es', ...).
  final String language;

  @override
  String toString() => '$route[$language]: $text';
}

class RoutedMessage {
  const RoutedMessage(this.text, this.parts, this.language);

  /// The message as typed (trimmed).
  final String text;
  final List<RoutedPart> parts;

  /// Language of the message as a whole.
  final String language;

  Iterable<RoutedPart> of(MessageRoute route) =>
      parts.where((p) => p.route == route);

  bool has(MessageRoute route) => parts.any((p) => p.route == route);

  /// Routes in the order of the parts, repeats removed.
  List<MessageRoute> get routes => [
    for (final (i, p) in parts.indexed)
      if (i == 0 || parts[i - 1].route != p.route) p.route,
  ];

  bool get onlyRecords =>
      parts.isNotEmpty && parts.every((p) => p.route == MessageRoute.record);

  /// Text the capture parser receives: the message unchanged when every part
  /// is a record (so day words keep their place), else only the record parts.
  /// Null when no part is a record.
  String? get recordText {
    if (onlyRecords) return text;
    final r = [
      for (final p in of(MessageRoute.record))
        p.day == null ? p.text : '${p.day} ${p.text}',
    ];
    return r.isEmpty ? null : r.join('; ');
  }

  /// Language for the capture parser: the language of the record parts when
  /// they agree, else the message language.
  String get recordLanguage {
    final langs = {for (final p in of(MessageRoute.record)) p.language};
    return langs.length == 1 ? langs.single : language;
  }

  /// The asking parts, for the answer path. Null when nothing is asked.
  String? get questionText {
    final q = of(MessageRoute.question).map((p) => p.text).toList();
    return q.isEmpty ? null : q.join(' ');
  }

  /// The change parts, for the path that names one record or asks.
  String? get changeText {
    final c = of(MessageRoute.change).map((p) => p.text).toList();
    return c.isEmpty ? null : c.join('; ');
  }
}

// ── Splitting ─────────────────────────────────────────────────────────

/// Hard ends: a sentence end followed by space, CJK and Arabic sentence ends,
/// a line end. A decimal point ("1.5") is not an end, and neither is the point
/// of a shortened thousand or million inside a sum ("2 tys. 500 zł",
/// "25 Tsd. Euro").
final _sentenceEnd = RegExp(
  r'(?<=[.!?…])(?!(?<=\d\s?(?:[Tt]ys|[Tt]sd|[Mm]io|[Mm]ln|[Jj]t|[Rr]b)\.)\s+'
  r'(?:(?:i|und|dan|e)\s+)?(?:\d|[€$£]|zł|PLN|Euro|EUR|Franken|CHF|Dollar|USD|'
  r'euro|rupiah|IDR))\s+(?=\S)|(?<=[。！？؟])|\n+|(?=[¿¡])',
  unicode: true,
);

/// Soft joints: split here only when the two sides route differently.
const _joints = <String, String>{
  'tr': r'ama|fakat|ancak|ve',
  'en': r'and|but|so',
  'de': r'und|aber|doch',
  'es': r'y|pero|e',
  'fr': r'et|mais',
  'it': r'e|ma|pero',
  'pt': r'e|mas|porem',
  'pl': r'i|ale|a',
  'id': r'dan|tapi|tetapi|namun',
  'ar': r'و|لكن|بس',
  'hi': r'और|लेकिन|पर|मगर',
};

final _cjkJoint = RegExp(r'、|，|,|けど|けれど|でも|그리고|근데|하지만|지만|但是|可是|不过|還|还');

/// Korean joins two sentences without a mark: a finished past form ("냈어",
/// "마셨다", "샀어요") or a "-고" form ("안 마시고") followed by more words.
/// "마시고 싶어" is one wish, "12000원 말고 9500원" one change, and a trailing
/// "ㅠ" no part of its own.
final _koJoint = RegExp(
  r'(?<=(?:[었았했였웠셨갔왔샀봤잤졌썼냈켰쳤찍탔됐줬났][어다]요?|습니다|\p{L}(?<!말)고))'
  r'\s+(?!싶)(?=.*[가-힯0-9])',
  unicode: true,
);

/// Arabic writes "and" on the next word ("وكم", "والشهر"). Split there only
/// when the rest alone is not a record: a word that merely starts with the
/// letter ("وجبة") must never become a record of its own.
final _arPrefixJoint = RegExp(r'(?<=\s)[وف](?=\p{L}{2})', unicode: true);

List<String> _hardParts(String text) => [
  for (final s in text.split(_sentenceEnd))
    for (final p in splitCaptureSegments(s, englishAnd: true))
      if (p.trim().isNotEmpty) p.trim(),
];

// ── Deciding one part ────────────────────────────────────────────────

final _cache = <String, RegExp>{};

RegExp _words(String alts, {bool start = false}) => _cache.putIfAbsent(
  '${start ? '^' : ''}$alts',
  () => RegExp(
    start
        ? '^[^\\p{L}\\p{N}]*(?:$alts)(?![\\p{L}\\p{M}])'
        : '(?<![\\p{L}\\p{M}\\d])(?:$alts)(?![\\p{L}\\p{M}])',
    unicode: true,
  ),
);

RegExp _arabicWords(String alts) => _cache.putIfAbsent(
  'ar:$alts',
  () => RegExp(
    '(?<![\\p{L}\\p{M}])[وف]?(?:$alts)(?![\\p{L}\\p{M}])',
    unicode: true,
  ),
);

RegExp _plain(String alts) =>
    _cache.putIfAbsent('cjk:$alts', () => RegExp(alts, unicode: true));

final _asks = RegExp(r'[?？؟¿]');

/// The Turkish question word follows the word it asks about; it never opens
/// a sentence ("Mi salario" is not a Turkish question).
final _trParticle = RegExp(
  r"(?<=[\p{L}\d.,']\s{1,3})m[iu](?:yim|yiz|sin|siniz|ydi|ydim|ymis|dir|yum)?(?![\p{L}\p{M}])",
  unicode: true,
);

final _arabicMarks = RegExp(r'[ً-ْـ]');

String _arabicNorm(String s) => s
    .replaceAll(_arabicMarks, '')
    .replaceAll(RegExp('[أإآ]'), 'ا')
    .replaceAll('ى', 'ي')
    .replaceAll('ؤ', 'و')
    .replaceAll('ئ', 'ي');

/// What one part is, by the rules of [language] (base code, see
/// [routeBaseLanguage]).
MessageRoute routePart(String part, String language) {
  final lang = routeBaseLanguage(language);
  final lower = part.replaceAll('İ', 'i').toLowerCase().trim();
  final cjk = kRouteRulesCjk[lang];
  if (cjk != null) {
    bool hit(String? alts) => alts != null && _plain(alts).hasMatch(lower);
    if (hit(cjk.change)) return MessageRoute.change;
    if (_asks.hasMatch(lower) || hit(cjk.questionAny)) {
      return MessageRoute.question;
    }
    if (hit(cjk.plan)) return MessageRoute.plan;
    if (hit(cjk.negation) && !hit(kRouteMood[lang])) {
      return MessageRoute.negation;
    }
    return MessageRoute.record;
  }
  final rules = kRouteRules[lang] ?? kRouteRules['en']!;
  final arabic = lang == 'ar';
  final text = arabic
      ? _arabicNorm(lower)
      : routeLatinLanguage(lang)
      ? routeFold(part).trim()
      : lower;
  bool hit(String? alts) =>
      alts != null &&
      (arabic ? _arabicWords(alts) : _words(alts)).hasMatch(text);
  if (hit(rules.change)) return MessageRoute.change;
  if (_asks.hasMatch(text) ||
      hit(rules.questionAny) ||
      (rules.questionStart != null &&
          _words(rules.questionStart!, start: true).hasMatch(text)) ||
      (lang == 'tr' && _trParticle.hasMatch(text))) {
    return MessageRoute.question;
  }
  if (hit(rules.plan) ||
      (rules.planRaw != null &&
          RegExp(rules.planRaw!, unicode: true).hasMatch(lower))) {
    return MessageRoute.plan;
  }
  if (hit(rules.negation) && !hit(kRouteMood[lang])) {
    return MessageRoute.negation;
  }
  return MessageRoute.record;
}

final _digit = RegExp(r'[\d٠-٩०-९]');

final _too = RegExp(
  r'(?<![\p{L}\p{M}])(?:de|da|too|also|auch|tambien|aussi|anche|tambem|tez|'
  r'juga|bhi|bhee|aussi)[.!]?$',
  unicode: true,
);

final _sentenceMark = RegExp(r'[.!?…;。！？؟\n]');

/// A number with at most a currency or unit word beside it ("300 lira",
/// "\$600", "600 dollars"); "dinner \$30" names a thing and is a record.
bool _bareAmount(String text) {
  if (!_digit.hasMatch(text)) return false;
  final words = [
    for (final m in RegExp(r'[\p{L}\p{M}]+', unicode: true).allMatches(text))
      routeFold(m.group(0)!),
  ];
  return words.length <= 2 && words.every(_unitWord.hasMatch);
}

final _unitWord = RegExp(
  r'^(?:lira|tl|try|kurus|bin|dollars?|usd|bucks|euros?|eur|pounds?|gbp|'
  r'yen|won|rupees?|rs|reais|real|zl|zlotych|zloty|ribu|rb|rp|rupiah|juta|riyal|'
  r'ريال|درهم|جنيه|دولار|रुपये|रुपए|元|块|块钱|钱|円|원|천원|만원|ml|lt|litre|liter|saat|'
  r'hours?|dk|min|minutes?)$',
  unicode: true,
);

final _endsSentence = RegExp(r'[.!?…;。！？؟]\s*$');

/// Words that deny the day after them ("not yesterday", "it wasn't
/// yesterday", "no ayer", "pas hier") and after which a day is denied
/// ("dün değil"; German "gestern nicht" negates the verb).
final _denierBefore = RegExp(
  r"^(?:not|wasnt|wasn't|isnt|isn't|no|non|nao|não|nie|bukan|tidak|pas|"
  r'kein|nicht|नहीं|ليس|لا)$',
  unicode: true,
  caseSensitive: false,
);
final _denierAfter = RegExp(
  r'^(?:degil|değil|degildi|değildi)$',
  unicode: true,
  caseSensitive: false,
);

/// The negation [text] denies its own day [phrase]: a denier stands right
/// before it, or right after it for the languages that put it there; for
/// text without spaces the denier touches it ("不是昨天", "어제가 아니라").
bool _deniesDay(String text, String phrase) {
  final at = text.indexOf(phrase);
  if (at < 0) return false;
  final before = text.substring(0, at).trimRight();
  final after = text.substring(at + phrase.length).trimLeft();
  if (before.endsWith('不是') || before.endsWith('并非')) return true;
  for (final w in const ['가 아니', '이 아니', '가아니', 'じゃな', 'ではな']) {
    if (after.startsWith(w)) return true;
  }
  final split = RegExp(r"[^\p{L}\p{M}']+", unicode: true);
  final b = before.split(split).where((w) => w.isNotEmpty);
  final a = after.split(split).where((w) => w.isNotEmpty);
  return (b.isNotEmpty && _denierBefore.hasMatch(b.last)) ||
      (a.isNotEmpty && _denierAfter.hasMatch(a.first));
}

bool _leansOnNeighbour(RoutedPart p) {
  if (_digit.hasMatch(p.text)) return false;
  if (captureDayOf(p.text, now: DateTime(2000)).dateOnly) return true;
  final f = routeFold(p.text).trim();
  return f.split(RegExp(r'\s+')).length <= 3 && _too.hasMatch(f);
}

/// A soft joint: its places in the part and the rule that found it.
typedef _Joint = ({int start, int end, Pattern pattern});

_Joint _joint(RegExpMatch m) =>
    (start: m.start, end: m.end, pattern: m.pattern);

/// The joining words of [lang] in [part]. Latin words are found in the folded
/// part, which has another length than [part], so their places are carried
/// back to [part].
Iterable<_Joint> _wordJoints(String part, String lang) {
  final words = _words(_joints[lang] ?? _joints['en']!);
  if (!routeLatinLanguage(lang)) return words.allMatches(part).map(_joint);
  final folded = routeFoldWithPlaces(part);
  return [
    for (final m in words.allMatches(folded.text))
      (start: folded.at[m.start], end: folded.at[m.end], pattern: m.pattern),
  ];
}

/// [part] split at a soft joint when its two sides route differently,
/// recursively; otherwise [part] whole.
List<RoutedPart> _refine(String part, String lang) {
  final whole = routePart(part, lang);
  final joints = kRouteRulesCjk.containsKey(lang)
      ? [
          for (final m in [
            ..._cjkJoint.allMatches(part),
            if (lang == 'ko') ..._koJoint.allMatches(part),
          ])
            _joint(m),
        ]
      : [
          ..._wordJoints(part, lang),
          // A comma between digits is a decimal mark ("13,5"), not a joint;
          // the Arabic comma is a comma.
          ...RegExp(r'(?<!\d)[,،]|[,،](?!\d)').allMatches(part).map(_joint),
          if (lang == 'ar') ..._arPrefixJoint.allMatches(part).map(_joint),
        ];
  for (final j in joints) {
    if (j.start == 0) continue;
    final left = part.substring(0, j.start).trim();
    final right = part.substring(j.end).trim();
    if (left.isEmpty || right.isEmpty) continue;
    final l = routePart(left, lang);
    final r = routePart(right, lang);
    if (l == r) continue;
    if (j.pattern == _arPrefixJoint && r == MessageRoute.record) continue;
    // Only split when a side alone differs from the whole: "didn't drink
    // coffee and tea" stays one negation.
    if (l == whole && r == whole) continue;
    return [..._refine(left, lang), ..._refine(right, lang)];
  }
  return [RoutedPart(part, whole, lang)];
}

/// Routes every part of [text]. [appLanguage] is the phone's language; it
/// judges only parts that do not show their own language.
RoutedMessage routeMessage(String text, {String? appLanguage, DateTime? now}) {
  final t = text.trim();
  final msgLang = routeLanguageOf(t, appLanguage: appLanguage);
  final parts = <RoutedPart>[];
  for (final p in _hardParts(t)) {
    final lang = routeLanguageOf(
      p,
      appLanguage: appLanguage,
      fallback: msgLang,
    );
    parts.addAll(_refine(p, lang));
  }
  // Where each part stands in the message, to see sentence ends between two
  // parts.
  final starts = <int>[];
  var from = 0;
  for (final p in parts) {
    final at = t.indexOf(p.text, from);
    starts.add(at);
    if (at >= 0) from = at + p.text.length;
  }
  bool sameSentence(int i) {
    if (i <= 0 || starts[i] < 0 || starts[i - 1] < 0) return false;
    final prev = parts[i - 1].text;
    if (_endsSentence.hasMatch(prev)) return false;
    final between = t.substring(starts[i - 1] + prev.length, starts[i]);
    return !_sentenceMark.hasMatch(between);
  }

  // A part that is only a day ("dün,", "ayer,") or a short "X too" ("kahve
  // de", "tea too") belongs with its neighbour: the next one, the last part
  // with the one before. A day in the sentence of a record ("300 lira
  // harcadım, dün, bu ay ne kadar?") is that record's day: it stays with
  // the record, it never moves the record to today.
  final out = [...parts];
  for (var i = 0; i < out.length; i++) {
    final p = out[i];
    if (p.route != MessageRoute.record || !_leansOnNeighbour(p)) continue;
    if (i > 0 && out[i - 1].route == MessageRoute.record && sameSentence(i)) {
      continue;
    }
    // "300 lira harcadım. Dün. Bu ay ne kadar oldu?": a day that is a
    // sentence of its own between a record and a question is the day of the
    // record BEFORE it (before a plan it may be the plan's: left as it was), never of a record after the
    // question ("kahve içtim. dün, ne kadar?" still asks).
    if (i > 0 &&
        out[i - 1].route == MessageRoute.record &&
        out[i - 1].day == null &&
        i + 1 < out.length &&
        out[i + 1].route == MessageRoute.question &&
        !sameSentence(i + 1) &&
        captureDayOf(p.text, now: DateTime(2000)).dateOnly &&
        !captureDayOf(out[i - 1].text, now: DateTime(2000)).mentioned) {
      final prev = out[i - 1];
      out[i - 1] = RoutedPart(
        prev.text,
        prev.route,
        prev.language,
        day: p.text.replaceAll(RegExp(r'[.!?…;。！？؟,]+\s*$'), '').trim(),
      );
    }
    final n = i + 1 < out.length ? out[i + 1] : (i > 0 ? out[i - 1] : null);
    if (n == null || n.route == MessageRoute.record) continue;
    out[i] = RoutedPart(p.text, n.route, p.language);
  }
  // "corrige o almoço pra 35, não 53", "make it 250, not 280": a short "not
  // <number>" after a change is part of that change, not a negation.
  for (var i = 1; i < out.length; i++) {
    final p = out[i];
    if (p.route != MessageRoute.negation ||
        out[i - 1].route != MessageRoute.change ||
        !_digit.hasMatch(p.text) ||
        p.text.trim().split(RegExp(r'\s+')).length > 3) {
      continue;
    }
    out[i] = RoutedPart(p.text, MessageRoute.change, p.language);
  }
  // A coming appointment, bill or warranty is a record with its own date:
  // "yarın 14:00 doktor randevum var" is not a plan to leave out, and an
  // unpaid bill ("bill not paid yet \$50") is a bill that asks.
  for (var i = 0; i < out.length; i++) {
    final p = out[i];
    if (p.route != MessageRoute.plan && p.route != MessageRoute.negation) {
      continue;
    }
    final docs =
        parseCaptureCandidates(
          p.text,
          now: now ?? DateTime.now(),
          languageCode: p.language,
        ).any(
          (c) => p.route == MessageRoute.plan
              ? c.kind.requiresDate
              : c.kind == CandidateKind.bill,
        );
    if (docs) out[i] = RoutedPart(p.text, MessageRoute.record, p.language);
  }
  // After the documents: an unpaid bill keeps its amount. A bare amount ("Yarın markete gideceğim, 300 lira", "need to buy tires,
  // 600 dollars", "kahve almadım, 50 lira") is the amount of the plan or
  // negation before it in the same sentence, never a record of its own.
  for (var i = 1; i < out.length; i++) {
    final p = out[i];
    final before = out[i - 1].route;
    if (p.route != MessageRoute.record ||
        (before != MessageRoute.plan && before != MessageRoute.negation) ||
        !sameSentence(i) ||
        !_bareAmount(p.text)) {
      continue;
    }
    out[i] = RoutedPart(p.text, before, p.language);
  }
  // "Usta 700 lira istedi, ödedim": the asked price is the amount of the
  // payment that follows it.
  for (var i = 0; i + 1 < out.length; i++) {
    final ask = kRoutePriceAsked[out[i].language];
    if (out[i].route != MessageRoute.plan ||
        out[i + 1].route != MessageRoute.record ||
        ask == null ||
        _digit.hasMatch(out[i + 1].text) ||
        !sameSentence(i + 1) ||
        !RegExp(ask, unicode: true).hasMatch(routeFold(out[i].text))) {
      continue;
    }
    out[i] = RoutedPart(out[i].text, MessageRoute.record, out[i].language);
  }
  // A record without its own day takes the day said before it in the same
  // sentence by a negation part ("Dün kahve içmedim ama çay aldım 20 lira"):
  // the record never moves to today because only it goes on. A day asked in
  // a question or meant for a plan is not the record's day.
  final ref = DateTime(2000);
  for (var i = 1; i < out.length; i++) {
    final p = out[i];
    if (p.route != MessageRoute.record || !sameSentence(i)) continue;
    if (captureDayOf(p.text, now: ref).mentioned) continue;
    for (var j = i - 1; j >= 0; j--) {
      if (out[j].route != MessageRoute.negation) break;
      final d = captureDayOf(out[j].text, now: ref);
      // "Dün değil, 50 lira ödedim", "No, not yesterday, I paid 50": the
      // negation denies the day itself and carries nothing.
      if (d.mentioned &&
          d.phrase.trim().isNotEmpty &&
          !_deniesDay(out[j].text, d.phrase.trim())) {
        out[i] = RoutedPart(p.text, p.route, p.language, day: d.phrase.trim());
        break;
      }
      if (j == 0 || !sameSentence(j)) break;
    }
  }
  return RoutedMessage(t, out, msgLang);
}
