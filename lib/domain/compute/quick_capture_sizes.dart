/// The words of size beside a sum: "25 mil euros", "25 Tsd. Euro",
/// "Rp 2 juta" are 25,000, 25,000 and two million, never 25 or 2.
///
/// Turkish and English sizes ("bin", "thousand") are read with the other number
/// words (quick_capture_spelled.dart); this is the one place that knows those of
/// the other languages. A size counts only beside the sum itself: the number in
/// front of it, and a currency right behind it or right before the number.
/// Everywhere else the text stays as it is ("25 mil passos", "5 km", "Emil").
/// What stands beside a sum and is not understood ("2 mil e quinhentos euros",
/// "5 M€") makes the sum unclear: it is asked.
///
/// A sum read here is right but not yet sure: sure is only a closed sentence,
/// decided once on the whole text ([captureSizeShape]). No native speaker read
/// the words.
library;

import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show captureFold, captureMoneySpans, captureNamesMoney;
import 'package:lifeos/domain/compute/quick_capture_spelled.dart'
    show readSpelledNumbers;

RegExp _re(String s, {bool exact = false}) =>
    RegExp(s, unicode: true, caseSensitive: exact);

const _thousand =
    r'mil|mila|mille|tausend|tsd\.?|tysi[aą]c[ea]?|tysi[eę]cy|tys\.?|ribu|rb\.?|'
    'हज़ार|हज़ार|हजार|ألف|الف|آلاف|الاف';
const _million =
    r'milh[aã]o|milh[oõ]es|mill[oó]n|millones|milion[ei]|millions|'
    r"million(?=\s+d['’])|millionen|milion(?:y|a|[oó]w)?|mln\.?|mio\.?|juta|jt\.?|"
    'مليون|ملايين';
const _indian = 'लाख|lakhs?';
const _tenMillion = 'करोड़|करोड़|crores?';
const _cjk = <String, double>{
  '百万': 1e6,
  '百萬': 1e6,
  '백만': 1e6,
  '万': 1e4,
  '萬': 1e4,
  '만': 1e4,
  '千': 1e3,
  '천': 1e3,
};
final _cjkAny = _cjk.keys.join('|');
// "duemila 500 euro", in one word.
const _itThousand =
    r'\p{L}*(?:due|tre|quattro|cinque|sei|sette|otto|nove|dieci|undici|dodici|'
    r'quindici|venti|trenta|quaranta|cinquanta|sessanta|cento)mila';

// Sizes that are known but not read: they only make a sum unclear.
const _larger =
    r'milliards?|milliarden|mrd\.?|mld\.?|mds?\.?|bilh[aã]o|bilh[oõ]es|bill[oó]n|'
    r'billones|miliard[aeiyoó]w?|miliardi|miliar|bn|mn|مليار|अरब';
const _largerCjk = '[億亿억]';

// "20 euros mil-folhas", "mille feuille": a cake, no size.
const _end =
    r'(?![\p{L}\p{M}\d]|-\p{L}|\s+(?:folhas?|hojas|feuilles?|fiori)(?!\p{L}))';
const _start = r'(?<![\p{L}\p{M}\d])';
final _words = <(RegExp, double)>[
  (_re('^(?:$_thousand)\$'), 1e3),
  (_re('^(?:$_million)\$'), 1e6),
  (_re('^(?:$_indian)\$'), 1e5),
  (_re('^(?:$_tenMillion)\$'), 1e7),
];
const _read = '$_thousand|$_million|$_indian|$_tenMillion';
double _sizeOf(String word) =>
    _cjk[word] ??
    _words.firstWhere((w) => w.$1.hasMatch(word), orElse: () => _words[1]).$2;

