// L2-058 — a number read only in part is no amount. Next to a value nothing
// may be left over that could change it: more digits, a smaller unit, a
// fraction word, a second number, a range, a price per piece, a discount.
// What is not understood is asked, for every kind of record.
part of 'quick_capture_parser.dart';

/// A number of the words and what stands around it.
class _Said {
  _Said(
    this.value,
    this.start,
    this.end,
    this.unitStart,
    this.unitEnd,
    this.unit,
  );
  final double value;

  /// The digits.
  final int start;
  final int end;

  /// The digits with their unit or sign.
  final int unitStart;
  final int unitEnd;
  final _Unit? unit;
  bool partly = false;
}

/// A unit: units of one [family] can add up ("1 h 30 min"); [size] in the
/// smallest of them.
class _Unit {
  const _Unit(this.family, this.size);
  final String family;
  final double size;
}

const _moneyFamily = 'money';
final _wholeUnits = <(RegExp, _Unit)>[
  for (final (words, family, size) in const [
    (
      r'tl|try|lira\p{L}*|usd|eur|gbp|chf|cad|aud|jpy|pln|dolar\p{L}*|'
          r'dollars?|bucks?|euro\p{L}*|avro\p{L}*|pounds?|quid|sterlin\p{L}*|'
          r'yen|yuan|rupees?|rupi\p{L}*|zlot\p{L}*|francs?|frang\p{L}*|'
          r'frank|pesos?|reais|real|kron\p{L}*|z[lł]|рубл\p{L}*|руб|(?:us|ca|au|nz|hk|sg|mx|r|c|a|s)?\$|'
          '[₺€£¥￥₩₹]',
      _moneyFamily,
      100.0,
    ),
    (
      r'kurus\p{L}*|kr|sent|cents?|pence|centimes?|¢|centimos?|centavos?|'
          r'centesim\p{L}*|grosz\p{L}*|коп\p{L}*|ore',
      _moneyFamily,
      1.0,
    ),
    (r'saat(?:lik|i|ini|in)?|sa|hours?|hrs?|h', 'time', 3600.0),
    (r'dakika\p{L}*|dakka|dak|dk|minutes?|mins?', 'time', 60.0),
    (r'saniye\p{L}*|sn|seconds?|secs?', 'time', 1.0),
    (r'kilogram\p{L}*|kilo(?!met)\p{L}*|kgs?', 'mass', 1000.0),
    (r'gram\p{L}*|gr?|grams?', 'mass', 1.0),
    (r'stones?', 'weight', 224.0),
    (r'lbs?', 'weight', 16.0),
    (r'oz|ounces?', 'weight', 1.0),
    (r'kilomet\p{L}*|kms?', 'length', 100000.0),
    (r'met(?:re|er)\p{L}*|m', 'length', 100.0),
    (r'santim\p{L}*|centimet\p{L}*|cm', 'length', 1.0),
    (r'feet|foot|ft', 'feet', 12.0),
    (r'inch(?:es)?|inc|in(?=\s*(?:[.!?,]|$))', 'feet', 1.0),
    (r'miles?|mi', 'miles', 1.0),
    (r'lit(?:re|er)\p{L}*|lt?', 'volume', 1000.0),
    (r'cl', 'volume', 10.0),
    (r'kcal|cals?|calories?|kalori\p{L}*', 'energy', 1.0),
    (r'mililitre\p{L}*|millilit(?:re|er)s?|ml', 'volume', 1.0),
  ])
    (
      RegExp('^(?:$words)(?![\\p{L}\\p{M}])', unicode: true),
      _Unit(family, size),
    ),
];
final _wholeSign = RegExp(
  r'(?:(?<!\p{L})(?:us|ca|au|nz|hk|sg|mx|r|c|a|s)?\$|[₺€£¥￥₩₹]|'
  r'(?<!\p{L})(?:usd|eur|gbp|try|tl|chf))\s*$',
  unicode: true,
);
final _wholeNumber = RegExp(r'\d+(?:[.,]\d+)*|(?<!\d)[.,]\d+');

/// "A101", "ps5": a name, no number.
final _nameDigits = RegExp(
  r'(?<![\p{L}\d])(?!(?:tl|try|usd|eur|gbp|chf|cad|aud|jpy|pln|inr|idr|aed|sek|nok|dkk|'
  r'huf|ron|lei|rp|rs|rm|kr|kc|ft|z[lł]|x)\d)[a-zçğıöşüß]{1,4}\d+$',
  unicode: true,
);

final _ordinalAfter = RegExp(r'^(?:st|nd|rd|th)(?!\p{L})', unicode: true);

/// A word after a number that is no thing counted by it: "3 euros 50 for".
const _noThing =
    'a|an|the|this|that|per|for|on|at|in|from|to|with|by|of|and|but|then|or|'
    'i|we|it|my|was|is|today|yesterday|tonight|now|only|each|total|altogether|'
    'monthly|weekly|yearly|daily|paid|spent|cash|again|please|'
    'icin|ve|ama|bugun|dun|simdi|toplam|sadece|nakit|kartla|ayda|yilda|'
    r'haftada|aylik|yillik|haftalik|gunluk|(?!adim)\p{L}{2,}[dt][iu][mk]|'
    'tuttu|gitti|oldu|etti|surdu|geldi|cikti|yatti|bitti|'
    'tip|bahsis|discount|off|indirim|change|'
    'und|et|y|e|en|och|fur|pour|para|por|voor|za|за|na|на|mit|avec|con|com|'
    'am|im|au|le|la|heute|gestern|hoy|ayer|oggi|ieri|hoje|ontem|hier|'
    'vandaag|gisteren|dzis|wczoraj|сегодня|вчера|bezahlt|paye|pagado|pagato|pago';
final _bareAfter = RegExp(
  r"^(?:['’]\p{L}+)?\s*(?:$|[^\p{L}\d\s%'’/:]|"
  '(?:$_noThing)(?!\\p{L}))',
  unicode: true,
);

