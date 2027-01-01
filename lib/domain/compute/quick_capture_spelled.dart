/// Hızlı kayıtta yazıyla ve parça parça söylenen sayılar (TR + EN).
///
/// "beş bin 250 TL", "$5k", "5 lira 50 kuruş", "bir buçuk saat", "an hour and
/// a half" tek sayıdır; rakamla yazılır ki sonraki kurallar yalnız bir
/// parçasını okumasın. Birbirine eklenemeyen sayılar ("fifty 5 dollars")
/// UYDURULMAZ: `unclear` true döner ve miktar sorulur.
library;

import 'package:lifeos/domain/compute/quick_capture_clear.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show captureFold;
import 'package:lifeos/domain/compute/quick_capture_sizes.dart';

const _trWords = {
  'bir': 1,
  'iki': 2,
  'uc': 3,
  'dort': 4,
  'bes': 5,
  'alti': 6,
  'yedi': 7,
  'sekiz': 8,
  'dokuz': 9,
  'on': 10,
  'yirmi': 20,
  'otuz': 30,
  'kirk': 40,
  'elli': 50,
  'altmis': 60,
  'yetmis': 70,
  'seksen': 80,
  'doksan': 90,
  'yuz': 100,
  'bin': 1000,
  'milyon': 1000000,
};

const _enWords = {
  'a': 1,
  'an': 1,
  'one': 1,
  'two': 2,
  'three': 3,
  'four': 4,
  'five': 5,
  'six': 6,
  'seven': 7,
  'eight': 8,
  'nine': 9,
  'ten': 10,
  'eleven': 11,
  'twelve': 12,
  'thirteen': 13,
  'fourteen': 14,
  'fifteen': 15,
  'sixteen': 16,
  'seventeen': 17,
  'eighteen': 18,
  'nineteen': 19,
  'twenty': 20,
  'thirty': 30,
  'forty': 40,
  'fifty': 50,
  'sixty': 60,
  'seventy': 70,
  'eighty': 80,
  'ninety': 90,
  'hundred': 100,
  'thousand': 1000,
  'million': 1000000,
};

/// Rakamdan sonra gelen büyüklük sözcükleri.
const _sizes = {
  'bin': 1000,
  'thousand': 1000,
  'grand': 1000,
  'k': 1000,
  'milyon': 1000000,
  'million': 1000000,
  'm': 1000000,
};

/// Sizes said as a word: a part of one is no whole one ("yarım milyon").
const _wordSizes = {'bin', 'thousand', 'milyon', 'million'};

const _fractions = {'½': 0.5, '¼': 0.25, '¾': 0.75};

const _moneyWord =
    r'tl|try|lira\p{L}*|dolar\p{L}*|euro\p{L}*|avro\p{L}*|dollars?|bucks?|usd|'
    r'eur|gbp|pounds?|sterlin|quid|liras|yen|yuan|rupees?|rupi|zlot\p{L}*|'
    r'korun\p{L}*|forint\p{L}*|francs?|frang\p{L}*|frank|pesos?|kron\p{L}*';

/// Yeri söyleyen sözcük para adından önce gelir: "two hundred Canadian
/// dollars", "yüz Kanada doları".
final _place = RegExp(
  r'^(?:australian|aussie|canadian|american|us|singapore|swiss|mexican|'
  r'turkish|british|avustralya|kanada|amerikan|abd|singapur|isvicre|ingiliz|'
  r'korean|kore|japanese|japon|czech|cek|meksika|indian|hint|swedish|isvec|'
  r'norwegian|norvec|danish|danimarka)$',
  // "Japon yeni", "Kore wonu": yalnız yeriyle para.
);
const _twoWordPlaces = {
  'new zealand', 'hong kong', 'yeni zelanda', //
};
const _centWord = r'kurus\p{L}*|kr|sent|cents?';
const _measureWord =
    r'saat\p{L}*|sa|dk|dakika\p{L}*|dakka|saniye\p{L}*|sn|hours?|hrs?|h|minutes?|'
    r'mins?|seconds?|secs?|bardak|fincan|kupa|sise|litre|lt|ml|cl|kilo|kg|km|'
    r'adim\p{L}{0,3}|kahve|cay|espresso|glass(?:es)?|cups?|mugs?|shots?|bottles?|'
    r'lattes?|americanos?|cappuccinos?|macchiatos?|mochas?|cortados?|flat|'
    r'lit(?:er|re)s?|steps?|coffees?|teas?|espressos?|kilos?|miles?';
