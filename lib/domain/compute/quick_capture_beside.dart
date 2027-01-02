/// Sums that are only a part of what the text says.
part of 'quick_capture_sizes.dart';

final _anySize =
    '(?:(?:$_itThousand|$_read|$_larger|bin|milyon|milyar|thousand|million|'
    'billion|hundred)$_end|$_cjkAny|$_largerCjk)';
// Marks that end a sentence and stand in "2 tys. 500 zł" as well.
const _mark = r'[\s.,;:。，、；．]*';
final _sizeThenMark = _re('($_anySize)($_mark)((?:$_joint\\s+)?)\$');
// Only with a mark: two numbers with a space between them are judged where the
// numbers are read. A line end parts two entries of a list.
const _apart = r'[^\S\n]*[.,;。，、；][^\S\n]*';
final _thousandsApart = RegExp('(?<![\\d.,])(?:\\d{1,3}|\\d+000)$_apart\$');
// "1. 200 lira market", "2. 300 lira benzin": the lines are numbered.
final _listed = RegExp(r'(?:^|[\n\r])\s*\d{1,2}[.)]\s*$');
final _numbered = RegExp(r'(?:^|[\n\r])\s*\d{1,2}[.)]\s');
final _hundreds = RegExp(r'^\d{3}(?!\d)');
// Only a measure behind the digits says that they are no money ("€20. 500 g of
// meat"). Any other word leaves it open, so a measure missing here costs a
// question, never a wrong sum.
const _measure =
    '(?:%|(?:k?g|gr|gramm?\\p{L}*|kilo\\p{L}*|m?l|cl|'
    'k?m|cm|mm|k?cal|kalori\\p{L}*|calor\\p{L}*|lit[er]\\p{L}*|met[er]\\p{L}*|'
    'min\\p{L}*|dakika|dk|menit|steps?|schritte?n?|adım|pas|pasos?|passos?|passi|'
    'krok\\p{L}*|langkah|pages?|seiten?|sayfa|p[aá]ginas?|pagine|stron\\p{L}*|'
    'halaman)(?!\\p{L})|克|公斤|毫升|分钟|分鐘|步|页|頁|グラム|キロ|ミリ|歩|ページ|'
    '그램|킬로|걸음|보(?!\\p{L})|분(?!\\p{L})|쪽|ग्राम|किलो|कदम|मिनट|غرام|جرام|كيلو|'
    'خطوة|دقيقة|صفحة)';
final _measured = _re('^\\s*$_measure');
final _hundredsNext = _re('^$_apart\\d{3}(?!\\d)(?!\\s*$_measure)');
final _sizedNumber = _re(
  '(\\d+(?:[.,]\\d+)?)\\s*(\\d/\\d|[½¼¾])?\\s*($_anySize|grand(?!\\p{L}))',
);
final _numberNext = _re(
  '^(?:[\\s.。]*(?:$_joint\\s+)?\\d|[,;:，、；]\\s*(?:$_joint\\s+)?\\d[\\d.,]*\\s*'
  '(?:$_anySize|[€\$£₺₹₩¥]|(?:eur|euros?|zł|pln|usd|rupiah|lira)(?!\\p{L})))',
);

/// The values that are never a sure sum in [whole], the whole text of a person:
/// each is a number there that has a neighbour the reading did not use.
///
/// The rule looks at the places and not at the words: what stands beside a
/// number has to be known, or the sum is asked.
///  * between a number and the currency behind it: nothing but a known place
///    ("20 Turkish lira") or a word that ends a number ("20 today in euros");
///    any other may be a size ("25 milles euros", "25 (mil) euros");
///  * behind a number with its currency in front: no letter glued to it, and no
///    size in the next three words ("Rp 5 ratus ribu", "Rp 2 koma 5 juta");
///  * in front of the sum: no number with a size, whatever joins them
///    ("2 mil con 500 euros", "2 tys. 500 zł" cut at the point);
///  * behind the sum: no second number and no small unit ("25 € 50 Cent").
/// This holds however a text is cut into parts, because the whole text is
/// looked at: one place is enough, and then no sum of this value is sure.
///
/// Worked out once for a text, in one walk over it: [has] is asked for every
/// sum, many times.
class CaptureLeftOver {
  CaptureLeftOver(this.whole);