final _fractionAfter = RegExp(
  r'^\s*(?:[½⅓¼¾⅔⅕⅛]|(?:(?:and|ve)\s+)?(?:(?:an?|one|bir|three|two)\s+)?'
  r'(?:bucuk\p{L}*|ceyrek|yarim(?!\s+(?:maraton|saat|litre|kilo|ekmek|porsiyon))|'
  r'half(?!\s+(?:marathon|of|an?|hour|way|time))|'
  r'quarters?(?!\s+(?:past|to|pounder))|thirds?|kusur|odd|something)(?!\p{L})|'
  r'(?:e\s+mezz[oa]|et\s+demie?|y\s+medi[oa]|e\s+mei[oa]|i\s+po[lł]|с\s+половиной|'
  r'en\s+een\s+hal(?:f|ve)|und\s+(?:ein(?:e|en)?\s+)?halb\p{L}*)(?!\p{L})|\s*-?ish(?!\p{L}))',
  unicode: true,
);
final _sizeAfter = RegExp(
  r'^\s*(?:hundred|thousand|million|billion|grand|yuz|bin|milyon|milyar|'
  r'dozen|duzine)(?!\p{L})',
  unicode: true,
);
final _pointAfter = RegExp(
  r'^\s*(?:point|virgul|nokta|comma)\s+[\p{L}\d]',
  unicode: true,
);
// Glued to something that is neither a unit nor a suffix: "1'25", "3x", "2_5".
final _gluedAfter = RegExp(
  r"^(?:['’_·*×^~+=:]\s*\d|[_*×^~+=]|x(?!\p{L}))",
  unicode: true,
);
final _gluedBefore = RegExp(
  r"(?:\d['’_·:]|[_*×^]|(?<!\p{L})x)\s*$",
  unicode: true,
);
final _timesBefore = RegExp(
  r'(?:\d\s*|(?<!\p{L})(?:iki|uc|dort|bes|two|three|four|five)\s+)'
  r'(?:x|×|\*|times|kere|kez|defa)\s*$|(?<!\p{L})(?:twice|thrice)\s*$',
  unicode: true,
);
final _timesAfter = RegExp(
  r'^\s*(?:x|times|kere|kez|defa)\s*(?:\d|[$€₺£]|$)',
  unicode: true,
);

/// "3 dollars higher", "3 dollars on top", "3 dollars back".
final _differenceAfter = RegExp(
  r"^(?:['’]?\p{L}{0,3})?\s+(?:higher|lower|cheaper|dearer|more|less|on\s+top|"
  r'back|extra|short|left|off|ustune|daha|eksik|fazla\p{L}*|geri)(?!\p{L})',
  unicode: true,
);

/// A limit is no amount: "more than 20 euros", "20 liradan fazla".
final _limitBefore = RegExp(
  r'(?<!\p{L})(?:(?:more|less|fewer|greater|higher|lower)\s+than|over|under|'
  r'above|below|at\s+(?:least|most)|up\s+to|max(?:imum)?|min(?:imum)?|'
  r'en\s+(?:az|fazla|cok)|almost|nearly|roughly|approximately|neredeyse|'
  r'yaklasik|asagi\s+yukari|knapp|fast|etwa|ungef[aä]hr|environ|presque|casi|'
  r'(?:shy|short|north|south)\s+of|close\s+to|just\s+(?:under|over|about)|almost\s+hit|'
  r'm[aá]s\s+de|quasi|quase|mais\s+de|bijna|ongeveer|prawie|oko[lł]o|plus\s+de|[uü]ber|~|≈)\s*$',
  unicode: true,
);
final _limitAfter = RegExp(
  r"^['’]?\p{L}*\s+(?:(?<=[dt][ae]n\s+)(?:fazla|az|cok|asagi|yukari)|"
  r'ustu(?:nde)?|uzeri(?:nde)?|alti(?:nda)?(?=\s*(?:$|[.,!]|\p{L}+[dt][iu]))|'
  r'or\s+(?:more|less|so)|and\s+change|(?<=y[ae]\s+)yakin|(?<=y[iu]\s+)gecti|plus)(?!\p{L})',
  unicode: true,
);

/// Between two numbers: either one, or a way from one to the other.
final _eitherOr = RegExp(
  r"^(?:['’]?\p{L}{0,4})?\s*(?:or(?:\s+maybe)?|to|veya|ya\s+da|yahut|ila|"
  'oder|ou|o|lub|albo|или|of|eller|bis|a|до|do|tot|till|hingga|atau|'
  r'-|\.{2,3}|…|~)\s*$',
  unicode: true,
);
final _andBetween = RegExp(
  r'^\s*(?:and|ve|ile|to|und|et|y|e|a|i|и|en|och|og|dan)\s*$',
);
final _betweenBefore = RegExp(
  r'(?<!\p{L})(?:between|zwischen|entre|tra|fra|mi[eę]dzy|между|tussen|'
  r'mellan|mellem|antara)\s*$',
  unicode: true,
);
final _betweenAfter = RegExp(r'^\s*(?:\p{L}+\s+)?aras[iu]', unicode: true);
final _fromTo = RegExp(
  r"^['’]?(?:y?[dt][ae]n|\p{L}+[dt][ae]n)\s+$",
  unicode: true,
);

/// The person takes the first number back: "5, no 4 euros".
const _takenBack =
    r'(?:no|nope|wait|sorry|oops|i\s+mean|or\s+rather|rather|actually|'
    r'make\s+that|correction|scratch\s+that|pardon|yok|hayir|yanlis|'
    r'daha\s+dogrusu|aslinda|duzeltiyorum|duzeltme|make\s+it|well|nein|non|anzi|'
    r'ali[aá]s|nee|quatsch|perd[oó]n|scusa|nie|desole|désolé|entschuldigung|'
    r'hang\s+on|hold\s+on|my\s+bad|not\s+quite|dur|bekle)';

