// L2-059 — yerel kurallar: sayısal tarihin gün/ay sırası, profil listesindeki
// para birimleri, yerin doları, sterlin ile ağırlık ve "k" binliği.
part of 'quick_capture_parser.dart';

/// L2-059: sayısal kısa tarihte gün mü önce yazılır? Bir yer ve dil için tek
/// kural: İngilizce ABD ve çevresinde ay önce (false), öbür İngilizce
/// ülkelerde gün önce (true); ülkesi bilinmeyen İngilizce ve Kanada'da null
/// (iki okuması olan tarih sorulur). Öbür dillerde gün önce; ja/zh/ko yıl-ay-gün
/// sırasını [captureDayOf] kendi tutar.
bool? captureDayFirst({String? languageCode, String? countryCode}) {
  final country = countryCode?.toUpperCase();
  // ja/ko/zh ay önce yazar; Hong Kong ve Makao gün ([captureDayOf] ülkeyle).
  if (const {'ja', 'ko'}.contains(languageCode)) return false;
  // Singapur Çincesinde ve ABD İspanyolcasında iki sıra da yaygındır:
  // yer bilinir ama sıra bilinmez, iki okuması olan tarih sorulur (null).
  if (languageCode == 'zh') {
    return country == 'SG' ? null : country == 'HK' || country == 'MO';
  }
  if (languageCode == 'es' && country == 'US') return null;
  if (languageCode != 'en') return true;
  if (country == null || country.isEmpty || country == 'CA') return null;
  return !_monthFirstPlaces.contains(country);
}

/// Ay-gün sırasıyla yazan yerler (ABD ve ona bağlı bölgeler, Filipinler).
const _monthFirstPlaces = {
  'US', 'PR', 'GU', 'VI', 'AS', 'MP', 'UM', 'PH', 'FM', 'MH', 'PW', //
};

/// L2-059: profilde seçilebilen ve metinde kodla yazılabilen para birimleri
/// (Ayarlar'daki liste; bir test ikisini eşit tutar).
const captureListedCurrencyCodes = {
  'GBP', 'CHF', 'CAD', 'AUD', 'SEK', 'NOK', 'DKK', 'CZK', 'HUF', 'RON', //
  'MXN', 'ZAR', 'SGD', 'HKD', 'NZD', 'AED', 'SAR',
};
final _listedCodePattern = captureListedCurrencyCodes
    .map((c) => c.toLowerCase())
    .join('|');

/// Çıplak "\$" ve "dollar" yerin dolarıdır: profil bunlardan biriyse o alınır.
const _dollarPlaces = {'USD', 'CAD', 'AUD', 'NZD', 'SGD', 'HKD', 'MXN'};

/// Adıyla söylenen dolarlar (küçük harfle; boşluk tek sayılır).
const _placeCodes = {
  'australian': 'AUD', 'aussie': 'AUD', 'avustralya': 'AUD', //
  'canadian': 'CAD', 'kanada': 'CAD', //
  'new zealand': 'NZD', 'kiwi': 'NZD', 'yeni zelanda': 'NZD', //
  'singapore': 'SGD', 'singapur': 'SGD', 'hong kong': 'HKD', //
  'us': 'USD', 'american': 'USD', 'amerikan': 'USD', 'abd': 'USD', //
};
final _placePattern = _placeCodes.keys
    .map((k) => k.replaceAll(' ', r'\s+'))
    .join('|');

/// Yeriyle söylenen öbür birimler: (kalıp, kod). Yer söylenmezse ("francs",
/// "kron") hangisi olduğu belli değildir, okunmaz.
final _namedMoney = [
  (r'(?:swiss|[iİ]svi[cç]re)\s+fran(?:cs?|g[ıi]|k)[a-zığüşöç]*', 'CHF'),
  (r'(?:hungarian\s+)?forint[a-zığüşöç]*', 'HUF'),
  (r'(?:korean|kore)\s+won[a-zığüşöç]*', 'KRW'),
  (r'(?:japanese|japon)\s+yen[a-zığüşöç]*', 'JPY'),
  (r'(?:czech|[çcÇ]ek)\s+(?:korun|kron|crown)[a-zığüşöç]*', 'CZK'),
  (r'(?:mexican|meksika)\s+peso[a-zığüşöç]*', 'MXN'),
  (r'(?:indian|hint)\s+rup[a-zığüşöç]*', 'INR'),
  (r'(?:swedish|[iİ]sve[çc])\s+(?:kron|crown)[a-zığüşöç]*', 'SEK'),
  (r'(?:norwegian|norve[çc])\s+(?:kron|crown)[a-zığüşöç]*', 'NOK'),
  (r'(?:danish|danimarka)\s+(?:kron|crown)[a-zığüşöç]*', 'DKK'),
];
final _namedMoneyPattern = _namedMoney.map((e) => e.$1).join('|');
final _namedMoneyWhole = [
  for (final (pattern, code) in _namedMoney)
    (RegExp('^(?:$pattern)\$', caseSensitive: false), code),
];
String? _namedMoneyCode(String sign) => _namedMoneyWhole
    .where((e) => e.$1.hasMatch(sign))
    .map((e) => e.$2)
    .firstOrNull;