  final String whole;

  late final Set<int> _parts = _partsOf();
  late final List<({double big, Set<int> others})> _cents = _centsOf();

  bool has(double value) =>
      _parts.contains(_key(value)) ||
      _cents.any(
        (c) =>
            !(value > c.big && value < c.big + 1) &&
            !c.others.contains(_key(value)),
      );

  Set<int> _partsOf() {
    captureSizeWork += whole.length;
    final read = readSizeWords(whole).text;
    return {
      ..._broken(whole, sized: true),
      if (read != whole) ..._broken(read, sized: false),
      ..._addedOverDash(whole),
    };
  }

  /// "25 € 50 Cent": right is only what holds both, or another sum.
  List<({double big, Set<int> others})> _centsOf() {
    final found = _withCents.allMatches(whole).toList();
    if (found.isEmpty) return const [];
    captureSizeWork += whole.length;
    final read = readSpelledNumbers(whole).text.replaceAll(_thousandsMark, '');
    final spans = captureMoneySpans(whole);
    final out = <({double big, Set<int> others})>[];
    for (final m in found) {
      // "3 elma 50 kuruş" are three apples: the first number has to be money.
      final from = m.start < 4 ? 0 : m.start - 4;
      final head = whole.substring(from, m.start + m[1]!.length + m[2]!.length);
      if (captureMoneySpans(head).isEmpty) continue;
      final big = double.parse(m[1]!.replaceAll(_marks, ''));
      // Joined by the reader ("25 lira 50 kuruş" is 25.50): nothing is left.
      final joined = RegExp('(?<!\\d)${big.toInt()}[.,]\\d');
      if (joined.hasMatch(read) && !joined.hasMatch(whole)) continue;
      // Another sum of the text may have a value of its own, unless that is
      // just what the pieces of this one give when they are read alone.
      final small = m[3] == null ? null : double.parse(m[3]!);
      out.add((
        big: big,
        others: small == null
            ? const {}
            : {
                for (final s in spans)
                  if (s.end <= m.start || s.start >= m.end)
                    for (final d in _numberIn.allMatches(
                      whole.substring(s.start, s.end),
                    ))
                      ..._keysOf(d[0]!),
              }.difference({_key(big), _key(small), _key(small / 10)}),
      ));
    }
    return out;
  }
}

int _key(double value) => (value * 100).round();

// "1.250" is 1250 or 1.25: either of them counts.
Set<int> _keysOf(String digits) => {
  for (final v in [
    double.tryParse(digits.replaceAll(_marks, '')),
    double.tryParse(digits.replaceAll(',', '')),
    double.tryParse(digits.replaceAll('.', '').replaceAll(',', '.')),
    double.tryParse(digits.replaceAll(',', '.')),
  ])
    if (v != null && v < 1e13) _key(v),
};

final _marks = RegExp('[.,]');
final _thousandsMark = RegExp(r'(?<=\d)[.,](?=\d{3})');
final _numberIn = RegExp(r'\d+(?:[.,]\d+)*');

/// So much of a text stands beside a number: no more is looked at, so that a
/// long text costs what its length says.
const _near = 60;
String _nearBefore(String text, int at) =>
    text.substring(at < _near ? 0 : at - _near, at);
String _nearAfter(String text, int at) =>
    text.substring(at, at + _near > text.length ? text.length : at + _near);