/// Anything of this file's business? Else the text is not touched at all.
final _any = _re(
  '(?<!\\p{L})(?:$_read|$_larger|$_itThousand)$_end|$_cjkAny|$_largerCjk',
);
final _letter = _re(
  r'(?<![\d.,])\d[\d.,]*(?:\s?(?:M|MM|T|B|Md)(?=\s?[€$£₺₹¥](?!\s?\d)|\s(?:EUR|USD|GBP|CHF|PLN|BRL)(?!\p{L}))|'
  r'(?<=(?:Rp\.?|[¥₹₩]|(?:CHF|PLN|BRL|IDR|INR|JPY|KRW|CNY))\s?\d[\d.,]*)[MTB](?![\p{L}\p{N}-])|'
  r'm(?=[€$£](?!\s?\d)))|(?<!\p{L})\d[\d.,]*\s?(?:TEUR|MEUR)(?!\p{L})|'
  r'R\$\s?\d[\d.,]*\s?(?:mi|bi)(?!\p{L})',
  exact: true,
);

const _joint = r'(?:e|y|et|und|i|dan|و)';
final _number = _re(
  '(?<![\\d.,])(?:(?<!\\p{L})|(?<=(?<!\\p{L})(?:rp|eur|usd|gbp|chf|pln|brl|idr)))'
  '(\\d+(?:[.,]\\d+)*)\\s*'
  "(?:($_read)$_end|($_cjkAny)(?!$_cjkAny|$_largerCjk|\\s*\\d))"
  "(?:\\s*(?:(?:de|di)(?![\\p{L}\\p{M}])|d['’])(?=\\s*\\S))?",
);
// "2 mil e 500", "2 milhões e 300 mil".
final _rest = _re(
  '^\\s*(?:$_joint\\s+)?(\\d{1,3})(?![\\d]|[.,]\\d)(?:\\s*($_thousand)$_end'
  "(?:\\s*(?:(?:de|di)(?![\\p{L}\\p{M}])|d['’]))?)?",
);
// What may follow a size and change it, in words.
final _restInWords = _re(
  '^\\s*(?:(?:$_joint|con|com)\\s+)?(?:'
  r'mei[ao]|medi[ao]|mezz[ao]|demie?|halb\p{L}*|p[oó][lł]|setengah|'
  r'cem|cento|duzent\p{L}*|trezent\p{L}*|quatrocent\p{L}*|quinhent\p{L}*|'
  r'seiscent\p{L}*|setecent\p{L}*|oitocent\p{L}*|novecent\p{L}*|'
  r'cien|ciento|doscient\p{L}*|trescient\p{L}*|cuatrocient\p{L}*|quinient\p{L}*|'
  r'seiscient\p{L}*|setecient\p{L}*|ochocient\p{L}*|novecient\p{L}*|'
  r'(?:due|tre|quattro|cinque|sei|sette|otto|nove)?cento|'
  r'(?:(?:deux|trois|quatre|cinq|six|sept|huit|neuf)\s+)?cents?|'
  r'(?:ein|zwei|drei|vier|funf|fünf|sechs|sieben|acht|neun)?hundert|'
  r'st[oó]|dwie[sś]cie|trzysta|czterysta|\p{L}+set|'
  r'\p{L}+\s+ratus|seratus|pouc[oa]s?|pico|poch[io]|uns|unos|quelques|'
  '$_read|$_larger)$_end',
);
final _sizeBefore = _re(
  '(?:$_start(?:$_read|$_larger)$_end|$_cjkAny|$_largerCjk)\\s*(?:$_joint\\s+)?\$|'
  r'\d\s+$',
);
final _plainNumber = RegExp(r'^\d+(?:[.,]\d{1,2})?$');

/// "mil" is a million in English: beside dollars or pounds, or in an English
/// sentence, only a word of Spanish or Portuguese settles it.
final _latinDeed = _re(
  '$_start(?:gast[eéa]\\p{L}*|pag(?:u[eé]|uei|[oó]|ou|amos|aron|aram|ado)|'
  r'compr\p{L}+|receb\p{L}+|recib\p{L}+|cobr\p{L}+|cost[oó]|custou)'
  '$_end',
);
final _english = _re(
  '$_start(?:i|we|the|for|on|paid|spent|bought|costs?|received|got|sent)$_end|'
  r'dollars?|bucks|pounds?|quid|(?<!r)\$|£',
);

