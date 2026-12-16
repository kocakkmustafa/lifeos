/// v2 L3 — doğal-dil hızlı kayıt: DETERMİNİSTİK çekirdek parser (saf Dart).
///
/// Mimari karar (FABLE_PLAN_V2 S12): küçük cihaz-içi model serbest üretimde
/// halüsinasyonludur ama YAPILANDIRILMIŞ çıkarım güvenlidir; ve özellik
/// MODELSİZ de herkes için çalışmalıdır. Bu yüzden çekirdek, tamamen
/// deterministik bir kural parser'ıdır (regex + anahtar sözcük, TR+EN):
/// hızlı, offline, %100 test edilebilir. Telefonda model yoktur (LIFE-093);
/// bulut tabanlı bir katman eklenirse serbest-formu bu ŞEMAYA çevirir ve aynı
/// doğrulamadan geçer.
///
/// Dürüstlük kuralları:
/// - Anlaşılmayan parça UYDURULMAZ → [CaptureType.unknown] olarak işaretlenir
///   ve önizlemede "anlaşılmadı" görünür; asla otomatik yazılmaz.
/// - Belirsiz yorum (ör. "kahve 15") düşük güvenle işaretlenir; önizleme
///   vurgular, kullanıcı düzeltir (zorunlu onay adımı zaten var).
library;

import 'package:lifeos/domain/compute/quick_capture_lexicon.dart';

enum CaptureType {
  expense,
  income,
  water,
  sleep,
  caffeine,
  workout,
  steps,
  mood,
  unknown,
}

class CapturedEntry {
  final CaptureType type;

  /// Birincil sayı: TL tutarı / ml / saat / dk / adet / adım / 1-5 mood.
  final double? amount;

  /// Normalize birim etiketi ('tl', 'ml', 'saat', 'dk', 'adet', 'adım').
  final String? unit;

  /// Kaynak metin parçası (önizleme + düzeltme için).
  final String raw;

  /// Kural belirsizse false — önizlemede vurgulanır, otomatik güven verilmez.
  final bool confident;

  const CapturedEntry({
    required this.type,
    required this.raw,
    this.amount,
    this.unit,
    this.confident = true,
  });
}

/// Mood capture uses the existing discrete 1-5 scale at every input boundary.
/// A fractional value must never be previewed and then silently truncated.
bool isValidMoodCaptureAmount(double amount) =>
    amount.isFinite &&
    amount >= 1 &&
    amount <= 5 &&
    amount == amount.truncateToDouble();

/// Tek satırlık serbest girdiyi parçalara ayırır ve her parçayı sınıflar.
/// Parça ayırıcıları: virgül (ondalık "7,5" HARİÇ — rakamlar arasındaki
/// virgül bölmez), orta nokta, noktalı virgül, satır sonu, " ve ".
List<CapturedEntry> parseQuickCapture(String input) => [
  for (final s in splitCaptureSegments(input)) _parseSegment(s),
];

final _splitBase = RegExp(r'[;·\n]|,(?!\d)| ve ');

/// Girdiyi parçalara böler (bkz. [parseQuickCapture]); aday ayrıştırıcı
/// (LIFE-P0-03) aynı bölmeyi paylaşır ki iki yol ayrışmasın.
///
/// [englishAnd] true ise " and " de ayırıcıdır (aday ayrıştırıcı kullanır;
/// eski hızlı-kayıt davranışı değişmesin diye varsayılan kapalı).
List<String> splitCaptureSegments(String input, {bool englishAnd = false}) {
  final base = input
      .split(_splitBase)
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty);
  if (!englishAnd) return base.toList();
  // " and ": yalnız iki yanında da rakam varsa ayırıcı ("water 500 and coffee 2");
  // "bread and butter 45 tl" tek parça kalır.
  final digit = RegExp(r'\d');
  final out = <String>[];
  for (final seg in base) {
    final parts = seg.split(' and ');
    var cur = parts.first;
    for (final p in parts.skip(1)) {
      if (digit.hasMatch(cur) && digit.hasMatch(p)) {
        out.add(cur.trim());
        cur = p;
      } else {
        cur = '$cur and $p';
      }
    }
    if (cur.trim().isNotEmpty) out.add(cur.trim());
  }
  return out;
}

