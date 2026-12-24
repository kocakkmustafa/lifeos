/// L2-082 — the words of a routine sentence, pure Dart: "sabah yürüyüşümü
/// yaptım", "I meditated for 20 minutes", "skipped yoga today" (a log of a
/// routine the person has), "her sabah 10 dakika meditasyon yapacağım",
/// "every evening stretch" (a new routine). A negation, a question, a wish
/// or another person's action reads as nothing. Every value keeps the place
/// of its words.
library;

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

/// Minutes as said: [minutes] null with [asked] true when a duration is
/// said without digits or twice (never guessed).
class RoutineMinutes {
  const RoutineMinutes(this.minutes, this.span, {this.fromHours = false});
  final int? minutes;
  final RoutineSpan? span;
  final bool fromHours;
}

/// A log sentence.
class RoutineLogReading {
  const RoutineLogReading({
    required this.state,
    required this.stateSpan,
    required this.words,
    required this.wordsSpan,
    this.minutes,
  });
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

  /// Null = asked ("every week": no day said).
  final RoutineFrequency? frequency;
  final RoutineSpan frequencySpan;

  /// Weekdays 1 (Monday) to 7 for [RoutineFrequency.days] and weekdays.
  final List<int> days;
  final RoutineMinutes? minutes;

  /// 'HH:mm', or null; [timeSpan] set and [time] null = not a time.
  final String? time;
  final RoutineSpan? timeSpan;
}

// --- words -------------------------------------------------------------------

const _from = 'ıişğüöçâîûéèêáàíóúñäß';
const _to = 'iisguocaiueeeaaiounas';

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
    routineFold(s.trim()).split(RegExp(r'\s+')).join(' ');

final _token = RegExp(r"[\p{L}\p{N}']+", unicode: true);

class _Tok {
  const _Tok(this.w, this.raw, this.start, this.end);

  /// Folded.
  final String w;

  /// Lower case, not folded (Spanish first person "medité").
  final String raw;
  final int start;
  final int end;
}

List<_Tok> _tokens(String text) {
  final f = routineFold(text);
  final low = text.toLowerCase().length == text.length ? text.toLowerCase() : f;
  return [
    for (final m in _token.allMatches(f))
      _Tok(m.group(0)!, low.substring(m.start, m.end), m.start, m.end),
  ];
}

/// English endings taken off before two words are compared.
String _stem(String w) {
  for (final e in const ['ing', 'ed', 's']) {
    if (w.length > e.length + 3 && w.endsWith(e)) {
      return w.substring(0, w.length - e.length);
    }
  }
  return w;
}

/// The same word: equal, one a short ending of the other (Turkish suffixes:
/// "yürüyüşümü", "yürüyüş"), or the same stem ("meditated", "meditation").
bool routineSameWord(String a, String b) {
  if (a == b) return true;
  final x = _stem(a), y = _stem(b);
  if (x == y) return true;
  final (s, l) = x.length <= y.length ? (x, y) : (y, x);
  if (s.length >= 3 && l.startsWith(s) && l.length - s.length <= 5) {
    return true;
  }
  var p = 0;
  while (p < s.length && s.codeUnitAt(p) == l.codeUnitAt(p)) {
    p++;
  }
  return p >= 5 && p >= s.length - 4;
}

/// Words of a routine's name, folded.
List<String> routineWordsOf(String name) => [
  for (final t in _tokens(name))
    if (!_filler.contains(t.w)) t.w,
];

/// Does every word of [a] meet a word of [b]?
bool routineWordsIn(List<String> a, List<String> b) =>
    a.isNotEmpty && a.every((x) => b.any((y) => routineSameWord(x, y)));

// --- markers -----------------------------------------------------------------

const _doneTr = {
  'yaptim',
  'yaptik',
  'tamamladim',
  'tamamladik',
  'bitirdim',
  'bitirdik',
  'ettim',
  'ettik',
};
const _skipTr = {'atladim', 'atladik'};
const _passTr = {'pas', 'es'};
const _passTrVerb = {'gectim', 'gectik'};

const _doneEn = {
  'did',
  'done',
  'completed',
  'finished',
  'practiced',
  'practised',
  'went',
};
const _skipEn = {'skipped', 'missed'};
const _doneDe = {'gemacht', 'erledigt', 'meditiert', 'absolviert'};
const _skipDe = {'ausgelassen', 'ubersprungen'};
const _doneEs = {'hice', 'complete', 'termine'};
const _skipEs = {'salte'};

/// Words that stand before an English verb of the person's own.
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

final _neg = RegExp(
  r"^(?:not|never|didn't|didnt|don't|dont|haven't|havent|no|nicht|kein\w*|nie|nunca|asla|hic)$",
);