// "paguei mil euros", "ich habe eine Million Euro bezahlt" are read only
// right behind the deed; "cem mil euros" stays as it is.
const _deed =
    r"(?:gastei|paguei|recebi|gasté|pagué|recibí|(?:ho|abbiamo) (?:speso|pagato|"
    r"ricevuto)|j['’]ai (?:pay[eé]|d[eé]pens[eé]|re[cç]u)|(?:ich habe|habe)|"
    r'wydał[ea]m|zapłacił[ea]m|otrzymał[ea]m|bayar|terima)';
final _bare = _re(
  '(?<=$_start$_deed\\s+)(?:(mil|mille|tausend|tysi[aą]c)|'
  "(?:um|un|uno|eine|jeden) ($_million|million))$_end"
  "(?:\\s*(?:(?:de|di)(?![\\p{L}\\p{M}])|d['’]))?",
);

/// [raw] with each sum beside a size written in digits. `unclear`: a size
/// stands beside a sum and is not understood.
({String text, bool unclear}) readSizeWords(String raw) {
  // One sentence is asked for many times in a row.
  if (_last case (final said, final read) when said == raw) return read;
  final read = _readSizeWords(raw);
  _last = (raw, read);
  return read;
}

(String, ({String text, bool unclear}))? _last;

({String text, bool unclear}) _readSizeWords(String raw) {
  if (_letter.hasMatch(raw)) return (text: raw, unclear: true);
  if (!_any.hasMatch(raw) && !_bare.hasMatch(raw)) {
    return (text: raw, unclear: false);
  }
  var text = raw;
  bool isSum(String s, int start, int end) => captureMoneySpans(s).any(
    (m) => m.start <= start && m.end >= end && (m.start, m.end) != (start, end),
  );

  // [value] in digits for [start] to [end], when it then is a sum.
  String? written(int start, int end, double value) {
    final digits = _digits(value);
    final next = text.replaceRange(start, end, digits);
    return isSum(next, start, start + digits.length) ? next : null;
  }

  for (final m in _bare.allMatches(raw).toList().reversed) {
    text = written(m.start, m.end, m[1] != null ? 1e3 : 1e6) ?? text;
  }
  final milOpen = _english.hasMatch(raw) && !_latinDeed.hasMatch(raw);
  var from = 0;
  while (true) {
    final m = _number.allMatches(text, from).firstOrNull;
    if (m == null) break;
    from = m.end;
    final number = m[1]!;
    final word = m[2] ?? m[3]!;
    if (m[3] != null &&
        m[0]!.contains(RegExp(r'\d\s')) &&
        !_cjkAlone.hasMatch(text.substring(m.end))) {
      continue;
    }
    final size = _sizeOf(word);
    final tail = text.substring(m.end);
    final signed = isSum(text, m.start, m.start + number.length);
    var value = (double.tryParse(number.replaceAll(',', '.')) ?? 0) * size;
    var end = m.end;
    final more = _rest.firstMatch(tail);
    if (more != null) {
      final small = double.parse(more[1]!);
      final behind = tail.substring(more.end);
      // The currency stands behind the whole, or the text ends there.
      if (isSum('${more[1]}$behind', 0, more[1]!.length) ||
          (signed && RegExp(r'^\s*[.!]?\s*$').hasMatch(behind))) {
        final adds = more[2] != null && size == 1e6
            ? small * 1e3
            : more[2] == null && size == 1e3 && value % 1e3 == 0
            ? small
            : null;
        if (adds == null) return (text: raw, unclear: true);
        value += adds;
        end += more.end;
      } else if (signed && more[1]!.length == 3) {
        return (text: raw, unclear: true);
      }
    }
    final next = written(m.start, end, value);
    if (next == null) continue;
    if (!_plainNumber.hasMatch(number) ||
        value >= 1e12 ||
        _sizeBefore.hasMatch(text.substring(0, m.start)) ||
        _restInWords.hasMatch(text.substring(end)) ||
        (word.toLowerCase() == 'mil' && milOpen)) {
      return (text: raw, unclear: true);
    }
    from = m.start + _digits(value).length;
    text = next;
  }
  return _sizeLeft(text)
      ? (text: raw, unclear: true)
      : (text: text, unclear: false);
}

