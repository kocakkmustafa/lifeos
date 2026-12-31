/// L2-082 — the words of a routine sentence, pure Dart: "sabah yürüyüşümü
/// yaptım", "I meditated for 20 minutes", "bugün yogayı pas geçtim" (a log of
/// a routine the person has), "her sabah 10 dakika meditasyon yapacağım",
/// "every evening stretch" (a new routine). A negation, a question (also
/// without "?"), a wish, an attempt, a cancel, a condition, a goal or another
/// person's action reads as nothing. Done comes only from a closed list of
/// completion verbs per language; skipped only from a closed list of skip
/// words. Every value keeps the place of its words.
library;

import 'package:lifeos/application/story/circumflex.dart';

/// Done or skipped (a log), never both.
enum RoutineLogState {
  done('storyRoutineStateDone'),
  skipped('storyRoutineStateSkipped');

  const RoutineLogState(this.option);

  /// The option key of the strip's choice.
  final String option;

  static RoutineLogState? ofOption(Object? v) {
    for (final s in values) {
      if (s.option == v) return s;
    }
    return null;
  }
}

/// How often a new routine runs.
enum RoutineFrequency {
  daily('storyRoutineFreqDaily'),
  weekdays('storyRoutineFreqWeekdays'),
  days('storyRoutineFreqDays');

  const RoutineFrequency(this.option);
  final String option;

  static RoutineFrequency? ofOption(Object? v) {
    for (final f in values) {
      if (f.option == v) return f;
    }
    return null;
  }
}

/// A place [start, end) in the read text.
typedef RoutineSpan = (int, int);

/// Minutes as said; [minutes] null = asked (a duration without digits, two
/// durations, or not whole minutes).
class RoutineMinutes {
  const RoutineMinutes(this.minutes, this.span, {this.fromHours = false});
  final int? minutes;
  final RoutineSpan? span;
  final bool fromHours;
}

/// One clause of a log sentence.
class RoutineLogReading {
  const RoutineLogReading({
    required this.clause,
    required this.state,
    required this.stateSpan,
    required this.words,
    required this.wordsSpan,
    this.minutes,
  });

  /// The clause in the read text.
  final RoutineSpan clause;
  final RoutineLogState state;
  final RoutineSpan stateSpan;

  /// The naming words (folded), matched against the owner's routines.
  final List<String> words;
  final RoutineSpan wordsSpan;
  final RoutineMinutes? minutes;
}

/// A sentence that sets up a routine.
class RoutinePlanReading {
  const RoutinePlanReading({
    required this.name,
    required this.nameSpan,
    required this.frequency,
    required this.frequencySpan,
    this.days = const [],
    this.minutes,
    this.time,
    this.timeSpan,
  });
  final String name;
  final RoutineSpan nameSpan;

  /// Null = asked ("every week", "except Sunday", two that disagree).
  final RoutineFrequency? frequency;
  final RoutineSpan? frequencySpan;

  /// Weekdays 1 (Monday) to 7.
  final List<int> days;
  final RoutineMinutes? minutes;

  /// 'HH:mm', or null; [timeSpan] set and [time] null = asked.
  final String? time;
  final RoutineSpan? timeSpan;
}

// --- words -------------------------------------------------------------------

const _from = 'ıişğüöçâîûéèêáàíóúñäß’';
const _to = "iisguocaiueeeaaiounas'";

/// Lower case and folded, one character for one, so a place in it is a
/// place in [s].
String routineFold(String s) {
  final b = StringBuffer();
  for (final r in s.runes) {
    final c = String.fromCharCode(r);
    var l = switch (c) {
      'I' => 'i',
      'İ' => 'i',
      _ => c.toLowerCase(),
    };
    if (l.length != c.length) l = c;
    final i = _from.indexOf(l);
    b.write(i >= 0 ? _to[i] : l);
  }
  return b.toString();
}

/// The name key of a routine (folded words, one space).
String routineNameKey(String s) =>
    routineFold(withoutCircumflex(s).trim()).split(RegExp(r'\s+')).join(' ');

final _token = RegExp(r"[\p{L}\p{N}']+", unicode: true);

class _Tok {
  const _Tok(this.w, this.raw, this.start, this.end, this.upper);

  /// Folded.
  final String w;

  /// Lower case, not folded (the Turkish question particle "mı").
  final String raw;
  final int start;
  final int end;

