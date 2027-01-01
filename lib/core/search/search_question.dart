/// L2-105 — a question asked in whole words ("when did I last go to the
/// dentist"): what it asks for ([questionTerms]), the days it names
/// ([takeDays], [takeMonth]) and which documents answer it ([nearDocuments]).
///
/// Used only after the search of every word as written found nothing. A
/// document answers when it holds more than half of what is asked for: one
/// shared common word ("ticket", "lesson") is not enough, and a question of
/// two things needs both. Silence is better than a wrong source.
library;

import 'dart:math' as math;

import 'package:sqlite3/sqlite3.dart' as sql;

import 'package:lifeos/core/search/search_fold.dart';
import 'package:lifeos/core/search/search_language.dart';
import 'package:lifeos/core/search/search_letters.dart';
import 'package:lifeos/core/search/search_money.dart';
import 'package:lifeos/core/search/search_words.dart';

/// The most things of a question that are looked for.
const int kQuestionMaxTerms = 8;

/// The most words of the index taken for one word of a question.
const int _maxRelated = 64;

/// The most characters of one word that are taken apart: a pasted address or
/// key is no question, and every part costs a query.
const int _maxTakenApart = 24;

/// Han characters that are quiet alone and a part of many words (銀行, 花园,
/// 信用卡): cut only where no single character is left beside them.
const String _inWords = '行日時月回見観今何買払使連取花用地得对为过和有带来到做交';

/// The words of the index, for finding forms of a word.
const String kQuestionVocabularySchema =
    "CREATE VIRTUAL TABLE search_vocab USING fts5vocab('search_fts', 'row')";

DateTime _back(DateTime d, int n) => DateTime(d.year, d.month, d.day - n);

/// [words] with the relative days of [language] ("gestern", "先週") taken
/// out. Turkish and English are read by [readSearchWords] already.
SearchWords takeDays(
  SearchWords words,
  SearchLanguage language, {
  required DateTime now,
}) {
  final today = DateTime(now.year, now.month, now.day);
  final monday = _back(today, today.weekday - 1);
  // Weeks and months first: "minggu kemarin" is last week, "kemarin" alone
  // yesterday.
  final rules = [
    (language.lastWeek, _back(monday, 7), _back(monday, 1)),
    (language.thisWeek, monday, today),
    (
      language.lastMonth,
      DateTime(today.year, today.month - 1),
      DateTime(today.year, today.month, 0),
    ),
    (language.thisMonth, DateTime(today.year, today.month), today),
    (language.beforeYesterday, _back(today, 2), _back(today, 2)),
    (language.yesterday, _back(today, 1), _back(today, 1)),
    (language.today, today, today),
  ];
  var out = SearchWords(
    text: plainLetters(words.text).replaceAll(RegExp('[‘’]'), "'"),
    fromDay: words.fromDay,
    toDay: words.toDay,
  );
  for (final (pattern, from, to) in rules) {
    if (pattern.isEmpty) continue;
    final m = _alone(pattern, language).firstMatch(out.text);
    if (m != null) out = _within(out, m, from, to);
  }
  return out;
}

/// [words] without the word [SearchLanguage.asWritten] where [raw] holds it in
/// its own letters.
SearchWords takeAsWritten(
  String raw,
  SearchWords words,
  SearchLanguage language,
) {
  final word = language.asWritten;
  if (word.isEmpty) return words;
  final typed = raw
      .replaceAll('Ş', 'ş')
      .toLowerCase()
      .split(RegExp(r'[^\p{L}]+', unicode: true));
  final plain = plainLetters(word);
  if (!typed.contains(word) || typed.contains(plain)) return words;
  return SearchWords(
    // "şu an" (now) first: it is one word.
    text: language
        .joined(words.text)
        .split(' ')
        .where((w) => w != plain)
        .join(' '),
    fromDay: words.fromDay,
    toDay: words.toDay,
  );
}