/// Only a word of taking back stands here: what follows it is the correction
/// ("spent \$30, no wait, \$36").
final _onlyTakenBack = RegExp(
  '^(?:[\\s,.;!-]*$_takenBack(?!\\p{L}))+[\\s,.;!-]*\$',
  unicode: true,
);
bool captureOnlyTakenBack(String part) =>
    _onlyTakenBack.hasMatch(captureFold(part));
final _takenBackBetween = RegExp(
  '(?:[,;.!-]|^)\\s*$_takenBack(?!\\p{L})[^\\d]{0,20}\$',
  unicode: true,
);

/// The price of one piece, not what was paid.
final _perPiece = RegExp(
  r'(?<!\p{L})(?:each|apiece|a\s+piece|per\s+(?:piece|kilo|kg|'
  r'litre|liter|cup|item|unit|hour|night)|(?<!bir\s)tanesi|adedi|kilosu|'
  r'litresi|birer|ikiser|(?<!\d\s?)(?:gecelik|saatlik|saati)|gunde|her\s+gun|'
  r'(?<!for\s|half\s)(?:a|an|per|every|each)\s+(?:ticket|head|person|night|hour|'
  r'day(?!\s+(?:ago|after|before|off|out|early|late))|slice|pop|bottle|glass|gallon|mile|km)|'
  r"pro\s+st[uü]ck|chacune?|la\s+pi[eè]ce|cada|l['’]un[ao]|ciascun[oa]|per\s+stuk)(?!\p{L})|"
  r'(?<!\p{L})(?:biri|litre|je|po|[àa])\s+\d[\d.,]*\s*(?:tl|lira|z[lł]|euros?)(?!\p{L})|'
  r'(?:tl|lira|dolar|euro)\p{L}{0,3},?\s+(?:\d+|iki|uc|dort|bes|alti|on)\s+(?:tane|adet)(?!\p{L})|'
  // "3 bira 120 şer lira", "yüzer lira", "5 ekmek 10 liradan".
  // "3 dollars an hour" is read as "3 dollars 1 hour".
  r'(?:[$€£]\s?\d[\d.,]*|\d\s*(?:dollars?|bucks|euros?|pounds?))\s+1\s+hour(?!\p{L}|\s+(?:ago|before|after|later|early|late))|'
  r"\d\s*['’]?\s*[sy]?[ae]r\s+(?:tl|lira|dolar|euro)|"
  r"(?<!\d)(?:[2-9]|\d{2,})\s+(?!tl|lira|dolar|euro)\p{L}[^.,;]*\d\s*(?:tl|lira|dolar|euro)['’]?y?[dt][ae]n(?!\p{L}|\s+(?:fazla|az|cok))|"
  // "3 beers at 4 euros".
  r'(?<![\d.,$€£])(?:[2-9]|\d{2,})\s+\p{L}+(?:\s+\p{L}+)?\s+(?:at|@|for)\s+(?:only\s+)?[$€£]?\d[\d.,]*\s*(?:\p{L}+\s+)?(?:each|a\s+pop)|'
  r'(?<![\d.,$€£])(?:[2-9]|\d{2,})\s+\p{L}+(?:\s+\p{L}+)?\s+(?:at|@)\s+[$€£]?\d',
  unicode: true,
);

/// The sum was not the person's own cost: shared, halved, without tax.
final _notWhole = RegExp(
  r'(?<!\p{L})(?:half\s+price|yari\s+fiyat\p{L}*|marked\s+down|reduced|excl\p{L}*|'
  r'plus\s+(?:tax|shipping|vat|tip)|before\s+tax|haric|'
  r'ustu\s+kals\p{L}*|gross|brut|split|shared|divided|halved|went\s+halves|'
  r'between\s+(?:the\s+)?(?:two|three|four|five|us)|bolus\p{L}*|paylas\p{L}*|'
  r'(?:ikiye|uce|dorde|bese|altiya)\s+bol\p{L}*|(?:pays?|paid|owes?)\s+(?:me\s+)?half|'
  r'yari\s+yariya|'
  r'geteilt|partag[eé]\p{L}*|entre\s+(?:los\s+|les\s+)?(?:dos|tres|cuatro|deux|trois)|'
  r'divis[ao]|dividid[ao]|gedeeld|podziel\p{L}*|na\s+p[oó][lł]|moiti[eé]|mitad|'
  r'h[aä]lfte|helft|met[aà]\s+(?:del|di)|metade)(?!\p{L})|'
  r'\+\s*(?:kargo|kdv|tax|tip|shipping|vat)|(?<!\p{L})with\s+an?\s+\d+\s*\p{L}+\s+(?:bill|note)(?!\p{L})',
  unicode: true,
);

/// A second number that takes something from the sum or adds to it.
final _lessPaid = RegExp(
  r'(?<!\p{L})(?:insurance|sigorta\p{L}*|refund\p{L}*|returned|iade\p{L}*|back|geri|'
  r'cover(?:s|ed)|coupons?|kupon\p{L}*|vouchers?|discount\p{L}*|indirim\p{L}*|off|'
  r'points|puan\p{L}*|gift\s+card|hediye\s+cek\p{L}*|down|deposit|pesin\p{L}*|'
  r'kapora\p{L}*|(?<!\d\s)(?:taksit\p{L}*|installments?)|net|after\s+tax|ustune|fazladan|'
  r'on\s+top|sepette|para\s+ustu|(?:my|in|the)\s+change|yapiyor|ediyor|olacak|'
  r'\p{L}+\s+\d[\d.,]*\s+(?:verdi|odedi|gonderdi)|(?:gave|paid|sent)\s+me|'
  r'rabatt?u?|pfand|r[eé]duction|descuento|desconto|sconto|korting|propina|mancia|'
  r'gorjeta|pourboire|trinkgeld|fooi)(?!\p{L})',
  unicode: true,
);

