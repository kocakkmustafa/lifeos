/// A sum written in words ("six hundred dollars", "altı yüz lira") gives the
/// entry of the same sum in digits.
///
/// Most readers write the sum in digits first; the reader of bills, a dash
/// before the sum and the subscription look at the words as they stand. Two
/// rules bring them together, both decided on the WHOLE text
/// ([captureReadWhole]):
/// - [captureSumInWords]: a few closed sentences are read as the same sentence
///   in digits. Every word has to stand in a list. A sentence added here is a
///   decision of its own.
/// - [captureNamesSumInWords]: any other text goes on as it stands, but is
///   never surer than in digits: where the two answers differ, it is asked.
library;

import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show captureFold;
import 'package:lifeos/domain/compute/quick_capture_spelled.dart'
    show readSpelledNumbers;

/// [text] with its one sum in digits: the words from [start] on are
/// [longer] characters longer than their digits.
class CaptureSumInWords {
  const CaptureSumInWords(this.text, this.digits, this.start, this.longer);

  final String text;
  final String digits;
  final int start;
  final int longer;

  /// The place in [text] of the place [at] in [digits].
  int placeOf(int at) => at <= start ? at : at + longer;
}

const _unit =
    r'(?:dollars?|bucks|usd|euros?|eur|pounds?|gbp|quid|dolar|lira|tl|try)';
const _sum = '\\d+(?:\\.\\d{1,2})? $_unit';
const _when =
    '(?:today|yesterday|this (?:morning|afternoon|evening)|'
    'bugun|dun|(?:bu|dun) (?:sabah|aksam))';

/// [shape] and nothing else, but for one word that says when.
RegExp _whole(String shape) => RegExp(
  '^(?:$shape|$_when,? (?:$shape)|(?:$shape),? $_when)\$',
  unicode: true,
);

/// The same, the word only at the end: in front it would be read as a part of
/// the name of a subscription.
RegExp _named(String shape) =>
    RegExp('^(?:$shape)(?:,? $_when)?\$', unicode: true);

// ── A bill that was paid ─────────────────────────────────────────────────

const _done = '(?:(?:just|finally|already) )?';
const _billEn =
    '(?:the |my |our )?(?:(?:electric|electricity|gas|water|phone|internet|'
    'heating|power|credit card) )?(?:bill|invoice)';
const _billTr =
    '(?:(?:elektrik|su|dogalgaz|internet|telefon|kredi karti) )?'
    'fatura(?:yi|mi|mizi|si|sini)?';
// Without the sum a visit still to come.
const _visit = '(?:haircut|physio|dentist|eye exam)';
const _weekday = '(?:mon|tues|wednes|thurs|fri|satur|sun)day';
const _paidTr = '(?:odedi[mk]|yatirdi[mk])';
final _bills = [
  '(?:i |we )?${_done}paid $_billEn,? $_sum',
  '(?:i |we )?${_done}paid $_sum (?:for|on) $_billEn',
  '$_billTr $_sum $_paidTr',
  '$_billTr $_paidTr $_sum',
  '$_billTr icin $_sum $_paidTr',
  '$_sum $_billTr $_paidTr',
  '(?:the |my |our )?(?:electric|gas|water|phone|internet|vet) bill '
      'paid(?: today)?,? $_sum',
  '(?:the |my )?$_visit(?: on $_weekday)? cost me $_sum(?: on $_weekday)?',
  // Money that came in.
  '(?:the|my|our) (?:client|customer|employer|company|studio|agency) '
      '(?:has )?${_done}paid (?:my|our) invoice $_sum',
];

// ── A dash before the sum ────────────────────────────────────────────────

const _thing =
    '(?:lunch|dinner|breakfast|brunch|groceries|coffee|taxi|parking|petrol|'
    'fuel|rent|haircut|pharmacy|cinema|salary|'
    'market|kahve|yemek|(?:ogle|aksam) yemegi|kahvalti|taksi|benzin|kira|'
    'otopark|eczane|manav|kasap|kuafor|berber|sinema|maas)';
const _dashed = '$_thing [-−] $_sum';

// ── A subscription ───────────────────────────────────────────────────────

const _service =
    '(?:netflix|spotify(?: premium)?|youtube(?: premium)?|icloud|disney(?: plus)?|'
    '(?:amazon )?prime|hbo max|hulu|apple (?:music|tv)|chatgpt(?: plus)?|'
    'adobe|canva|notion|dropbox|duolingo|audible|playstation plus|'
    'xbox game pass|blutv|exxen|mubi|deezer|gym|spor salonu|gazete)';
const _member = '(?:subscription|membership|plan)';
const _memberTr = '(?:abonelik|uyelik|(?:abonelig|uyelig)(?:i|im|imiz))';
const _period =
    '(?:monthly|yearly|annually|weekly|(?:a|per|every) (?:month|year|week))';
const _periodTr = '(?:aylik|yillik|haftalik|ayda|yilda|her (?:ay|yil|hafta))';
const _yearly = '(?:annual |yearly |monthly )?';
const _goesTr = '(?: (?:oldu|oduyorum|odendi|kesildi|cekildi))?';
final _subscriptions = [
  '(?:my |our |the )?$_service(?: $_member)?(?: is)? $_sum $_period',
  '(?:my |our |the )?$_yearly$_service $_member (?:just )?renewed,?(?: for)? '
      '$_sum',
  '(?:i |we )?(?:just )?renewed (?:my |our )?$_yearly$_service $_member'
      '(?: for)? $_sum',
  '(?:i |we )?${_done}paid (?:for )?(?:my |our )?$_service(?: $_member)? '
      '$_sum $_period',
  '$_sum $_period(?: for (?:my |our )?$_service(?: $_member)?)?',
  '$_service(?: $_memberTr)? $_periodTr $_sum$_goesTr',
  '$_periodTr $_service(?: $_memberTr)? $_sum$_goesTr',
  '$_service $_memberTr (?:yenilendi|kesildi|cekildi),? $_sum',
  '$_service $_memberTr $_sum (?:kesildi|cekildi)',
  '$_periodTr $_sum',
];

final _shapes = [
  ...[..._bills, _dashed].map(_whole),
  ..._subscriptions.map(_named),
];

/// [text], the whole text of the person, when it is one of the sentences above
/// with its sum in words; null when a word is left over.
CaptureSumInWords? captureSumInWordsOf(String text) {
  if (text.contains(RegExp(r'[\d\n\r;]'))) return null;
  final read = readSpelledNumbers(text);
  final digits = read.text;
  if (read.unclear || digits == text) return null;
  final s = captureFold(
    digits,
  ).trim().replaceAll(RegExp(r'\s+'), ' ').replaceFirst(RegExp(r'[.!]$'), '');
  if (!_shapes.any((r) => r.hasMatch(s))) return null;
  var start = 0;
  while (start < digits.length && digits[start] == text[start]) {
    start++;
  }
  return CaptureSumInWords(text, digits, start, text.length - digits.length);
}

final _anySum = RegExp(
  '\\d ?(?:$_unit|liras?|avro|sterlin|[₺\$€£])(?!\\p{Ll}{4})|[₺\$€£] ?\\d',
  unicode: true,
);
int _sums(String text) => _anySum.allMatches(captureFold(text)).length;

/// [text] in digits, when a sum of money in it is written in words.
String? captureNamesSumInWords(String text) {
  final digits = readSpelledNumbers(text).text;
  return digits != text && _sums(digits) > _sums(text) ? digits : null;
}
