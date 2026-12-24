import 'package:lifeos/core/search/search_fold.dart';

/// Dates said in words inside a search, in Turkish and English: the words
/// become a day range, the rest stays the text that is searched.
///
/// A word that is also an ordinary word ("ocak" is a stove, "pazar" a
/// market, "may" a verb) is a date only when something marks it as one: a
/// day number or a year next to it, a locative ending ("martta", "salıda"),
/// or "bu", "geçen", "this", "last", "in", "on" before it. Everything is
/// matched on folded text, so `Geçen Ay`, `GECEN AY` and `geçen ay` agree.
class SearchWords {
  const SearchWords({required this.text, this.fromDay, this.toDay});

  /// What is left to search after the date words were taken out.
  final String text;

  /// Inclusive bounds, `YYYYMMDD`; null when no date was said.
  final int? fromDay;
  final int? toDay;

  /// Two dates were said that share no day: nothing can match.
  bool get impossible => fromDay != null && toDay != null && fromDay! > toDay!;
}

class _Range {
  const _Range(this.from, this.to);
  final DateTime from;
  final DateTime to;
}

const List<String> _monthsTr = [
  'ocak',
  'subat',
  'mart',
  'nisan',
  'mayis',
  'haziran',
  'temmuz',
  'agustos',
  'eylul',
  'ekim',
  'kasim',
  'aralik',
];

const List<String> _monthsEn = [
  'january',
  'february',
  'march',
  'april',
  'may',
  'june',
  'july',
  'august',
  'september',
  'october',
  'november',
  'december',
];

const List<String> _daysTr = [
  'pazartesi',
  'sali',
  'carsamba',
  'persembe',
  'cuma',
  'cumartesi',
  'pazar',
];

const List<String> _daysEn = [
  'monday',
  'tuesday',
  'wednesday',
  'thursday',
  'friday',
  'saturday',
  'sunday',
];

/// Locative and other endings after a month or a weekday ("martta",
/// "salıya", "ocak'ta"); with one of them the word is a date.
const String _ending =
    "'?(?:da|de|ta|te|ya|ye|nda|nde|ki|daki|deki|taki|teki|dan|den|tan|ten)";

final String _month = [..._monthsTr, ..._monthsEn].join('|');
final String _weekday = [..._daysTr, ..._daysEn].join('|');
const String _this = r'bu|this';
const String _last = r'gecen|gectigimiz|onceki|last|previous';

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