/// What was typed ([raw]) with "last night" taken out, or null when it does
/// not say so: a night is kept on the day it began or on the day after. Asked
/// only when the words as written found nothing.
SearchWords? takeLastNight(
  String raw,
  SearchLanguage language, {
  required DateTime now,
}) {
  if (language.lastNight.isEmpty) return null;
  final text = plainLetters(raw).replaceAll(RegExp('[‘’]'), "'");
  final m = _alone(language.lastNight, language).firstMatch(text);
  if (m == null) return null;
  final rest = takeDays(
    readSearchWords(text.replaceRange(m.start, m.end, ' '), now: now),
    language,
    now: now,
  );
  final today = DateTime(now.year, now.month, now.day);
  return _within(rest, null, _back(today, 1), today);
}

/// [words] with a month taken out that is said by its name alone
/// ("farmacia noviembre") or as a number ("11月"), or null when none is. Asked
/// only when the words as written, the month among them, found nothing.
SearchWords? takeMonth(
  SearchWords words,
  SearchLanguage language, {
  required DateTime now,
}) {
  final text = plainLetters(words.text);
  final RegExpMatch? m;
  final int month;
  if (language.months.isEmpty) {
    m = RegExp(
      '(?:(\\d{4})\\s*[年년]\\s*)?(?<!\\d)(1[0-2]|[1-9]|十[一二]?|[一二三四五六七八九])'
      '\\s*[月월](?:[に에份]|에서)?(?:の|的)?',
    ).firstMatch(text);
    if (m == null) return null;
    final said = m[2]!;
    const digits = '一二三四五六七八九十';
    month =
        int.tryParse(said) ??
        (said.length == 2
            ? 10 + digits.indexOf(said[1]) + 1
            : digits.indexOf(said) + 1);
  } else {
    final names = {
      for (final (i, forms) in language.months.indexed)
        for (final form in forms)
          if (form != '-') form: i + 1,
    };
    final mark = language.monthMark.isEmpty
        ? ''
        : '(?:(?:${language.monthMark})\\s*)?';
    final inner = _alone(
      '$mark(${names.keys.join('|')})(?:\\s+(?:de |del |of )?(\\d{4}))?',
      language,
    ).firstMatch(text);
    if (inner == null) return null;
    m = inner;
    month = names[inner[1]!]!;
  }
  final saidYear = int.tryParse((language.months.isEmpty ? m[1] : m[2]) ?? '');
  // Without a year: the last one that has begun.
  final year = saidYear ?? (month <= now.month ? now.year : now.year - 1);
  return _within(
    SearchWords(text: text, fromDay: words.fromDay, toDay: words.toDay),
    m,
    DateTime(year, month),
    DateTime(year, month + 1, 0),
  );
}

RegExp _alone(String pattern, SearchLanguage language) => language.unspaced
    ? RegExp('(?:$pattern)(?:的|の|に)?')
    : RegExp(
        '(?<![\\p{L}\\p{N}])(?:$pattern)'
        '${language.dayEnding.isEmpty ? '' : '(?:${language.dayEnding})?'}'
        '(?![\\p{L}\\p{N}])',
        unicode: true,
      );

SearchWords _within(
  SearchWords words,
  RegExpMatch? m,
  DateTime from,
  DateTime to,
) {
  int key(DateTime d) => d.year * 10000 + d.month * 100 + d.day;
  final a = words.fromDay, b = words.toDay;
  return SearchWords(
    text:
        (m == null ? words.text : words.text.replaceRange(m.start, m.end, ' '))
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim(),
    fromDay: a == null ? key(from) : math.max(a, key(from)),
    toDay: b == null ? key(to) : math.min(b, key(to)),
  );
}

/// What [text] asks for: its words without the quiet ones of [language], in
/// their order, each once. Beside a word of a measure ("slept", "water") the
/// words that only say how it is counted ("hours", "glasses") are left out.
/// [every] keeps all but the quiet ones.
List<String> questionTerms(
  String text,
  SearchLanguage language, {
  bool every = false,
}) {
  final money = moneyAsked(text, language);
  final out = <String>{};
  for (final (run, unspaced) in scriptRuns(
    language.joined(plainLetters(text)),
  )) {
    if (unspaced) {
      // Chinese writes "coffee expenses" as one word.
      final pieces = money == MoneyAsked.no || !run.runes.every(isHan)
          ? [run]
          : run.split(_anyOf(language.moneyWords));
      out.addAll(
        pieces
            .where((piece) => piece.isNotEmpty)
            .expand((piece) => _unspacedTerms(piece, language))
            .expand((t) => _said(t, language)),
      );
    } else {
      out.addAll(searchTokens(run).where((t) => !language.quiet.contains(t)));
    }
  }
  if (every) return out.take(kQuestionMaxTerms).toList();
  final things = out.difference(language.moneyWords);
  if (money != MoneyAsked.no) {
    if (things.isNotEmpty) {
      out.retainAll(things);
    } else if (spendingTerm(text, language) != null) {
      // Nothing but money: every expense.
      out.retainWhere((t) => language.measuresOf(t).contains(kSpentMeasure));
    }
  }
  final measures = {
    for (final t in out) ...language.measuresOf(t),
    if (money != MoneyAsked.no && money != MoneyAsked.other) kSpentMeasure,
  };
  out.removeWhere(
    (t) => language.measuresOf(t).isEmpty && language.isBeside(t, measures),
  );
  return out.take(kQuestionMaxTerms).toList();
}