final _money = RegExp('^(?:$_moneyWord|$_centWord)\$', unicode: true);
final _unit = RegExp('^(?:$_measureWord)\$', unicode: true);
final _span = RegExp(r'^(?:gun|hafta|ay|yil|days?|weeks?|months?|years?)$');
final _moodBefore = RegExp(
  r'^(?:mood|moral\p{L}*|hal\p{L}*|mod\p{L}{0,2})$',
  unicode: true,
);
final _moodLink = RegExp(r'^(?:score|level|rating|is|was|as|down|puani|:|=)$');
final _token = RegExp(r'\p{L}+|\d+(?:[.,]\d+)*|\S', unicode: true);
final _plain = RegExp(r'^\d+(?:[.,]\d{1,2})?$');

String _write(double v) {
  final s = v.toStringAsFixed(4);
  return s.replaceFirst(RegExp(r'\.?0+$'), '');
}

class _Reader {
  _Reader(this.source) {
    final folded = captureFold(source);
    tokens = _token.allMatches(folded).toList();
    words = [for (final t in tokens) t[0]!];
  }

  final String source;
  late final List<RegExpMatch> tokens;
  late final List<String> words;
  bool unclear = false;

  String at(int i) => i >= 0 && i < words.length ? words[i] : '';
  bool isDigits(int i) => RegExp(r'^\d').hasMatch(at(i));
  bool glued(int i) =>
      i > 0 && i < tokens.length && tokens[i - 1].end == tokens[i].start;

  /// Yazıyla sayı: (değer, sonraki sözcük, tutarsız mı). Sayı yoksa null.
  (double, int, bool)? spelled(int from, Map<String, int> table) {
    var total = 0;
    var group = 0;
    var scale = 1 << 40;
    var room = 1000; // eklenebilecek parçanın üst sınırı
    var i = from;
    var clash = false;
    while (i < words.length) {
      final word = at(i);
      if (word == '-' && glued(i) && i > from && table.containsKey(at(i + 1))) {
        i++;
        continue;
      }
      if (table == _enWords &&
          word == 'and' &&
          i > from &&
          room == 100 &&
          (table[at(i + 1)] ?? 1000) < 100 &&
          at(i + 1) != 'a') {
        i++;
        continue;
      }
      final v = table[word];
      if (v == null || (i > from && (word == 'a' || word == 'an'))) break;
      if (v >= 1000) {
        if (v >= scale || (table == _enWords && group == 0)) {
          clash = true;
          break;
        }
        total += (group == 0 ? 1 : group) * v;
        scale = v;
        group = 0;
        room = 1000;
        if (table == _enWords) room = 100;
      } else if (v == 100) {
        // "twelve hundred dollars" 1200'dür; "twenty hundred" değildir.
        final teens =
            table == _enWords &&
            total == 0 &&
            group > 10 &&
            group < 100 &&
            group % 10 != 0;
        if ((group > 9 && !teens) || (table == _enWords && group == 0)) {
          clash = true;
          break;
        }
        group = (group == 0 ? 1 : group) * 100;
        room = 100;
      } else {
        // Binden sonra yüzler basamağı da gelebilir ("two thousand five hundred").
        final hundreds = v < 10 && group == 0 && at(i + 1) == 'hundred';
        if (v >= room && !hundreds) {
          clash = true;
          break;
        }
        group += v;
        room = v >= 20 || (v == 10 && table == _trWords) ? 10 : 1;
        if (hundreds) room = 1000;
      }
      i++;
    }
    if (i == from) return null;
    return ((total + group).toDouble(), i, clash);
  }