  /// Written with a capital letter.
  final bool upper;
}

List<_Tok> _tokens(String text, [int from = 0, int? to]) {
  final f = routineFold(text);
  final low = text.toLowerCase();
  final same = low.length == text.length;
  final out = <_Tok>[];
  for (final m in _token.allMatches(f)) {
    if (m.start < from || m.end > (to ?? f.length)) continue;
    final first = text.substring(m.start, m.start + 1);
    out.add(
      _Tok(
        m.group(0)!,
        same ? low.substring(m.start, m.end) : m.group(0)!,
        m.start,
        m.end,
        first != first.toLowerCase(),
      ),
    );
  }
  return out;
}

// --- comparing words ---------------------------------------------------------

/// Turkish case and possessive endings (folded): "yürüyüşümü" is
/// "yürüyüşü" with "mu", "yogayı" is "yoga" with "yi".
const _trEndings = {
  'u',
  'i',
  'yu',
  'yi',
  'mu',
  'mi',
  'nu',
  'ni',
  'm',
  'im',
  'um',
  'imi',
  'umu',
  'imu',
  'umi',
  'yla',
  'yle',
  'la',
  'le',
  'da',
  'de',
  'ta',
  'te',
  'a',
  'e',
  'ya',
  'ye',
  'in',
  'un',
  'nin',
  'nun',
  'mizi',
  'muzu',
  'si',
  'su',
  'sini',
  'sunu',
  'ini',
  'unu',
};

/// English, German and Spanish word endings taken off before two words of
/// one stem are compared ("meditated", "meditation", "meditiert").
const _stemEndings = [
  'ations',
  'ation',
  'ating',
  'ated',
  'ates',
  'ate',
  'iert',
  'ing',
  'ion',
  'ed',
  'es',
  's',
  'e',
];

String _stem(String w) {
  for (final e in _stemEndings) {
    if (w.length >= e.length + 4 && w.endsWith(e)) {
      return w.substring(0, w.length - e.length);
    }
  }
  return w;
}

/// The same word: equal, the same with a Turkish case or possessive ending,
/// or the same stem; never a longer other word ("koşu", "koşucu"; "spor",
/// "sporcu").
bool routineSameWord(String a, String b) {
  if (a == b) return true;
  final (s, l) = a.length <= b.length ? (a, b) : (b, a);
  if (s.length >= 3 &&
      l.startsWith(s) &&
      _trEndings.contains(l.substring(s.length))) {
    return true;
  }
  final x = _stem(a), y = _stem(b);
  return x.length >= 4 && x == y;
}

/// Words of a routine's name, folded.
List<String> routineWordsOf(String name) => [
  for (final t in _tokens(name))
    if (!_filler.contains(t.w)) t.w,
];

/// Does every word of [a] meet a word of [b]?
bool routineWordsIn(List<String> a, List<String> b) =>
    a.isNotEmpty && a.every((x) => b.any((y) => routineSameWord(x, y)));

// --- closed lists ------------------------------------------------------------

/// Completion verbs that name nothing themselves.
const _doneGeneric = {
  // tr
  'yaptim', 'yaptik', 'tamamladim', 'tamamladik', 'bitirdim', 'bitirdik',
  'gittim', 'gittik',
  // en
  'did', 'done', 'finished', 'completed', 'went',
  // de
  'gemacht', 'erledigt', 'absolviert', 'beendet',
  // es
  'hice', 'termine', 'complete',
};

/// Completion verbs that name the activity too ("meditated").
const _doneNaming = {
  // tr
  'yurudum', 'yuruduk', 'kostum', 'kostuk', 'okudum', 'okuduk', 'esnedim',
  'yuzdum', 'yuzduk',
  // en
  'walked', 'ran', 'meditated', 'stretched', 'journaled', 'journalled',
  'practiced', 'practised', 'exercised', 'jogged', 'swam', 'cycled',
  'trained', 'prayed',
  // de
  'meditiert', 'gelaufen', 'gejoggt', 'gedehnt', 'trainiert', 'gelesen',
  // es
  'medite', 'camine', 'corri', 'estire', 'entrene', 'lei',
};

const _skip = {
  'atladim',
  'atladik',
  'skipped',
  'ausgelassen',
  'ubersprungen',
  'salte',
};
const _passTr = {'pas', 'es'};
const _passTrVerb = {'gectim', 'gectik'};