/// [terms] without the word for steps where another thing is said with it:
/// French "pas" that negates, Turkish "adım" that asks "my name". [text] is
/// what is left to look for, [raw] the question as typed. To be used for the
/// records that hold the words, not for what was done.
List<String> termsInTheirSense(
  String raw,
  String text,
  List<String> terms,
  String? language,
) {
  final plain = searchTokens(plainLetters(text)).join(' ');
  bool says(String pattern) => RegExp(
    '(?<![\\p{L}\\p{N}])(?:$pattern)(?![\\p{L}\\p{N}])',
    unicode: true,
  ).hasMatch(plain);
  final String word;
  final bool other;
  switch (language?.split(RegExp('[-_]')).first.toLowerCase()) {
    case 'fr':
      word = 'pas';
      // "mes pas", "combien de pas", "8000 pas" are the steps. Else "pas"
      // negates after "ne" and after a verb of being or having, and beside
      // other words asked for ("je mange pas").
      other =
          !says(
            '(?:de|d|des|les|le|mes|tes|ses|nos|vos|leurs|ces|combien|nombre|'
            '\\d+) pas',
          ) &&
          (terms.length > 1 ||
              says('(?:ne|n) (?:.* )?pas') ||
              says('(?:ai|as|a|avons|avez|ont|suis|es|est|sommes|sont) pas'));
    case 'tr':
      word = plainLetters('adım');
      // Only the bare question for the name: a day, a sum or a number beside
      // it asks for steps, so the whole question is read, days and all.
      other = RegExp(
        plainLetters(r'^(?:benim )?adım (?:ne|neydi|nedir)$'),
      ).hasMatch(searchTokens(plainLetters(raw)).join(' '));
    default:
      return terms;
  }
  return other
      ? [
          for (final term in terms)
            if (term != word) term,
        ]
      : terms;
}

/// What [text] asks the price of where it says so with a phrase of
/// [MoneyWords.priceAsked], or empty. Empty too where it names a time, an
/// amount or a distance ([MoneyWords.counted]), water, sleep or weight, or
/// asks when or where: the phrase then has another meaning. To be asked only
/// where nothing else found an answer, so that it takes none away.
List<String> priceTerms(String text, SearchLanguage language) {
  final asked = language.asked;
  if (asked.priceAsked.isEmpty) return const [];
  final plain = language.joined(plainLetters(text));
  final price = _alone(plainLetters(asked.priceAsked), language);
  if (!price.hasMatch(plain)) return const [];
  for (final pattern in [asked.counted, asked.notSum]) {
    if (pattern.isNotEmpty &&
        _alone(plainLetters(pattern), language).hasMatch(plain)) {
      return const [];
    }
  }
  var rest = plain.replaceAll(price, ' ');
  if (asked.asking.isNotEmpty) {
    rest = rest.replaceAll(_alone(plainLetters(asked.asking), language), ' ');
  }
  final terms = questionTerms(rest, language);
  final measured = terms.any(
    (t) => language
        .measuresOf(t)
        .any((m) => const {'water', 'sleep', 'weight'}.contains(m)),
  );
  if (measured) return const [];
  return [
    for (final term in terms)
      if (!language.moneyWords.contains(term)) term,
  ];
}