/// Tek bir parçayı sınıflar ([parseQuickCapture] ile aynı kural seti).
CapturedEntry parseCaptureSegment(String segment) => _parseSegment(segment);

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
  '(?<![$_ltr])(tl|lira|try|usd|eur|dolar[$_ltr]*|dollars?|euro[$_ltr]*|'
  'jpy|krw|inr|brl|idr|pln|cny)(?![$_ltr])|'
  r'(?<![a-zA-Z])R\$|'
  '(?<![$_ltr])zł(?![$_ltr])|'
  // 元 "元気", "单元", "元素", "公元" gibi sözcüklerde de geçer: yalnız sayıya
  // bitişikse ve öbür yanında CJK/kana harfi yoksa ("120 元", "120元",
  // "元120"; "单元 3", "3 元素", "公元2026" değil).
  r'(?<=\d)\s*元(?![぀-ヿ㐀-鿿])|'
  r'(?<![぀-ヿ㐀-鿿])元(?=\d)|'
  '[₺\$€¥￥₩₹]',
  caseSensitive: false,
);
// "Rp" yalnız bir sayıya bitişik ya da boşlukla ayrılmışsa para birimidir
// ("Rp 50000", "50000 Rp", "Rp50.000"); metin içindeki başka "Rp" sayılmaz.
final _rupiah = RegExp(r'(?<![a-zA-Z])Rp\.?\s*(?=\d)|(?<=\d)\s*Rp(?![a-zA-Z])');
bool _hasCurrency(String raw) =>
    _currency.hasMatch(raw) || _rupiah.hasMatch(raw);

// Known currency markers outside the parser's vocabulary must not fall
// through to a bare amount or a caffeine count.
final _unsupportedCurrency = RegExp(
  '(?<![$_ltr])(gbp|chf|cad|aud|sek|nok|dkk|czk|huf|ron|'
  'mxn|zar|sgd|hkd|nzd|aed|sar|rub)(?![$_ltr])|[£]|'
  // Harf önekli dolarlar USD değildir ("BR$" de: "R$" ancak önünde harf
  // yoksa BRL).
  r'(?<![a-zA-Z])(C|A|NZ|HK|SG|S|BR|MX|CA|AU|NT)\$',
  caseSensitive: false,
);

// ¥ hem JPY hem CNY için kullanılır: profil bu ikisinden biriyse o alınır,
// değilse eşleşmez (YENİ-70 tasarım notu §4).
const _yenOrYuan = 'JPY|CNY';

// Sıfır ondalıklı birimler: ayraçlı sayı ("¥1,500", "₩15.000") binlik mi
// ondalık mı bilinemez; tutar uydurulmaz, parça anlaşılmadı kalır.
const _zeroDecimalCodes = {'JPY', 'KRW', 'IDR', _yenOrYuan};
// Yeni birimlerde binlik görünümlü sayı ("R$ 1.234", "₹1,500") de belirsizdir.
const _newCodes = {'JPY', 'KRW', 'INR', 'BRL', 'IDR', 'PLN', 'CNY', _yenOrYuan};
final _anySeparatedNumber = RegExp(r'\d[.,]\d');
final _groupedNumber = RegExp(r'\d[.,]\d{3}(?!\d)');

// Explicit currency is still present in raw text until persistence. Validate
// its identity rather than interpreting every marker as the profile currency.
Set<String> _explicitCurrencyCodes(String raw) => {
  for (final match in _currency.allMatches(raw))
    switch (match.group(0)!.trim().toLowerCase()) {
      'tl' || 'lira' || 'try' || '₺' => 'TRY',
      'usd' || 'dollar' || 'dollars' || r'$' => 'USD',
      'eur' || '€' => 'EUR',
      'jpy' => 'JPY',
      'krw' || '₩' => 'KRW',
      'inr' || '₹' => 'INR',
      'brl' || r'r$' => 'BRL',
      'idr' => 'IDR',
      'pln' || 'zł' => 'PLN',
      'cny' || '元' => 'CNY',
      '¥' || '￥' => _yenOrYuan,
      final w when w.startsWith('dolar') => 'USD',
      final w when w.startsWith('euro') => 'EUR',
      _ => throw StateError('Unrecognized currency regex match'),
    },
  if (_rupiah.hasMatch(raw)) 'IDR',
};

/// Metinde TEK ve desteklenen bir açık para birimi varsa ISO kodu, yoksa
/// (işaret yok, çelişen çoklu işaret ya da desteklenmeyen birim) null.
/// ¥ belirsizdir: [profileCurrency] JPY ya da CNY ise o döner, değilse null.
/// Yalnız gösterim içindir; tutar dönüştürülmez.
String? captureExplicitCurrencyCode(String raw, {String? profileCurrency}) {
  if (_unsupportedCurrency.hasMatch(raw)) return null;
  final codes = _explicitCurrencyCodes(raw);
  if (codes.length != 1) return null;
  return _resolveYen(codes.single, profileCurrency);
}