/// "a 20 dollar coupon", "para üstü 35 lira": no money that was paid.
final _noPayAfter = RegExp(
  r'^\s*(?:worth\s+)?(?:(?:of|de|di|w)\s+)?(?:\p{L}+\s+)?(?:coupons?|kupon\p{L}*|vouchers?|discount|'
  r'indirim|iskonto|rabatt?u?|r[eé]duction|descuento|desconto|sconto|korting|pfand|'
  r'gift\s+card|hediye\s+cek\p{L}*|cashback|yapiyor|ediyor|eder)(?!\p{L})',
  unicode: true,
);
final _noPayBefore = RegExp(
  r'(?<!\p{L})(?:para\s+ustu|(?:my|got|the)\s+change|change\s+(?:was|is))\s*$',
  unicode: true,
);

/// "2 hours less than usual", "2 saat az uyudum": a difference.
final _difference = RegExp(
  r'\d\s+(?:more|extra|fewer)\s+\p{L}+\s+than(?!\p{L})|(?<!\p{L})(?:than\s+(?:usual|normal|yesterday|last|before|the|i|my|on)|'
  r'(?:normalden|dunden(?!\s+(?:kalan|beri))|her\s+zamankinden|genelden|gecen\s+\p{L}+[dt][ae]n))(?!\p{L})',
  unicode: true,
);
final _unitDifference = RegExp(
  r'^\p{L}*(?:\s+(?!en\s|very\s|cok\s|\p{L}{2,}[dt][iu][mk]\s)\p{L}+)?\s+(?:less|fewer|az(?!\s+(?:once|evvel|sonra))|fazla|eksik|gec|'
  r'erken|smaller|shorter|longer|later|earlier)(?!\p{L})',
  unicode: true,
);

/// What was meant stands beside what was done.
final _planBeside = RegExp(
  r'(?<!\p{L})(?:planned|meant\s+to|supposed\s+to|intended|aimed|aiming|was\s+going\s+to|'
  r'wanted|expected|budgeted|instead\s+of|goal|target|plan\p{L}*|niyet\p{L}*|hedef\p{L}*|'
  r'yerine|\p{L}+(?:acak|ecek)t[iu][mk]?|\p{L}+(?:acag|eceg)[iu]m(?=.*(?<!\p{L})(?:ama|fakat)))(?!\p{L})',
  unicode: true,
);

/// A tip was left and its sum is not said: the bill alone is not the whole.
final _tipUnsaid = RegExp(
  r'(?<!\p{L})(?:(?:ustune|ayrica|bir\s+de|artı|arti|plus|and|\+|left)\s+(?:an?\s+|some\s+|the\s+)?'
  r'(?:bahsis|tip)|bahsis\s+(?:de|da)\s+(?:birakti|verdi))\p{L}{0,2}(?!\p{L})',
  unicode: true,
);

/// A part of what the number says.
final _partOf = RegExp(
  r'(?<!\p{L})(?:half\s+of|(?:a|one|two)\s+thirds?\s+of|\d+\s+of\s+the\s+\d|'
  r'yarisi(?:ni|n[iu]n)?|half\s+an?\s+\d)(?!\p{L})',
  unicode: true,
);

/// The number holds several times: "30 minutes twice", "3 x 500 ml".
final _manyTimes = RegExp(
  r'(?<!\p{L})(?:twice|thrice|(?:\d+|two|three|four|five|six|iki|uc|dort|bes|alti)\s+'
  r'(?:times|kere|kez|defa|sets?|pomodoro)|each\s+way|both\s+ways|\d+\s*\p{L}+\s+(?:\p{L}+\s+){0,4}(?:and|ve)\s+\d+\s*\p{L}+\s+(?:back|geri|donus)|her\s+biri|'
  r'per\s+(?:slice|serving|bottle|glass|portion)|dilimi|porsiyonu)(?!\p{L})|'
  r'\d\s*(?:\p{L}{1,7}\s*)?[x×]\s*\d|(?<!\d)\d+\s*/\s*(?![234](?!\d))\d+\s+(?:glass|cup|bardak|bottle)|(?<!\p{L})[x×]\s*\d|\d\s*[x×](?!\p{L})|'
  r'(?<![\d.,\p{L}])(?:[2-9]|\d{2}|two|three|four|five|six|iki|uc|dort|bes|alti)\s+(?:(?:\p{L}+\s+){1,2}of\s+)?'
  r'\d+\s*(?:ml|cl|kcal|cal\p{L}*|kalori\p{L}*)(?!\p{L})|'
  r"\d+\s*(?:kalori|gram|litre|ml|lira)['’]?l[iu]k\s+\d+\s|\d\s+porsiyon\s+\d",
  unicode: true,
);

/// "çay 20 tost 80 lira": two prices, one of them without its unit.
final _twoThings = RegExp(
  r'(?<!\p{L})\p{L}{2,}\s+\d{2,}\s+\p{L}{2,}\s+\d[\d.,]*\s*(?:tl|lira|dolar|euros?|dollars?|bucks)(?!\p{L})',
  unicode: true,
);

/// "günde 100 lira harcadım 5 gün": the price of one, and how many.
final _eachAndCount = RegExp(
  r'(?<!\p{L})(?:gunde|her\s+gun|gecelik|saatlik)(?!\p{L}).*(?<!\p{L})(?:\d+|iki|uc|dort|bes)\s+(?:gun|gece|saat)(?!\p{L})|'
  r'(?:kisi|adam)\s+basi.*\d\s*kisi|\d\s+(?:taksit|installments?)\p{L}*\s+(?:of\s+)?[$€₺£]?\d|\d\s*(?:tl|lira)\s+tuttu\s+\d[\d.,]*\s+(?:verdi[mk]|odedi[mk])',
  unicode: true,
);