/// Words that make a sentence no done record of the person's own: a cancel,
/// a delay, forgetting, missing, an attempt, a wish, "without".
const _blocked = {
  // tr
  'iptal', 'ihmal', 'istedim', 'istiyorum', 'isterim', 'istiyordum',
  'calistim', 'denedim', 'keske', 'lazim', 'gerek', 'gerekiyor',
  'neredeyse', 'kacirdim', 'kacirdik', 'unuttum', 'unuttuk',
  // en
  'cancelled', 'canceled', 'cancel', 'postponed', 'postpone', 'forgot',
  'forget', 'forgotten', 'missed', 'miss', 'wanted', 'want', 'wanna',
  'tried', 'try', 'trying', 'without', 'almost', 'nearly', 'supposed',
  'would', 'should', 'could', 'might', 'need', 'needed', 'hope', 'wish',
  'planned', 'meant', 'failed',
  // de
  'vergessen', 'abgesagt', 'verschoben', 'wollte', 'versucht', 'ohne',
  'fast', 'mochte', 'sollte', 'wurde', 'konnte',
  // es
  'olvide', 'cancele', 'pospuse', 'posponi', 'queria', 'intente', 'sin',
  'casi', 'quiero', 'deberia',
};

/// "ertelemek", "kaçırmak", "unutmak" in any form; "yapmadan" (without
/// doing it).
final _blockedTr = RegExp(r'^(?:ertele|kacir|unut)|m[ae]d[ae]n$');

final _neg = RegExp(
  r"^(?:not|never|no|didn't|didnt|don't|dont|doesn't|haven't|havent|hasn't|"
  r"won't|wont|can't|cant|cannot|shouldn't|shouldnt|mustn't|isn't|aren't|"
  r"wasn't|nicht|kein\w*|nie|niemals|nunca|jamas|asla|hic)$",
);

/// "yapmadım", "yapamadım", "yürümedim" (folded).
final _trNeg = RegExp(r'm[ae][dt][iu][mk]$');
final _trFutureNeg = RegExp(r'm[ae]y[ae]c[ae]g');
final _trWish = RegExp(r's[ae]yd[iu][mk]$');

/// Conditions: "if", "olursa", "yaparsam", "vaktim varsa".
const _ifWords = {'if', 'unless', 'eger', 'wenn', 'falls', 'sofern', 'si'};
final _trIf = RegExp(r'(?:[aeiu]rs[ae]|ys[ae])(?:m|k|n|niz)?$');

/// Goals are a goal, not a routine.
const _goalWords = {
  'goal',
  'goals',
  'aim',
  'hedef',
  'hedefim',
  'amacim',
  'ziel',
  'objetivo',
  'meta',
};

/// Other people.
const _others = {
  'he',
  'she',
  'they',
  'his',
  'her',
  'their',
  'you',
  'your',
  'wife',
  'husband',
  'son',
  'daughter',
  'mom',
  'mum',
  'dad',
  'mother',
  'father',
  'brother',
  'sister',
  'friend',
  'kids',
  'children',
  'partner',
  'esim',
  'annem',
  'babam',
  'kardesim',
  'oglum',
  'kizim',
  'arkadasim',
  'cocuklar',
  'cocuklarim',
  'onlar',
  'er',
  'frau',
  'mann',
  'ella',
  'ellos',
};

/// Words before an English, German or Spanish verb of the person's own.
const _ownLead = {
  'i',
  "i've",
  'ive',
  'we',
  "we've",
  'just',
  'today',
  'this',
  'morning',
  'evening',
  'finally',
  'also',
  'already',
  'yesterday',
  'and',
  'so',
  'have',
  'ich',
  'habe',
  'hab',
  'heute',
  'yo',
  'hoy',
  'ayer',
  'gestern',
  'bugun',
  'dun',
  'ben',
};

/// Words that never name a routine.
const _filler = {
  'i',
  "i've",
  'ive',
  'we',
  'my',
  'our',
  'the',
  'a',
  'an',
  'for',
  'of',
  'just',
  'today',
  'yesterday',
  'finally',
  'also',
  'already',
  'and',
  'so',
  'have',
  'ben',
  'bugun',
  'dun',
  'icin',
  've',
  'ich',
  'habe',
  'hab',
  'heute',
  'gestern',
  'meine',
  'meinen',
  'mein',
  'yo',
  'mi',
  'hoy',
  'ayer',
  'de',
  'la',
  'el',
  'routine',
  'rutin',
  'rutinimi',
  'rutinim',
  'session',
};

