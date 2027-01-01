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
final _sizedNumber = _re('(\\d+(?:[.,]\\d+)?)\\s*($_anySize)');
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
///    ("20 Turkish lira"); any other word may be a size ("25 milles euros");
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
  for (final s in spans) {
    final sum = text.substring(s.start, s.end);
    final digits = _numberIn.firstMatch(sum)?[0];
    if (digits == null) continue;
    final before = _nearBefore(text, s.start);
    final after = _nearAfter(text, s.end);
    if (_hasSizeBefore(before, sum) ||
        RegExp(r'\d$').hasMatch(sum) &&
            (_sizeBehind(sum, after) ||
                _hundredsNext.hasMatch(after) ||
                _openBehind.hasMatch(after) ||
                _sizeSoon(after))) {
      yield* _keysOf(digits);
    }
  }
  yield* _wordsBetween(text, spans);
  if (!sized) return;
  // "3 yüz bin lira": the words alone are 100,000.
  if (_hundredWord.hasMatch(text)) {
    yield* const <double>[100, 1e5, 1e8].map(_key);
  }
  // "Rp 2 jt. 500 rb" cut behind "jt.".
  for (final m in _sizedNumber.allMatches(text)) {
    final number = double.tryParse(m[1]!.replaceAll(',', '.'));
    if (number == null) continue;
    final after = _nearAfter(text, m.end);
    if (_numberNext.hasMatch(after) || _joinedNumber.hasMatch(after)) {
      yield _key(number * _anySizeOf(m[2]!));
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
  // Whatever joins them, but for a thing that is counted ("5 bin adım").
  final joined = _sizedBefore.firstMatch(before);
  if (joined == null) return false;
  final word = joined[1];
  return word == null ||
      word.isEmpty ||
      !_measured.hasMatch(word) && !captureNamesMoney('1 $word');
}

/// A number, one to three words and a currency: none of them was used.
Iterable<int> _wordsBetween(
  String text,
  List<({int start, int end})> spans,
) sync* {
  final money = captureCurrencyPlaces(text)
    ..sort((a, b) => a.start.compareTo(b.start));
  if (money.isEmpty) return;
  var next = 0;
  for (final n in _numberIn.allMatches(text)) {
    while (next < money.length && money[next].start < n.end) {
      next++;
    }
    if (next == money.length) return;
    final to = money[next];
    if (to.start - n.end > _near) continue;
    final between = text.substring(n.end, to.start);
    if (!_someWords.hasMatch(between) || _place.hasMatch(between)) continue;
    // "€20 for a book, dollars": this number has its currency in front.
    if (spans.any((s) => s.start < n.start && s.end == n.end)) continue;
    // "2 Kaffee € 5": the sign belongs to the number behind it.
    if (_digitNext.hasMatch(_nearAfter(text, to.end)) && !_sizeSoon(between)) {
      continue;
    }
    yield* _keysOf(n[0]!);
  }
}

final _hundredWord = _re(r'\d\s*(?:y[uü]z|hundred)(?!\p{L})');
final _digitNext = RegExp(r'^\s*\d');
// "20 heute in Euro" says the currency of a number that is whole.
final _someWords = _re(
  r"^\s*(?:[\p{L}\p{M}]+(?:\.|['’-])?\s*){1,3}$(?<!\s(?:in|en|em|w|auf|dalam)\s+)",
);
final _place = _re(
  r'^\s+(?:us|american|canadian|australian|turkish|t[uü]rk|swiss|mexican|'
  r'british|english|egyptian|danish|swedish|norwegian|czech|indian|'
  r'hong kong|singapore|new zealand|brazilian|brasil\p{L}+|'
  r'schweizer|türkische|amerikan\p{L}*|kanada|amerikanische)\s+$',
);

// Sizes as people write them, with endings and slips: only to ask, never to
// read. "Milano" and "milk" are none.
const _sizeLike =
    r'(?:(?:mil|mill|mila|milles?|mln|mio|mlrd|tds|tsd|tys|tyś|rb|jt|lacs?|crs?|hazaa?r|r[eu]?bu|'
    r'(?:m|b|tr|quadr)il(?:l?i?[oó]n\p{L}{0,5}|liun|iun|h[aãoõ]\p{L}{1,3}|'
    r'l?iard\p{L}{0,3}|yon\p{L}{0,4}|yar\p{L}{0,4})|miliar(?:an)?|'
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
  r"(?!(?:का|की|के|को|में|से|पर)(?![\p{L}\p{M}]))\p{L}|"
  r"\s(?-i:[MBTLb])(?![\p{L}\p{N}'’&-]))",
);
final _soon = _re(
  '^\\s*(?:(?!(?:$_apartWord)(?!\\p{L}))[\\p{L}\\p{M}\\d]+\\s+){0,2}'
  '(?<![\\p{L}\\p{M}])$_sizeLike',
);
// Behind these words begins something else: "$5 for two hundred stickers".
const _apartWord =
    'for|on|at|from|with|to|für|fur|von|bei|pour|avec|para|por|'
    'per|untuk|dari|na|za|do|için|icin|ile';