final _sizeHere = _re(
  '\\d\\s*(?:(?:$_read|$_larger)$_end|$_cjkAny|$_largerCjk)',
);
// Apart from the number ("₩3000 만두", "30元 千层面") it is a size only before a
// currency or the end; else it begins another word, a dumpling or a lasagne.
final _cjkAlone = _re(
  r'^\s*(?:$|[^\p{L}\p{M}\s]|원|엔|달러|유로|위안|을|를|元|円|圆|圓|块|塊|人民币|'
  r'日元|美元|欧元|歐元|ユーロ|ドル|(?:EUR|USD|GBP|KRW|JPY|CNY)(?!\p{L}))',
);

final _ahead = _re(
  '(?:$_start($_itThousand|$_read|$_larger)$_end|($_cjkAny|$_largerCjk))'
  "\\s*(?:($_joint|de|di|d['’])\\s*)?\$",
);
// Words that are names as well: a shop, a person, a bar.
final _alsoName = _re(r'^(?:mila|mio|mds?|mld|bn|mn|rb|jt)\.?$');
final _oneThousand = _re(r'^(?:mil|mille)$');
final _countBefore = _re(
  r'(?:\d|(?<!\p{L})(?:dois|duas|tr[eêé]s|quatro|cinco|seis|sete|oito|nove|dez|'
  r'vinte|trinta|cem|dos|cuatro|siete|ocho|nueve|diez|veinte|treinta|cien|deux|'
  r'trois|quatre|cinq|six|sept|huit|neuf|dix|vingt|trente|cent|due|tre|quattro|'
  r'cinque|sei|sette|otto|dieci|venti|trenta|cento))\s*$',
);
final _cjkCountBefore = RegExp(r'[\d一二两兩三四五六七八九十百千几幾数數半]\s*$');
final _hangulCountBefore = RegExp(r'[일이삼사오육칠팔구십백]\s*$');

/// [before] ends with a size that belongs to the number [sum] behind it: "mil e
/// 500 euros", "dos mil 500 euros". "MD 20 euro", "regalo per Mila 20 euro",
/// "bar Mil 20 euros" and "인천 20 EUR" are names.
bool _sizeAhead(String before, String sum) {
  final m = _ahead.firstMatch(before);
  if (m == null) return false;
  final front = before.substring(0, m.start);
  // "mil 500" is 1,500, "mil 20" is no number anybody writes.
  final three = RegExp(r'^\d{3}(?!\d)').hasMatch(sum);
  if (m[2] case final sign?) {
    return '만천백만'.contains(sign)
        ? RegExp(r'\d\s*$').hasMatch(front) ||
              three && _hangulCountBefore.hasMatch(front)
        : _cjkCountBefore.hasMatch(front);
  }
  final word = m[1]!;
  if (_alsoName.hasMatch(word)) return _countBefore.hasMatch(front);
  if (!_oneThousand.hasMatch(word)) return true;
  return m[3] != null ||
      _countBefore.hasMatch(front) ||
      three && (word == word.toLowerCase() || front.trim().isEmpty);
}

/// "R$ 25 bilhões": a size right behind a [sum] whose currency stands in front.
/// Behind "20 euros" or "30元" begins another word ("mille-feuille", "千层面").
bool _sizeBehind(String sum, String behind) {
  if (!RegExp(r'\d$').hasMatch(sum)) return false;
  final m = _sizeNext.firstMatch(behind);
  if (m == null || m[0]!.trim() == 'MD') return false;
  return m[1] == null ||
      !m[0]!.startsWith(RegExp(r'\s')) ||
      _cjkAlone.hasMatch(behind.substring(m.end));
}