int _key(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

int _monthIndex(String word) {
  final tr = _monthsTr.indexOf(word);
  return tr >= 0 ? tr + 1 : _monthsEn.indexOf(word) + 1;
}

int _weekdayIndex(String word) {
  final tr = _daysTr.indexOf(word);
  return tr >= 0 ? tr + 1 : _daysEn.indexOf(word) + 1;
}

_Range _monthRange(int year, int month) =>
    _Range(DateTime(year, month), DateTime(year, month + 1, 0));

/// A month without a year is the last one that has begun: in February,
/// "martta" is March of last year.
int _yearOfMonth(int month, DateTime today) =>
    month <= today.month ? today.year : today.year - 1;

/// "geçen mart" is the last March that is over: in March itself, last
/// year's; in any other month, the last one that has begun.
int _yearOfPastMonth(int month, DateTime today) =>
    month < today.month ? today.year : today.year - 1;

/// [n] days before [d], by the calendar (a day with a clock change is still
/// one day).
DateTime _minus(DateTime d, int n) => DateTime(d.year, d.month, d.day - n);

DateTime? _date(int y, int m, int d) {
  if (m < 1 || m > 12 || d < 1) return null;
  final value = DateTime(y, m, d);
  return value.month == m ? value : null;
}

/// "ocakta" is also "on the stove", "pazarda" "at the market", "nisanda"
/// (folded) also "at the engagement": with an
/// ending alone they are dates only when written as a name ("Ocak'ta");
/// "pazar günü" stays a date.
const Set<String> _alsoNouns = {'ocak', 'pazar', 'nisan'};

bool _needsApostrophe(String? word, String matched) =>
    word != null &&
    _alsoNouns.contains(word) &&
    !matched.contains("'") &&
    !RegExp(r'\sgunu?$').hasMatch(matched);

DateTime _monday(DateTime d) => _minus(d, d.weekday - 1);

/// One rule: a pattern on folded text and the range it gives.
class _Rule {
  _Rule(String pattern, this.range)
    : pattern = RegExp(
        // An ending written after an apostrophe belongs to the date
        // ("12 Mart 2026'da", "yesterday's").
        "(?<![\\p{L}\\p{N}])(?:$pattern)(?:'\\p{L}+)?(?![\\p{L}\\p{N}])",
        unicode: true,
      );
  final RegExp pattern;
  final _Range? Function(RegExpMatch m, DateTime today) range;
}

final List<_Rule> _rules = [
  // 2026-03-12
  _Rule(r'(\d{4})-(\d{1,2})-(\d{1,2})', (m, _) {
    final d = _date(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
    return d == null ? null : _Range(d, d);
  }),
  // 12.03.2026, 12/03/2026 (day first, as written in Turkey and Europe)
  _Rule(r'(\d{1,2})[./](\d{1,2})[./](\d{4})', (m, _) {
    final d = _date(int.parse(m[3]!), int.parse(m[2]!), int.parse(m[1]!));
    return d == null ? null : _Range(d, d);
  }),
  // 12 mart 2026, 12 mart, march 12 2026, march 12
  _Rule('(\\d{1,2})\\s+($_month)(?:$_ending)?(?:\\s+(\\d{4}))?', (m, today) {
    final month = _monthIndex(m[2]!);
    final year = m[3] != null ? int.parse(m[3]!) : _yearOfMonth(month, today);
    final d = _date(year, month, int.parse(m[1]!));
    return d == null ? null : _Range(d, d);
  }),
  _Rule('($_month)\\s+(\\d{1,2})(?:\\s+(\\d{4}))?', (m, today) {
    final month = _monthIndex(m[1]!);
    final year = m[3] != null ? int.parse(m[3]!) : _yearOfMonth(month, today);
    final d = _date(year, month, int.parse(m[2]!));
    return d == null ? null : _Range(d, d);
  }),
  // mart 2026, march 2026
  _Rule('($_month)(?:$_ending)?\\s+(\\d{4})', (m, _) {
    return _monthRange(int.parse(m[2]!), _monthIndex(m[1]!));
  }),
  // geçen mart, last march, geçen martta: the last one that is over
  _Rule('(?:$_last)\\s+($_month)(?:$_ending)?', (m, today) {
    final month = _monthIndex(m[1]!);
    return _monthRange(_yearOfPastMonth(month, today), month);
  }),
  // bu mart, this march, in march, martta
  _Rule('(?:$_this|in)\\s+($_month)(?:$_ending)?|($_month)$_ending', (
    m,
    today,
  ) {
    if (_needsApostrophe(m[2], m[0]!)) return null;
    final month = _monthIndex(m[1] ?? m[2]!);
    return _monthRange(_yearOfMonth(month, today), month);
  }),
  // son 3 gün, last 3 days, son 2 hafta, last 2 months
  _Rule(
    r'(?:son|last|past)\s+(\d{1,3})\s+(gun|gunde|day|days|hafta|haftada|week|weeks|ay|ayda|month|months)',
    (m, today) {
      final n = int.parse(m[1]!);
      if (n < 1) return null;
      final unit = m[2]!;
      final DateTime from;
      if (unit.startsWith('gun') || unit.startsWith('day')) {
        from = _minus(today, n - 1);
      } else if (unit.startsWith('hafta') || unit.startsWith('week')) {
        from = _minus(today, 7 * n - 1);
      } else {
        // The same day n months back, cut to that month's last day, and
        // the day after it: on 31 December "son 1 ay" starts on 1 December.
        final last = DateTime(today.year, today.month - n + 1, 0).day;
        final day = today.day < last ? today.day : last;
        from = DateTime(today.year, today.month - n, day + 1);
      }
      return _Range(from, today);
    },
  ),
  _Rule(r'evvelsi\s+gun|evvelki\s+gun|dunden\s+once|day\s+before\s+yesterday', (
    _,
    today,
  ) {
    final d = _minus(today, 2);
    return _Range(d, d);
  }),
  _Rule(r'bugun(?:ku|den)?|today', (_, today) => _Range(today, today)),
  _Rule(r'dun(?:ku|kun|den)?|yesterday', (_, today) {
    final d = _minus(today, 1);
    return _Range(d, d);
  }),
  _Rule('(?:$_this)\\s+(?:hafta|week)(?:$_ending)?', (_, today) {
    return _Range(_monday(today), today);
  }),
  _Rule('(?:$_last)\\s+(?:hafta|week)(?:$_ending)?', (_, today) {
    final monday = _minus(_monday(today), 7);
    return _Range(monday, _minus(monday, -6));
  }),
  _Rule('(?:$_this)\\s+(?:ay|month)(?:$_ending)?', (_, today) {
    return _Range(DateTime(today.year, today.month), today);
  }),
  _Rule('(?:$_last)\\s+(?:ay|month)(?:$_ending)?', (_, today) {
    return _monthRange(today.year, today.month - 1);
  }),
  _Rule('(?:$_this)\\s+(?:yil|sene|year)(?:$_ending)?', (_, today) {
    return _Range(DateTime(today.year), today);
  }),
  _Rule('(?:$_last)\\s+(?:yil|sene|year)(?:$_ending)?', (_, today) {
    return _Range(DateTime(today.year - 1), DateTime(today.year - 1, 12, 31));
  }),
  // geçen salı, last tuesday: the one before today's week day of that name
  // (a week back when today is that day)
  _Rule('(?:$_last)\\s+($_weekday)(?:$_ending|\\s+gunu?)?', (m, today) {
    final want = _weekdayIndex(m[1]!);
    var back = (today.weekday - want) % 7;
    if (back == 0) back = 7;
    final d = _minus(today, back);
    return _Range(d, d);
  }),
  // bu salı, this tuesday, on tuesday, salıda, salı günü: the last such day
  // up to today
  _Rule('(?:$_this|on)\\s+($_weekday)(?:$_ending|\\s+gunu?)?|'
      '($_weekday)(?:$_ending|\\s+gunu?)', (m, today) {
    if (_needsApostrophe(m[2], m[0]!)) return null;
    final want = _weekdayIndex(m[1] ?? m[2]!);
    final d = _minus(today, (today.weekday - want) % 7);
    return _Range(d, d);
  }),
];

/// Takes the date words out of [raw]. [now] is the device's local time.
///
/// Several dates are intersected; dates that share no day give
/// [SearchWords.impossible]. A date that does not exist ("31 şubat") and an
/// ambiguous word without its mark are left as text.
SearchWords readSearchWords(String raw, {required DateTime now}) {
  final today = _day(now);
  // The search works on folded text anyway, so the rest is kept folded.
  // A phone writes a curly apostrophe; each of these is one code unit, so
  // places stay the same.
  var text = searchFold(
    raw,
  ).replaceAll(RegExp('[\u2019\u2018\u02bc\u00b4`]'), "'");
  // Places a rule found not to be a date ("31 şubat 2026", "ocakta"): no
  // later rule may take a part of them. Taken dates become spaces of the
  // same length, so places stay where they are.
  final held = List<bool>.filled(text.length, false);
  DateTime? from;
  DateTime? to;
  for (final rule in _rules) {
    final taken = <RegExpMatch>[];
    for (final m in rule.pattern.allMatches(text)) {
      if (held.sublist(m.start, m.end).any((h) => h)) continue;
      final range = rule.range(m, today);
      if (range == null) {
        // Not a real date: left to the text search, whole.
        held.fillRange(m.start, m.end, true);
        continue;
      }
      from = from == null || range.from.isAfter(from) ? range.from : from;
      to = to == null || range.to.isBefore(to) ? range.to : to;
      taken.add(m);
    }
    for (final m in taken) {
      text = text.replaceRange(m.start, m.end, ' ' * (m.end - m.start));
    }
  }
  return SearchWords(
    text: text.replaceAll(RegExp(r'\s+'), ' ').trim(),
    fromDay: from == null ? null : _key(from),
    toDay: to == null ? null : _key(to),
  );
}