/// Ağırlık sözcüğü: "lost 2 pounds", "I weigh 150 pounds" para değildir.
final _weightWords = RegExp(
  r'(?<![a-zA-Z])(?:lost|lose|losing|gained|gain|gaining|weigh[a-z]*|'
  r'heavier|lighter|scales?\s+(?:says?|said|reads?|shows?|showed)|lbs?|lift(?:ed|ing|s)?|deadlift[a-z]*|squat[a-z]*|'
  r'benched|bench\s+press(?:ed)?|carr(?:y|ied|ying)|dumbbells?|'
  r'kettlebells?|barbells?|reps?|press(?:ed)?|curl(?:s|ed)?|oz|ounces?|'
  r'stone|caught|fish|baby|born)(?![a-zA-Z])',
  caseSensitive: false,
);

/// ¥ JPY ya da CNY profilinde o birimdir, başka profilde belirsizdir (null);
/// birden çok birimi adlandıran her yerel işaret de öyle ([_localCode]).
/// Çıplak "\$" ya da "dollar" bir dolar ülkesinin profilinde o dolardır
/// ("USD" ya da "US\$" yazıldıysa ABD doları kalır).
String? _resolveSign(String code, String? profileCurrency, String raw) {
  final profile = profileCurrency?.toUpperCase();
  // Meksika'da "\$" pesodur, ama "dollars", "bucks", "dólares" ABD dolarıdır.
  if (code == 'USD' &&
      profile == 'MXN' &&
      RegExp(
        r'(?<![a-zA-Z])(?:dollars?|bucks|d[oó]lar\p{L}*)',
        caseSensitive: false,
        unicode: true,
      ).hasMatch(raw)) {
    return code;
  }
  if (code == 'USD' &&
      profile != null &&
      _dollarPlaces.contains(profile) &&
      !RegExp(
        r'(?<![a-zA-Z])(?:us(?:d(?![a-zA-Z])|\$|\s+dollar)|american\s+dollar|'
        r'(?:amerikan|abd)\s+dolar)',
        caseSensitive: false,
      ).hasMatch(raw)) {
    return profile;
  }
  // Birden çok birimi adlandıran işaret ("¥", "kr", "Fr.", "lei") profilin
  // birimiyse odur; değilse belirsizdir, sorulur (null).
  if (!code.contains('|')) return code;
  return code.split('|').contains(profile) ? profile : null;
}

// L2-059: para işaretli metinde "1.5k" bindir ("\$1.5k" 1500, 1,5 değil).
// Hemen ardından harf gelirse ("5 km") çarpan değildir.
final _kSuffix = RegExp(
  r'(?<![\d.,])(\d+(?:[.,]\d+)?)\s?[kK](?![\p{L}\p{N}-])',
  unicode: true,
);

/// [_thousandSuffix] belge adayı yolu için ("fatura 3K TL" 3000).
String captureThousandSuffix(String text) => _thousandSuffix(text);

String _thousandSuffix(String text) {
  if (!_hasCurrency(text)) return text;
  return text.replaceAllMapped(_kSuffix, (m) {
    final v = double.tryParse(m[1]!.replaceAll(',', '.'));
    if (v == null) return m[0]!;
    final n = v * 1000;
    final whole = n.roundToDouble() == n;
    return whole ? n.toInt().toString() : n.toString();
  });
}

/// A sum has two decimals, never one: "155.6 pounds" may be a weight.
final _oneDecimalPounds = RegExp(
  r'\d[.,]\d\s*pounds?(?![a-zA-Z])',
  caseSensitive: false,
);

/// Metnin tek sterlin işareti "pound(s)" sözcüğüyse true.
bool _poundOnly(String text) {
  final signs = [
    for (final m in _currency.allMatches(text)) m[0]!.trim().toLowerCase(),
  ];
  return signs.isNotEmpty && signs.every((w) => w.startsWith('pound'));
}