String? _resolveYen(String code, String? profileCurrency) {
  if (code != _yenOrYuan) return code;
  final profile = profileCurrency?.toUpperCase();
  return profile == 'JPY' || profile == 'CNY' ? profile : null;
}

bool captureNeedsCurrencyContext(CapturedEntry entry) =>
    (entry.type == CaptureType.expense || entry.type == CaptureType.income) &&
    (_hasCurrency(entry.raw) || _unsupportedCurrency.hasMatch(entry.raw));

/// Bare finance values keep the selected-profile convention. Explicit markers
/// require a known, matching profile code; no amount conversion is performed.
bool captureCurrencyMatches(CapturedEntry entry, String? currencyCode) {
  if (!captureNeedsCurrencyContext(entry)) return true;
  if (_unsupportedCurrency.hasMatch(entry.raw)) return false;
  final codes = _explicitCurrencyCodes(entry.raw);
  if (codes.length != 1 || currencyCode == null) return false;
  return _resolveYen(codes.single, currencyCode) == currencyCode.toUpperCase();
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

final _incomeWords = _kw(r'gelir|maaş|maas|income|salary|kazandım|kazandim');
final _sleepWords = RegExp(
  '(?<![$_ltr])(uyu[$_ltr]*|uyku|sleep|slept)|$quickCaptureSleepPattern',
  caseSensitive: false,
);
final _waterWords = _kw(r'su|water');
final _caffeineWords = _kw(
  r'kahve|coffee|kafein|caffeine|espresso|çay|cay|tea',
);
final _workoutWords = RegExp(
  '(?<![$_ltr])(koş[$_ltr]*|kos[$_ltr]*|run|ran|yürü[$_ltr]*|yuru[$_ltr]*|walk[$_ltr]*|antrenman|workout|spor|egzersiz|exercise|gym)(?![$_ltr])',
  caseSensitive: false,
);
final _stepsWords = _kw(r'adım|adim|steps?');
final _moodWords = _kw(r'mood|ruh hali|ruh halim|moral|moralim');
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

// Match the number with its own unit, including attached units and mixed
// durations. Looking for a unit anywhere in the segment misreads 1h30min.
final _durationParts = RegExp(
  r'([+−-]?(?:\d+(?:[.,]\d+)?|[.,]\d+))\s*(saat|sa|hours?|hrs?|h|dakika|dk|minutes?|mins?|m)(?![a-zA-ZçğıiİöşüÇĞIÖŞÜ])',
  caseSensitive: false,
);
final _durationHours = _kw(r'saat|sa|hours?|hrs?|h');

final _durationContext = _kw(
  r'i|for|today|tonight|yesterday|last|night|this|morning|about|approximately|'
  r'ben|bugün|bugun|dün|dun|gece|bu|sabah|boyunca|yaklaşık|yaklasik',
);

double? _durationMinutes(String raw) {
  final lexical = quickCaptureSleepMinutes(raw);
  if (lexical.matched) return lexical.minutes;
  final parts = _durationParts.allMatches(raw).toList();
  // A duration is either completely unit-bearing, or genuinely unitless.
  // Permit ordinary TR/EN sentence words around it, not arbitrary leftover
  // tokens that could be an unsupported unit. NaN fails the range check.
  var remainder = raw
      .replaceAll(_sleepWords, ' ')
      .replaceAll(_workoutWords, ' ');
  if (parts.isEmpty) {
    if (_numbers.allMatches(raw).length != 1) return double.nan;
    remainder = remainder.replaceAll(_numbers, ' ');
  } else {
    remainder = remainder.replaceAll(_durationParts, ' ');
    if (_numbers.hasMatch(remainder)) return double.nan;
  }
  remainder = remainder.replaceAll(_durationContext, ' ');
  if (remainder.replaceAll(RegExp(r'[\s.!?]'), '').isNotEmpty) {
    return double.nan;
  }
  if (parts.isEmpty) return null;
  var minutes = 0.0;
  for (final part in parts) {
    final value = double.parse(part.group(1)!.replaceAll(',', '.'));
    minutes += value * (_durationHours.hasMatch(part.group(2)!) ? 60 : 1);
  }
  return minutes;
}

// Bitişik birimler ("1.5l", "500ml"): rakamdan sonra da eşleşir.
final _mlUnits = RegExp(
  '(?<![$_ltr])(ml|mililitre)(?![$_ltr])|(?<=\\d)\\s*ml(?![$_ltr])',
  caseSensitive: false,
);
final _literUnits = RegExp(
  '(?<![$_ltr])(litre|liters?|lt)(?![$_ltr])|(?<=\\d)\\s*(l|lt)(?![$_ltr])',
  caseSensitive: false,
);
final _glassUnits = _kw(r'bardak|glass(es)?');

final _numbers = RegExp(r'[+−-]?(?:\d+(?:[.,]\d+)?|[.,]\d+)');

/// İlk sayıyı yakalar (TR ondalık virgülü desteklenir: "1,5" → 1.5).
double? _firstNumber(String s) {
  final m = _numbers.firstMatch(s);
  if (m == null) return null;
  return double.tryParse(m.group(0)!.replaceAll(',', '.').replaceAll('−', '-'));
}

final _waterContext = _kw(
  r'i|drank|drink|of|for|today|yesterday|about|approximately|'
  r'ben|içtim|ictim|bugün|bugun|dün|dun|yaklaşık|yaklasik',
);

double? _waterMilliliters(String raw, double? number) {
  if (number == null ||
      !number.isFinite ||
      number <= 0 ||
      _numbers.allMatches(raw).length != 1) {
    return null;
  }
  final lexical = quickCaptureWaterMilliliters(raw, number);
  if (lexical.matched) return lexical.ml;
  final ml = _mlUnits.hasMatch(raw);
  final liters = _literUnits.hasMatch(raw);
  final glasses = _glassUnits.hasMatch(raw);
  if ([ml, liters, glasses].where((unit) => unit).length > 1) {
    return null;
  }
  final remainder = raw
      .replaceAll(_waterWords, ' ')
      .replaceAll(_mlUnits, ' ')
      .replaceAll(_literUnits, ' ')
      .replaceAll(_glassUnits, ' ')
      .replaceAll(_numbers, ' ')
      .replaceAll(_waterContext, ' ')
      .replaceAll(RegExp(r'[\s.!?]'), '');
  // A remaining token can be an unsupported unit; never guess milliliters.
  if (remainder.isNotEmpty) return null;
  final normalized = liters
      ? number * 1000
      : glasses
      ? number * 250
      : ml
      ? number
      : number <= 10
      ? number * 250
      : number;
  // A finite input can overflow when scaled to milliliters. Never preview or
  // persist a non-finite/non-positive normalized measurement.
  return normalized.isFinite && normalized > 0 ? normalized : null;
}

CapturedEntry _parseSegment(String raw) {
  final n = _firstNumber(raw);
  if (n != null && !n.isFinite) {
    return CapturedEntry(type: CaptureType.unknown, raw: raw);
  }
  final hasCurrency = _hasCurrency(raw);
  // Saat aralığı "-" içerir; işaretli sayı korumasından ÖNCE ele alınır.
  if (_sleepWords.hasMatch(raw) && !hasCurrency && _clockRange.hasMatch(raw)) {
    final hours = _sleepRangeHours(raw);
    return hours == null
        ? CapturedEntry(type: CaptureType.unknown, raw: raw)
        : CapturedEntry(
            type: CaptureType.sleep,
            amount: hours,
            unit: 'saat',
            raw: raw,
          );
  }
  final explicitCodes = _explicitCurrencyCodes(raw);
  if (_unsupportedCurrency.hasMatch(raw) ||
      explicitCodes.length > 1 ||
      _ambiguousSeparator(raw, explicitCodes)) {
    return CapturedEntry(type: CaptureType.unknown, raw: raw);
  }
  // A signed or zero quantity must not become a positive measurement (or
  // the default one coffee). Unknown remains visible and cannot be saved.
  if (RegExp(r'[-−]\s*(?:\d|[.,]\d)').hasMatch(raw) ||
      (n != null &&
          n <= 0 &&
          !((_sleepWords.hasMatch(raw) || _workoutWords.hasMatch(raw)) &&
              (_durationMinutes(raw) ?? 0) > 0))) {
    return CapturedEntry(type: CaptureType.unknown, raw: raw);
  }

  // 1) Uyku — "8 saat uyudum" / "slept 7.5h" / "uyku 8".
  if (_sleepWords.hasMatch(raw)) {
    final duration = _durationMinutes(raw);
    final hours = duration == null ? n : duration / 60;
    if (hours != null && hours > 0 && hours <= 24) {
      return CapturedEntry(
        type: CaptureType.sleep,
        amount: hours,
        unit: 'saat',
        raw: raw,
      );
    }
    return CapturedEntry(type: CaptureType.unknown, raw: raw);
  }

  // 2) Adım — "8000 adım" / "steps 12000".
  if (_stepsWords.hasMatch(raw) && n != null && n >= 1) {
    return CapturedEntry(
      type: CaptureType.steps,
      amount: n,
      unit: 'adım',
      raw: raw,
    );
  }

  // 3) Mood — "mood 4" / "ruh hali 3" (yalnız tam sayı 1-5).
  if (_moodWords.hasMatch(raw)) {
    if (n != null && isValidMoodCaptureAmount(n)) {
      return CapturedEntry(type: CaptureType.mood, amount: n, raw: raw);
    }
    if (n == null && !hasCurrency) {
      final score = _moodFromWords(raw);
      if (score != null) {
        return CapturedEntry(
          type: CaptureType.mood,
          amount: score,
          raw: raw,
          confident: false,
        );
      }
    }
    // Invalid explicit mood must not fall through to a currency/water rule.
    return CapturedEntry(type: CaptureType.unknown, raw: raw);
  }

  // 3b) Gelir (TR/EN dışı diller) — Türkçe "su" ile çakışan "su salario"
  // (es/it "su") su sayılmasın diye su adımından önce, su sözcüğü yoksa.
  // Çarpan, çoklu sayı, vergi/ödeme ya da bilinmeyen sözcük → unknown.
  // İki anlamlı sözcük ("vencimento", "수입") hiçbir türe düşmez.
  if (quickCaptureAmbiguousIncomeWords.hasMatch(raw)) {
    return CapturedEntry(type: CaptureType.unknown, raw: raw);
  }
  if (quickCaptureIncomeWords.hasMatch(raw) &&
      !quickCaptureWaterWords.hasMatch(raw)) {
    final income = quickCaptureIncomeAmount(raw);
    if (income == null) {
      return CapturedEntry(type: CaptureType.unknown, raw: raw);
    }
    return CapturedEntry(
      type: CaptureType.income,
      amount: income,
      unit: 'tl',
      raw: raw,
    );
  }

  // 4) Su — "su 500" (ml varsayılır) / "2 litre su" / "3 bardak su".
  if ((_waterWords.hasMatch(raw) || quickCaptureWaterWords.hasMatch(raw)) &&
      !hasCurrency) {
    final ml = _waterMilliliters(raw, n);
    if (ml == null) {
      return CapturedEntry(type: CaptureType.unknown, raw: raw);
    }
    return CapturedEntry(
      type: CaptureType.water,
      amount: ml,
      unit: 'ml',
      raw: raw,
    );
  }

  // 5) Egzersiz — "30dk koşu" / "run 45 min" (süre dakika).
  if (_workoutWords.hasMatch(raw) && !hasCurrency) {
    final minutes = _durationMinutes(raw) ?? n;
    if (minutes != null && minutes > 0 && minutes <= 24 * 60) {
      return CapturedEntry(
        type: CaptureType.workout,
        amount: minutes,
        unit: 'dk',
        raw: raw,
      );
    }
    return CapturedEntry(type: CaptureType.unknown, raw: raw);
  }

  // 6) Kafein / harcama ayrımı — "kahve 45" Türkçede çoğunlukla 45 TL demek.
  if (_caffeineWords.hasMatch(raw)) {
    if (hasCurrency) {
      return CapturedEntry(
        type: CaptureType.expense,
        amount: n,
        unit: 'tl',
        raw: raw,
      );
    }
    if (n == null || n <= 0) {
      // "kahve" tek başına → 1 fincan.
      return CapturedEntry(
        type: CaptureType.caffeine,
        amount: 1,
        unit: 'adet',
        raw: raw,
      );
    }
    if (n <= 10) {
      return CapturedEntry(
        type: CaptureType.caffeine,
        amount: n,
        unit: 'adet',
        raw: raw,
      );
    }
    if (n >= 20) {
      // Birimsiz büyük sayı: fiyat okuması (düşük güven — önizleme vurgular).
      return CapturedEntry(
        type: CaptureType.expense,
        amount: n,
        unit: 'tl',
        raw: raw,
        confident: false,
      );
    }
    // 10-20 arası gerçekten belirsiz.
    return CapturedEntry(
      type: CaptureType.unknown,
      amount: n,
      raw: raw,
      confident: false,
    );
  }

  // 7) Gelir — "maaş 85000" / "income 500".
  if (_incomeWords.hasMatch(raw) && n != null && n > 0) {
    return CapturedEntry(
      type: CaptureType.income,
      amount: n,
      unit: 'tl',
      raw: raw,
    );
  }

  // 8) Harcama — para birimi işaretli her şey ("market 850 tl").
  if (hasCurrency && n != null && n > 0) {
    return CapturedEntry(
      type: CaptureType.expense,
      amount: n,
      unit: 'tl',
      raw: raw,
    );
  }

  return CapturedEntry(type: CaptureType.unknown, raw: raw);
}