/// [terms] without their verbs of consuming ([SearchLanguage.intake]) and the
/// units beside them, or null when they hold none or name nothing else: asked
/// for only where the question found nothing, so that "when did I swallow the medicine" finds it. Beside
/// water such a verb asks for the water as drinking does; where the question
/// is about money ([money]) it is left out there too.
List<String>? termsBesideIntake(
  List<String> terms,
  SearchLanguage language, {
  required MoneyAsked money,
}) {
  final onto = [
    if (language.intakeBefore.isNotEmpty)
      RegExp('^(?:${plainLetters(language.intakeBefore)})'),
    if (language.intakeBehind.isNotEmpty)
      RegExp('(?:${plainLetters(language.intakeBehind)})\$'),
  ];
  String thing(String term) => language.isIntake(term)
      ? ''
      : onto.fold(term, (t, verb) => t.replaceFirst(verb, ''));

  final things = {
    for (final term in terms)
      if (!language.isUnit(term) && thing(term).isNotEmpty) thing(term),
  }.toList();
  if (things.isEmpty || terms.every((t) => thing(t) == t)) return null;
  final water = things.any((t) => language.measuresOf(t).contains('water'));
  final aboutMoney = switch (money) {
    MoneyAsked.no || MoneyAsked.other || MoneyAsked.maybe => false,
    _ => true,
  };
  final drink = language.drinkVerb;
  if (!water || aboutMoney || drink == null) return things;
  // Water and another thing are asked for together, as before: "water" may be
  // a part of the other one's name.
  if (things.any((t) => !language.measuresOf(t).contains('water'))) {
    return things;
  }
  final asDrunk = {
    for (final term in terms)
      thing(term) == term || language.measuresOf(term).contains('water')
          ? term
          : drink,
  }.toList();
  return asDrunk.join(' ') == terms.join(' ') ? null : asDrunk;
}

RegExp _anyOf(Set<String> words) => RegExp(
  (words.toList()..sort((a, b) => b.length.compareTo(a.length)))
      .map(RegExp.escape)
      .join('|'),
);

/// Whether [text] asks about money ("how much did I pay for the gym"): what
/// was trained, drunk, slept or weighed is then no answer.
MoneyAsked moneyAsked(String text, SearchLanguage language) {
  final plain = language.joined(plainLetters(text));
  return language.moneyIn(
    plain,
    searchTokens(plain),
    (pattern) => pattern.isEmpty
        ? null
        : _alone(plainLetters(pattern), language).firstMatch(plain),
    () => _asksSum(plain, language),
  );
}

/// Whether [plain] asks for a sum ("how much did I pay", "how many dollars")
/// and not how much of a thing ("how much coffee did I pay for").
bool _asksSum(String plain, SearchLanguage language) {
  Iterable<String> after(RegExpMatch m) {
    final rest = plain.substring(m.end);
    return language.unspaced
        ? scriptRuns(rest).expand((run) => _unspacedTerms(run.$1, language))
        : searchTokens(rest);
  }

  final many = _alone(plainLetters(language.asked.howMany), language);
  if (many
      .allMatches(plain)
      .any((m) => language.money.contains(after(m).firstOrNull))) {
    return true;
  }
  final much = _alone(
    plainLetters(language.asked.howMuchSpent),
    language,
  ).firstMatch(plain);
  if (much == null) return false;
  final rest = plain.substring(much.end);
  if (language.unspaced && language.moneyWords.any(rest.startsWith)) {
    return true;
  }
  for (final word in after(much)) {
    if (language.moneyWords.contains(word) || language.bills.contains(word)) {
      return true;
    }
    if (language.quiet.contains(word) || language.beside.contains(word)) {
      continue;
    }
    // What the money went to, or how much of a thing.
    return spentOn(plain, language).any((on) => !on.ending && on.word == word);
  }
  return true;
}

/// The words of [text] that say what the money went to ("on coffee",
/// "kahveye"); `ending`: only the ending of the word says so.
List<({String word, bool ending})> spentOn(
  String text,
  SearchLanguage language,
) {
  final plain = language.joined(plainLetters(text));
  Iterable<String> said(String pattern) => pattern.isEmpty
      ? const []
      : _alone(plainLetters(pattern), language)
            .allMatches(plain)
            .expand((m) => [for (var i = 1; i <= m.groupCount; i++) ?m[i]]);
  Iterable<String> wordsOf(String part) => language.unspaced
      ? scriptRuns(part).expand((run) => _unspacedTerms(run.$1, language))
      : searchTokens(part);
  bool names(String word) => ![
    language.quiet,
    language.beside,
    language.moneyWords,
  ].any((list) => list.contains(word));
  return [
    for (final word in said(language.asked.spentOn).expand(wordsOf))
      if (names(word)) (word: word, ending: false),
    for (final word in said(language.asked.ending).expand(wordsOf))
      if (names(word)) (word: word, ending: true),
  ];
}