const _dayWords = {
  'bugun',
  'dun',
  'today',
  'yesterday',
  'heute',
  'gestern',
  'hoy',
  'ayer',
};

const _withWords = {'ile', 'with', 'mit', 'con'};

/// Clause breaks inside one routed part.
final _clauseBreak = RegExp(
  r"\s*[,;]\s*|\s+(?:and|but|then|ve|ama|sonra|und|aber|dann|y|pero|luego)\s+",
);

// --- questions ---------------------------------------------------------------

const _aux = {
  'did',
  'do',
  'does',
  'have',
  'has',
  'should',
  'can',
  'could',
  'shall',
  'will',
  'would',
  'is',
  'are',
  'am',
  'was',
  'hast',
  'habe',
  'hab',
  'soll',
  'sollte',
};
const _pronoun = {'i', 'you', 'we', 'ich', 'du', 'wir'};
final _trParticle = RegExp(
  r'^m[iıuü](?:y[iıuü][mz]|s[iıuü]n(?:[iıuü]z)?|d[iıuü]r)?$',
);

bool _question(String text, List<_Tok> toks) {
  if (text.contains('?') || text.contains('¿')) return true;
  if (toks.length >= 2 &&
      _aux.contains(toks[0].w) &&
      _pronoun.contains(toks[1].w)) {
    return true;
  }
  for (var i = 0; i < toks.length; i++) {
    final r = toks[i].raw;
    if (!_trParticle.hasMatch(r)) continue;
    // "mı", "mu", "mü" are Turkish only; "mi" also Spanish "my": a question
    // only after a Turkish verb form.
    if (r != 'mi') return true;
    if (i > 0 && RegExp(r'(?:[iu][mkn]|[dt][iu])$').hasMatch(toks[i - 1].w)) {
      return true;
    }
  }
  return false;
}

bool _negated(List<_Tok> toks) => toks.any(
  (t) =>
      _neg.hasMatch(t.w) ||
      _trFutureNeg.hasMatch(t.w) ||
      (t.w.length > 5 && _trNeg.hasMatch(t.w) && !_doneGeneric.contains(t.w)),
);

/// "her" is English "her" unless Turkish "her sabah", "her pazartesi".
bool _herTurkish(List<_Tok> toks, int i) =>
    toks[i].w == 'her' &&
    i + 1 < toks.length &&
    (_dayTimes.contains(toks[i + 1].w) ||
        _weekdays.containsKey(toks[i + 1].w) ||
        toks[i + 1].w == 'hafta');

bool _blockedAny(List<_Tok> toks) =>
    toks.indexed.any((e) => !_herTurkish(toks, e.$1) && _blockedTok(e.$2));

bool _blockedTok(_Tok t) =>
    _blocked.contains(t.w) ||
    _blockedTr.hasMatch(t.w) ||
    _trWish.hasMatch(t.w) ||
    _ifWords.contains(t.w) ||
    (t.w.length >= 5 && _trIf.hasMatch(t.w)) ||
    _others.contains(t.w);

// --- minutes and times ---------------------------------------------------------

final _minutesRe = RegExp(
  r'(?<![\d.,])(\d{1,4}(?:[.,]\d+)?)\s*(?:dk|dakika\p{L}*|mins?|minutes?|minuten|minutos?)(?![\p{L}])',
  unicode: true,
);
final _hoursRe = RegExp(
  r'(?<![\d.,])(\d{1,2}(?:[.,]\d+)?)\s*(?:saat\p{L}*|hours?|hrs?|stunden?|horas?)(?![\p{L}])',
  unicode: true,
);
final _durationWord = RegExp(
  r'(?<![\p{L}])(?:dakika\p{L}*|minutes?|minuten|minutos?|saat\p{L}*|hours?|stunden?|horas?)(?![\p{L}])',
  unicode: true,
);