// ¥ hem JPY hem CNY için kullanılır: profil bu ikisinden biriyse o alınır,
// değilse eşleşmez (YENİ-70 tasarım notu §4).
const _yenOrYuan = 'JPY|CNY';
// "60 rupees": birden çok ülkenin parası.
const _anyRupee = 'INR|PKR|LKR|NPR';

// Sıfır ondalıklı birimler: ayraçlı sayı ("¥1,500", "₩15.000") binlik mi
// ondalık mı bilinemez; tutar uydurulmaz, parça anlaşılmadı kalır.
const _zeroDecimalCodes = {'JPY', 'KRW', 'IDR', _yenOrYuan};
// Yeni birimlerde binlik görünümlü sayı ("R$ 1.234", "₹1,500") de belirsizdir.
const _newCodes = {
  'JPY', 'KRW', 'INR', 'BRL', 'IDR', 'PLN', 'CNY', _yenOrYuan, //
  ...captureListedCurrencyCodes,
  ..._localCodes,
};

// Explicit currency is still present in raw text until persistence. Validate
// its identity rather than interpreting every marker as the profile currency.
/// The only currency mark of [raw] is a bare dollar sign ("\$12"): no
/// "USD", "US\$", "dollar(s)" or "bucks" names it. Such a sign is a dollar of
/// some place; without a currency the person chose it is asked, never read
/// as USD (story strip, device desk 19).
bool captureBareDollarSign(String raw) {
  final marks = [
    for (final m in _currency.allMatches(raw)) m.group(0)!.trim().toLowerCase(),
  ];
  return marks.isNotEmpty && marks.every((w) => w == r'$');
}

Set<String> _explicitCurrencyCodes(String raw) => {
  for (final match in _currency.allMatches(raw))
    _namedMoneyCode(match.group(0)!.trim()) ??
        switch (match.group(0)!.trim().toLowerCase()) {
          final w
              when _placeCodes.keys.any((k) => _named(w).startsWith('$k ')) =>
            _placeCodes.entries
                .firstWhere((e) => _named(w).startsWith('${e.key} '))
                .value,
          'yen' => 'JPY',
          'yuan' || 'rmb' => 'CNY',
          final w when w.startsWith('rup') => _anyRupee,
          final w when w.startsWith('zlot') => 'PLN',
          'tl' || 'try' || '₺' => 'TRY',
          'usd' || 'dollar' || 'dollars' || 'bucks' || r'$' => 'USD',
          'eur' || '€' => 'EUR',
          'jpy' => 'JPY',
          'krw' || '₩' => 'KRW',
          'inr' || '₹' => 'INR',
          'brl' || r'r$' || 'reais' || 'real' => 'BRL',
          'idr' => 'IDR',
          'pln' || 'zł' => 'PLN',
          'cny' || '元' => 'CNY',
          '¥' || '￥' => _yenOrYuan,
          '£' || 'quid' => 'GBP',
          r'us$' => 'USD',
          r'c$' || r'ca$' => 'CAD',
          r'a$' || r'au$' => 'AUD',
          r'nz$' => 'NZD',
          r'hk$' => 'HKD',
          r's$' || r'sg$' => 'SGD',
          r'mx$' => 'MXN',
          final w when w.startsWith('sterlin') || w.startsWith('pound') =>
            'GBP',
          final w when captureListedCurrencyCodes.contains(w.toUpperCase()) =>
            w.toUpperCase(),
          final w when w.startsWith('lira') => 'TRY',
          final w when w.startsWith('dolar') => 'USD',
          final w when w.startsWith('euro') || w.startsWith('avro') => 'EUR',
          _ => throw StateError('Unrecognized currency regex match'),
        },
  if (_rupiah.hasMatch(raw)) 'IDR',
  for (final m in _localSign.allMatches(raw)) _localCode(m[0]!),
};