/// "yapmadım", "yapamadım", "yürümedim" (folded).
final _trNeg = RegExp(r'm[ae][dt][iu][mk]$');
final _trWish = RegExp(r's[ae]yd[iu][mk]$');
const _wish = {
  'keske',
  'want',
  'wanna',
  'wish',
  'would',
  'should',
  'could',
  'might',
  'need',
  'hope',
  'mochte',
  'wurde',
  'sollte',
  'quiero',
  'deberia',
  'istiyorum',
  'isterim',
  'lazim',
  'gerek',
};

/// Turkish past of the first person ("yürüdüm", "koştuk"), folded.
final _trPast1 = RegExp(r'^\p{L}{3,}[dt][iu][mk]$', unicode: true);

/// Turkish past or future of someone else ("yaptı", "yapacak").
final _trOther = RegExp(r'^\p{L}{2,}(?:[dt][iu]|acak|ecek)$', unicode: true);

/// German participle "gelaufen", "gedehnt".
final _deParticiple = RegExp(r'^ge\p{L}{3,}(?:t|en)$', unicode: true);

final _minutesRe = RegExp(
  r'(\d{1,4})\s*(?:dk|dakika\p{L}*|mins?|minutes?|minuten|minutos?)(?![\p{L}])',
  unicode: true,
);
final _hoursRe = RegExp(
  r'(\d{1,2})\s*(?:saat\p{L}*|hours?|hrs?|stunden?|horas?)(?![\p{L}])',
  unicode: true,
);
final _durationWord = RegExp(
  r'(?<![\p{L}])(?:dakika\p{L}*|minutes?|minuten|minutos?|saat\p{L}*|hours?|stunden?|horas?)(?![\p{L}])',
  unicode: true,
);

/// The minutes the words say: null when no duration is said.
RoutineMinutes? readRoutineMinutes(String text) {
  final f = routineFold(text);
  final mins = _minutesRe.allMatches(f).toList();
  final hours = _hoursRe.allMatches(f).toList();
  final words = _durationWord.allMatches(f).length;
  if (mins.isEmpty && hours.isEmpty) {
    return words == 0 ? null : const RoutineMinutes(null, null);
  }
  if (mins.length + hours.length != 1 || words != 1) {
    return const RoutineMinutes(null, null);
  }
  if (mins.length == 1) {
    final m = mins.single;
    return RoutineMinutes(int.parse(m.group(1)!), (m.start, m.end));
  }
  final h = hours.single;
  return RoutineMinutes(int.parse(h.group(1)!) * 60, (
    h.start,
    h.end,
  ), fromHours: true);
}

bool _durationTok(_Tok t, List<_Tok> all, int i) {
  if (RegExp(r'^\d+$').hasMatch(t.w)) return true;
  return _durationWord.hasMatch(t.w) && t.w.length == t.end - t.start;
}

bool _negated(List<_Tok> toks) => toks.any(
  (t) =>
      _neg.hasMatch(t.w) ||
      (t.w.length > 5 && _trNeg.hasMatch(t.w) && !_trPast1Ok(t.w)),
);

/// Turkish words that end like a negation but are none.
bool _trPast1Ok(String w) => w == 'tamamladim' || w == 'tamamladik';

bool _wished(List<_Tok> toks) =>
    toks.any((t) => _wish.contains(t.w) || _trWish.hasMatch(t.w));

/// The marker of a log, its index and state; null when none of the person's
/// own stands in [toks].
(int, RoutineLogState, int)? _logMarker(List<_Tok> toks) {
  for (var i = 0; i < toks.length; i++) {
    final t = toks[i];
    if (_skipTr.contains(t.w) ||
        _skipEn.contains(t.w) ||
        _skipDe.contains(t.w) ||
        (_skipEs.contains(t.w) && t.raw.endsWith('é'))) {
      return (i, RoutineLogState.skipped, i);
    }
    if (_passTr.contains(t.w) &&
        i + 1 < toks.length &&
        _passTrVerb.contains(toks[i + 1].w)) {
      return (i, RoutineLogState.skipped, i + 1);
    }
  }
  for (var i = 0; i < toks.length; i++) {
    final t = toks[i];
    final done =
        _doneTr.contains(t.w) ||
        _doneEn.contains(t.w) ||
        _doneDe.contains(t.w) ||
        (_doneEs.contains(t.w) && (t.raw.endsWith('é') || t.w == 'hice')) ||
        _trPast1.hasMatch(t.w) ||
        (t.w.length >= 5 && t.w.endsWith('ed')) ||
        _deParticiple.hasMatch(t.w) ||
        (t.raw.length >= 4 && t.raw.endsWith('é'));
    if (done) return (i, RoutineLogState.done, i);
  }
  return null;
}