/// Times of day, in this order: "07:30", "saat 7'de", "7am", "um 7 Uhr";
/// "at 7" (morning or evening?) is a time that is asked.
final _clock = RegExp(
  r"(?<![\d.,])(\d{1,2})[:.](\d{2})(?![\d])(?:'?\p{L}+)?",
  unicode: true,
);
final _saat = RegExp(r"saat\s+(\d{1,2})(?![\d:.])(?:'?\p{L}+)?", unicode: true);
final _ampm = RegExp(
  r'(?:at\s+)?(?<![\d.,])(\d{1,2})\s*(am|pm|a\.m\.|p\.m\.)',
  unicode: true,
);
final _uhr = RegExp(r'um\s+(\d{1,2})\s*uhr', unicode: true);
final _atBare = RegExp(r'(?:\bat|a las)\s+(\d{1,2})(?![\d:.])', unicode: true);

/// (time 'HH:mm' or null for asked, span) of the first time of day.
(String?, RoutineSpan)? _timeOf(String folded) {
  String hm(int h, int m) =>
      '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  final c = _clock.firstMatch(folded);
  if (c != null) {
    final h = int.parse(c.group(1)!), m = int.parse(c.group(2)!);
    // "at 7:30" before it belongs to the time too.
    final lead = RegExp(
      r'(?:\bat|\bum|\bsaat|\ba las)\s+$',
    ).firstMatch(folded.substring(0, c.start));
    final from = lead?.start ?? c.start;
    return (h < 24 && m < 60 ? hm(h, m) : null, (from, c.end));
  }
  final a = _ampm.firstMatch(folded);
  if (a != null) {
    final h = int.parse(a.group(1)!);
    final pm = a.group(2)!.startsWith('p');
    if (h < 1 || h > 12) return (null, (a.start, a.end));
    return (hm(h % 12 + (pm ? 12 : 0), 0), (a.start, a.end));
  }
  for (final re in [_saat, _uhr]) {
    final m = re.firstMatch(folded);
    if (m != null) {
      final h = int.parse(m.group(1)!);
      return (h < 24 ? hm(h, 0) : null, (m.start, m.end));
    }
  }
  final b = _atBare.firstMatch(folded);
  if (b != null) return (null, (b.start, b.end));
  return null;
}

double? _number(String s) => double.tryParse(s.replaceAll(',', '.'));

/// The minutes the words say: null when no duration is said. A time of day
/// ([skip]) is no duration.
RoutineMinutes? readRoutineMinutes(String text, {RoutineSpan? skip}) {
  final f = routineFold(text);
  bool out(Match m) => skip != null && m.start >= skip.$1 && m.end <= skip.$2;
  final mins = [
    for (final m in _minutesRe.allMatches(f))
      if (!out(m)) m,
  ];
  final hours = [
    for (final m in _hoursRe.allMatches(f))
      if (!out(m)) m,
  ];
  final words = [
    for (final m in _durationWord.allMatches(f))
      if (!out(m)) m,
  ];
  if (mins.isEmpty && hours.isEmpty) {
    return words.isEmpty ? null : const RoutineMinutes(null, null);
  }
  if (mins.length + hours.length != 1 || words.length != 1) {
    return const RoutineMinutes(null, null);
  }
  final hour = hours.isNotEmpty;
  final m = hour ? hours.single : mins.single;
  final v = _number(m.group(1)!);
  final total = v == null ? null : (hour ? v * 60 : v);
  if (total == null || total != total.roundToDouble()) {
    return RoutineMinutes(null, (m.start, m.end), fromHours: hour);
  }
  return RoutineMinutes(total.toInt(), (m.start, m.end), fromHours: hour);
}

bool _in(_Tok t, RoutineSpan? s) =>
    s != null && t.start >= s.$1 && t.end <= s.$2;

/// Words of a duration without digits ("yarım saat", "half an hour").
const _durationLead = {
  'yarim',
  'half',
  'an',
  'bir',
  'one',
  'birkac',
  'couple',
  'few',
  'ein',
  'eine',
  'einer',
  'media',
  'una',
  'un',
  'quarter',
  'ceyrek',
};

bool _durationTok(_Tok t, RoutineMinutes? m) =>
    _in(t, m?.span) ||
    _durationLead.contains(t.w) ||
    RegExp(r'^\d').hasMatch(t.w) ||
    _durationWord.hasMatch(t.w);

// --- a log -------------------------------------------------------------------