// L2-060 — yerel yazılışlar: tutarın yanındaki "kr", "Kč", "Ft", "lei",
// "Fr.", "rand", "dirham", "dólares". Büyük/küçük harf önemlidir: "Ft"
// forinttir, "500 ft" ayaktır; tutardan sonra "kr" küçük yazılır. Sözcük de
// olabilen işaret ("lei" İtalyancada "o"dur, "Fr." Almancada cuma) yalnız
// sayıdan hemen sonra para sayılır;
// birden çok birimi adlandıran işaret profilin birimiyse odur, yoksa sorulur.
const _localBefore = r'(?<=\d\s?)';
const _localAfter = r'(?![\p{L}\p{N}])';
final _localSign = RegExp(
  '$_localBefore(?:kr\\.?|[Kk]ron(?:or|er|ur)|[Kk]rónur|Kč|KČ|'
  '[Kk]orun[ay]?|Ft|[Ff]orint(?:s|ot|ok)?|[Rr]ands?|[Dd]irhams?|Dhs?|DHS?|'
  // "Fr" Almancada cuma, "Krone" diş kronudur: yalnız "Fr." ve "SFr." alınır.
  '[Ff]ranken|[Ff]rancs?|S?Fr\\.(?!\\s?\\d)|[Pp]esos)$_localAfter|'
  // Arapça; ekli biçim ("50 ريالاً") de. "ريال مدريد" kulüptür, para değil.
  '$_localBefore(?:درهم|دراهم|ريال|ريالات)[اً]{0,2}(?![\\p{L}\\p{N}])'
  '(?!\\s*(?:مدريد|سوسيداد|بيتيس|مايوركا|سرقسطة|بلد الوليد))|'
  // Danca ve Norveççe tutardan önce de yazar: "kr. 50", "kr 50".
  r'(?<![\p{L}\p{N}])[Kk]r\.?\s?(?=\d)|'
  // Rumence: yalnız "50 de lei" okunur (her boşluk, her harf büyüklüğü).
  // Çıplak "lei" İtalyancada zamirdir ("Alle 5 lei è uscita", "Il 12 lei
  // compie gli anni") ve okunmaz: parça sorulur ([_unsupportedCurrency]);
  // "RON" yazılırsa o okunur. Birim tahmin edilmez.
  r'(?<=\d\s+)[Dd][Ee]\s+[Ll][Ee][Ii](?![\p{L}\p{N}])|'
  // "dólares" ABD doları ya da profildeki dolardır, sayı gerekmez ("dollars").
  r'(?<![\p{L}\p{N}])[Dd][óÓ]lar(?:es)?(?![\p{L}\p{N}])',
  unicode: true,
);

/// Yerel işaretin ISO kodu; birden çok birim "|" ile ayrılır, profil seçer.
String _localCode(String sign) => switch (sign
    .trim()
    .toLowerCase()
    .replaceAll('.', '')
    .replaceAll(RegExp(r'\s+'), ' ')) {
  'kr' => 'SEK|NOK|DKK|ISK',
  'kronor' => 'SEK',
  'kroner' => 'NOK|DKK',
  'kronur' || 'krónur' => 'ISK',
  'kč' || 'koruna' || 'korun' || 'koruny' => 'CZK',
  'ft' || 'forint' || 'forints' || 'forintot' || 'forintok' => 'HUF',
  'de lei' => 'RON|MDL',
  'rand' || 'rands' => 'ZAR',
  'dirham' || 'dirhams' || 'dh' || 'dhs' => 'AED|MAD',
  final w when w.startsWith('درهم') || w.startsWith('دراهم') => 'AED|MAD',
  final w when w.startsWith('ريال') => 'SAR|QAR|OMR|YER',
  'franken' => 'CHF',
  'fr' || 'sfr' || 'franc' || 'francs' => 'CHF|XOF|XAF',
  'pesos' => 'MXN|ARS|CLP|COP|PHP|UYU|DOP',
  _ => 'USD', // dólar, dólares: [_resolveSign] yerin dolarını seçer
};

String _named(String sign) => sign.replaceAll(RegExp(r'\s+'), ' ');

/// Listede olmayan yerel kodlar (SEK, CZK, HUF, ZAR, CHF listede): binlik
/// görünümlü sayı onlarda da sorulur.
const _localCodes = {
  'SEK|NOK|DKK|ISK', 'NOK|DKK', 'ISK', 'RON|MDL', //
  'AED|MAD', 'SAR|QAR|OMR|YER', 'CHF|XOF|XAF', 'MXN|ARS|CLP|COP|PHP|UYU|DOP',
};