/// Generic verbs that name nothing ("did", "yaptım"); a verb like
/// "meditated" names the routine itself.
bool _generic(String w) =>
    _doneTr.contains(w) ||
    _skipTr.contains(w) ||
    _passTr.contains(w) ||
    _passTrVerb.contains(w) ||
    _doneEn.contains(w) ||
    _skipEn.contains(w) ||
    (_doneDe.contains(w) && w != 'meditiert') ||
    _skipDe.contains(w) ||
    _doneEs.contains(w) ||
    _skipEs.contains(w);

/// A log sentence of the person's own; null otherwise.
RoutineLogReading? readRoutineLog(String text) {
  if (text.contains('?')) return null;
  final toks = _tokens(text);
  if (toks.isEmpty || _negated(toks) || _wished(toks)) return null;
  if (_recurrence(toks) != null) return null;
  final marker = _logMarker(toks);
  if (marker == null) return null;
  final (at, state, end) = marker;
  // English, German, Spanish: only the person's own words before the verb
  // ("Ali meditated" is someone else's).
  final german = toks.any((t) => t.w == 'ich' || t.w == 'habe' || t.w == 'hab');
  if (toks.any((t) => t.w == 'hat' || t.w == 'ist') && !german) return null;
  final m = toks[at].w;
  final turkish =
      _trPast1.hasMatch(m) ||
      _doneTr.contains(m) ||
      _skipTr.contains(m) ||
      _passTr.contains(m);
  // Turkish: the first person ending carries it; "Ali yaptı" has no marker.
  if (!turkish) {
    for (var i = 0; i < at; i++) {
      final w = toks[i].w;
      if (!_ownLead.contains(w) &&
          !_filler.contains(w) &&
          !_durationTok(toks[i], toks, i) &&
          !german) {
        return null;
      }
    }
  }
  if (toks.any((t) => _trOther.hasMatch(t.w) && _otherVerb(t.w))) return null;
  final words = <_Tok>[];
  for (var i = 0; i < toks.length; i++) {
    final t = toks[i];
    if (i >= at && i <= end && _generic(t.w)) continue;
    if (_filler.contains(t.w) || _durationTok(t, toks, i)) continue;
    if (_lowDayWord.contains(t.w)) continue;
    if (const {'ile', 'with', 'mit', 'con'}.contains(t.w)) continue;
    words.add(t);
  }
  if (words.isEmpty) return null;
  return RoutineLogReading(
    state: state,
    stateSpan: (toks[at].start, toks[end].end),
    words: [for (final t in words) t.w],
    wordsSpan: (words.first.start, words.last.end),
    minutes: readRoutineMinutes(text),
  );
}

/// "yaptı", "gitti", "yapacak": a verb of someone else (not a noun that
/// ends the same way: those are short or end in a vowel of a noun).
bool _otherVerb(String w) =>
    const {
      'yapti',
      'yaptilar',
      'gitti',
      'etti',
      'bitirdi',
      'tamamladi',
      'atladi',
    }.contains(w) ||
    w.endsWith('acak') ||
    w.endsWith('ecek');

const _lowDayWord = {
  'bugun',
  'dun',
  'today',
  'yesterday',
  'heute',
  'gestern',
  'hoy',
  'ayer',
  'sabahki',
};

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
  'lunes': 1,
  'martes': 2,
  'miercoles': 3,
  'jueves': 4,
  'viernes': 5,
  'sabado': 6,
  'domingo': 7,
};

/// Words of a day time that belong to "every morning" (not to the name).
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

const _every = {'her', 'every', 'each', 'jeden', 'jede', 'jedes', 'cada'};
const _daily = {'daily', 'taglich', 'hergun', 'diario', 'diariamente'};