  /// "three quarters of an hour", "a quarter of an hour", "çeyrek saat".
  (double, int, bool, bool)? _quarter(int i) {
    var k = i;
    var count = 1;
    if (const {'a', 'one', 'bir'}.contains(at(k))) {
      k++;
    } else if (at(k) == 'three' || at(k) == 'uc') {
      k++;
      count = 3;
    }
    if (at(k) == '-') k++;
    if (!const {'quarter', 'quarters', 'ceyrek'}.contains(at(k))) return null;
    k++;
    if (at(k) == 'of') k++;
    if (at(k) == 'an' || at(k) == 'a') k++;
    // "a quarter of a million dollars": the size is read with it.
    if (_wordSizes.contains(at(k))) return (count / 4, k, false, true);
    // "çeyrek altın", "a quarter past nine": miktar değil.
    // "seven and three quarter hours": bütün saatler kaybolmasın, sorulur.
    final more = at(i - 1) == 'and' && _number(i - 2);
    return _unitAt(k) ? (count / 4, k, more, true) : null;
  }

  /// [i]'den başlayan sayı ifadesi: (değer, son, tutarsız, sözcük mü).
  (double, int, bool, bool)? phrase(int i) {
    final frac = _fractions[at(i)];
    if (frac != null) return (frac, i + 1, false, true);
    if (at(i) == 'yarim') return (0.5, i + 1, false, true);
    if (_quarter(i) case final q?) return q;
    if (at(i) == 'half' && (at(i + 1) == 'a' || at(i + 1) == 'an')) {
      return (0.5, i + 2, false, true);
    }
    if (isDigits(i)) {
      if (at(i + 1) == '/' && glued(i + 1) && glued(i + 2)) {
        final a = int.tryParse(at(i));
        final b = int.tryParse(at(i + 2));
        if (a == null || b == null || a >= b || b > 8) return null;
        return (a / b, i + 3, false, true);
      }
      if (!_plain.hasMatch(at(i))) return null;
      var v = double.parse(at(i).replaceAll(',', '.'));
      var end = i + 1;
      var changed = false;
      final half = _fractions[at(end)];
      if (half != null && glued(end)) return (v + half, end + 1, false, true);
      final size = _sizes[at(end)];
      final letter = at(end).length == 1;
      if (size != null && (!letter || (glued(end) && _bigLetter(i, end)))) {
        v *= size;
        end++;
        changed = true;
        // "5 bin 250 TL"
        final tail = RegExp(r'^\d{1,3}$').hasMatch(at(end))
            ? double.parse(at(end))
            : null;
        if (tail != null && !letter && _isUnit(end + 1)) {
          v += tail;
          end++;
        } else if (!letter) {
          final rest =
              spelled(end, _trWords) ??
              (at(end) == 'a' ? null : spelled(end, _enWords));
          if (rest != null && rest.$1 < size && _isUnit(rest.$2)) {
            return (v + rest.$1, rest.$2, rest.$3, true);
          }
        }
      }
      return (v, end, false, changed);
    }
    for (final table in [_trWords, _enWords]) {
      var start = i;
      // "on" İngilizcede edattır.
      if (table == _trWords &&
          at(i) == 'on' &&
          (_enWords.containsKey(at(i + 1)) || _onBehindSum(i))) {
        continue;
      }
      final s = spelled(start, table);
      if (s == null) continue;
      // "beş bin 250 TL"
      // (tek başına "bin" Almanca bir fiildir de: "bin 3 km gelaufen")
      if (s.$1 >= 1000 &&
          s.$2 > i + 1 &&
          s.$1 % 1000 == 0 &&
          RegExp(r'^\d{1,3}$').hasMatch(at(s.$2)) &&
          _isUnit(s.$2 + 1)) {
        return (s.$1 + double.parse(at(s.$2)), s.$2 + 1, s.$3, true);
      }
      return (s.$1, s.$2, s.$3, true);
    }
    return null;
  }

  /// "spent 25 € on the car": the sum stands before the sign, so this "on" is
  /// the English word and not the Turkish ten ("25 ₺ on kuruş" stays ten).
  bool _onBehindSum(int i) =>
      RegExp(r'^[$€₺£]$').hasMatch(at(i - 1)) &&
      (isDigits(i - 2) || _wordSizes.contains(at(i - 2))) &&
      !_isUnit(i + 1) &&
      !_trWords.containsKey(at(i + 1));