/// Logs of the person's own in [text], one per clause with its own verb;
/// empty when the sentence is a question, a negation, a wish, a condition,
/// an attempt, a cancel or someone else's.
List<RoutineLogReading> readRoutineLogs(String text) {
  final all = _tokens(text);
  if (all.isEmpty ||
      _question(text, all) ||
      _negated(all) ||
      _blockedAny(all)) {
    return const [];
  }
  if (_recurrence(all) != null) return const [];
  final f = routineFold(text);
  final out = <RoutineLogReading>[];
  var from = 0;
  for (final m in [..._clauseBreak.allMatches(f), null]) {
    final to = m?.start ?? f.length;
    final r = _clause(text, from, to);
    if (r != null) out.add(r);
    from = m?.end ?? f.length;
  }
  return out;
}

RoutineLogReading? _clause(String text, int from, int to) {
  final toks = _tokens(text, from, to);
  if (toks.isEmpty) return null;
  final marks = <(int, int, RoutineLogState)>[];
  for (var i = 0; i < toks.length; i++) {
    final w = toks[i].w;
    if (_skip.contains(w)) marks.add((i, i, RoutineLogState.skipped));
    if (_passTr.contains(w) &&
        i + 1 < toks.length &&
        _passTrVerb.contains(toks[i + 1].w)) {
      marks.add((i, i + 1, RoutineLogState.skipped));
    }
    if (_doneGeneric.contains(w) || _doneNaming.contains(w)) {
      marks.add((i, i, RoutineLogState.done));
    }
  }
  // No verb, or two (done and skipped in one clause): not clear, nothing.
  if (marks.length != 1) return null;
  final (at, end, state) = marks.single;
  final m = toks[at].w;
  final turkish = RegExp(r'[dt][iu][mk]$').hasMatch(m) || _passTr.contains(m);
  if (!turkish) {
    // English, German, Spanish: only the person's own words before the verb
    // ("Ali meditated" is someone else's).
    for (var i = 0; i < at; i++) {
      final t = toks[i];
      if (!_ownLead.contains(t.w) &&
          !_filler.contains(t.w) &&
          !RegExp(r'^\d').hasMatch(t.w) &&
          !_durationWord.hasMatch(t.w)) {
        return null;
      }
    }
  }
  final minutes = readRoutineMinutes(text.substring(from, to));
  final shifted = minutes?.span == null
      ? minutes
      : RoutineMinutes(minutes!.minutes, (
          minutes.span!.$1 + from,
          minutes.span!.$2 + from,
        ), fromHours: minutes.fromHours);
  final words = <_Tok>[];
  for (var i = 0; i < toks.length; i++) {
    final t = toks[i];
    if (i >= at && i <= end && !_doneNaming.contains(t.w)) continue;
    if (_filler.contains(t.w) ||
        _durationTok(t, shifted) ||
        _dayWords.contains(t.w) ||
        _withWords.contains(t.w)) {
      continue;
    }
    words.add(t);
  }
  if (words.isEmpty) return null;
  return RoutineLogReading(
    clause: (from, to),
    state: state,
    stateSpan: (toks[at].start, toks[end].end),
    words: [for (final t in words) t.w],
    wordsSpan: (words.first.start, words.last.end),
    minutes: shifted,
  );
}

// --- a new routine -----------------------------------------------------------

const _weekdays = <String, int>{
  'pazartesi': 1,
  'sali': 2,
  'carsamba': 3,
  'persembe': 4,
  'cuma': 5,
  'cumartesi': 6,
  'pazar': 7,
  'monday': 1,
  'tuesday': 2,
  'wednesday': 3,
  'thursday': 4,
  'friday': 5,
  'saturday': 6,
  'sunday': 7,
  'mondays': 1,
  'tuesdays': 2,
  'wednesdays': 3,
  'thursdays': 4,
  'fridays': 5,
  'saturdays': 6,
  'sundays': 7,
  'montag': 1,
  'dienstag': 2,
  'mittwoch': 3,
  'donnerstag': 4,
  'freitag': 5,
  'samstag': 6,
  'sonntag': 7,
  'montags': 1,
  'dienstags': 2,
  'mittwochs': 3,
  'donnerstags': 4,
  'freitags': 5,
  'samstags': 6,
  'sonntags': 7,
  'lunes': 1,
  'martes': 2,
  'miercoles': 3,
  'jueves': 4,
  'viernes': 5,
  'sabado': 6,
  'domingo': 7,
};