Iterable<int> _broken(String text, {required bool sized}) sync* {
  final spans = captureMoneySpans(text)
    ..sort((a, b) => a.start.compareTo(b.start));
  final list = _numbered.allMatches(text).length > 1;
  for (final s in [...spans, ..._marked(text, spans)]) {
    final sum = text.substring(s.start, s.end);
    final digits = _numberIn.firstMatch(sum)?[0];
    if (digits == null) continue;
    final before = _nearBefore(text, s.start);
    // "€2½ mil", "$2 1/2 million": the fraction is a part of the number.
    final near = _nearAfter(text, s.end);
    final fraction = _fraction.firstMatch(near)?[0];
    final after = near.substring(fraction?.length ?? 0);
    if (!(list && _listed.hasMatch(before)) && _hasSizeBefore(before, sum) ||
        RegExp(r'\d$').hasMatch(sum) &&
            (_sizeBehind(sum, after) ||
                _hundredsNext.hasMatch(after) ||
                _openBehind.hasMatch(after) ||
                _sizeSoon(after))) {
      yield* _numberKeys('$digits${fraction ?? ''}');
    }
  }
  yield* _wordsBetween(text, spans);
  if (!sized) return;
  for (final n in _wholeNumber.allMatches(text)) {
    final after = _nearAfter(text, n.end);
    // "25 trilhões (50) euros": with a size behind it a number is not the sum.
    if (_sizeNear.hasMatch(after) && _sizeSoon(after)) {
      yield* _numberKeys(n[0]!);
    }
    // "2+milyon lira", "2 (bin) lira": the word alone is no sum either.
    if (_wordApart.hasMatch(after)) {
      yield* const <double>[100, 1e3, 1e5, 1e6, 1e9].map(_key);
    }
  }
  // "3 yüz bin lira": the words alone are 100,000.
  for (final m in _hundredWord.allMatches(text)) {
    final rest = _restBehind.firstMatch(_nearAfter(text, m.end))?[1];
    for (final word in const <double>[100, 1e5, 1e8]) {
      yield _key(word);
      // "2yüz lira" is read as 2 and 100 written together.
      yield* _keysOf('${m[1] ?? ''}${word.toInt()}');
      if (rest != null) yield _key(word + double.parse(rest));
    }
  }
  // "Rp 2 jt. 500 rb" cut behind "jt.".
  for (final m in _sizedNumber.allMatches(text)) {
    // "2 1/2 milyon lira": half a million is a part of it.
    if (m[2] case final part?) {
      for (final n in _numberKeys('0 $part')) {
        yield (n * _anySizeOf(m[3]!)).round();
      }
    }
    final after = _nearAfter(text, m.end);
    final join = _joinedNumber.firstMatch(after)?[1];
    if (_numberNext.hasMatch(after) ||
        join != null && join.isNotEmpty && _unread(join)) {
      for (final n in _numberKeys('${m[1]}${m[2] ?? ''}')) {
        yield (n * _anySizeOf(m[3]!)).round();
      }
    }
  }
}

bool _hasSizeBefore(String before, String sum) {
  if (_thousandsApart.hasMatch(before) &&
      _hundreds.hasMatch(sum) &&
      !_dayBefore.hasMatch(before)) {
    return true;
  }
  final size = _sizeThenMark.firstMatch(before);
  if (size != null) {
    final front = before.substring(0, size.start);
    if (RegExp(r'\d\s*$').hasMatch(front) ||
        _sizeAhead('$front${size[1]} ${size[3]}', sum)) {
      return true;
    }
  }
  final joined = _sizedBefore.firstMatch(before);
  if (joined == null) return false;
  // "Rp 2 jt. kopi Rp 20000": each has its own currency, a point and a thing.
  if (_ownSum.hasMatch(before) && !RegExp(r'^\d').hasMatch(sum)) return false;
  return joined[1] == null || _unread(joined[1]!);
}

/// What stands between a number with a size and a sum joins them, unless it
/// says that something else begins: a thing that is counted ("5 bin adım"), a
/// currency, a payment, a purpose, a word behind a comma.
bool _unread(String between) {
  // The point of a short size hides no thing: "8 tys. kroków, 20 zł".
  final thing = between.replaceFirst(
    RegExp(r'^\s*\.(?=\s*\p{L})', unicode: true),
    '',
  );
  return _wordsIn.allMatches(between).length <= 3 &&
      !_measured.hasMatch(thing) &&
      !_otherThing.hasMatch(thing) &&
      !_sentence.hasMatch(between) &&
      !captureNamesMoney('1 $between');
}