  /// "5k", "5M": yalnız para ya da adım yanında büyüklüktür.
  bool _bigLetter(int number, int letter) {
    final signed = RegExp(r'^[$€₺£]$').hasMatch(at(number - 1));
    if (at(letter) == 'm') return signed;
    return signed ||
        _money.hasMatch(at(letter + 1)) ||
        RegExp(r'^(?:adim|steps?)').hasMatch(at(letter + 1));
  }

  /// "flat" yalnız "flat white" içinde ölçüdür ("got a flat tire" değil).
  bool _unitAt(int i) =>
      _unit.hasMatch(at(i)) &&
      (at(i) != 'flat' || at(i + 1).startsWith('white'));

  bool _moneyAt(int i) =>
      (_twoWordPlaces.contains('${at(i)} ${at(i + 1)}') &&
          _money.hasMatch(at(i + 2))) ||
      _money.hasMatch(at(i)) ||
      (_place.hasMatch(at(i)) &&
          (_money.hasMatch(at(i + 1)) ||
              RegExp(r'^(?:yeni|won)').hasMatch(at(i + 1))));

  bool _isUnit(int i) =>
      _moneyAt(i) || _unitAt(i) || RegExp(r'^[$€₺£]$').hasMatch(at(i));

  /// "Mood a bit low", "moralim iki gündür bozuk": sözcük puan değildir.
  bool _endsMood(int i, int end) =>
      isDigits(i) ||
      (at(i) != 'a' &&
          at(i) != 'an' &&
          RegExp(
            r'^(?:|[^\p{L}\d]|bugun|today|tonight|out|bucuk)$',
            unicode: true,
          ).hasMatch(at(end)));

  /// "mood four", "mood is a five", "put my mood down as four".
  bool _afterMood(int i) {
    var k = i - 1;
    while (k > i - 4 && _moodLink.hasMatch(at(k))) {
      k--;
    }
    return _moodBefore.hasMatch(at(k));
  }

  bool _number(int i) =>
      isDigits(i) ||
      at(i) != 'a' &&
          at(i) != 'an' &&
          (_trWords.containsKey(at(i)) || _enWords.containsKey(at(i)));

  /// "yedi sekiz saat", "six or seven hours": hangisi olduğu belli değil.
  bool _range(int i, int end) {
    if (!_moneyAt(end) && !_unitAt(end)) return false;
    final before = at(i - 1);
    if (before == 'or' ||
        before == 'to' ||
        before == 'veya' ||
        before == 'ila' ||
        before == 'ile' ||
        before == 'bucuk' ||
        (before == 'and' && at(i - 3) == 'between')) {
      return _number(i - 2);
    }
    if (before == 'da' && at(i - 2) == 'ya') return _number(i - 3);
    if (isDigits(i) || !_unitAt(end)) return false;
    if (before == '-') return glued(i) && _number(i - 2);
    // "on two hours of sleep": edat.
    if (before == 'on' && _enWords.containsKey(at(i))) return false;
    return !isDigits(i - 1) && _number(i - 1);
  }