/// A size still stands beside the sum of [text]: between the number and the
/// currency, or in front of the number.
bool _sizeLeft(String text) {
  final spans = captureMoneySpans(text);
  // No number stands at the currency: "2 mil e quinhentos euros".
  if (spans.isEmpty) {
    return _sizeHere.hasMatch(text) && captureNamesMoney(text) ||
        _digit.hasMatch(text) && captureNamesMoney(text, behind: _sizeThere);
  }
  return spans.any(
    (s) =>
        // "R$ 25 bilhões", "mil e 500 euros".
        _sizeBehind(text.substring(s.start, s.end), text.substring(s.end)) ||
        _sizeAhead(text.substring(0, s.start), text.substring(s.start, s.end)),
  );
}

final _digit = RegExp(r'\d');
final _sizeNext = _re(
  '^\\s*(?:(?:$_read|$_larger)$_end|($_largerCjk|$_cjkAny))',
);
final _sizeThere = _re(
  "$_start(?:$_itThousand|$_read|$_larger)$_end\\s*(?:de|di|d['’])?\\s*\$",
);

// ── The closed sentences ─────────────────────────────────────────────────
// Folded as [captureFold] does it (ç is c, ü is u); "¤" is the one sum.

const _sentences = [
  r'(?:eu )?(?:gastei|paguei) ¤(?: (?:n[oa]|em|com [oa]|pel[oa]) '
      '(?:carro|casa|obra|reforma|viagem|moto|curso|cozinha))?',
  r'(?:yo )?(?:gasté|pagué|he gastado|he pagado) ¤(?: (?:en|por) '
      '(?:(?:el|la|un|una) )?'
      '(?:coche|carro|casa|obra|reforma|viaje|moto|curso|cocina))?',
  r'(?:io )?ho (?:speso|pagato) ¤(?: (?:per|in) (?:(?:la|il|una|un) )?'
      '(?:macchina|auto|casa|viaggio|moto|corso|cucina))?',
  "j'ai (?:payé|dépensé) ¤(?: (?:pour|dans) (?:(?:la|le|une|un|ma|mon) )?"
      '(?:voiture|maison|cuisine|moto|voyage|cours))?',
  r'(?:(?:ich )?(?:habe|hab) )?(?:(?:heute|gestern) )?¤ '
      '(?:fur (?:(?:das|die|den|ein|eine|einen) )?'
      '(?:auto|haus|kuche|motorrad|reise|kurs) )?'
      '(?:bezahlt|gezahlt|ausgegeben)',
  r'(?:wydał[ea]m|zapłacił[ea]m) ¤(?: (?:na|za) '
      '(?:samochód|auto|dom|kuchnię|motocykl|podróż|kurs|mieszkanie|remont))?',
  '(?:saya |aku )?(?:bayar|membayar) ¤'
      '(?: untuk (?:mobil|rumah|dapur|motor|perjalanan|kursus))?',
];
const _when =
    "(?:hoje|ontem|hoy|ayer|oggi|ieri|aujourd'hui|hier|heute|gestern|"
    'dzis|dziś|dzisiaj|wczoraj|hari ini|kemarin)';
final _closed = RegExp(
  '^(?:$_when,? )?(?:${_sentences.join('|')})(?:,? $_when)?\$',
  unicode: true,
);

/// [text] in small letters with "¤" for its one sum, sizes read; null when it
/// has no sum, several, another number or a second line.
String? captureAroundSum(String text) {
  final raw = text.trim();
  if (raw.contains(RegExp(r'[\n\r;¤]'))) return null;
  final read = readSizeWords(raw);
  final spans = captureMoneySpans(read.text);
  if (read.unclear || spans.length != 1) return null;
  final around = read.text.replaceRange(
    spans.single.start,
    spans.single.end,
    ' ¤ ',
  );
  if (_digit.hasMatch(around)) return null;
  return captureFold(
    around,
  ).trim().replaceAll(RegExp(r'\s+'), ' ').replaceFirst(RegExp(r' ?[.!]$'), '');
}

// "25 mil reais" and "2 mil e 500 reais" are asked; "R$ 25 mil" says it plainly.
final _asksSize = _re(
  r'(?<!\p{L})(?:mil|milh\p{L}+)\s+(?:(?:de|e\s+\d+)\s+)?reais',
);