// Brazilian sums as people write them: "25 reais", "R$ 1.250,75". The closed
// shapes below are sure; any other sentence of the writer's own spending is
// asked, and where the words name no spending of the writer nothing is offered.
final _brazilWritten = RegExp(
  r'(?<=\d\s?)reais(?!\p{L})|(?<=\s1\s?)real(?!\p{L})|\d\.\d{3}(?!\d)|\d,\d{3}(?!\d)',
  unicode: true,
  caseSensitive: false,
);
const _brazilSum =
    r'(?:r\$\s?(?:\d{1,3}(?:\.\d{3})+|\d+)(?:,\d{1,2})?|'
    r'(?:\d{1,3}(?:\.\d{3})+|\d+)(?:,\d{1,2})?\s?(?:r\$|brl|reais)|1\s?real)';
// What changes the sum or the payer behind a preposition.
const _brazilOpen =
    r'(?:dias?|m[eê]s|meses|semanas?|anos?|horas?|pessoas?|cada|vez(?:es)?|'
    r'parcelas?|volta|troco|desconto|reembolso|estorno|menos|mais|sal[aá]rio|'
    r'renda|ele|ela|eles|elas|que|se|n[aã]o)';
const _brazilWhere =
    r'(?:\s+(?:n[oa]s?|num|numa|em|de|d[oa]s?|com|por|pel[oa]s?|para|pr[ao]s?|ao?s?|[àa]s?)'
    r'(?:\s+(?:o|a|os|as|um|uma|meu|minha))?\s+(?!'
    '$_brazilOpen'
    r'(?!\p{L}))\p{L}{2,}){0,3}';
// Everyday things that are only ever bought.
const _brazilThing =
    r'(?:mercado|supermercado|padaria|farm[aá]cia|restaurante|lanchonete|'
    r'almo[cç]o|jantar|lanche|caf[eé]|pizza|gasolina|[oô]nibus|metr[oô]|t[aá]xi|'
    r'estacionamento)';
final _brazilClear = RegExp(
  r'^(?:(?:hoje|ontem|[àa] (?:noite|tarde)|de manh[aã]|eu|e|depois)\s+)*'
  '(?:gastei|paguei)\\s+$_brazilSum$_brazilWhere(?:\\s+hoje)?[\\s.!]*\$|'
  '^$_brazilThing[,:]?\\s+$_brazilSum[\\s.!]*\$|'
  '^$_brazilSum\\s+(?:(?:n[oa]|em|de|d[oa])\\s+)?$_brazilThing[\\s.!]*\$',
  unicode: true,
  caseSensitive: false,
);
final _brazilBare = RegExp(
  '^$_brazilSum[\\s.!]*\$',
  unicode: true,
  caseSensitive: false,
);
final _brazilOwn = RegExp(
  r'(?<!\p{L})(?:gastei|paguei|comprei)(?!\p{L})',
  unicode: true,
  caseSensitive: false,
);
final _brazilDenied = RegExp(
  r'(?<!\p{L})(?:n[aã]o|nunca|nem|jamais)(?!\p{L})',
  unicode: true,
  caseSensitive: false,
);
final _brazilSize = RegExp(
  r'(?<!\p{L})(?:mil|milh|bilh)|\d[\d.,]*[^\d.,]+\d',
  unicode: true,
  caseSensitive: false,
);

// "R$ 25 reais": said twice, the sign is enough.
final _brazilTwice = RegExp(
  r'(r\$\s?\d[\d.,]*)\s?reais(?!\p{L})',
  unicode: true,
  caseSensitive: false,
);

/// [e] as read from [text] (its day words taken out), kept only as far as the
/// words carry a Brazilian sum that [_brazilWritten] finds.
CapturedEntry _brazilJudged(CapturedEntry e, String text) {
  final words = text
      .trim()
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAllMapped(_brazilTwice, (m) => m[1]!);
  if (e.type != CaptureType.expense && e.type != CaptureType.income ||
      !_brazilWritten.hasMatch(words) ||
      !_explicitCurrencyCodes(text).contains('BRL') ||
      // "recebi 1.250 reais": money that came in has its own closed sentence.
      captureToldIn(e.raw) == CaptureTold.cameIn) {
    return e;
  }
  if (e.type == CaptureType.expense && _brazilClear.hasMatch(words)) return e;
  // "25 reais" alone is asked, as "25 euros" is.
  final own =
      _brazilBare.hasMatch(words) ||
      _brazilOwn.hasMatch(words) && !_brazilDenied.hasMatch(words);
  if (!own) return CapturedEntry(type: CaptureType.unknown, raw: e.raw);
  return CapturedEntry(
    type: CaptureType.expense,
    raw: e.raw,
    amount: _brazilSize.hasMatch(words) ? null : e.amount,
    unit: e.unit,
    confident: false,
  );
}
