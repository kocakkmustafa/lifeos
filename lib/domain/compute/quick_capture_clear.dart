/// Whole sentences that are clear although a single word in them is not.
///
/// "nap", "toplam", "koydum", "costing me" or a second number are open words:
/// beside any other word they may mean something else ("took a nap 2 hours
/// before work", "komisyon toplam 30 lira"). Here they count only when EVERY
/// word of the sentence stands in a closed shape. One word more, and the
/// sentence is read as if this file did not exist; another clause beside it,
/// and it is asked ([captureClearInPart]).
library;

import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show captureFold, splitCaptureSegments;
import 'package:lifeos/domain/compute/quick_capture_spelled.dart'
    show readSpelledNumbers;

const _when =
    '(?:today|yesterday|tonight|last night|earlier today|'
    'this (?:morning|afternoon|evening)|'
    'bugun|dun|(?:bu|dun) (?:sabah|aksam|gece))';
const _sum =
    r'(?:[₺$€£] ?\d[\d.,]*k?|\d[\d.,]*k? ?(?:dollars?|bucks|usd|euros?|eur|'
    r'pounds?|gbp|quid|dolar|lira|tl|try|[₺$€£]))';
const _sumWorth =
    '(?:$_sum|'
    r'\d[\d.,]*k? ?(?:lira|tl)lik)';
const _clock = r'(?:\d{1,2}(?::\d{2})? ?[ap]m|\d{1,2}:\d{2})';
const _clockTr =
    r"saat \d{1,2}(?:[:.]\d{2})?(?:['’]? ?[dt][ae])?(?: (?:gibi|civari))?";

/// [shape] and nothing else, but for one word that says when.
RegExp _whole(String shape) =>
    RegExp('^(?:$shape|$_when,? (?:$shape)|(?:$shape) $_when)\$');

/// The groups of [m] that were met: a shape stands in it several times.
List<String> _said(RegExpMatch m) => [
  for (var i = 1; i <= m.groupCount; i++) ?m[i],
];

String _plain(String raw) => captureFold(
  raw,
).replaceAll(RegExp(r'\s+'), ' ').replaceAll(RegExp(r'^[ ,;.]+|[ ,;.!]+$'), '');

bool _isWhole(RegExp shape, String raw) =>
    shape.hasMatch(_plain(readSpelledNumbers(raw).text));

// ── A nap with its own length ────────────────────────────────────────────

const _length = r'(\d+(?:[.,]\d+)?)[ -]?(hours?|hrs?|h|minutes?|mins?)';
const _napKind = '(?:(?:short|quick|long|little|power|nice) )?';
const _napTime =
    '(?: (?:at $_clock|just now|after (?:lunch|dinner|work|school)))?';
final _napLengthFirst = _whole(
  '(?:i |we )?took (?:an? )?$_napKind$_length nap$_napTime',
);
final _napLengthLast = _whole(
  '(?:i |we )?took (?:an? )?${_napKind}nap$_napTime for (?:about |around )?'
  '$_length',
);

/// "took a 2 hour nap this afternoon" as "slept 2 hour"; null when a word is
/// left over.
String? captureClearNap(String raw) {
  if (!raw.toLowerCase().contains('nap')) return null;
  final s = _plain(readSpelledNumbers(raw).text);
  final m = _napLengthFirst.firstMatch(s) ?? _napLengthLast.firstMatch(s);
  return m == null ? null : 'slept ${_said(m).join(' ')}';
}

// ── Cups ─────────────────────────────────────────────────────────────────

const _drinkEn = '(?:coffee|espresso|latte|cappuccino|americano|mocha|tea)s?';
const _drinkTr =
    '(?:turk kahvesi|kahve|cay|latte|espresso|americano|cappuccino)';
const _placeTr = '(?:(?:ofiste|evde|iste|okulda|kafede) )?';
final _cupsAtTime = _whole(
  '(?:i |we )?(?:had|drank) (\\d+|an?) (?:cups? of )?$_drinkEn '
  '(?:at|around|before|after) $_clock|'
  '(\\d+) $_drinkEn down since $_clock|'
  '$_placeTr(\\d+) (?:(?:bardak|fincan|kupa) )?$_drinkTr ictim $_clockTr|'
  '$_clockTr $_placeTr(\\d+) (?:(?:bardak|fincan|kupa) )?$_drinkTr ictim',
);