/// [text], the whole text of the person, is one closed sentence of money spent
/// whose sum has a size.
bool captureSizeShape(String text) {
  if (!captureHasSize(text) || _asksSize.hasMatch(text)) return false;
  final s = captureAroundSum(text);
  return s != null && _closed.hasMatch(s);
}

/// The sum of [text] stands beside a size, understood or not.
bool captureHasSize(String text) {
  final read = readSizeWords(text);
  return read.unclear || read.text != text;
}

// ── No part of a longer number ───────────────────────────────────────────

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
final _hundredsNext = _re(
  '^$_apart\\d{3}(?!\\d)(?!\\s*(?:%|(?:k?g|gr|gramm?\\p{L}*|kilo\\p{L}*|m?l|cl|'
  'k?m|cm|mm|k?cal|kalori\\p{L}*|calor\\p{L}*|lit[er]\\p{L}*|met[er]\\p{L}*|'
  'min\\p{L}*|dakika|dk|menit|steps?|schritte?n?|adım|pas|pasos?|passos?|passi|'
  'krok\\p{L}*|langkah|pages?|seiten?|sayfa|p[aá]ginas?|pagine|stron\\p{L}*|'
  'halaman)(?!\\p{L})|克|公斤|毫升|分钟|分鐘|步|页|頁|グラム|キロ|ミリ|歩|ページ|'
  '그램|킬로|걸음|보(?!\\p{L})|분(?!\\p{L})|쪽|ग्राम|किलो|कदम|मिनट|غرام|جرام|كيلو|'
  'خطوة|دقيقة|صفحة))',
);
final _sizedNumber = _re('(\\d+(?:[.,]\\d+)?)\\s*($_anySize)');
final _numberNext = _re(
  '^(?:[\\s.。]*(?:$_joint\\s+)?\\d|[,;:，、；]\\s*(?:$_joint\\s+)?\\d[\\d.,]*\\s*'
  '(?:$_anySize|[€\$£₺₹₩¥]|(?:eur|euros?|zł|pln|usd|rupiah|lira)(?!\\p{L})))',
);

/// [value], found in a part of [whole], is only a part of a number there: a
/// size or a second number stands beside it that the reading did not use ("2
/// tys. 500 zł" cut at the point, "2 thousand. 500 dollars", "2. 500 Euro").
///
/// This holds whatever cuts a text into parts and in every language, because
/// it looks at the places of [value] in the whole text: one place with such a
/// neighbour is enough, and then no sum of this value is sure.
bool captureSumBroken(String whole, double value) =>
    _centsLeft(whole, value) ||
    _brokenIn(whole, value) ||
    _brokenIn(readSizeWords(whole).text, value, sized: false);

// "25 € 50 Cent", "25 ₺ elli kuruş", "25元5角": the small unit behind the sum.
final _withCents = _re(
  r'(?<![\d.,])(\d+(?:[.,]\d+)*)(\s*(?:[€$£₺₹₩¥元]|\p{L}{1,9}\.?)?)\s*'
  '(?:$_joint\\s+|and\\s+|ve\\s+)?'
  r'(?:(\d{1,2})\s*|(?:\p{L}[\p{L}\p{M}]*\s+){1,2})'
  r'(?:kuru[şs]|cents?|pence|centimes?|centesim[oi]|c[eéê]ntimos?|centavos?|'
  r'grosz\p{L}*|sen|पैसे|पैसा|سنت|قرش|هللة|角|毛|分(?!钟|鐘))(?![\p{L}\p{M}])',
);

