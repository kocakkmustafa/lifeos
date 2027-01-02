/// Whole texts that are clear although a single word in them is not.
///
/// "nap", "toplam", "koydum", "costing me" or a second number are open words:
/// beside any other word they may mean something else. Here they count only
/// when the WHOLE text of the person is one closed shape: no other clause, no
/// joining word, no second statement. [captureReadWhole] decides that once, on
/// the text as it was written, for every reader (the quick entry and the story
/// card); in every other case all functions of this file answer as if it did
/// not exist.
library;

import 'dart:async' show Zone, runZoned;

import 'package:lifeos/domain/compute/quick_capture_in_words.dart';
import 'package:lifeos/domain/compute/quick_capture_others_pay.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show captureFold;
import 'package:lifeos/domain/compute/quick_capture_received.dart';
import 'package:lifeos/domain/compute/quick_capture_sizes.dart';
import 'package:lifeos/domain/compute/quick_capture_spelled.dart'
    show readSpelledNumbers;
import 'package:lifeos/domain/compute/quick_capture_told.dart';
import 'package:lifeos/domain/text/circumflex_mark.dart';

const Symbol _key = #lifeos.captureReadWhole;

/// Runs [read] on [typed], the whole text of the person. Parts of it that are
/// read inside keep the decision of the outermost call.
T captureReadWhole<T>(String typed, T Function() read) =>
    _readWhole(joinedCircumflex(typed), read);

T _readWhole<T>(String text, T Function() read) => Zone.current[_key] != null
    ? read()
    : runZoned(
        read,
        zoneValues: {
          _key: (
            shape: _isShape(text),
            told: _toldOf(text),
            read: text.trim().isNotEmpty,
            across:
                captureOthersPayAcross(text) && captureOneSum(text) ||
                captureCameBehindComma(text),
            cutOff: captureReceivesAcross(text),
            inWords: captureSumInWordsOf(text),
            sized: captureSizeShape(text),
            leftOver: CaptureLeftOver(text),
          ),
        },
      );

typedef _Decided = ({
  bool shape,
  CaptureTold? told,
  bool read,
  bool across,
  bool cutOff,
  CaptureSumInWords? inWords,
  bool sized,
  CaptureLeftOver leftOver,
});
_Decided? get _decided => Zone.current[_key] as _Decided?;
bool get _on => _decided?.shape ?? false;

CaptureTold? _toldOf(String text) =>
    captureToldOf(text) ??
    (captureReceivedShape(text) ? CaptureTold.cameIn : null);

/// Who paid, when the whole text is one of the sentences that tell it.
CaptureTold? get captureTold => _decided?.told;

/// The same for [part], where no whole text is being read: then it stands
/// for itself ("recebi 300 euros ontem", looked at once more).
CaptureTold? captureToldIn(String part) =>
    _decided == null && captureReceivedShape(part)
    ? CaptureTold.cameIn
    : captureTold;

/// [part] would be sure if it stood alone, but the whole text says more.
bool captureSureOnlyAlone(String part) =>
    _decided != null &&
    (_decided!.cutOff ||
        captureSizeShape(part) && captureSizeOpen(part) ||
        captureTold == null &&
            (captureReceivedShape(part) ||
                captureToldOf(part) == CaptureTold.open));

/// The whole text, when it is one closed sentence with its sum in words.
CaptureSumInWords? get captureSumInWords => _decided?.inWords;

/// A whole text of the person is being read.
bool get captureReadsWhole => _decided?.read ?? false;

/// Somebody else paid what [part] of the text says: no sure expense.
bool captureSomeoneElsePaid(String part) =>
    _decided != null &&
    _decided!.read &&
    (_decided!.across || captureOthersPay(part));

/// [amount] is only a piece of a longer number in the whole text of the person,
/// however that was cut into parts, or in the [part] it was read from: never a
/// sure sum.
bool captureAmountBroken(double? amount, String part) {
  final decided = _decided;
  if (amount == null || decided == null) return false;
  part = joinedCircumflex(part);
  return decided.leftOver.has(amount) ||
      part.trim() != decided.leftOver.whole.trim() &&
          CaptureLeftOver(
            captureListItem(part, decided.leftOver.whole),
          ).has(amount);
}

/// The sum of [part] is written with a size ("25 mil euros") and the whole text
/// is none of the sentences that make it sure.
bool captureSizeOpen(String part) =>
    captureHasSize(part) &&
    !(_decided?.sized ?? captureSizeShape(part)) &&
    captureToldIn(part) != CaptureTold.cameIn;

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
String? captureClearNap(String raw) => _on ? _napOf(raw) : null;

String? _napOf(String raw) {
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
double? captureClearCups(String raw) => _on ? _cupsOf(raw) : null;

double? _cupsOf(String raw) {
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
    _on && _biCup.hasMatch(_plain(raw)) ? raw.replaceFirst(_bi, 'bir') : raw;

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
bool captureClearSpent(String raw) => _on && _isWhole(_spent, raw);

/// "3 elbise sattım, toplam 720 lira": the total of one sale and nothing else.
bool captureClearSold(String raw) => _on && _isWhole(_sold, raw);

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
bool captureClearRenewal(String raw) => _on && _isWhole(_renewed, raw);

final _moved = _whole(
  '(?:the |my |our |freelance )?(?:invoice|payment|rent) '
  '(?:(?:has )?(?:finally|just)|has) '
  '(?:cleared|came through|came in|come in|arrived|landed):? $_sum',
);

/// "Freelance invoice finally cleared: 600 dollars": it does not say which way
/// the money went.
bool captureClearMoved(String raw) => _on && _isWhole(_moved, raw);

bool _isShape(String text) =>
    _napOf(text) != null ||
    _cupsOf(text) != null ||
    _biCup.hasMatch(_plain(text)) ||
    [_spent, _sold, _renewed, _moved].any((s) => _isWhole(s, text));