/// "coffee 4 and cake 6 dollars": the 4 is a price, no count.
final _priceBeside = RegExp(
  r'^\s*(?:and|ve|,)\s+(?:\p{L}+\s+)?\p{L}+\s+\d[\d.,]*\s*(?:tl|lira|dolar|euros?|dollars?|bucks|pounds?)(?!\p{L})',
  unicode: true,
);

/// "200 liraya yakın", "200 lirayı geçti".
final _nearAfter = RegExp(
  r"^\s*['’]?\p{L}*(?:y?[ae]\s+yakin|y?[iu]\s+(?:gecti\p{L}*|asti\p{L}*)|[dt][ae]n\s+(?:fazla|az|asagi|yukari))(?!\p{L})",
  unicode: true,
);

final _oneOnly = RegExp(
  r'(?<!\p{L})(?:bought|got|took|just|only)\s+(?:one|1)(?![\p{L}\d])|'
  r'(?<!\p{L})(?:bir|1|tek)\s+tane\s+(?:aldim|yedim|ictim)',
  unicode: true,
);
final _documentNumber = RegExp(
  r'(?:#|(?<!\p{L})(?:no|nr|numara\p{L}*|number)\.?)\s*$',
  unicode: true,
);

/// Something is added to or taken from the amount.
final _adjusted = RegExp(
  r'(?<!\p{L})(?:discount(?:ed)?|off|coupon|voucher|rebate|cashback|'
  r'indirim\p{L}*|iskonto\p{L}*|kupon\p{L}*|tip|tips|tipped|bahsis\p{L}*|'
  r'refund(?:ed)?|iade\p{L}*|plus|arti|extra|shipping|delivery\s+fee|'
  r'kargo(?:su|yla)?|tax|vat|kdv\p{L}*|service\s+charge|servis\s+ucreti|'
  r'(?:got|with|and)\s+[^\s]{1,9}\s+(?:\p{L}+\s+)?(?:change|back)|'
  r'para\s+ustu)(?!\p{L})',
  unicode: true,
);
final _paidBefore = RegExp(
  r'(?<!\p{L})(?:paid|spent|total(?:\s+(?:was|of))?|came\s+to|cost(?:\s+me)?|'
  r'toplam|charged|for|net)\s*(?:me\s+)?$',
  unicode: true,
);
final _paidAfter = RegExp(
  r"^(?:['’]?\p{L}{0,3})?\s*,?\s*(?:odedim|odedik|verdim|verdik|tuttu|harcadim|cekildi|"
  r'gitti|in\s+total|total|altogether|toplam)(?!\p{L})',
  unicode: true,
);

