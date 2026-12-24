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
  // ja/ko/zh ay önce yazar ([_DayScan] de öyle okur); Hong Kong ve Makao gün.
  if (const {'ja', 'ko'}.contains(languageCode)) return false;
  if (languageCode == 'zh') return country == 'HK' || country == 'MO';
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

/// Ağırlık sözcüğü: "lost 2 pounds", "I weigh 150 pounds" para değildir.
final _weightWords = RegExp(
  r'(?<![a-zA-Z])(?:lost|lose|losing|gained|gain|gaining|weigh[a-z]*|'
  r'heavier|lighter|lbs?|lift(?:ed|ing|s)?|deadlift[a-z]*|squat[a-z]*|'
  r'benched|bench\s+press(?:ed)?|carr(?:y|ied|ying)|dumbbells?|'
  r'kettlebells?|barbells?|reps?|press(?:ed)?|curl(?:s|ed)?|oz|ounces?|'
  r'stone|caught|fish|baby|born)(?![a-zA-Z])',
  caseSensitive: false,
);

/// ¥ JPY ya da CNY profilinde o birimdir, başka profilde belirsizdir (null).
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
        r'(?<![a-zA-Z])us(?:d(?![a-zA-Z])|\$)',
        caseSensitive: false,
      ).hasMatch(raw)) {
    return profile;
  }
  if (code != _yenOrYuan) return code;
  return profile == 'JPY' || profile == 'CNY' ? profile : null;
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

/// Metnin tek sterlin işareti "pound(s)" sözcüğüyse true.
bool _poundOnly(String text) {
  final signs = [
    for (final m in _currency.allMatches(text)) m[0]!.trim().toLowerCase(),
  ];
  return signs.isNotEmpty && signs.every((w) => w.startsWith('pound'));
}