/// The word of [text] that asks what was spent ("spent", "paid"), a quiet
/// one too, or null. Asked for when the question names nothing else.
String? spendingTerm(String text, SearchLanguage language) {
  for (final (run, unspaced) in scriptRuns(
    language.joined(plainLetters(text)),
  )) {
    for (final word in unspaced ? language.spent : searchTokens(run)) {
      if (unspaced && !run.contains(word)) continue;
      if (language.measuresOf(word).contains(kSpentMeasure)) return word;
    }
  }
  return null;
}

/// The words an unspaced [term] is made of when every part of it is one of a
/// measure or of how it is counted ("睡眠时间"); else [term] itself.
List<String> _said(String term, SearchLanguage language) {
  final known = {
    ...language.water,
    ...language.sleep,
    ...language.weight,
    ...language.training,
    ...language.spent,
    ...language.beside,
    ...language.units,
    ...language.money,
    ...language.moneyWords,
  };
  if (known.contains(term) || term.length > _maxTakenApart) return [term];
  // The words of the shortest way to write each beginning of the term.
  final ways = List<List<String>?>.filled(term.length + 1, null)..[0] = [];
  for (var end = 1; end <= term.length; end++) {
    for (var from = 0; from < end; from++) {
      final before = ways[from];
      final word = term.substring(from, end);
      if (before == null || !known.contains(word)) continue;
      final way = [...before, word];
      if (way.length < (ways[end]?.length ?? end + 1)) ways[end] = way;
    }
  }
  return ways.last ?? [term];
}

/// The pieces of an unspaced run between its quiet words. In Japanese the
/// kana after a Han character are its ending, not a word.
Iterable<String> _unspacedTerms(String run, SearchLanguage language) sync* {
  final quiet = language.quiet.toList()
    ..sort((a, b) => b.length.compareTo(a.length));
  if (quiet.isEmpty) {
    yield run;
    return;
  }
  final cut = RegExp(
    quiet.where((q) => !_inWords.contains(q)).map(RegExp.escape).join('|'),
  );
  Iterable<String> han(String text) => text
      .split(cut)
      .expand((t) => _withoutQuietHan(t, language.quiet))
      .where((t) => t.isNotEmpty);
  final kana = run.runes.any((r) => isHiragana(r) || isKatakana(r));
  if (!kana) {
    yield* han(run);
    return;
  }
  final long = RegExp(
    quiet.where((q) => q.runes.length > 1).map(RegExp.escape).join('|'),
  );
  final part = StringBuffer();
  final parts = <String>[];
  int kindOf(int r) => isHan(r) ? 0 : (isHiragana(r) ? 1 : 2);
  int? last;
  for (final r in run.runes) {
    final kind = kindOf(r);
    if (last != null && kind != last) {
      parts.add(part.toString());
      part.clear();
    }
    part.writeCharCode(r);
    last = kind;
  }
  parts.add(part.toString());
  for (final (i, p) in parts.indexed) {
    switch (kindOf(p.runes.first)) {
      case 0:
        yield* han(p);
      case 1 when i == 0 || kindOf(parts[i - 1].runes.first) == 2:
        for (final piece in p.split(long)) {
          // Particles stand after a word; within one they are its letters.
          final t = piece.runes.map(String.fromCharCode).toList();
          while (t.isNotEmpty && language.quiet.contains(t.last)) {
            t.removeLast();
          }
          if (i > 0 && t.isNotEmpty && language.quiet.contains(t.first)) {
            t.removeAt(0);
          }
          if (t.length > 1) yield t.join();
        }
      case 2:
        yield p;
    }
  }
}