/// The numbers of [text] with their units; [partly] marks each number beside
/// which something is left over. Two neighbours that add up ("1 h 30 min")
/// come as one number more, their sum.
List<_Said> _saidNumbers(
  String text, {
  bool money = false,
  bool each = false,
  Set<double> own = const {},
}) {
  final t = captureFold(text);
  final out = <_Said>[];
  for (final m in _wholeNumber.allMatches(t)) {
    if (_nameDigits.hasMatch(t.substring(0, m.end))) continue;
    // "my 21st" counts nothing.
    if (_ordinalAfter.hasMatch(t.substring(m.end))) continue;
    final v = double.tryParse(m[0]!.replaceAll(',', '.'));
    if (v == null) {
      out.add(_Said(double.nan, m.start, m.end, m.start, m.end, null));
      continue;
    }
    final before = t.substring(0, m.start);
    final gap = RegExp(r'^\s*').firstMatch(t.substring(m.end))!.end;
    final rest = t.substring(m.end + gap);
    _Unit? unit;
    var from = m.start, to = m.end;
    for (final (re, u) in _wholeUnits) {
      final h = re.firstMatch(rest);
      if (h == null) continue;
      // "week 2 $400": a sign glued to the next number is that number's.
      if (gap > 0 &&
          RegExp(r'[^\p{L}]$', unicode: true).hasMatch(h[0]!) &&
          RegExp(r'^\d').hasMatch(rest.substring(h.end))) {
        continue;
      }
      unit = u;
      to = m.end + gap + h.end;
      break;
    }
    if (unit == null) {
      final s = _wholeSign.firstMatch(before);
      if (s != null && (out.isEmpty || out.last.unitEnd <= s.start)) {
        unit = const _Unit(_moneyFamily, 100);
        from = s.start;
      }
    }
    out.add(_Said(v, m.start, m.end, from, to, unit));
  }

  for (final n in out) {
    // "7.30 saat": half past, or 7.3 hours? "72.500 kg": not 72500 kg.
    final digits = t.substring(n.start, n.end);
    if ((n.unit?.size == 3600 &&
            RegExp(r'^\d+[.,](?!25$|50$|75$)\d\d$').hasMatch(digits)) ||
        (n.unit?.size == 1000 &&
            n.unit?.family == 'mass' &&
            RegExp(r'^\d+[.,]\d{3}$').hasMatch(digits))) {
      n.partly = true;
    }
  }

  final sums = <_Said>[];
  for (final (i, n) in out.indexed) {
    final before = t.substring(0, n.unitStart);
    final after = t.substring(n.unitEnd);
    final digitsAfter = t.substring(n.end);
    if (_fractionAfter.hasMatch(after) ||
        _fractionAfter.hasMatch(digitsAfter) ||
        _sizeAfter.hasMatch(digitsAfter) ||
        _pointAfter.hasMatch(digitsAfter) ||
        _gluedAfter.hasMatch(digitsAfter) ||
        _gluedBefore.hasMatch(t.substring(0, n.start)) ||
        _unitDifference.hasMatch(after) ||
        _betweenBefore.hasMatch(before) ||
        // "140 over 90" is a pair, no limit.
        (_limitBefore.hasMatch(before) &&
            !(own.length > 1 && own.contains(n.value))) ||
        _limitAfter.hasMatch(after) ||
        _nearAfter.hasMatch(digitsAfter) ||
        (!money && n.unit == null && _priceBeside.hasMatch(digitsAfter)) ||
        (money &&
            (_timesAfter.hasMatch(digitsAfter) ||
                _differenceAfter.hasMatch(after) ||
                _timesBefore.hasMatch(before) ||
                _noPayAfter.hasMatch(after) ||
                _noPayBefore.hasMatch(before)))) {
      n.partly = true;
    }
    if (i + 1 >= out.length) continue;
    final next = out[i + 1];
    if (next.unitStart < n.unitEnd) continue;
    // Both are values of this record: "135 over 85".
    if (own.contains(n.value) && own.contains(next.value)) continue;
    final between = t.substring(n.unitEnd, next.unitStart);
    if (_eitherOr.hasMatch(between) ||
        between.trim() == '/' ||
        _fromTo.hasMatch(t.substring(n.end, next.unitStart)) ||
        _takenBackBetween.hasMatch(between) ||
        (_andBetween.hasMatch(between) &&
            (_betweenBefore.hasMatch(before) ||
                _betweenAfter.hasMatch(t.substring(next.unitEnd))))) {
      n.partly = next.partly = true;
      continue;
    }
    if (!RegExp(
      r'^[\s,]*(?:(?:and|ve|&|und|et|y|e|i|и|en|och|og|con|com|mit)\s*)?$',
    ).hasMatch(between)) {
      continue;
    }
    final a = n.unit, b = next.unit;
    if (a == null) {
      // "1 250 TL", "3 50 euros".
      // "tickets for 2 $29": the sign starts another number.
      if (money && b?.family == _moneyFamily && between.trim().isNotEmpty) {
        // "20, 25 dollars", "20 ve 80 lira".
        n.partly = next.partly = true;
      } else if (between.trim().isEmpty &&
          next.unitStart == next.start &&
          !_documentNumber.hasMatch(before) &&
          next.value.isFinite &&
          next.end - next.start <= 3 &&
          (b != null || _bareAfter.hasMatch(t.substring(next.unitEnd)))) {
        n.partly = next.partly = true;
      }
    } else if (b == null) {
      // "3 euros 50 for", "72 kg 500"; "30 lira 2 kahve" is another thing.
      // "\$3 400 salary": a thousand written with a space.
      if ((money &&
              n.unitStart < n.start &&
              between.trim().isEmpty &&
              n.value % 1 == 0 &&
              n.value < 1000 &&
              next.start == next.unitStart &&
              next.end - next.start == 3) ||
          _bareAfter.hasMatch(t.substring(next.end)) ||
          (a.family == 'time' && next.value < 60 && !between.contains(','))) {
        n.partly = next.partly = true;
      }
    } else if (a.family == _moneyFamily &&
        RegExp(
          r'^\s*gr(?!\p{L})',
          unicode: true,
        ).hasMatch(t.substring(next.end)) &&
        RegExp('z[lł]').hasMatch(t.substring(n.end, n.unitEnd))) {
      n.partly = next.partly = true; // "12 zł 50 gr": grosz, not grams
    } else if (a.family == b.family && b.size < a.size) {
      n.partly = next.partly = true;
      final sum = _Said(
        n.value + next.value * b.size / a.size,
        n.start,
        next.end,
        n.unitStart,
        next.unitEnd,
        a,
      );
      if (next.value * b.size < a.size) sums.add(sum);
    }
  }
  if (out.length > 1 && _planBeside.hasMatch(t)) {
    // "planned 60 minutes but quit after 40": which one was done is asked,
    // unless it says so itself.
    for (final n in [...out, ...sums]) {
      if (!money ||
          (!_paidBefore.hasMatch(t.substring(0, n.unitStart)) &&
              !_paidAfter.hasMatch(t.substring(n.unitEnd)))) {
        n.partly = true;
      }
    }
  }
  final several =
      _manyTimes.hasMatch(t) || _difference.hasMatch(t) || _partOf.hasMatch(t);
  if (several ||
      (money &&
          (_notWhole.hasMatch(t) ||
              (out.length == 1 && _tipUnsaid.hasMatch(t)) ||
              _twoThings.hasMatch(t) ||
              _eachAndCount.hasMatch(t) ||
              (out.length > 1 && _lessPaid.hasMatch(t))))) {
    for (final n in [...out, ...sums]) {
      n.partly = true;
    }
  }
  if (money) {
    final paid = [
      for (final n in out)
        if (n.unit?.family == _moneyFamily) n,
    ];
    if (!each && _perPiece.hasMatch(t) && !_oneOnly.hasMatch(t)) {
      for (final n in paid.isEmpty ? out : paid) {
        if (!_paidAfter.hasMatch(t.substring(n.unitEnd))) n.partly = true;
      }
    }
    if (out.length > 1 && _adjusted.hasMatch(t)) {
      for (final n in paid) {
        if (!_paidBefore.hasMatch(t.substring(0, n.unitStart)) &&
            !_paidAfter.hasMatch(t.substring(n.unitEnd))) {
          n.partly = true;
        }
      }
    }
  }
  return [...out, ...sums];
}

/// "$29.99 monthly, was $39": the old price beside the one that counts.
/// [head] is what was said before [part].
bool captureOldPrice(String head, String part) =>
    RegExp(r'\d').hasMatch(readSpelledNumbers(head).text) &&
    RegExp(
      r"^[\s,.;(-]*(?:it\s+)?(?:was|used\s+to\s+be|formerly|normally|usually|regular(?:ly)?|"
      r'originally|instead\s+of|down\s+from|up\s+from|onceden|once|eskiden|normalde|'
      r'normali|eski(?:si|\s+fiyat\p{L}*)?)\s+[$€₺£]?\d',
      unicode: true,
    ).hasMatch(captureFold(readSpelledNumbers(part).text));