/// A [part] of a list without the numbers of its lines: alone it does not show
/// that "1. 200 lira" stands in a list.
String captureListItem(String part, String whole) =>
    _numbered.allMatches(whole).length > 1
    ? part.replaceAll(_numbered, '\n')
    : part;

/// "25 mil - 500 euros": a range, a minus or a second number, never one sum.
/// What a reader gets only when it takes the dash for a space is no sum.
Iterable<int> _addedOverDash(String whole) sync* {
  if (!_dashBeside.hasMatch(whole)) return;
  captureSizeWork += whole.length;
  Set<int> sums(String dash) => {
    for (final n in _numberIn.allMatches(
      readSpelledNumbers(whole.replaceAll(_dashBeside, dash)).text,
    ))
      ..._keysOf(n[0]!),
  };
  yield* sums(' ').difference(sums(' | '));
}

/// A number and a currency behind it with something between them that no reader
/// used, whatever it is: a word, known or not, in brackets, quotes, with a dash.
Iterable<int> _wordsBetween(
  String text,
  List<({int start, int end})> spans,
) sync* {
  final money = captureCurrencyPlaces(text)
    ..sort((a, b) => a.start.compareTo(b.start));
  if (money.isEmpty) return;
  var next = 0;
  for (final n in _wholeNumber.allMatches(text)) {
    while (next < money.length && money[next].start < n.end) {
      next++;
    }
    if (next == money.length) return;
    final to = money[next];
    if (to.start - n.end > _near) continue;
    final between = text.substring(n.end, to.start);
    if (!_gap.hasMatch(between) ||
        _place.hasMatch(between) ||
        _numberEnds.hasMatch(between)) {
      continue;
    }
    // "€20 lunch, no euros left": with a currency in front it is a sum, so
    // only what stands close by is looked at.
    if (spans.any((s) => s.start < n.start && s.end > n.start) &&
        (_wordsIn.allMatches(between).length > 3 ||
            between.contains(_clauseMark))) {
      continue;
    }
    // "2 Kaffee € 5": the sign belongs to the number behind it.
    if (_digitNext.hasMatch(_nearAfter(text, to.end)) && !_sizeSoon(between)) {
      continue;
    }
    yield* _numberKeys(n[0]!);
    // "25 Tsd. an Euro": the article is no number.
    if (_article.hasMatch(between)) yield _key(1);
  }
}

/// The numbers that only marks part from their currency: "(50) zł", "50 + €".
List<({int start, int end})> _marked(
  String text,
  List<({int start, int end})> spans,
) {
  final money = captureCurrencyPlaces(text);
  final numbers = _numberIn.allMatches(text).toList();
  return [
    for (final c in money)
      if (_markedNumber.firstMatch(_nearBefore(text, c.start)) case final m?)
        for (final n in numbers)
          if (n.end == c.start - m[1]!.length &&
              !spans.any((s) => s.start <= n.start && s.end >= n.end))
            (start: n.start, end: n.end),
  ];
}

final _markedNumber = _re(r'\d([^\p{L}\p{M}\d\n\r]+)$');
final _article = _re(r'(?<!\p{L})(?:an?|one|bir)(?!\p{L})');
final _fractionEnd = RegExp(r'(?:1/2|1/4|3/4|[½¼¾])$');
final _fraction = RegExp(r'^(?:\s?\d/\d|\s?[½¼¾])');

/// The number, its pieces and the number with its fraction.
Iterable<int> _numberKeys(String number) sync* {
  for (final part in _numberIn.allMatches(number)) {
    yield* _keysOf(part[0]!);
  }
  yield* _keysOf(number.replaceAll(RegExp(r'\s'), ''));
  final first = double.tryParse(
    _numberIn.firstMatch(number)![0]!.replaceAll(',', '.'),
  );
  final part = switch (_fractionEnd.firstMatch(number)?[0]) {
    '½' || '1/2' => .5,
    '¼' || '1/4' => .25,
    '¾' || '3/4' => .75,
    _ => null,
  };
  if (first != null && part != null) yield _key(first + part);
}

