// Hızlı kaydın sözcük listeleri ve para işaretleri (TR + EN): hangi sözcük
// hangi türü söyler.
part of 'quick_capture_parser.dart';

// ── Sözlükler (TR+EN) ────────────────────────────────────────────────────
// NOT: Dart RegExp'te `\b`/`\w` ASCII'dir — Türkçe harflerde (ç,ğ,ş…) kelime
// sınırı YANLIŞ çalışır ("çay", "maaş" kaçar). Bu yüzden sınırlar, Türkçe
// harf sınıfıyla elle kurulur (T13 korpusunun yakaladığı gerçek hata).
const String _ltr = r'a-zA-ZçğıiİöşüÇĞIÖŞÜ';
RegExp _kw(String alts) =>
    RegExp('(?<![$_ltr])(?:$alts)(?![$_ltr])', caseSensitive: false);

// YENİ-70a: ¥ ₩ ₹ R$ 元 zł (ve kodları) da açık para birimidir. "R$", tek
// başına "$"tan önce denenir ki USD sayılmasın. "Rp" ayrı ve büyük/küçük
// harfe duyarlıdır (aşağıda [_rupiah]).
final _currency = RegExp(
  // "200 Australian dollars", "50 Kanada doları": yeri söylenen dolar.
  '(?<![$_ltr])(?:$_placePattern)\\s+(?:dollars?|dolar[$_ltr]*)(?![$_ltr])|'
  // Adıyla yazılan birimler yalnız sayıdan sonra ("yen" Türkçede addır).
  '(?<=\\d\\s?)(?:yen|yuan|rmb|rupees?|rupi|zlot[$_ltr]*)(?![$_ltr])|'
  // "25 reais", "gastei 1 real": "real" alone is an everyday word, so it
  // counts only right after "1" and a verb of spending.
  '(?<=\\d\\s?)reais(?![$_ltr\\u00C0-\\u024F])|'
  '(?<=(?<![$_ltr])(?:gastei|paguei)\\s+1\\s?)real(?![$_ltr\\u00C0-\\u024F])|'
  // "14 İsviçre frangı", "700 Czech koruna": yeriyle adı söylenen birim.
  '(?<![$_ltr])(?:$_namedMoneyPattern)(?![$_ltr])|'
  '(?<![$_ltr])(tl|liras|lira(?:l[ıi]k|ya|y[ıi]|dan|yd[ıi])?|try|usd|eur|dolar[$_ltr]*|dollars?|bucks|euro[$_ltr]*|avro[$_ltr]*|'
  'jpy|krw|inr|brl|idr|pln|cny|$_listedCodePattern|sterlin[$_ltr]*|quid)(?![$_ltr])|'
  // L2-059: "pound" ağırlık da olabilir; yalnız sayıdan hemen sonra ve
  // "of" gelmiyorsa para sayılır; ağırlık sözü varsa para değildir ([_poundOnly]).
  r'(?<=\d\s?)pounds?(?![a-zA-Z])(?!\s+of(?![a-zA-Z]))|'
  // Harf önekli dolarlar: yalnız bu liste tanınır, gerisi [_unsupportedCurrency].
  r'(?<![a-zA-Z])(?:US|CA|C|AU|A|NZ|HK|SG|S|MX|R)\$|'
  '(?<![$_ltr])zł(?![$_ltr])|'
  // 元 "元気", "单元", "元素", "公元" gibi sözcüklerde de geçer: yalnız sayıya
  // bitişikse ve öbür yanında CJK/kana harfi yoksa ("120 元", "120元",
  // "元120"; "单元 3", "3 元素", "公元2026" değil).
  r'(?<=\d)\s*元(?![぀-ヿ㐀-鿿])|'
  r'(?<![぀-ヿ㐀-鿿])元(?=\d)|'
  '[₺€¥￥₩₹£]|'
  // Çıplak "\$" önünde harf yoksa: "CL\$", "AR\$" ABD doları DEĞİLDİR.
  r'(?<![a-zA-Z])\$',
  caseSensitive: false,
);
// "Rp" yalnız bir sayıya bitişik ya da boşlukla ayrılmışsa para birimidir
// ("Rp 50000", "50000 Rp", "Rp50.000"); metin içindeki başka "Rp" sayılmaz.
final _rupiah = RegExp(r'(?<![a-zA-Z])Rp\.?\s*(?=\d)|(?<=\d)\s*Rp(?![a-zA-Z])');
bool _hasCurrency(String raw) =>
    _currency.hasMatch(raw) ||
    _rupiah.hasMatch(raw) ||
    _localSign.hasMatch(raw);