/// The cups of "had two coffees at 10:30": the other number is a clock time.
double? captureClearCups(String raw) {
  final m = _cupsAtTime.firstMatch(_plain(readSpelledNumbers(raw).text));
  if (m == null) return null;
  final n = _said(m).single;
  return n.startsWith('a') ? 1 : double.parse(n);
}

final _biCup = _whole(
  'bi bardak su(?: ictim)?|bi (?:bardak|fincan|kupa) (?:cay|kahve)',
);
final _bi = RegExp(r'(?<!\p{L})bi(?= )', caseSensitive: false, unicode: true);

/// "bi bardak su" with "bi" written out.
String captureClearCup(String raw) =>
    _biCup.hasMatch(_plain(raw)) ? raw.replaceFirst(_bi, 'bir') : raw;

// ── Money ────────────────────────────────────────────────────────────────

const _fuel = '(?:benzin|mazot|yakit) koydum';
const _car = '(?:(?:arabaya|arabama|araca|motora|motoruma) )?';
final _spent = _whole(
  '(?:the |my |our )?(?:(?:car|phone|laptop|bike|roof|house) )?'
  '(?:repairs?|service|trip|dinner|lunch|tickets?|haircut) '
  '(?:ended|wound) up costing me $_sum|'
  '$_car$_sumWorth $_fuel|$_car$_fuel,? $_sum',
);
const _item =
    '(?:elbise|ceket|gomlek|tisort|kazak|ayakkabi|canta|kitap|oyuncak|telefon|'
    'bisiklet|masa|sandalye|koltuk)';
final _sold = _whole(
  '(?:dolaptan |evden )?'
  '(?:(?:\\d+|bir|iki|uc|dort|bes|alti|yedi|sekiz|dokuz|on) )?$_item sat(?:tim|tik),? toplam $_sum'
  '(?: kazan(?:dim|dik))?',
);

/// "the car repair ended up costing me 300 dollars", "arabaya 500 lira benzin
/// koydum": [raw] is one payment and nothing else.
bool captureClearSpent(String raw) => _isWhole(_spent, raw);

/// "3 elbise sattım, toplam 720 lira": the total of one sale and nothing else.
bool captureClearSold(String raw) => _isWhole(_sold, raw);

const _service =
    '(?:icloud|netflix|spotify|youtube|adobe|disney|prime|amazon prime|gym|'
    'spor salonu|gazete)';
const _member = '(?:subscription|membership|plan)';
final _renewed = _whole(
  '(?:my |our )?(?:annual |yearly |monthly )?$_service $_member '
  '(?:just )?renewed,? (?:for )?$_sum|'
  '(?:i |we )?renewed (?:my |our )(?:annual |yearly |monthly )?$_service '
  '$_member,? (?:for )?$_sum|'
  '$_service (?:aylik|yillik) (?:uyelik|abonelik) yenilendi,? $_sum'
  '(?: tek cekim)?|'
  '$_service (?:uyeligine|aboneligine) $_sum gitti yine',
);

/// "my icloud plan renewed for 2.99 dollars": a subscription and nothing else.
bool captureClearRenewal(String raw) => _isWhole(_renewed, raw);

final _sumOnly = RegExp('^$_sum(?: (?:tek cekim|pesin))?\$');

/// "5.499 TL tek çekim": an amount that names no thing of its own.
bool captureSumOnly(String raw) => _isWhole(_sumOnly, raw);

bool _isClear(String raw) =>
    captureClearNap(raw) != null ||
    captureClearCups(raw) != null ||
    captureClearCup(raw) != raw ||
    captureClearSpent(raw) ||
    captureClearSold(raw);

/// Is [clause] clear only by a shape of this file, and only a part of what
/// was said in [text]? The rest may say whose it is, or that it did not
/// happen: then it is asked.
bool captureClearInPart(String clause, String text) =>
    _isClear(clause) && !_isClear(text);

/// The same for a record whose words stand somewhere in [text].
bool captureClearWordsInPart(String words, String text) =>
    !_isClear(text) &&
    text.split(_sentenceEnd).any((sentence) {
      final s = splitCaptureSegments(sentence, englishAnd: true);
      return [
        ...s,
        // "telefon sattım, toplam 720 lira" is one saying in two parts.
        for (var i = 1; i < s.length; i++) '${s[i - 1]}, ${s[i]}',
      ].any((c) => (c.contains(words) || words.contains(c)) && _isClear(c));
    });

final _sentenceEnd = RegExp(r'[.!?;]+\s+|\n');

/// A clause that only this file reads is no record of its own for its
/// neighbours: they are read as if it said nothing.
bool captureClearByShape(String clause) => _isClear(clause);