/// [text] cut at the quiet characters of [_inWords], unless that leaves a
/// single character on a side: then they are a part of the word.
Iterable<String> _withoutQuietHan(String text, Set<String> quiet) sync* {
  final t = text.runes.map(String.fromCharCode).toList();
  var from = 0;
  for (var i = 0; i < t.length; i++) {
    if (!_inWords.contains(t[i]) || !quiet.contains(t[i])) continue;
    if (i - from == 1 || t.length - i - 1 == 1) continue;
    yield t.sublist(from, i).join();
    from = i + 1;
  }
  yield t.sublist(from).join();
}

/// Short endings of the languages in Latin letters, after a word of three.
const Set<String> _shortEndings = {
  's', 'es', 'e', 'en', 'er', 'ed', 'd', 'ing', 'n', 'a', 'o', 'os', 'as', //
  'i', 'y', 'u', 'um', 'em', 'am', 'im', 'in', 'yi', 'da', 'de', 'ya', 'ye',
  'nin', 'nun', 'dan', 'den', 'lar', 'ler', 'la', 'le', 'ta', 'te', 'si', 'su',
};

/// Whether [a] and [b] are forms of one word: one begins the other, or they
/// share a long beginning and differ in short endings only.
bool relatedWords(String a, String b) {
  if (a == b) return true;
  final x = a.runes.toList(), y = b.runes.toList();
  var same = 0;
  while (same < x.length && same < y.length && x[same] == y[same]) {
    same++;
  }
  // A number is only itself.
  if (RegExp(r'\d').hasMatch(a) || RegExp(r'\d').hasMatch(b)) return false;
  final restA = x.length - same, restB = y.length - same;
  if (isHangul(x.first)) {
    final apart = SearchLanguage.of('ko')!.apart;
    if (apart.any((w) => a.startsWith(w) != b.startsWith(w))) return false;
    return same >= 2 && restA <= 3 && restB <= 3;
  }
  if (restA == 0 || restB == 0) {
    final rest = String.fromCharCodes((restA == 0 ? y : x).skip(same));
    if (same < 3) return false;
    if (same == 3) {
      return _shortEndings.contains(rest) ||
          // run, running; plan, planned.
          (rest.length > 1 &&
              rest.runes.first == x[same - 1] &&
              _shortEndings.contains(rest.substring(1)));
    }
    return rest.runes.length <= 5;
  }
  // A Hindi vowel sign is a letter of its own here, so its stems are short.
  if (x.first >= 0x0904 && x.first <= 0x0939) {
    return same >= 3 && restA <= 2 && restB <= 2;
  }
  return same >= 4 && restA <= 3 && restB <= 3;
}

/// The forms a word may be looked up in: itself, an Arabic word without its
/// article or the letter written onto it, an Indonesian verb without its
/// prefix.
List<String> _lookups(String term) => [
  term,
  ?withoutArticle(term),
  if (term.length >= 5 && RegExp('^[وفبكل]').hasMatch(term)) term.substring(1),
  if (RegExp(r'^(?:ber|di|me[nmr]?)(\w{4,})$').firstMatch(term) case final m?)
    m[1]!,
];

String _quoted(String t) => '"${t.replaceAll('"', '""')}"';

/// With [measure] the term is a word of a measure, whose records are known
/// without their text: only a longer form of it counts, or a beginning that
/// is no short unit ("min", "minutes" are no forms of "minum").
Set<String> _relatedInIndex(
  sql.Database db,
  String term, {
  bool measure = false,
}) {
  final out = <String>{};
  for (final form in _lookups(term)) {
    final runes = form.runes.toList();
    final head = String.fromCharCodes(
      runes.take(isHangul(runes.first) ? 2 : 3),
    );
    for (final row in db.select(
      'SELECT term FROM search_vocab WHERE term >= ? AND term < ?',
      [head, '$head\u{10FFFF}'],
    )) {
      final word = row['term'] as String;
      if (measure &&
          (word.length < 4 && form.length > word.length ||
              !word.startsWith(form) && !form.startsWith(word))) {
        continue;
      }
      if (relatedWords(form, word)) out.add(word);
      if (out.length >= _maxRelated) return out;
    }
  }
  return out;
}