/// The sums of [s]: each number beside a currency, with its sign.
List<({int start, int end})> captureMoneySpans(String s) => [
  for (final m in _moneySpans(s)) (start: m.start, end: m.end),
];

/// Every currency of [s] and where it stands, also apart from a number.
List<({int start, int end})> captureCurrencyPlaces(String s) => [
  for (final re in [
    _currency,
    _rupiah,
    _localSign,
    _unsupportedCurrency,
    _currencyName,
  ])
    for (final m in re.allMatches(s))
      (start: m.end - m[0]!.trimLeft().length, end: m.end),
];
// Names the readers take only behind a number.
final _currencyName = RegExp(
  r'(?<![\p{L}\p{M}])(?:yen|yuan|rmb|rupees?|rupi\p{L}*|[zż][lł]ot\p{L}*|reais|'
  r'pounds?|रुपय[ेा]|रुपए|ريال|درهم)(?![\p{L}\p{M}])|円|圆|圓|원',
  caseSensitive: false,
  unicode: true,
);

/// A currency stands in [s], right [behind] these words where they are given.
bool captureNamesMoney(String s, {RegExp? behind}) => [
  for (final re in [_currency, _rupiah, _localSign, _unsupportedCurrency])
    ...re.allMatches(s),
].any((m) => behind == null || behind.hasMatch(s.substring(0, m.start)));

// Known currency markers outside the parser's vocabulary must not fall
// through to a bare amount or a caffeine count.
final _unsupportedCurrency = RegExp(
  '(?<![$_ltr])(rub|ars|clp|twd|uyu|rubles?|ruble|roubles?)(?![$_ltr])|'
  // Listede olmayan bir yerin doları ("Jamaican dollars") ABD doları değildir.
  '(?<![$_ltr])(?!(?:$_placePattern)\\s)(?<=\\d\\s?)(?:[a-z]+(?:an|ese|ian)|fiji|taiwan|hong)\\s+(?:dollars?)(?![$_ltr])(?!\\s+(?:store|menu|tree|shop|meal))|'
  // L2-060: "lei" leu da İtalyanca zamir de olabilir. Okunan tek biçim
  // "<sayı> de lei"dir; öbür her "lei" (çıplak, bitişik, başka boşlukla)
  // sorulur, tutar ne ilk sayı ne profilin birimi diye yazılır.
  '(?<![$_ltr])(?<!\\d\\s+de\\s+)lei(?![$_ltr])|'
  // Listede olmayan harf önekli her dolar ("AR\$", "CL\$", "NT\$", "BR\$")
  // tanınmaz: USD sayılmaz, kaydedilmez.
  r'(?<![a-zA-Z])(?!(?:US|CA|C|AU|A|NZ|HK|SG|S|MX|R)\$)[a-zA-Z]{1,3}\$',
  caseSensitive: false,
);

final _anySeparatedNumber = RegExp(r'\d[.,]\d');
final _groupedNumber = RegExp(r'\d[.,]\d{3}(?!\d)');

/// Metinde TEK ve desteklenen bir açık para birimi varsa ISO kodu, yoksa
/// (işaret yok, çelişen çoklu işaret ya da desteklenmeyen birim) null.
/// ¥ belirsizdir: [profileCurrency] JPY ya da CNY ise o döner, değilse null.
/// Yalnız gösterim içindir; tutar dönüştürülmez.
String? captureExplicitCurrencyCode(String raw, {String? profileCurrency}) {
  // "six pounds": birim ancak sayı rakamla yazılınca görünür.
  final text = readSpelledNumbers(raw).text;
  if (_unsupportedCurrency.hasMatch(text)) return null;
  final codes = _explicitCurrencyCodes(text);
  if (codes.length != 1) return null;
  return _resolveSign(codes.single, profileCurrency, text);
}