/// Parts of a day: "every morning" is every day.
const _dayTimes = {
  'gun',
  'sabah',
  'aksam',
  'gece',
  'ogle',
  'day',
  'morning',
  'evening',
  'night',
  'tag',
  'morgen',
  'abend',
  'dia',
  'manana',
  'noche',
  'tarde',
};

const _every = {'her', 'every', 'each', 'jeden', 'jede', 'jedes', 'cada', 'on'};
const _daily = {
  'daily',
  'taglich',
  'hergun',
  'diario',
  'diariamente',
  'morgens',
  'abends',
};
const _except = {
  'except',
  'excluding',
  'haric',
  'disinda',
  'ausser',
  'excepto',
  'menos',
};
const _joins = {'ve', 'and', 'und', 'y', 'or', 'veya', 'oder', 'o'};

enum _Rec { daily, weekdays, weekend, days, weekly, except }

/// Every recurrence piece: (kind, days, first token, last token).
List<(_Rec, List<int>, int, int)> _pieces(List<_Tok> toks) {
  final out = <(_Rec, List<int>, int, int)>[];
  String at(int i) => i < toks.length ? toks[i].w : '';
  for (var i = 0; i < toks.length; i++) {
    final w = toks[i].w;
    if (_except.contains(w)) out.add((_Rec.except, const [], i, i));
    if (w == 'hafta' && at(i + 1) == 'ici') {
      out.add((_Rec.weekdays, const [1, 2, 3, 4, 5], i, i + 1));
    }
    if (w == 'hafta' && at(i + 1).startsWith('son')) {
      out.add((_Rec.weekend, const [6, 7], i, i + 1));
    }
    if (w == 'weekends' ||
        w == 'wochenende' ||
        (w == 'weekend' && i > 0 && _every.contains(at(i - 1)))) {
      out.add((
        _Rec.weekend,
        const [6, 7],
        i > 0 && _every.contains(at(i - 1)) ? i - 1 : i,
        i,
      ));
    }
    if (w == 'fines' && at(i + 1) == 'de' && at(i + 2) == 'semana') {
      out.add((_Rec.weekend, const [6, 7], i, i + 2));
    }
    if (w == 'weekdays' ||
        w == 'werktags' ||
        (w == 'weekday' && i > 0 && _every.contains(at(i - 1)))) {
      out.add((
        _Rec.weekdays,
        const [1, 2, 3, 4, 5],
        i > 0 && _every.contains(at(i - 1)) ? i - 1 : i,
        i,
      ));
    }
    if (_daily.contains(w)) out.add((_Rec.daily, const [], i, i));
    if (w == 'todos' && at(i + 1) == 'los' && at(i + 2) == 'dias') {
      out.add((_Rec.daily, const [], i, i + 2));
    }
    if (_every.contains(w) && w != 'on' && _dayTimes.contains(at(i + 1))) {
      out.add((_Rec.daily, const [], i, i + 1));
    }
    if (_every.contains(w) &&
        w != 'on' &&
        const {'hafta', 'week', 'woche', 'semana'}.contains(at(i + 1))) {
      out.add((_Rec.weekly, const [], i, i + 1));
    }
    // "every Monday, Wednesday and Friday", "her pazartesi, çarşamba ve
    // cuma", "Mondays".
    final plural =
        _weekdays.containsKey(w) && (w.endsWith('s') && !w.endsWith('es'));
    final led =
        _every.contains(w) && w != 'on' && _weekdays.containsKey(at(i + 1));
    if (led || plural) {
      var j = led ? i + 1 : i;
      final days = <int>[_weekdays[at(j)]!];
      while (true) {
        if (_weekdays.containsKey(at(j + 1))) {
          j++;
        } else if (_joins.contains(at(j + 1)) &&
            _weekdays.containsKey(at(j + 2))) {
          j += 2;
        } else {
          break;
        }
        days.add(_weekdays[at(j)]!);
      }
      out.add((_Rec.days, (days.toSet().toList()..sort()), i, j));
      i = j;
    }
  }
  return out;
}