/// The documents that are called [word]: as [nearDocuments] finds them, but a
/// single Han character only where it stands for itself (目 is no 目薬).
Set<int> documentsOf(
  sql.Database db,
  String word,
  Map<int, int> allowed, {
  required Map<String, Set<int>> measured,
  required Iterable<String> Function(String term) forms,
}) => word.runes.length == 1 && isUnspaced(word.runes.first)
    ? {...holding(db, word), ...?measured[word]}
    : nearDocuments(
        db,
        [word],
        allowed,
        measured: measured,
        forms: forms,
      ).toSet();

/// The documents that hold [word] in this very form.
Set<int> holding(sql.Database db, String word) => _holding(db, _quoted(word));

Set<int> _holding(sql.Database db, String match) => {
  for (final row in db.select(
    'SELECT rowid AS id FROM search_fts WHERE search_fts MATCH ?',
    [match],
  ))
    row['id'] as int,
};

/// Per document the share of [term] it holds, 0 to 1.
Map<int, double> _shares(sql.Database db, String term, {bool measure = false}) {
  Set<int> holdingAny(Set<String> words) =>
      words.isEmpty ? {} : _holding(db, words.map(_quoted).join(' OR '));
  if (isUnspaced(term.runes.first)) {
    final pieces = unspacedPieces(
      String.fromCharCodes(term.runes.take(_maxTakenApart)),
    );
    if (term.runes.length == 1) {
      return {
        for (final id in _holding(db, '${_quoted(pieces.single)}*')) id: 1,
      };
    }
    final covered = <int, Set<int>>{};
    for (final (i, piece) in pieces.indexed) {
      for (final id in _holding(db, _quoted(piece))) {
        (covered[id] ??= {}).addAll([i, i + 1]);
      }
    }
    return {
      for (final MapEntry(:key, :value) in covered.entries)
        key: value.length / (pieces.length + 1),
    };
  }
  final whole = holdingAny(_relatedInIndex(db, term, measure: measure));
  if (whole.isNotEmpty) return {for (final id in whole) id: 1};
  // Two words typed as one ("jobinterview", "수학시험").
  final runes = term.runes.toList();
  final least = isHangul(runes.first) ? 2 : 3;
  if (runes.length <= _maxTakenApart && !RegExp(r'\d').hasMatch(term)) {
    for (var cut = least; cut <= runes.length - least; cut++) {
      final first = holdingAny(
        _relatedInIndex(db, String.fromCharCodes(runes.take(cut))),
      );
      final both = first.intersection(
        holdingAny(_relatedInIndex(db, String.fromCharCodes(runes.skip(cut)))),
      );
      if (both.isNotEmpty) return {for (final id in both) id: 1};
    }
  }
  return {};
}

/// Row ids of the documents that answer a question for [terms], the ones
/// that hold the rarer words first; of equal ones the latest day first.
/// Only documents of [allowed] (row id to day). [measured] are the documents
/// a term names by what was measured in them, whatever words they hold;
/// [forms] gives other words that count for a term when they stand alone.
List<int> nearDocuments(
  sql.Database db,
  List<String> terms,
  Map<int, int> allowed, {
  Map<String, Set<int>> measured = const {},
  Iterable<String> Function(String term)? forms,
}) {
  if (terms.isEmpty || allowed.isEmpty) return const [];
  final share = <int, double>{};
  final weight = <int, double>{};
  for (final term in terms) {
    final found = {
      ..._shares(db, term, measure: measured.containsKey(term)),
      for (final form in forms?.call(term) ?? const <String>[])
        for (final id in _holding(db, _quoted(form))) id: 1.0,
      for (final id in measured[term] ?? const <int>{}) id: 1.0,
    }..removeWhere((id, _) => !allowed.containsKey(id));
    if (found.isEmpty) continue;
    final rare = math.log(1 + allowed.length / found.length);
    for (final MapEntry(:key, :value) in found.entries) {
      share[key] = (share[key] ?? 0) + value;
      weight[key] = (weight[key] ?? 0) + value * rare;
    }
  }
  final out = [
    for (final MapEntry(:key, :value) in share.entries)
      if (value > terms.length / 2) key,
  ];
  return out..sort((a, b) {
    final byWeight = weight[b]!.compareTo(weight[a]!);
    if (byWeight != 0) return byWeight;
    final byDay = allowed[b]!.compareTo(allowed[a]!);
    return byDay != 0 ? byDay : b.compareTo(a);
  });
}