bool captureNeedsCurrencyContext(CapturedEntry entry) =>
    (entry.type == CaptureType.expense || entry.type == CaptureType.income) &&
    (_hasCurrency(entry.raw) ||
        _unsupportedCurrency.hasMatch(entry.raw) ||
        _hasCurrency(readSpelledNumbers(entry.raw).text));

/// Bare finance values keep the selected-profile convention. Explicit markers
/// require a known, matching profile code; no amount conversion is performed.
bool captureCurrencyMatches(CapturedEntry entry, String? currencyCode) {
  if (!captureNeedsCurrencyContext(entry)) return true;
  final text = readSpelledNumbers(entry.raw).text;
  if (_unsupportedCurrency.hasMatch(text)) return false;
  final codes = _explicitCurrencyCodes(text);
  if (codes.length != 1 || currencyCode == null) return false;
  return _resolveSign(codes.single, currencyCode, text) ==
      currencyCode.toUpperCase();
}

/// Metindeki tek açık birim YENİ-70a birimlerinden biriyse ve tutar ayraç
/// yüzünden belirsizse true. Belge adayı yolu tarih ve saati ayıkladıktan
/// sonra kalan metni [amountToken] olarak verir (tarih ayraçları sayılmaz).
bool captureAmountSeparatorAmbiguous(String raw, {String? amountToken}) =>
    _ambiguousSeparator(amountToken ?? raw, _explicitCurrencyCodes(raw));

/// Yeni birimlerde ayraçlı tutar belirsiz mi (bkz. [_zeroDecimalCodes]).
bool _ambiguousSeparator(String raw, Set<String> codes) {
  if (codes.length != 1) return false;
  final code = codes.single;
  if (_zeroDecimalCodes.contains(code)) {
    return _anySeparatedNumber.hasMatch(raw);
  }
  return _newCodes.contains(code) && _groupedNumber.hasMatch(raw);
}

final _incomeWords = _kw(
  r'gelir(?:im)?|maaş|maas|maaş[ıi]m|maas[ıi]m|income|salary|paycheck|wages?|'
  r'kazandım|kazandim|kazandık|earned',
);
final _sleepWords = RegExp(
  '(?<![$_ltr])(uyu[$_ltr]*|uyku(?:m|yu|dan)?|sleep|slept|asleep|napped|dozed|snoozed|'
  'overslept|shut-?eye|sleeping|kestir(?:dim|dik)|s[ıi]zd[ıi]m|out cold)(?![$_ltr])|$quickCaptureSleepPattern',
  caseSensitive: false,
);
// Kestirilen saç, uykuya dalma süresi ve uyuşan ayak uyku değildir.
final _notSleep = RegExp(
  '(?<![$_ltr])(?:(?:saç|sac|sakal|perde|kumaş|kumas|tırnak|tirnak|berber|kuaför|kuafor|terzi)[$_ltr]*'
  '(?=.*kestir)|(?:fall|fell|falling|fallen)\\s+asleep|'
  '(?:baby|kids?|cat|dog|foot|leg|arm|hand)\\s+(?:is\\s+|was\\s+|has\\s+been\\s+)?asleep)(?![$_ltr])',
  caseSensitive: false,
);
final _sleepAgain = _kw('slept|sleep|uyudum|uyku');
bool _saysSleep(String raw) =>
    _sleepWords.hasMatch(raw) &&
    (!_notSleep.hasMatch(raw) ||
        _sleepAgain.hasMatch(raw.replaceAll(_notSleep, ' ')));
final _waterWords = _kw(r'su|water|(?<=(?:litre|lt|ml|bardak|şişe)\s)suyu');
final _caffeineWords = _kw(
  r'kahve(?:si|m)?|coffees?|kafein|caffeine|espressos?|çay|cay|teas?|latte|'
  r'cappuccinos?|americanos?|lattes|macchiatos?|flat whites?|cortados?|mochas?|'
  r'kahvem[ıi]|kahveyi|çay[ıi]m[ıi]?|earl grey|matcha',
);