// With its fraction or its thousands apart: "2 1/2", "1 500".
final _wholeNumber = RegExp(
  r'\d+(?:[.,]\d+)*(?:[ \u00a0]\d{3}(?![\d.,]))*(?:\s?\d/\d|\s?[½¼¾])?',
);
final _gap = _re(r'^[^\d\n\r]*[\p{L}][^\d\n\r]*$');
final _wordsIn = _re(r'[\p{L}\p{M}]+');
final _clauseMark = RegExp('[$captureClauseMarks]|[.。](?=\\s)');
// Behind these words the number is whole: a purpose, a day, a payment, the
// currency in words ("20 in euros", "20 bezahlt in Euro"). They are the only
// words that are let through.
const _dayWord =
    'today|yesterday|tonight|now|cash|heute|gestern|bar|hoy|ayer|oggi|ieri|'
    "hoje|ontem|hier|aujourd['’]hui|dzi[sś]|dzisiaj|wczoraj|kemarin|hari|"
    'bugün|bugun|dün|dun';
const _payment =
    r'(?:spen[dt]|paid|pay|bought|buy|cost|got|received|sent|gast|pag[uoaóué]|'
    r'compr|speso|acheté|payé|dépens|bezahl|gezahlt|ausgegeben|kauf|gekauft|'
    r'wyda[lł]|zap[lł]ac|kupi|bayar|beli|[öo]de|harca|verdi|ald[ıi]|tuttu)\p{L}*';
final _numberEnds = _re(
  '^\\s*(?:$_apartWord|$_dayWord|in|en|em|w|auf|dalam|as|by|im|am|con|com|'
  'dla|buat|$_payment)(?![\\p{L}\\p{M}])',
);
final _dashBeside = RegExp(r'(?<=[\s\d])\s*[-–—−]\s*(?=\d)|\s[-–—−]\s');
final _restBehind = _re(r'^\D{0,20}?(\d{1,3})(?![\d.,])');
final _hundredWord = _re(
  r'(\d[\d.,]*)?[½¼¾]?\s*(?<=[\d½¼¾]\s*)(?:y[uü]z|hundred)(?=\s*(?:$|[^\p{L}\s]|'
  r'(?:bin|milyon|thousand|million|and|on|yirmi|otuz|k[ıi]rk|elli|altm[ıi][sş]|'
  r'yetmi[sş]|seksen|doksan|bir|iki|üç|dört|beş|altı|yedi|sekiz|dokuz|tl|lira|'
  r'euro|dolar|dollars?|euros?|bucks|pounds?)(?!\p{L})))(?!\p{L})',
);
final _digitNext = RegExp(r'^\s*\d');
final _place = _re(
  r'^\s+(?:us|american|canadian|australian|turkish|t[uü]rk|swiss|mexican|'
  r'british|english|egyptian|danish|swedish|norwegian|czech|indian|'
  r'hong kong|singapore|new zealand|brazilian|brasil\p{L}+|'
  r'schweizer|türkische|amerikan\p{L}*|kanada|amerikanische)\s+$',
);