  String read() {
    final out = StringBuffer();
    var copied = 0;
    var i = 0;
    while (i < words.length) {
      final p = phrase(i);
      if (p == null) {
        i++;
        continue;
      }
      var (value, end, clash, spelledOut) = p;
      final single = end == i + 1 && value == 1;
      if (at(end) == 'bucuk') {
        value += 0.5;
        end++;
        spelledOut = true;
      } else if (at(end) == 'and' &&
          at(end + 1) == 'a' &&
          at(end + 2) == 'half') {
        value += 0.5;
        end += 3;
        spelledOut = true;
      } else if (at(end) == 'and' && at(end + 1) == 'half') {
        value += 0.5;
        end += 2;
        spelledOut = true;
      }
      // "iki buçuk bin lira", "half a million dollars".
      if (value % 1 != 0 && spelledOut && _wordSizes.contains(at(end))) {
        value *= _sizes[at(end)]!;
        end++;
        if (_number(end)) clash = true;
      }
      // "10 A\$" Avustralya dolarıdır, "bir dolar" değil.
      final money =
          _moneyAt(end) ||
          // "a $120 jacket": işaret sonraki sayınındır.
          (at(end) == r'$' &&
              !isDigits(end + 1) &&
              (isDigits(i) || !glued(end)));
      final before = at(i - 1);
      final signBefore =
          RegExp(r'^[$€₺£]$').hasMatch(before) ||
          before == 'usd' ||
          before == 'eur' ||
          before == 'try';
      final next =
          money ||
          _unitAt(end) ||
          signBefore ||
          (_span.hasMatch(at(end)) && !single) ||
          (_afterMood(i) && _endsMood(i, end));
      if (!next) {
        // "two $50 shirts": tanesi mi, hepsi mi, belli değil.
        if (!single &&
            RegExp(r'^[$€₺£]$').hasMatch(at(end)) &&
            isDigits(end + 1) &&
            // "dinner for two $80", "at five $50": tane değil.
            !RegExp(r'^(?:for|of|at|by|in|on|us)$').hasMatch(before) &&
            _enWords.containsKey(at(i))) {
          unclear = true;
        }
        i++;
        continue;
      }
      // Hemen önünde eklenemeyen başka bir sayı: "fifty 5 dollars".
      final joined = before == 'and' || before == '-' ? at(i - 2) : before;
      // "Ahmet'ten 500 lira": ek, sayı değil.
      final suffix =
          before == 'ten' && RegExp('[\u2019\x27]').hasMatch(at(i - 2));
      final loose =
          money &&
              !suffix &&
              !(before == '-' && !glued(i)) &&
              // "half million dollars": not a whole one.
              (value >= 1000 &&
                  !isDigits(i) &&
                  const {
                    'half',
                    'quarter',
                    'yarim',
                    'ceyrek',
                  }.contains(before)) ||
          money &&
              !suffix &&
              !(before == '-' && !glued(i)) &&
              (_trWords.containsKey(joined) &&
                      (joined != 'bir' || (spelledOut && value < 10)) ||
                  _enWords.containsKey(joined) &&
                      joined != 'a' &&
                      joined != 'an' ||
                  (before == 'on' && _enWords.containsKey(at(i))));
      if (clash || loose || _range(i, end)) {
        unclear = true;
        i = end;
        continue;
      }
      if (spelledOut) {
        out
          ..write(source.substring(copied, tokens[i].start))
          ..write(_write(value));
        copied = tokens[end - 1].end;
      }
      i = end;
      // "eight dollars fifty": sondaki sayı kuruştur.
      if (money &&
          RegExp('^(?:$_moneyWord)\$', unicode: true).hasMatch(at(end))) {
        final c = at(end + 1) == 'on'
            ? null
            : spelled(end + 1, _enWords) ?? spelled(end + 1, _trWords);
        if (c != null &&
            !c.$3 &&
            c.$1 >= 10 &&
            c.$1 < 100 &&
            (const {'', '.', '!'}.contains(at(c.$2)) ||
                // "two pounds fifty for apples"; "20 dollars thirty for" değil.
                (const {'pound', 'pounds', 'quid'}.contains(at(end)) &&
                    const {'on', 'for', 'at'}.contains(at(c.$2))))) {
          out
            ..write(source.substring(copied, tokens[end + 1].start))
            ..write(_write(c.$1));
          copied = tokens[c.$2 - 1].end;
          i = c.$2;
        }
      }
    }
    out.write(source.substring(copied));
    return out.toString();
  }
}

RegExp _re(String s) => RegExp(s, caseSensitive: false, unicode: true);

// "slept from 11pm to 6am": saat aralığı.
final _ampmRange = _re(
  r'(?<!\d)(1[0-2]|[1-9])(?::([0-5]\d))?\s*([ap])\.?m\.?\s*(?:-|–|to|till|until)\s*'
  r'(1[0-2]|[1-9])(?::([0-5]\d))?\s*([ap])\.?m(?!\p{L})',
);
String _clock(String hour, String? minute, String half) {
  final h = int.parse(hour) % 12 + (half.toLowerCase() == 'p' ? 12 : 0);
  return '${'$h'.padLeft(2, '0')}:${minute ?? '00'}';
}