final _partSaid = RegExp(
  r'(?<!\p{L})(?:(?:last\s+one|paid(?:\s+only)?|only|drank|ate|spilled|left)\s+half|'
  r'yarisi(?:ni|n[iu]n)?|(?:iade\s+ettim|returned|refunded)|'
  r'my\s+(?:half|share|part|third)|payim\p{L}*|bana\s+dusen|'
  r'\d+\s*(?:dakikasi|saati|lirasi|adimi|kilometresi|metresi))(?!\p{L})',
  unicode: true,
);

/// "1200 lira, 900 liraya aldım", "120 dollars, paid 80", "200 lira, iki tane".
final _priceAfter = RegExp(
  r'^[\s,.;-]*(?:\d[\d.,]*\s*(?:tl|lira|dolar|euro)\p{L}*\s+(?:aldim|odedim|verdim|tuttu|geldi)|'
  r'(?:paid|got\s+(?:it|them)\s+for|bought\s+(?:it|them)\s+for|jetzt|now)\s+[$€£₺]?\d|'
  r'(?:\d+|two|three|four|five|iki|uc|dort|bes)\s+(?:tane|adet|of\s+them|nights?|gece|times|kez|kere|days?|gun)(?!\p{L}))',
  unicode: true,
);
final _timesBeside = RegExp(
  r'^[\s,.;-]*(?:twice|thrice|(?:\d+|two|three|four|five|iki|uc|dort|bes)\s+(?:times|kez|kere|defa))(?!\p{L})',
  unicode: true,
);

/// "at 9", "row 12", "2-1", "35th": a number that is no amount.
final _placeNumber = RegExp(
  r'(?:(?<!\p{L})(?:at|row|no|saat|on|in|age|number|size|gate|seat|room|table|level|week|day|season|episode|until|till|from|since|beden|sira|koltuk|kapi|oda|masa|bolum|sezon)|#|\d\s*[-:])\s*$',
  unicode: true,
);
final _spentThere = RegExp(
  r'(?<!\p{L})(?:harcadi[mk]|i\s+spent)(?!\p{L})',
  unicode: true,
);

/// Whether a clause beside [clause] changes its value. `own`: that clause is
/// a record of its own ("coffee 3 euros, cake 4 euros").
bool captureChangedBeside(
  String clause, {
  required bool money,
  (String, {bool own})? before,
  (String, {bool own})? after,
}) {
  final c = captureFold(readSpelledNumbers(clause).text);
  if (!RegExp(r'\d').hasMatch(c)) return false;
  if (money && capturePayerUnsure(clause, beside: (before ?? after) != null)) {
    return true;
  }
  final families = {
    if (money)
      _moneyFamily
    else
      for (final n in _saidNumbers(c)) n.unit?.family,
  };
  bool same(String text, {required bool bare}) {
    final t = _withoutTimes(readSpelledNumbers(text).text);
    final f = captureFold(t);
    return _saidNumbers(t).any(
      (n) => n.unit == null
          ? bare &&
                _bareAfter.hasMatch(f.substring(n.end)) &&
                !_placeNumber.hasMatch(f.substring(0, n.start)) &&
                !RegExp(
                  r'^(?:[-:]|\.\s*\p{L})',
                  unicode: true,
                ).hasMatch(f.substring(n.end))
          : families.contains(n.unit!.family),
    );
  }

  if (after != null) {
    final (text, :own) = after;
    final f = captureFold(readSpelledNumbers(text).text);
    if (money) {
      if (captureChangedLater(clause, text)) return true;
    } else {
      final back = RegExp(
        '^[\\s,.;!-]*$_takenBack(?!\\p{L})',
        unicode: true,
      ).hasMatch(f);
      if (_partSaid.hasMatch(f) ||
          _timesBeside.hasMatch(f) ||
          (back && f.contains(RegExp(r'\d')))) {
        return true;
      }
      // "coffee 4 and cake 6 dollars": a price, no count.
      if (RegExp(r'\p{L}\s+\d+\s*$', unicode: true).hasMatch(c) &&
          _saidNumbers(f).any((n) => n.unit?.family == _moneyFamily)) {
        return true;
      }
    }
    if (!own && !_spentThere.hasMatch(f) && same(text, bare: true)) {
      return true;
    }
  }
  if (before != null) {
    final (text, :own) = before;
    // "spent 20, 25 dollars on lunch": two sums, one of them bare.
    final b = captureFold(readSpelledNumbers(text).text).trimRight();
    final bare = RegExp(r'(?<![\d.,:$€£₺])\d+$').firstMatch(b);
    if (money &&
        bare != null &&
        RegExp(r'^\s*[$€£₺]?\d').hasMatch(c) &&
        !_placeNumber.hasMatch(b.substring(0, bare.start))) {
      return true;
    }
    if (!own && same(text, bare: false)) return true;
  }
  return false;
}