// Sizes as people write them, with endings and slips: only to ask, never to
// read. "Milano" and "milk" are none.
const _sizeLike =
    r'(?:(?:mil|mill|mila|bin|y[uü]z(?:\s*bin)?|grand|miles|cents|setki|setek|milles?|mln|mio|mlrd|tds|tsd|tys|tyś|rb|jt|lacs?|crs?|hazaa?r|r[eu]?bu|'
    r'(?:m|b|tr|quadr)il(?:l?i?[oó]n\p{L}{0,5}|liun|iun|h[aãoõ]\p{L}{1,3}|'
    r'l?i?ard\p{L}{0,3}|yon\p{L}{0,4}|yar\p{L}{0,4})|miliar(?:an)?|'
    r'milliers?|migliai[ao]|tysi\p{L}{1,4}|tausend\p{L}{0,2}|hundert\p{L}{0,2}|'
    r'thousands?|hundreds?|cento|centinaia|cem|cien(?:tos?)?|centaines?|'
    r'(?:ratus|ribu|juta|puluh|triliun)\p{L}{0,3}|lakhs?|crores?)'
    r'(?![\p{L}\p{M}\d]|-(?!an?(?!\p{L}))\p{L})|'
    r'(?:सौ|हज़ार|हज़ार|हजार|लाख|करोड़|करोड़|अरब|مئة|مائة|مئات|ألف|الف|ألفين|آلاف|'
    r'الاف|مليون|ملايين|مليار|مليارات|ترليون|تريليون)(?![\p{L}\p{M}]))';
const _cjkDigits = '十百千万萬億亿兆零〇십백천만억조';
// "¥20の", "₩5000을" carry a small word, "₺20lik" an ending; everything else
// glued to the number may change it. "$20 M" stands apart and does the same.
final _openBehind = _re(
  '^(?:[$_cjkDigits]|'
  r'(?![\p{Script=Han}\p{Script=Hangul}\p{Script=Hiragana}\p{Script=Katakana}])'
  r"(?!(?:l[iıuü]k\p{L}*|[yn]?[aeıiuü]|[dt][ae]n?|s[iı])(?!\p{L}))"
  r"(?!(?:pp|pm|pn|ea|an|rs|usd|eur|gbp|rupiah|euros?|dollars?|lira|tl)(?!\p{L}))"
  r"(?!(?:का|की|के|को|में|से|पर)(?![\p{L}\p{M}]))\p{L}|"
  r"\s(?-i:[MBTLb])(?=\s*(?:$|[^\p{L}\p{N}\s'’&-]|"
  "(?:$_apartWord|$_dayWord)(?!\\p{L}))))",
);
// A mark between them is no excuse: "$2-million", "Rp 2 (juta)", "$2 1/2 million".
// A comma or a point begins something else.
const _noClause = '[^\\p{L}\\p{M}\\d$captureClauseMarks.。\\n\\r]';
final _soon = _re(
  '^$_noClause*(?:(?!(?:$_apartWord)(?!\\p{L}))[\\p{L}\\p{M}\\d/½¼¾]+$_noClause+){0,2}?'
  '(?<![\\p{L}\\p{M}])($_sizeLike)',
);
// Behind these words begins something else: "$5 for two hundred stickers".
const _apartWord =
    'for|on|at|from|with|to|für|fur|von|bei|pour|avec|para|por|'
    'per|untuk|dari|na|za|do|için|icin|ile';
// "€2 (万)", "€25 - 千", "€25 万 加 500"; "₩3000 만두" is a dumpling.
final _signSoon = _re(
  '^(?:\\s*[$_cjkDigits]+(?!\\p{L})|$_noClause*[^\\p{L}\\p{M}\\d\\s,;:!?.。，、；]'
  '\\s*[$_cjkDigits])',
);
bool _sizeSoon(String after) {
  if (_signSoon.hasMatch(after)) return true;
  final m = _soon.firstMatch(after);
  if (m == null) return false;
  final behind = after.substring(m.end);
  if (_measured.hasMatch(behind) || _countedThing.hasMatch(behind)) {
    return false;
  }
  final word = m[1]!;
  final apart = _wordsIn.hasMatch(
    m[0]!.substring(0, m[0]!.length - word.length),
  );
  // Words of every day as well: "€20 al mio amico", "€20 parking du lac",
  // "€20 cena da Mila".
  if (_everyday.hasMatch(word)) {
    return !apart &&
        (!_word.hasMatch(behind) ||
            _numberEnds.hasMatch(behind) ||
            _andBehind.hasMatch(behind));
  }
  return !(apart && RegExp(r'^\p{Lu}\p{Ll}', unicode: true).hasMatch(word)) ||
      _germanSize.hasMatch(word);
}