/// (frequency or null = asked, days, span tokens) of the recurrence; null
/// when nothing in the words recurs.
(RoutineFrequency?, List<int>, Set<int>, int, int)? _recurrence(
  List<_Tok> toks,
) {
  final ps = _pieces(toks);
  if (ps.isEmpty) return null;
  final used = <int>{
    for (final p in ps)
      for (var i = p.$3; i <= p.$4; i++) i,
  };
  final first = ps.map((p) => p.$3).reduce((a, b) => a < b ? a : b);
  final last = ps.map((p) => p.$4).reduce((a, b) => a > b ? a : b);
  final kinds = ps.map((p) => p.$1).toSet();
  // "except Sunday", a week without a day: asked.
  if (kinds.contains(_Rec.except) || kinds.contains(_Rec.weekly)) {
    return (null, const [], used, first, last);
  }
  final set = kinds.difference({_Rec.daily});
  if (set.length > 1) return (null, const [], used, first, last);
  if (set.isEmpty) return (RoutineFrequency.daily, const [], used, first, last);
  final p = ps.firstWhere((x) => x.$1 == set.single);
  return switch (set.single) {
    _Rec.weekdays => (RoutineFrequency.weekdays, p.$2, used, first, last),
    _ => (RoutineFrequency.days, p.$2, used, first, last),
  };
}

/// Future or plan words of the person's own (taken out of the name).
const _planWords = {
  'will',
  "i'll",
  'ill',
  "i'm",
  'im',
  'going',
  'to',
  'gonna',
  'start',
  'at',
  'on',
  'in',
  'um',
  'werde',
  'voy',
  'a',
  'las',
  'saat',
  'uhr',
};
final _trFuture1 = RegExp(r'(?:acag|eceg|yacag|yeceg)(?:im|iz)$');

/// Turkish "yürüyecek", "yapıyor": someone else.
final _trOther = RegExp(r'(?:acak|ecek|iyor|uyor)$');

/// A sentence that sets up a routine of the person's own; null otherwise.
RoutinePlanReading? readRoutinePlan(String text) {
  final toks = _tokens(text);
  if (toks.isEmpty || _question(text, toks) || _negated(toks)) return null;
  if (_blockedAny(toks)) return null;
  if (toks.any((t) => _goalWords.contains(t.w) || _trOther.hasMatch(t.w))) {
    return null;
  }
  final rec = _recurrence(toks);
  if (rec == null) return null;
  // A done past ("her sabah yürüdüm") is no plan.
  if (toks.any(
    (t) =>
        _doneGeneric.contains(t.w) ||
        _doneNaming.contains(t.w) ||
        _skip.contains(t.w),
  )) {
    return null;
  }
  final german = toks.any(
    (t) => const {'ich', 'werde', 'jeden', 'jede', 'taglich'}.contains(t.w),
  );
  final (freq, days, used, rf, rt) = rec;
  final f = routineFold(text);
  final time = _timeOf(f);
  final timeSpan = time?.$2;
  final minutes = readRoutineMinutes(text, skip: timeSpan);
  bool skipped(int i) {
    final t = toks[i];
    return used.contains(i) ||
        _in(t, timeSpan) ||
        _weekdays.containsKey(t.w) ||
        _filler.contains(t.w) ||
        _planWords.contains(t.w) ||
        _ownLead.contains(t.w) ||
        _durationTok(t, minutes) ||
        _trFuture1.hasMatch(t.w) ||
        _dayWords.contains(t.w);
  }

  final name = [
    for (var i = 0; i < toks.length; i++)
      if (!skipped(i)) i,
  ];
  if (name.isEmpty) return null;
  // One run of words: a name never holds a subject, a time or a frequency.
  if (name.last - name.first != name.length - 1) return null;
  // A name written with a capital inside the sentence is a person; so is a
  // capital word before a verb of the third person ("Ali walks").
  if (!german && name.any((i) => i > 0 && toks[i].upper)) return null;
  if (!german &&
      name.length > 1 &&
      toks[name.first].upper &&
      RegExp(r'[^s]s$').hasMatch(toks[name[1]].w)) {
    return null;
  }
  final s = toks[name.first].start, e = toks[name.last].end;
  final main = freq == null ? null : (toks[rf].start, toks[rt].end);
  return RoutinePlanReading(
    name: text.substring(s, e),
    nameSpan: (s, e),
    frequency: freq,
    frequencySpan: main,
    days: days,
    minutes: minutes,
    time: time?.$1,
    timeSpan: timeSpan,
  );
}