/// (frequency, days, first token, last token) of a recurrence; frequency
/// null = recurrence said without a day ("every week").
(RoutineFrequency?, List<int>, int, int)? _recurrence(List<_Tok> toks) {
  for (var i = 0; i < toks.length; i++) {
    final w = toks[i].w;
    // "hafta içi (her gün)", "weekdays", "every weekday".
    if (w == 'hafta' && i + 1 < toks.length && toks[i + 1].w == 'ici') {
      var end = i + 1;
      if (end + 2 < toks.length &&
          toks[end + 1].w == 'her' &&
          toks[end + 2].w == 'gun') {
        end += 2;
      }
      return (RoutineFrequency.weekdays, const [1, 2, 3, 4, 5], i, end);
    }
    if (w == 'weekdays' || w == 'werktags') {
      final from = i > 0 && const {'on', 'every'}.contains(toks[i - 1].w)
          ? i - 1
          : i;
      return (RoutineFrequency.weekdays, const [1, 2, 3, 4, 5], from, i);
    }
    if (_daily.contains(w)) return (RoutineFrequency.daily, const [], i, i);
    if (w == 'todos' &&
        i + 2 < toks.length &&
        toks[i + 1].w == 'los' &&
        toks[i + 2].w == 'dias') {
      return (RoutineFrequency.daily, const [], i, i + 2);
    }
    if (!_every.contains(w) || i + 1 >= toks.length) continue;
    final next = toks[i + 1].w;
    if (next == 'weekday') {
      return (RoutineFrequency.weekdays, const [1, 2, 3, 4, 5], i, i + 1);
    }
    if (_dayTimes.contains(next)) {
      return (RoutineFrequency.daily, const [], i, i + 1);
    }
    if (_weekdays.containsKey(next)) {
      final days = <int>[_weekdays[next]!];
      var end = i + 1;
      while (end + 2 < toks.length &&
          const {'ve', 'and', 'und', 'y', 'or'}.contains(toks[end + 1].w) &&
          _weekdays.containsKey(toks[end + 2].w)) {
        days.add(_weekdays[toks[end + 2].w]!);
        end += 2;
      }
      days.sort();
      return (RoutineFrequency.days, days.toSet().toList(), i, end);
    }
    if (const {'hafta', 'week', 'woche', 'semana'}.contains(next)) {
      return (null, const [], i, i + 1);
    }
  }
  return null;
}

final _timeRe = RegExp(r'(?<!\d)(\d{1,2})[:.](\d{2})(?!\d)');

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
  'a',
  'las',
  'werde',
  'voy',
  'saat',
};
final _trFuture1 = RegExp(r'(?:acag|eceg|yacag|yeceg)(?:im|iz)$');
final _trFutureNeg = RegExp(r'm[ae]y[ae]c[ae]g');

/// A sentence that sets up a routine of the person's own; null otherwise.
RoutinePlanReading? readRoutinePlan(String text) {
  if (text.contains('?')) return null;
  final toks = _tokens(text);
  if (toks.isEmpty || _negated(toks) || _wished(toks)) return null;
  if (toks.any((t) => _trFutureNeg.hasMatch(t.w))) return null;
  final rec = _recurrence(toks);
  if (rec == null) return null;
  // A past of the person ("her sabah yürüdüm") is no plan.
  final past = _logMarker(toks);
  if (past != null && !_planVerbOnly(toks, past.$1)) return null;
  if (toks.any((t) => _trOther.hasMatch(t.w) && _otherVerb(t.w))) return null;
  final (freq, days, rf, rt) = rec;
  final minutes = readRoutineMinutes(text);
  final tm = _timeRe.firstMatch(routineFold(text));
  String? time;
  RoutineSpan? timeSpan;
  if (tm != null) {
    timeSpan = (tm.start, tm.end);
    final h = int.parse(tm.group(1)!), m = int.parse(tm.group(2)!);
    if (h < 24 && m < 60) {
      time = '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
    }
  }
  final name = <_Tok>[];
  for (var i = 0; i < toks.length; i++) {
    final t = toks[i];
    if (i >= rf && i <= rt) continue;
    if (timeSpan != null &&
        t.start >= timeSpan.$1 &&
        t.end <= timeSpan.$2 + 3) {
      continue;
    }
    if (_filler.contains(t.w) ||
        _planWords.contains(t.w) ||
        _durationTok(t, toks, i) ||
        _trFuture1.hasMatch(t.w) ||
        _lowDayWord.contains(t.w)) {
      continue;
    }
    // A Turkish verb "yapacağım" with its noun stays a noun ("meditasyon").
    name.add(t);
  }
  // English words before the name must be the person's own.
  if (name.isEmpty) return null;
  final first = toks.indexOf(name.first);
  for (var i = 0; i < first; i++) {
    final w = toks[i].w;
    if (i >= rf && i <= rt) continue;
    if (timeSpan != null &&
        toks[i].start >= timeSpan.$1 &&
        toks[i].end <= timeSpan.$2 + 3) {
      continue;
    }
    if (!_ownLead.contains(w) &&
        !_planWords.contains(w) &&
        !_filler.contains(w) &&
        !_durationTok(toks[i], toks, i)) {
      return null;
    }
  }
  final s = name.first.start, e = name.last.end;
  return RoutinePlanReading(
    name: text.substring(s, e),
    nameSpan: (s, e),
    frequency: freq,
    frequencySpan: (toks[rf].start, toks[rt].end),
    days: days,
    minutes: minutes,
    time: time,
    timeSpan: timeSpan,
  );
}

/// The "done" marker found is the plan's own noun (an English "-ed" word
/// is not there in a plan; a Turkish future is no past).
bool _planVerbOnly(List<_Tok> toks, int at) =>
    toks.any((t) => _trFuture1.hasMatch(t.w)) ||
    toks.any(
      (t) => const {'will', "i'll", 'ill', 'gonna', 'werde'}.contains(t.w),
    );
