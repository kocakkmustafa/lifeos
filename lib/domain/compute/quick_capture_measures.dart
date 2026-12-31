// Hızlı kayıtta ölçüler: süre, su, uyku, adım, kahve (TR + EN).
part of 'quick_capture_parser.dart';

// Match the number with its own unit, including attached units and mixed
// durations. Looking for a unit anywhere in the segment misreads 1h30min.
final _durationParts = RegExp(
  r'([+−-]?(?:\d+(?:[.,]\d+)?|[.,]\d+))\s*(saat|sa|hours?|hrs?|h|dakika|dakka|dk|minutes?|mins?|m|saniye|sn|seconds?|secs?)(?![a-zA-ZçğıiİöşüÇĞIÖŞÜ])',
  caseSensitive: false,
);
final _durationHours = _kw(r'saat|sa|hours?|hrs?|h');
final _durationSeconds = _kw(r'saniye|sn|seconds?|secs?');
// Süre olmayan ama yanında söylenen ölçüler: "10 km in 55 minutes", "saat 5'te".
final _sideMeasure = RegExp(
  r'\d+(?:[.,]\d+)?\s*(?:km|kilometre|kilometers?|miles?|mi|k|kcal|kalori|'
  r'calories|tur|laps?|sets?)(?![a-zA-ZçğıiİöşüÇĞIÖŞÜ])|'
  r"(?<![a-z])(?:saat|at)\s*\d{1,2}(?:[:.]\d{2})?(?:\s*(?:am|pm)|'[a-zçğıöşü]+)|"
  r"\d{1,2}[:.]\d{2}'[a-zçğıöşü]+",
  caseSensitive: false,
);
// "m" tek başına metredir de: "ran 400 m".
final _bareMeters = RegExp(
  r'(?<![\d.,])\d+\s+m(?![a-zA-ZçğıiİöşüÇĞIÖŞÜ])',
  caseSensitive: false,
);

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
  if (_bareMeters.hasMatch(raw) &&
      parts.every((p) => p.group(2)!.toLowerCase() == 'm')) {
    return double.nan;
  }
  // Birimi yazılı tek süre ve kişinin kendi fiili: çevredeki sözcükler
  // miktarı değiştirmez ("sabah parkta 40 dk koştum").
  if (_sleepWords.hasMatch(raw) && _durationSeconds.hasMatch(raw)) {
    return double.nan; // uyku saniyeyle söylenmez
  }
  final free = raw.replaceAll(_sideMeasure, ' ');
  final said = _durationParts.allMatches(free).toList();
  final did = _sleepWords.hasMatch(raw)
      ? _sleptVerb.hasMatch(raw)
      : !captureStates(raw);
  if (did &&
      said.isNotEmpty &&
      !_numbers.hasMatch(free.replaceAll(_durationParts, ' '))) {
    return _sumMinutes(said);
  }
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
  return _sumMinutes(parts);
}

final _sleptVerb = _kw(
  r'kestirdim|kestirdik|sızdım|sizdim|napped|dozed|snoozed|overslept|out cold|shut-?eye|'
  r'nap(?<=took (?:an? )?(?:[\w.,]+ ){0,3}nap)|uykusu|uykuda|uyudum|uyuyup|uyumuştum|uyumustum|uyuyabildim|uyuduk|uyumuşum|uyumusum|slept|sleep|sleeping|asleep|uyku|uykum',
);

double _sumMinutes(List<RegExpMatch> parts) {
  var minutes = 0.0;
  var last = 3;
  for (final part in parts) {
    final value = double.parse(part.group(1)!.replaceAll(',', '.'));
    final unit = part.group(2)!;
    final rank = _durationHours.hasMatch(unit)
        ? 2
        : _durationSeconds.hasMatch(unit)
        ? 0
        : 1;
    // "2 saat ... 3 saat": iki ayrı süre, toplanmaz.
    if (rank >= last) return double.nan;
    last = rank;
    minutes += value * const [1 / 60, 1.0, 60.0][rank];
  }
  return minutes;
}