/// The small unit belongs to the sum: right is only what holds both.
bool _centsLeft(String text, double value) {
  for (final m in _withCents.allMatches(text)) {
    // "3 elma 50 kuruş" are three apples: the first number has to be money.
    final from = m.start < 4 ? 0 : m.start - 4;
    final head = text.substring(from, m.start + m[1]!.length + m[2]!.length);
    if (captureMoneySpans(head).isEmpty) continue;
    final big = double.parse(m[1]!.replaceAll(RegExp('[.,]'), ''));
    if (value > big && value < big + 1) continue;
    // Joined by the reader ("25 lira 50 kuruş" is 25.50): nothing is left over.
    final joined = RegExp('${big.toInt()}[.,]\\d');
    final read = readSpelledNumbers(
      text,
    ).text.replaceAll(RegExp(r'(?<=\d)[.,](?=\d{3})'), '');
    if (joined.hasMatch(read) && !joined.hasMatch(text)) continue;
    // Another sum of the text may have this value, unless it is just what the
    // pieces of this one give when they are read alone.
    final small = m[3] == null ? null : double.parse(m[3]!);
    if (small == null ||
        value == big ||
        value == small ||
        value == small / 10) {
      return true;
    }
    final others = text.replaceRange(m.start, m.end, ' ');
    if (!captureMoneySpans(others).any(
      (s) => RegExp(r'\d+(?:[.,]\d+)*')
          .allMatches(others.substring(s.start, s.end))
          .any((d) => _couldBe(d[0]!, value)),
    )) {
      return true;
    }
  }
  return false;
}

bool _brokenIn(String text, double value, {bool sized = true}) {
  for (final s in captureMoneySpans(text)) {
    final sum = text.substring(s.start, s.end);
    final digits = RegExp(r'\d+(?:[.,]\d+)*').firstMatch(sum)?[0];
    if (digits == null || !_couldBe(digits, value)) continue;
    final before = text.substring(0, s.start);
    final after = text.substring(s.end);
    if (_thousandsApart.hasMatch(before) && _hundreds.hasMatch(sum)) {
      if (!_dayBefore.hasMatch(before)) return true;
    }
    final size = _sizeThenMark.firstMatch(before);
    if (size != null) {
      final front = before.substring(0, size.start);
      if (RegExp(r'\d\s*$').hasMatch(front) ||
          _sizeAhead('$front${size[1]} ${size[3]}', sum)) {
        return true;
      }
    }
    if (RegExp(r'\d$').hasMatch(sum) &&
        (_sizeBehind(sum, after) || _hundredsNext.hasMatch(after))) {
      return true;
    }
  }
  if (!sized) return false;
  // "Rp 2 jt. 500 rb" cut behind "jt.".
  return _sizedNumber.allMatches(text).any((m) {
    final number = double.tryParse(m[1]!.replaceAll(',', '.'));
    return number != null &&
        (number * _anySizeOf(m[2]!) - value).abs() < .005 &&
        _numberNext.hasMatch(text.substring(m.end));
  });
}

// "am 12. 200 Euro", "on May 3, 200 dollars": a day ends there.
final _dayBefore = _re(
  r'(?:(?<!\p{L})(?:am|den|dem|vom|bis|on|the|dia|día|le|el|il|dnia|tanggal|tgl|'
  r'(?:jan|gen|sty|oca|feb|fév|fev|lut|şub|mar|mär|apr|avr|abr|kwi|nis|may|mai|'
  r'mag|maj|mei|jun|giu|cze|haz|juin|jul|lug|lip|tem|juil|aug|aoû|ago|sie|ağu|'
  r'sep|set|wrz|eyl|oct|okt|out|ott|paź|eki|nov|lis|kas|dec|dez|dic|déc|des|gru|'
  r'ara)\p{L}*) |\d[/.-])\d{1,2}[.,]?\s*$',
);

// "1.250" is 1250 or 1.25: either of them counts.
bool _couldBe(String digits, double value) => {
  double.tryParse(digits.replaceAll(RegExp('[.,]'), '')),
  double.tryParse(digits.replaceAll(',', '')),
  double.tryParse(digits.replaceAll('.', '').replaceAll(',', '.')),
}.any((v) => v != null && (v - value).abs() < .005);

double _anySizeOf(String word) => switch (word.toLowerCase()) {
  'bin' || 'thousand' => 1e3,
  'milyon' || 'million' => 1e6,
  'milyar' || 'billion' => 1e9,
  'hundred' => 100,
  _ => _sizeOf(word),
};

String _digits(double v) =>
    v.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