final _sizeNear = _re('^$_noClause*(?:$_sizeLike|[$_cjkDigits])');
final _wordApart = _re(
  '^$_noClause*[^\\p{L}\\p{M}\\d\\s,;:!?.]\\s*(?:bin|y[uü]z|milyon|milyar|thousand|'
  'million|billion|hundred)(?!\\p{L})',
);
// A new clause begins: "EUR 2 cents j'ai payé", "€2 miles y luego 50".
final _andBehind = _re(
  "^\\s*(?:$_joint|and|ve|j['’]ai|nous avons|on a|i|we|he|hemos|ho|abbiamo)"
  '(?!\\p{L})',
);
final _word = _re(r'^\s*\p{L}');
final _everyday = _re(
  r'^(?:mio|lacs?|crs?|miles|cents|grand|bin|y[uü]z(?:\s*bin)?)$',
);
final _germanSize = _re(r'^(?:tausend|hundert|million|milliard|trillion)');
// Things that are counted in thousands and are no money.
final _countedThing = _re(
  r'^\s*(?:piezas|peças|pezzi|pièces|teilen?|elementów|parça|pieces?|keping|'
  r'people|personas|pessoas|persone|personnes|leute|osób|kişi|orang|'
  r'words|palabras|palavras|parole|mots|wörter|słów|kelime|kata)(?!\p{L})',
);
final _ownSum = _re(
  r'(?:[€$£₺₹₩¥]|(?<!\p{L})rp\.?)\s*\d[\d.,]*\s*\p{L}+\.\s+\p{L}[\p{L}\p{M}]*\s+$',
);
final _sentence = RegExp(r'[.!?]\s+\p{Lu}', unicode: true);
final _otherThing = _re(
  '^\\s*(?:$_apartWord|piezas|peças|pezzi|pièces|teilen?|elementów|parça|pieces?|'
  'keping|people|personas|pessoas|persone|personnes|leute|osób|kişi|orang)'
  '(?!\\p{L})|[,;，、；،؛]\\s*(?!(?:$_joint|and|ve)(?!\\p{L}))\\p{L}|'
  '(?<!\\p{L})$_payment(?!\\p{L})|'
  // What came ends its clause: "₺25 bin geldi, 20 lira ödedim".
  '(?<!\\p{L})(?:geldi|aldım|yattı|kazandım|erhalten|bekommen|gekriegt|'
  'verdient|gewonnen)\\s*(?:[,;]|(?:und|ve)(?!\\p{L}))',
);

const _counted =
    r'[\d½¼¾]\s*|(?<!\p{L})(?:dois|duas|tr[eêé]s|quatro|cinco|seis|sete|oito|nove|dez|'
    r'dos|cuatro|siete|ocho|nueve|diez|deux|trois|quatre|cinq|six|sept|huit|'
    r'neuf|dix|due|tre|quattro|cinque|sei|sette|otto|dieci|zwei|drei|vier|'
    r'fünf|sechs|sieben|acht|neun|zehn|dwa|trzy|cztery|pięć|dua|tiga|empat|'
    r'lima|two|three|four|five|iki|üç|dört|beş)\s+';