// Bitişik birimler ("1.5l", "500ml"): rakamdan sonra da eşleşir.
final _mlUnits = RegExp(
  '(?<![$_ltr])(ml|mililitre)(?![$_ltr])|(?<=\\d)\\s*ml(?![$_ltr])',
  caseSensitive: false,
);
final _literUnits = RegExp(
  '(?<![$_ltr])(litres?|liters?|lt)(?![$_ltr])|(?<=\\d)\\s*(l|lt)(?![$_ltr])',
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

// Miktardan sonra gelen yer/zaman/eşlik sözü: "… with my meds", "… at work".
final _trailing = RegExp(
  r'(?<=\d.*)(?<![a-z])(?:with|after|before|during|at|when|while)\s[^\d]*$',
  caseSensitive: false,
);
final _waterContext = _kw(
  r'i|drank|drink|of|for|today|yesterday|about|approximately|'
  r'ben|içtim|ictim|bugün|bugun|dün|dun|yaklaşık|yaklasik|'
  r'so far|already|this morning|sabah|az önce|az once|'
  r'şimdiye kadar|simdiye kadar',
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
      .replaceAll(_trailing, ' ')
      .replaceAll(_waterWords, ' ')
      .replaceAll(_mlUnits, ' ')
      .replaceAll(_literUnits, ' ')
      .replaceAll(_glassUnits, ' ')
      .replaceAll(_numbers, ' ')
      .replaceAll(_waterContext, ' ')
      .replaceAll(RegExp(r'[\s.!?]'), '');
  // A remaining token can be an unsupported unit; never guess milliliters.
  // With its own unit and the person's own verb the amount is said.
  final said =
      (ml || liters || glasses) && captureDrank(raw) && !captureOtherDrink(raw);
  if (remainder.isNotEmpty && !said) return null;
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

final _caffeineShort = _kw(
  r'fincan|bardak|kupa|adet|tane|cups?|mugs?|glass(?:es)?|shots?|double|'
  r'of|i|a|an|ben|bugün|bugun|sabah|today|this|morning|afternoon|evening|'
  r'türk|turk|filtre|black|sade|green|yeşil|yesil|latte|iced|'
  r'öğlen|oglen|akşam|aksam|öğleden|sonra|more|another|daha',
);

final _sleepShort = _kw(
  r'my|was|total|toplam|sürem|surem|süresi|suresi|uykum|of|only|just|sadece|'
  r'nap|kestirdim|dün|dun|öğlen|oglen|akşam|aksam|kadar|a|the',
);

/// "8 saat uyudum", "uyku 8": kayıt. Kendi fiili olmayan uzun cümle sorulur.
/// Öbür dillerin sözlüğü kendi bağlamını zaten eler.
bool _sleepSure(String raw) {
  if (captureSlept(raw) || quickCaptureSleepMinutes(raw).matched) return true;
  return !RegExp(r'\p{L}', unicode: true).hasMatch(
    raw
        .replaceAll(_sleepWords, ' ')
        .replaceAll(_clockRange, ' ')
        .replaceAll(_durationParts, ' ')
        .replaceAll(_durationContext, ' ')
        .replaceAll(_sleepShort, ' '),
  );
}

/// Yapılan spor söyleniyor ya da söz kısa ("gym 75 min"); öbürü sorulur.
bool _workoutSure(String raw, String? languageCode) {
  if (captureOnlyWatched(raw)) return false;
  if (captureOnTheWay(raw)) return captureSurelySport(raw);
  if (captureDidSport(raw) ||
      !const {null, 'tr', 'en'}.contains(languageCode)) {
    return true;
  }
  final rest = raw
      .replaceAll(_workoutWords, ' ')
      .replaceAll(_durationParts, ' ')
      .replaceAll(_sideMeasure, ' ')
      .replaceAll(_durationContext, ' ');
  // Spor fiili yok ama başka bir iş yapılmış ("chatted with my trainer at the
  // gym for 15 minutes", "salonda 20 dk bekledim"): süre o işindir, sorulur.
  if (_otherDeed.hasMatch(rest)) return false;
  return RegExp(r'\p{L}+', unicode: true).allMatches(rest).length <= 6;
}

/// Geçmiş zamanda bir fiil (İngilizce "-ed", Türkçe "-dım/-tık").
final _otherDeed = RegExp(
  r'(?<![\p{L}])(?:\p{L}{2,}(?<!e)ed|\p{L}+[dt][ıiuü][mk])(?![\p{L}])',
  unicode: true,
  caseSensitive: false,
);

/// "2 saat önce koştum": zamanı söyler, süre ya da adet değil.
final _timeAgo = RegExp(
  r'(?:\d+(?:[.,]\d+)?\s*(?:saat|sa|hours?|hrs?|h)\s+(?:ve\s+|and\s+)?)?'
  r'\d+(?:[.,]\d+)?\s*(?:saat|sa|hours?|hrs?|h|dakika|dk|minutes?|mins?)\s+'
  '(?:kadar\\s+)?(?:önce|once|evvel|ago|earlier)(?![$_ltr])',
  caseSensitive: false,
);

/// "8000 adım" kayıt; "the recipe has 5 steps" sorulur.
bool _stepsSure(String raw) {
  if (captureStepped(raw)) return true;
  if ((readStepCount(raw) ?? 0) >= 1000 && !captureStates(raw)) return true;
  final rest = raw
      .replaceAll(_stepsWords, ' ')
      .replaceAll(_waterContext, ' ')
      .replaceAll(_durationContext, ' ')
      .replaceAll(_sideMeasure, ' ');
  return RegExp(r'\p{L}+', unicode: true).allMatches(rest).length <= 1;
}

/// "2 kahve", "kahve içtim": kayıt. "coffee with Ana at 3", "kahve makinesi":
/// içildiği söylenmedi, sorulur.
bool _caffeineSure(String raw) {
  if (captureDrank(raw)) return true;
  return raw
      .replaceAll(_trailing, ' ')
      .replaceAll(_waterContext, ' ')
      .replaceAll(_caffeineWords, ' ')
      .replaceAll(_caffeineShort, ' ')
      .replaceAll(_numbers, ' ')
      .replaceAll(RegExp(r'[\s.!]'), '')
      .isEmpty;
}