bool _sizeSoon(String after) {
  final m = _soon.firstMatch(after);
  return m != null && !_measured.hasMatch(after.substring(m.end));
}

const _counted =
    r'\d\s*|(?<!\p{L})(?:dois|duas|tr[eêé]s|quatro|cinco|seis|sete|oito|nove|dez|'
    r'dos|cuatro|siete|ocho|nueve|diez|deux|trois|quatre|cinq|six|sept|huit|'
    r'neuf|dix|due|tre|quattro|cinque|sei|sette|otto|dieci|zwei|drei|vier|'
    r'fünf|sechs|sieben|acht|neun|zehn|dwa|trzy|cztery|pięć|dua|tiga|empat|'
    r'lima|two|three|four|five|iki|üç|dört|beş)\s+';
// One word, whatever it is; "and another", but not "and paid".
const _joinWord =
    r'(?:(?:(?:e|y|et|und|i|dan|ve|and|و)\s+)(?:mais|m[aá]s|plus|più|noch|'
    r'weitere|jeszcze|lagi|artı|another)\s+|\p{L}[\p{L}\p{M}]{0,7}\.?\s+)';
final _sizedBefore = _re(
  '(?:(?:(?:$_counted)(?:$_sizeLike|(?:bin|thousand)(?!\\p{L}))|'
  // A number in one word, and "3 cent 50 euros".
  '(?<!\\p{L})\\p{L}+(?:tausend|hundert|mila|cento|cientos|centos)|'
  '(?<!\\p{L})(?:ألفين|الفين|ألفان|مئتين|مائتين|مليونين)|'
  '(?<![\\d.,])[2-9]\\s+cents?)\\s+'
  '((?:$_joinWord)?)|'
  '\\d\\s*[$_cjkDigits]+\\s*(?:[零〇又加和與与와과]|하고|と|に)\\s*)\$',
);
final _joinedNumber = _re('^\\s+$_joinWord\\d');

// "25 € 50 Cent", "25 ₺ elli kuruş", "25元5角": the small unit behind the sum.
final _withCents = _re(
  r'(?<![\d.,])(\d+(?:[.,]\d+)*)(\s*(?:[€$£₺₹₩¥元]|\p{L}{1,9}\.?)?)\s*'
  '(?:$_joint\\s+|and\\s+|ve\\s+)?'
  r'(?:(\d{1,2})\s*|(?:\p{L}[\p{L}\p{M}]*\s+){1,2})'
  r'(?:kuru[şs]|cents?|pence|centimes?|centesim[oi]|c[eéê]ntimos?|centavos?|'
  r'grosz\p{L}*|sen|पैसे|पैसा|سنت|قرش|هللة|角|毛|分(?!钟|鐘))(?![\p{L}\p{M}])',
);

// "am 12. 200 Euro", "on May 3, 200 dollars": a day ends there.
final _dayBefore = _re(
  r'(?:(?<!\p{L})(?:am|den|dem|vom|bis|on|the|dia|día|le|el|il|dnia|tanggal|tgl|'
  r'(?:jan|gen|sty|oca|feb|fév|fev|lut|şub|mar|mär|apr|avr|abr|kwi|nis|may|mai|'
  r'mag|maj|mei|jun|giu|cze|haz|juin|jul|lug|lip|tem|juil|aug|aoû|ago|sie|ağu|'
  r'sep|set|wrz|eyl|oct|okt|out|ott|paź|eki|nov|lis|kas|dec|dez|dic|déc|des|gru|'
  r'ara)\p{L}*) |\d[/.-])\d{1,2}[.,]?\s*$',
);

double _anySizeOf(String word) => switch (word.toLowerCase()) {
  'bin' || 'thousand' => 1e3,
  'milyon' || 'million' => 1e6,
  'milyar' || 'billion' => 1e9,
  'hundred' => 100,
  _ => _sizeOf(word),
};