final _sizedBefore = _re(
  // Words of every day ("2 yüz havlusu", "2 grand pianos") only with a word
  // that adds.
  '(?:[\\d½¼¾]\\s*(?:y[uü]z(?:\\s*bin)?|grand|miles|cents)(?!\\p{L})(?:[^\\p{L}\\d\\n\\r]|'
  '(?<!\\p{L})(?:artı|ve|sonra|daha|and|plus|then|con|y|luego|et|puis)(?!\\p{L}))+|'
  '(?:(?:$_counted)(?:(?!(?:y[uü]z|grand|miles|cents)(?!\\p{L}))$_sizeLike|(?:bin|thousand)(?!\\p{L}))|'
  // A number in one word, and "3 cent 50 euros".
  '(?<!\\p{L})\\p{L}+(?:tausend|hundert|mila|cento|cientos|centos)(?!\\p{L})|'
  '(?<!\\p{L})(?:ألفين|الفين|ألفان|مئتين|مائتين|مليونين)|'
  '(?<![\\d.,])[2-9]\\s+cents?(?!\\p{L}))(?=\\P{L})([^\\d\\n\\r]{0,40})|'
  '[\\d½¼¾]\\s*[$_cjkDigits]+[^\\p{L}\\d\\n\\r]*(?:[零〇又加和與与와과]|하고|と|に)?'
  '[^\\p{L}\\d\\n\\r]*)\$',
);
final _joinedNumber = _re(r'^([^\d\n\r]{0,40})\d');

// The numbers below a hundred in words, as far as a small unit needs them.
const _fewWords =
    r'(?:(?:\p{L}+(?:zig|ßig|zehn|teen|ty|dzie[sś]i[aą]t|dzie[sś]cia|naście))|'
    r'one|two|three|four|five|six|seven|eight|nine|ten|eleven|twelve|'
    r'on|yirmi|otuz|k[ıi]rk|elli|altm[ıi][sş]|yetmi[sş]|seksen|doksan|bir|iki|'
    r'[üu][çc]|d[öo]rt|be[sş]|alt[ıi]|yedi|sekiz|dokuz|zehn|elf|zwölf|fünf|'
    r'dix|quinze|vingt|trente|quarante|cinquante|soixante|'
    r'diez|quince|veinte|treinta|cuarenta|cincuenta|sesenta|setenta|ochenta|'
    r'noventa|dez|vinte|trinta|quarenta|cinquenta|sessenta|oitenta|'
    r'dieci|venti|trenta|quaranta|cinquanta|sessanta|settanta|ottanta|novanta|'
    r'puluh|lima|dua|tiga|empat|enam|tujuh|delapan|sembilan|sepuluh)';

// "25 € 50 Cent", "25 ₺ elli kuruş", "25元5角": the small unit behind the sum.
final _withCents = _re(
  r'(?<![\d.,])(\d+(?:[.,]\d+)*)(\s*(?:[€$£₺₹₩¥元]|\p{L}{1,9}\.?)?)[^\p{L}\d\n\r;:]*'
  '(?:$_joint\\s+|and\\s+|ve\\s+)?'
  '(?:(\\d{1,2})\\s*|(?:$_fewWords[\\s-]+){1,2})'
  r'(?:kuru[şs]|cents?|pence|centimes?|centesim[oi]|c[eéê]ntimos?|centavos?|'
  r'grosz\p{L}*|sen|पैसे|पैसा|سنت|قرش|هللة|角|毛|分(?!钟|鐘))(?![\p{L}\p{M}])',
);

// "am 12. 200 Euro", "on May 3, 200 dollars": a day ends there.
final _dayBefore = _re(
  r'(?:(?<!\p{L})(?:saat|jam|godz\.?|um|at|am|den|dem|vom|bis|on|the|dia|día|le|el|il|dnia|tanggal|tgl|'
  r'(?:jan|gen|sty|oca|feb|fév|fev|lut|şub|mar|mär|apr|avr|abr|kwi|nis|may|mai|'
  r'mag|maj|mei|jun|giu|cze|haz|juin|jul|lug|lip|tem|juil|aug|aoû|ago|sie|ağu|'
  r'sep|set|wrz|eyl|oct|okt|out|ott|paź|eki|nov|lis|kas|dec|dez|dic|déc|des|gru|'
  r'ara)\p{L}*) |\d[/.-])\d{1,2}[.,]?\s*$',
);

double _anySizeOf(String word) => switch (word.toLowerCase()) {
  'bin' || 'thousand' || 'grand' => 1e3,
  'milyon' || 'million' => 1e6,
  'milyar' || 'billion' => 1e9,
  'hundred' => 100,
  _ => _sizeOf(word),
};