// "ikiyüz elli", "onbeş bin": Turkish number words written together.
const _trPart =
    r'(?:b[iİ]r|[iİ]k[iİ]|[üu][çc]|d[öo]rt|be[şs]|alt[ıiI](?!m)|yed[iİ]|sek[iİ]z|'
    r'dokuz|on|y[iİ]rm[iİ]|otuz|k[ıiI]rk|ell[iİ]|altm[ıiI][şs]|yetm[iİ][şs]|'
    r'seksen|doksan|y[üu]z|b[iİ]n)';
final _trGlued = _re('(?<!\\p{L})(?:$_trPart){2,}(?=(?:bu[çc]uk)?(?!\\p{L}))');
final _trOne = _re(_trPart);
String _ungluedTr(String raw) => raw.replaceAllMapped(
  _trGlued,
  (m) => _trOne.allMatches(m[0]!).map((p) => p[0]!).join(' '),
);

const _joiner = r'\s*(?:,|&|\bve\b|\band\b)?\s*';
const _cents = r'(?:kuruş(?:a|luk)?|kurus(?:a|luk)?|kr|sent|cents?)(?!\p{L})';
const _major =
    r'(?:tl|try|liras?|dolar|euros?|avro|dollars?|bucks?|usd|eur|pounds?|quid|'
    r'sterlin)(?!\p{L})';
const _paidOrEnd =
    r"(?=\s*[.!]?\s*$|(?<=(?:pounds?|quid)\s+\d{2})\s+(?:on|for|at)\s|\s+(?:verdim|ödedim|odedim|tuttu|harcadım|harcadim|gitti|bayıldım)|"
    r"\s+(?:a|per|every|each)\s+(?:month|year|week|day)(?!\p{L})|\s+(?:monthly|yearly|weekly)(?!\p{L}))";
// "1.250 lira 50 kuruş": ayraçlı sayı bütün okunur.
const _whole = r'(?<![\d.,])(\d{1,3}(?:[.,]\d{3})+|\d+)';
final _moneyTail = _re('$_whole\\s*($_major)$_joiner(\\d{1,2})\\s*$_cents');
final _signTail = _re(
  // "€25 cents" and "€2,5 cents" are no 2.05: something has to part the two numbers.
  '([\$€₺£])\\s*$_whole$_joiner(?<!\\d|\\d[.,])(\\d{1,2})\\s*$_cents',
);
final _looseTail = _re('$_whole\\s*($_major)\\s+(\\d{2})$_paidOrEnd');
final _looseBeside = _re('\\d\\s*$_major\\s+\\d{2}\\s+(?:on|for|at)\\s');
// "3€50": the sign stands where the point would.
final _signInside = _re(r'(?<![\d.,])(\d{1,6})([€£₺$])(\d{2})(?![\d.,]*\d)');
// "1'250 euros": the Swiss way to group thousands.
final _apostrophes = _re(r"(?<![\d.,'’])(\d{1,3})((?:['’]\d{3})+)(?!\d)");
// "1h30", "2h 05": minutes behind the hours without their own unit.
final _hourGlued = _re(
  r'(?<![\d.,\p{L}])(\d{1,2})\s?h\s?([0-5]\d)(?!\d|[.,:]\d|\s*(?:dk|dak|dakika|minutes?|mins?|m|km|h|k)(?!\p{L}))',
);
// "3 point 5 km", "3 virgül 5 litre".
final _pointWord = _re(
  r'(?<![\d.,])(\d+)\s+(?:point|virgül|virgul|nokta)\s+(\d{1,2})(?![\d.,]*\d)',
);
final _hourWord = r'(?:saat|sa|hours?|hrs?|h)(?!\p{L})';
final _hourHalf = _re(
  '(?<![\\d.,])(\\d+)\\s*($_hourWord)\\s+(?:and\\s+(?:a\\s+)?half|bu[çc]uk)(?!\\p{L})',
);
final _literHalf = _re(
  r'(?<![\d.,])(\d+)\s*(lit(?:er|re)s?|cups?|glass(?:es)?)\s+and\s+a\s+half(?!\p{L})',
);
final _hourTail = _re(
  '(?<![\\d.,])(\\d+)\\s*($_hourWord)\\s+(\\d{1,2})'
  r'(?=\s*[.!]?\s*$|\s+(?:ko[sş]tum|y[uü]r[uü]d[uü]m|uyudum|y[uü]zd[uü]m))',
);
final _hourAnd = _re(
  '(\\d+)\\s*($_hourWord)\\s*(?:,|&|\\bve\\b|\\band\\b)\\s*'
  r'(\d{1,2})\s*(dk|dakika|minutes?|mins?|m)(?!\p{L})',
);
// "18:30 h" bir saattir, süre değil.
final _clockHours = _re(
  r'(?<!\d)(\d):([0-5]\d)\s*(?:saat|sa|hours?|hr)(?!\p{L})',
);

