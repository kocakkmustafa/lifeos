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

import 'package:lifeos/domain/compute/quick_capture_lexicon.dart'
    show captureClauseMarks;
import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show
        captureCurrencyPlaces,
        captureFold,
        captureMoneySpans,
        captureNamesMoney;
import 'package:lifeos/domain/compute/quick_capture_spelled.dart'
    show readSpelledNumbers;

part 'quick_capture_beside.dart';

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

/// "2 mil zł", "ho pagato 2 mil di euro": short for a million there.
final _milMillion = _re(
  '$_start(?:wyda\\p{L}+|zapłaci\\p{L}+|kupi[lł]\\p{L}*|otrzyma\\p{L}+|dosta\\p{L}+|'
  'ho|abbiamo|speso|pagato|comprato|ricevuto)$_end',
);
final _zloty = _re('$_start(?:zł|pln|złotych)$_end');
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

/// The letters this file has looked through; a test compares two lengths.
int captureSizeWork = 0;

({String text, bool unclear}) _readSizeWords(String raw) {
  if (_letter.hasMatch(raw)) return (text: raw, unclear: true);
  if (!_any.hasMatch(raw) && !_bare.hasMatch(raw)) {
    return (text: raw, unclear: false);
  }
  var text = raw;
  // Only what stands near is looked at: the whole text for every number of it
  // would cost the square of its length.
  bool isSum(String s, int start, int end) {
    final cut = start < _near ? 0 : start - _near;
    final part = s.substring(cut, end) + _nearAfter(s, end);
    captureSizeWork += part.length;
    return captureMoneySpans(part).any(
      (m) =>
          m.start + cut <= start &&
          m.end + cut >= end &&
          (m.start + cut, m.end + cut) != (start, end),
    );
  }

  // [value] in digits for [start] to [end], when it then is a sum.
  String? written(int start, int end, double value) {
    final digits = _digits(value);
    final next = text.replaceRange(start, end, digits);
    return isSum(next, start, start + digits.length) ? next : null;
  }

  for (final m in _bare.allMatches(raw).toList().reversed) {
    text = written(m.start, m.end, m[1] != null ? 1e3 : 1e6) ?? text;
  }
  final milOpen =
      _milMillion.hasMatch(raw) ||
      (_english.hasMatch(raw) || _zloty.hasMatch(raw)) &&
          !_latinDeed.hasMatch(raw);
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
        _sizeBefore.hasMatch(_nearBefore(text, m.start)) ||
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
        _sizeBehind(text.substring(s.start, s.end), _nearAfter(text, s.end)) ||
        _sizeAhead(_nearBefore(text, s.start), text.substring(s.start, s.end)),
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

// Each with the sizes of its own language: "mil" is a thousand in Spanish and
// Portuguese, and short for a million in Polish and Italian.
const _sentences = <String, String>{
  r'(?:eu )?(?:gastei|paguei) ¤(?: (?:n[oa]|em|com [oa]|pel[oa]) '
          '(?:carro|casa|obra|reforma|viagem|moto|curso|cozinha))?':
      r'mil|milh\p{L}+',
  r'(?:yo )?(?:gasté|pagué|he gastado|he pagado) ¤(?: (?:en|por) '
          '(?:(?:el|la|un|una) )?'
          '(?:coche|carro|casa|obra|reforma|viaje|moto|curso|cocina))?':
      'mil|mill[oó]n|millones',
  r'(?:io )?ho (?:speso|pagato) ¤(?: (?:per|in) (?:(?:la|il|una|un) )?'
          '(?:macchina|auto|casa|viaggio|moto|corso|cucina))?':
      r'mila|mille|milion[ei]|mln\.?',
  "j'ai (?:payé|dépensé) ¤(?: (?:pour|dans) (?:(?:la|le|une|un|ma|mon) )?"
          '(?:voiture|maison|cuisine|moto|voyage|cours))?':
      'mille|millions?',
  r'(?:(?:ich )?(?:habe|hab) )?(?:(?:heute|gestern) )?¤ '
          '(?:fur (?:(?:das|die|den|ein|eine|einen) )?'
          '(?:auto|haus|kuche|motorrad|reise|kurs) )?'
          '(?:bezahlt|gezahlt|ausgegeben)':
      r'tausend|tsd\.?|million(?:en)?|mio\.?|mln\.?',
  r'(?:wydał[ea]m|zapłacił[ea]m) ¤(?: (?:na|za) '
          '(?:samochód|auto|dom|kuchnię|motocykl|podróż|kurs|mieszkanie|remont))?':
      r'tys\.?|tysi\p{L}+|milion\p{L}*|mln\.?',
  '(?:saya |aku )?(?:bayar|membayar) ¤'
          '(?: untuk (?:mobil|rumah|dapur|motor|perjalanan|kursus))?':
      r'ribu|rb\.?|juta|jt\.?',
};
const _when =
    "(?:hoje|ontem|hoy|ayer|oggi|ieri|aujourd'hui|hier|heute|gestern|"
    'dzis|dziś|dzisiaj|wczoraj|hari ini|kemarin)';
final _closed = [
  for (final MapEntry(key: sentence, value: sizes) in _sentences.entries)
    (
      RegExp('^(?:$_when,? )?(?:$sentence)(?:,? $_when)?\$', unicode: true),
      _re('^(?:$sizes)\$'),
    ),
];

// The Latin size words of a text, each as it is written.
final _sizeWords = _re('(?<!\\p{L})(?:$_read|$_larger|$_itThousand)$_end');
bool _closedWith(String around, String text) => _closed.any(
  (c) =>
      c.$1.hasMatch(around) &&
      _sizeWords.allMatches(text).every((m) => c.$2.hasMatch(m[0]!)),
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
  return s != null && _closedWith(s, text);
}

/// The sum of [text] stands beside a size, understood or not.
bool captureHasSize(String text) {
  final read = readSizeWords(text);
  return read.unclear || read.text != text;
}

String _digits(double v) =>
    v.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