/// Tek fincan olmadığını söyleyen, ama rakama çevrilmeyen söz.
const _drinkWord =
    '(?:kahve|cay|coffee|tea|latte|espresso|cappuccino|americano|macchiato|'
    'cortado|mocha|matcha|flat|earl|cups?|mugs?|fincan)\\p{L}*';
final _cupsUnsaid = _dayRe(
  // Sayı içeceğe bağlı olmalı: "coffee with a few friends", "coffee on the
  // balcony" (Türkçe "on"), "on numara kahve", "iki şekerli çay" bir fincandır.
  '(?:birkac|bir\\s+kac|bir\\s+suru|bircok|onlarca|epey\\p{L}*|fazla\\p{L}*|'
  'iki|uc|dort|bes|alti|yedi|sekiz|dokuz|on|cift(?!\\s+shot)|'
  'several|some|few|couple|many|much|lots?|bunch|multiple|countless|both|'
  'two|three|four|five|six|seven|eight|nine|ten|dozen|half)'
  '(?!\\s+(?:sekerli|numara))(?=(?:\\s+\\p{L}+){0,2}\\s+$_drinkWord)|'
  // "çok güzel kahve", "az şekerli kahve": nitelik, sayı değil.
  '(?:cok(?:ca)?|az|bol)(?=\\s+(?:kahve|cay))|cok(?=\\s+(?:fazla|ictim))|'
  'coffees|teas|lattes|espressos|cappuccinos|americanos|macchiatos|'
  '(?:kahve|cay)(?:ler|lar)\\p{L}*',
);
final _workoutWords = RegExp(
  '(?<![$_ltr])(koş[$_ltr]*|kos[$_ltr]*|run|ran|yürü[$_ltr]*|yuru[$_ltr]*|walk[$_ltr]*|antrenman|workout|spor|egzersiz|exercise|gym|'
  'yüz(?:dü|me|üş)[$_ltr]*|yuz(?:du|me)[$_ltr]*|swim|swam|swimming|plank|yoga|'
  'pilates|kardiyo|cardio|bisiklet[$_ltr]*|biked?|biking|cycled|cycling|'
  'jog|jogged|jogging|hiked?|hiking|fitness|rowed|rowing|lifted weights|'
  'weight training|crossfit|hiit|treadmill|stretching|esneme|spin class|'
  'stationary bike|bike ride|a[ğg][ıi]rl[ıi]k [cç]al[ıi][sş]t[ıi]m|ip atla[$_ltr]*|'
  'jump(?:ed|ing)? rope|skipping rope|boks|boxing|kick ?boks|kickboxing|spinning|zumba|tabata|elliptical|eliptik|hal[ıi] saha ma[çc][ıi] (?=.*yapt[ıi][mk])|'
  'hal[ıi] saha oynad[ıi][mk]|'
  'played (?:basketball|football|soccer|tennis|volleyball|badminton|golf|hockey|rugby)|'
  '(?<!(?:roast|roasted|butternut|baked|acorn|cooked)\\s)squash(?!\\s+(?:soup|pie|curry))|pickleball|padel|tai chi|barre|karate|judo|lift(?:ing|ed)(?!\\s+(?:the|a|an|my|his|her|some)\\s)(?: weights?)?|weights|'
  'strolled|skat(?:ed|ing)|climb(?:ed|ing)|bouldering|danc(?:ed|ing)|stretched(?!\\s+(?:the|a|an|my budget)\\s)|stretch(?=\\s*(?:[.,!\\d]|\$|session|routine|class|at|after|before))|calisthenics|'
  'paddled|kayak(?:ed|ing)|ski(?:ed|ing)|surf(?:ed|ing)(?!\\s+(?:the\\s+)?(?:web|net|internet|channels|tv|online))|'
  'kardiyo[$_ltr]*|antrenman[$_ltr]*|eliptik[$_ltr]*|zumba[$_ltr]*|pilates[$_ltr]*|'
  'kula[çc] att[ıi]m|k[üu]rek (?:[çc]ek[$_ltr]*|makine[$_ltr]*)|squat|ş[ıi]nav|s[ıi]nav(?=\\s+[çc]ek)|mekik|'
  'top oynad[ıi][mk]|dans ettim|t[ıi]rman[ıi][şs][$_ltr]*|'
  '(?:basketbol|futbol|tenis|voleybol|badminton|squash|padel) (?:oyna|[çc]al[ıi][şs])[$_ltr]*)(?![$_ltr])',
  caseSensitive: false,
);
final _stepsWords = _kw(
  r'ad[ıi]m(?:[ıi](?:m[ıi])?|day[ıi]m|l[ıi]k)?|steps?|ad[ıi]msayar[ıi]?m?|pedometer',
);
final _moodWords = _kw(
  r'mood|modum[ua]?|mod(?=\s*:?\s*[1-5](?![\d.,]))|ruh h[aâ]l[iİ]m?|moral|moralim',
);
// "4/5", "4 out of 5", "5 üzerinden 4": uygulamanın 1-5 ölçeği.
final _moodOfFive = RegExp(
  r'(?<![\d.,/])([1-5])\s*(?:/|out of)\s*5(?![\d.,/]*\d)|'
  r'(?<![\d.,/])5\s+(?:üzerinden|uzerinden|üstünden|ustunden)\s+([1-5])(?![\d.,/]*\d)',
  caseSensitive: false,
);
final _feeling = _kw(r'feeling|feel|felt|hissediyorum|hissettim|keyfim');