/// "5 lira, elli kuruş" / "1 hour and 15 minutes" tek miktardır: içindeki
/// ayırıcı parçayı bölmez. Konumlar [raw] içindedir.
List<(int, int)> captureJoinedAmounts(String raw) {
  final folded = captureFold(raw);
  const n = r'(?:\d{1,2}|[a-z]+(?:[ -][a-z]+)?)';
  final money = RegExp(
    '(?:(?<![a-z])(?:$_moneyWord)|[\$€₺£]\\s*\\d+)'
    '\\s*(?:,|&|ve |and )\\s*$n\\s+(?:$_centWord)(?![a-z])',
    unicode: true,
  );
  final hours = RegExp(
    '(?<![a-z])(?:saat|hours?|hrs?|h)\\s*(?:,|&|ve |and )\\s*'
    '(?:$n\\s*(?:dk|dakika|minutes?|mins?)(?![a-z])|(?:a )?half(?![a-z]))',
  );
  return [
    for (final re in [money, hours])
      for (final m in re.allMatches(folded)) (m.start, m.end),
  ];
}

/// [raw] metnindeki yazıyla ve parça parça sayıları rakamla yazar.
({String text, bool unclear}) readSpelledNumbers(String raw) {
  final sized = readSizeWords(raw);
  final r = _Reader(_ungluedTr(captureClearCup(sized.text)));
  var s = r.read();
  String cents(String major, String minor) =>
      '${major.replaceAll(RegExp('[.,]'), '')}.${minor.padLeft(2, '0')}';
  s = s
      .replaceAllMapped(
        _ampmRange,
        (m) => '${_clock(m[1]!, m[2], m[3]!)}-${_clock(m[4]!, m[5], m[6]!)}',
      )
      .replaceAllMapped(
        _apostrophes,
        (m) => '${m[1]}${m[2]!.replaceAll(RegExp("['’]"), '')}',
      )
      .replaceAllMapped(_signInside, (m) => '${m[2]}${m[1]}.${m[3]}')
      .replaceAllMapped(_pointWord, (m) => '${m[1]}.${m[2]}')
      .replaceAllMapped(_hourGlued, (m) => '${m[1]} h ${int.parse(m[2]!)} dk')
      .replaceAllMapped(_moneyTail, (m) => '${cents(m[1]!, m[3]!)} ${m[2]}')
      .replaceAllMapped(_signTail, (m) => '${m[1]}${cents(m[2]!, m[3]!)}')
      .replaceAllMapped(_looseTail, (m) => '${cents(m[1]!, m[3]!)} ${m[2]}')
      .replaceAllMapped(_literHalf, (m) => '${m[1]}.5 ${m[2]}')
      .replaceAllMapped(_hourHalf, (m) => '${m[1]}.5 ${m[2]}')
      .replaceAllMapped(_hourAnd, (m) => '${m[1]} ${m[2]} ${m[3]} ${m[4]}')
      .replaceAllMapped(_hourTail, (m) => '${m[1]} ${m[2]} ${m[3]} dk')
      .replaceAllMapped(
        _clockHours,
        (m) => '${int.parse(m[1]!) * 60 + int.parse(m[2]!)} dk',
      );
  // "20 dollars 30 for lunch": sent mi, başka bir sayı mı? Sorulur.
  return (
    text: s,
    unclear: sized.unclear || r.unclear || _looseBeside.hasMatch(s),
  );
}