/// The words behind [head] change its amount: "coffee 5 euros, 1 euro
/// discount", "20 lira, yok 25 lira". Only the next few words count.
bool captureChangedLater(String head, String tail) {
  final h = captureFold(readSpelledNumbers(head).text);
  final t = captureFold(readSpelledNumbers(tail).text);
  if (!RegExp(r'\d').hasMatch(h)) return false;
  final near = RegExp(r'^[\s,.;!-]*[^.!?;\n]*').firstMatch(t)![0]!;
  // "60 euros, my half was 30", "600 lira, yarısını ben ödedim".
  if (_notWhole.hasMatch(near) || _partSaid.hasMatch(near)) return true;
  if (_priceAfter.hasMatch(near)) return true;
  // "kişi başı 300 lira, 3 kişi".
  if (h.contains(RegExp(r'(?:kisi|adam)\s+basi|per\s+person|a\s+head')) &&
      near.contains(RegExp(r'\d\s*(?:kisi|people|of\s+us)'))) {
    return true;
  }
  final digit = RegExp(r'\d').firstMatch(near);
  if (digit == null) return false;
  if (RegExp(
    '^[\\s,.;!-]*$_takenBack(?!\\p{L})',
    unicode: true,
  ).hasMatch(near)) {
    return true;
  }
  if (_lessPaid.hasMatch(near)) return true;
  // "paid 5 euros, 1 euro discount": what was paid is said. Money that came
  // back still changes it.
  final last = _saidNumbers(h).where((n) => n.unit?.family == _moneyFamily);
  final paid =
      last.isNotEmpty &&
      (_paidBefore.hasMatch(h.substring(0, last.last.unitStart)) ||
          _paidAfter.hasMatch(h.substring(last.last.unitEnd)));
  if (paid &&
      !RegExp(
        r'(?<!\p{L})(?:back|change|cashback|iade\p{L}*|ustu)(?!\p{L})',
        unicode: true,
      ).hasMatch(near)) {
    return false;
  }
  // Another thing with its own price ("tip" beside a taxi) is its own record.
  return RegExp(
    r"^[\s,+-]*(?:(?:and|but|with|minus|less|plus|then|ve|ama|eksi|arti)\s+)?"
    r"(?:(?:an?|got|had|i\s+got)\s+)?[$€₺£]?\d+(?:[.,]\d+)?\s*%?(?:\p{L}+['’]?\p{L}*\s+)?"
    r'(?:(?:de|da|of|as)\s+)?(?:discount|off|back|change|cashback|coupon|tip|'
    r'indirim|iskonto|bahsis|iade|para\s+ustu|kupon)|'
    r'^[\s,+-]*(?:%\s*\d+|yuzde\s+\d+)\s+(?:indirim|iskonto)',
    unicode: true,
  ).hasMatch(near);
}

/// [text] with its days and clock times hidden: their numbers are no amounts.
String _withoutTimes(String text) {
  final scan = _DayScan(text, DateTime(2000, 1, 3), true, null, const []);
  var out = _blank(text, scan.strip, '¤');
  for (final re in [_clockRange, _clockTime]) {
    out = out.replaceAllMapped(re, (m) => '¤' * m[0]!.length);
  }
  return out;
}

final _clockTime = RegExp(
  r'(?<!\d)\d{1,2}:\d{2}(?!\d)(?:\s*[ap]m)?|(?<![\d.,])\d{1,2}\s?[ap]m(?!\p{L})|'
  r'(?<!\p{L}|\d\s?)saat\s*\d{1,2}(?:[.:]\d{2})?(?![\d.,]|\s*\p{L}*(?:saat|dk|dakika))',
  caseSensitive: false,
  unicode: true,
);

/// How a value may be kept: hours said, minutes kept; litres said, ml kept.
const _keptAs = [1.0, 60.0, 1 / 60, 1000.0, 1 / 1000, 1 / 250];

/// Whether [value] is a number of [raw] read to its end. False when it is
/// only a part of what was said ("3 euros 50" as 3) or when something beside
/// it is left over: then it is asked, never shown as an amount.
///
/// [each]: the field is itself the price of one piece. [own]: the other
/// numbers of the same record, so a neighbour among them is understood.
bool captureValueWhole(
  String raw,
  double value, {
  bool money = false,
  bool each = false,
  Set<double> own = const {},
}) {
  final whole = _withoutTimes(readSpelledNumbers(captureDashAsSpace(raw)).text);
  final said = _saidNumbers(whole, money: money, each: each, own: own);
  bool reads(double n) => [
    n,
  ].any((x) => _keptAs.any((k) => (x - value * k).abs() < 1e-6 * (1 + x)));
  Iterable<double> readings(String s) sync* {
    for (final m in _wholeNumber.allMatches(s)) {
      final direct = double.tryParse(m[0]!.replaceAll(',', '.'));
      if (direct != null) yield direct;
      yield* _groupedReading(m[0]!);
    }
  }

  final partly = said.any((n) => n.partly);
  // "3 beers 120 lira": beside a sum with its unit, a bare number is no sum.
  final priced = money && said.any((n) => n.unit?.family == _moneyFamily);
  final hits = [
    for (final n in said)
      if (priced && n.unit?.family != _moneyFamily)
        ...const <_Said>[]
      else if (reads(n.value) ||
          _groupedReading(whole.substring(n.start, n.end)).any(reads))
        n,
  ];
  if (hits.isNotEmpty) return hits.any((n) => !n.partly);
  // Only a piece of a number: "5" of "2,5".
  if (whole.contains(RegExp(r'\d[.,]\d')) &&
      RegExp(r'\d+')
          .allMatches(whole)
          .map((m) => double.tryParse(m[0]!))
          .whereType<double>()
          .any(reads)) {
    return false;
  }
  // Said in the raw digits, but not in what they mean together.
  if (readings(_withoutTimes(raw)).any(reads)) return false;
  return !partly;
}

Iterable<double> _groupedReading(String digits) sync* {
  if (!RegExp(
    r'^\d{1,3}(?:([.,])\d{3})(?:\1\d{3})*(?:[.,]\d{1,2})?$',
  ).hasMatch(digits)) {
    return;
  }
  final sep = RegExp('[.,]').firstMatch(digits)![0]!;
  final v = double.tryParse(digits.replaceAll(sep, '').replaceAll(',', '.'));
  if (v != null) yield v;
}

/// [_parseJoined] of [typed] with each letter and its separate circumflex mark
/// read as the joined letter; the entry keeps the words as they were typed.
CapturedEntry _parseSegment(
  String typed, [
  String? languageCode,
  DateTime? now,
]) {
  final e = _parseJoined(joinedCircumflex(typed), languageCode, now);
  return !typed.contains(circumflexMark)
      ? e
      : CapturedEntry(
          type: e.type,
          raw: typed,
          amount: e.amount,
          unit: e.unit,
          confident: e.confident,
        );
}