/// Ruh hâli puanını ölçeksiz yazar ("mood 4/5" → "mood 4").
String _plainMood(String s) {
  if (!_moodOfFive.hasMatch(s)) return s;
  final named = _moodWords.hasMatch(s);
  if (!named && !_feeling.hasMatch(s)) return s;
  final plain = s.replaceAllMapped(_moodOfFive, (m) => m[1] ?? m[2]!);
  return named ? plain : plain.replaceAll(_feeling, 'mood');
}

// F1.4 — sözcükle ruh hâli. Yalnız ruh hâli anahtar sözcüğüyle birlikte ve
// her zaman DÜŞÜK güvenle (önizleme vurgular, kullanıcı onaylar). Çok
// sözcüklü kalıplar önce denenir ("çok kötü" "kötü"den önce).
final List<(RegExp, double)> _moodAdjectives = [
  (_kw(r'çok kötü|cok kotu|very bad'), 1),
  (_kw(r'çok iyi|cok iyi|very good'), 5),
  (_kw(r'fena değil|fena degil|idare eder|not bad|so-so'), 3),
  (_kw(r'berbat|awful|terrible'), 1),
  (
    _kw(r'harika|mükemmel|mukemmel|muhteşem|muhtesem|great|amazing|excellent'),
    5,
  ),
  (_kw(r'kötü|kotu|düşük|dusuk|bad|low'), 2),
  (_kw(r'iyi|güzel|guzel|good'), 4),
  (_kw(r'normal|okay|ok|meh'), 3),
];

double? _moodFromWords(String raw) {
  for (final (pattern, score) in _moodAdjectives) {
    if (pattern.hasMatch(raw)) return score;
  }
  return null;
}

// F1.4 — "23:30-07:00 uyudum" / "slept 23.15–6.45": saat aralığından uyku.
final _clockRange = RegExp(
  r'(?<![\d.:])([01]?\d|2[0-3])[:.]([0-5]\d)\s*[-–—]\s*([01]?\d|2[0-3])[:.]([0-5]\d)(?![\d.:])',
);

double? _sleepRangeHours(String raw) {
  final m = _clockRange.firstMatch(raw);
  if (m == null) return null;
  final start = int.parse(m[1]!) * 60 + int.parse(m[2]!);
  final end = int.parse(m[3]!) * 60 + int.parse(m[4]!);
  var minutes = end - start;
  if (minutes <= 0) minutes += 24 * 60; // gece yarısını geçen aralık
  final hours = minutes / 60;
  return hours > 0 && hours <= 16 ? hours : null;
}
