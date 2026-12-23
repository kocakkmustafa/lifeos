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

import 'package:lifeos/domain/compute/quick_capture_claim.dart';
import 'package:lifeos/domain/compute/quick_capture_lexicon.dart';
import 'package:lifeos/domain/compute/quick_capture_numbers.dart';
import 'package:lifeos/domain/compute/quick_capture_spelled.dart';

part 'quick_capture_day_words.dart';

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
///
/// [languageCode] yalnız iki türlü okunabilen ayraçlı sayılar içindir
/// ("1.500 EUR"); bilinmiyorsa böyle bir miktar boş kalır ve sorulur.
List<CapturedEntry> parseQuickCapture(String input, {String? languageCode}) => [
  for (final s in splitCaptureSegments(input)) _parseSegment(s, languageCode),
];

// "Nov 3, 2026" tarihindeki virgül ayırıcı değildir (yıl tutar sayılmasın).
final _splitBase = RegExp(
  '[;·\\n]|,(?!\\d)'
  '(?!(?<=(?<![a-z])(?:$_enMonthPat)\\.?\\s*\\d{1,2}(?:st|nd|rd|th)?,)'
  '\\s*(?:19|20)\\d{2}(?!\\d))| ve ',
  caseSensitive: false,
);

/// Girdiyi parçalara böler (bkz. [parseQuickCapture]); aday ayrıştırıcı
/// (LIFE-P0-03) aynı bölmeyi paylaşır ki iki yol ayrışmasın.
///
/// [englishAnd] true ise " and " de ayırıcıdır (aday ayrıştırıcı kullanır;
/// eski hızlı-kayıt davranışı değişmesin diye varsayılan kapalı).
List<String> splitCaptureSegments(String input, {bool englishAnd = false}) {
  // "5 lira, 50 kuruş", "1 hour and 15 minutes" tek miktardır, bölünmez.
  final joined = captureJoinedAmounts(input);
  final base = <String>[];
  var from = 0;
  void cut(int to) {
    final s = input.substring(from, to).trim();
    if (s.isNotEmpty) base.add(s);
  }

  for (final m in _splitBase.allMatches(input)) {
    if (joined.any((j) => m.start > j.$1 && m.start < j.$2)) continue;
    cut(m.start);
    from = m.end;
  }
  cut(input.length);
  if (!englishAnd) return base;
  // " and ": yalnız iki yanında da rakam varsa ayırıcı ("water 500 and coffee 2");
  // "bread and butter 45 tl" tek parça kalır.
  final digit = RegExp(r'\d');
  final out = <String>[];
  for (final seg in base) {
    final parts = seg.split(' and ');
    var cur = parts.first;
    for (final p in parts.skip(1)) {
      if (digit.hasMatch(readSpelledNumbers(cur).text) &&
          digit.hasMatch(readSpelledNumbers(p).text) &&
          captureJoinedAmounts('$cur and $p').isEmpty) {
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
///
/// Metin bugünden başka bir gün söylüyorsa sonuç DÜŞÜK güvenlidir: günü
/// ([captureDayOf]) okumayan yüzey onu sessizce bugüne yazmasın, göstersin.
CapturedEntry parseCaptureSegment(String segment, {String? languageCode}) {
  final e = _parseSegment(segment, languageCode);
  if (!e.confident || e.type == CaptureType.unknown) return e;
  final day = captureDayOf(
    segment,
    now: DateTime.now(),
    sleep: e.type == CaptureType.sleep,
  );
  if (!day.elsewhere) return e;
  return CapturedEntry(
    type: e.type,
    raw: e.raw,
    amount: e.amount,
    unit: e.unit,
    confident: false,
  );
}

// ── Gün (L2-036-R1) ──────────────────────────────────────────────────────
// Kayıt "dün", "3 Kasım'da" gibi bir gün söylüyorsa gün buradan okunur.
// Önce miktar kendi birimi ya da para işaretiyle işaretlenir, gün KALAN metinde
// aranır: bir sayı hem miktar hem gün olmaz. Çözülemeyen gün ("geçen salı",
// "31 Şubat", gelecek gün, iki ayrı gün) AÇIK kalır ve sorulur; gün hiç
// söylenmediyse bugündür.

/// Küçük harf + TR harf katlama; konumlar korunur (karakter başına bir).
String captureFold(String s) {
  const from = 'İIıŞşĞğÜüÖöÇç’‘–—';
  const to = "iiissgguuoocc''--";
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    final at = from.indexOf(s[i]);
    final low = at < 0 ? s[i].toLowerCase() : to[at];
    b.write(low.length == 1 ? low : s[i]);
  }
  return b.toString();
}

// Tarih tabloları belge adayı ayrıştırıcısıyla (capture_candidate_parser)
// ortaktır; anahtarlar katlanmış metindedir ([captureFold]).
const captureTrMonths = {
  'ocak': 1,
  'subat': 2,
  'mart': 3,
  'nisan': 4,
  'mayis': 5,
  'haziran': 6,
  'temmuz': 7,
  'agustos': 8,
  'eylul': 9,
  'ekim': 10,
  'kasim': 11,
  'aralik': 12,
};

const captureEnMonths = {
  'january': 1,
  'jan': 1,
  'february': 2,
  'feb': 2,
  'march': 3,
  'mar': 3,
  'april': 4,
  'apr': 4,
  'may': 5,
  'june': 6,
  'jun': 6,
  'july': 7,
  'jul': 7,
  'august': 8,
  'aug': 8,
  'september': 9,
  'sept': 9,
  'sep': 9,
  'october': 10,
  'oct': 10,
  'november': 11,
  'nov': 11,
  'december': 12,
  'dec': 12,
};

String captureAlternatives(Iterable<String> names) =>
    (names.toList()..sort((a, b) => b.length.compareTo(a.length))).join('|');

final captureIsoDate = RegExp(r'(?<!\d)(\d{4})-(\d{1,2})-(\d{1,2})(?!\d)');

const captureWeekdays = {
  'pazartesi': DateTime.monday,
  'sali': DateTime.tuesday,
  'carsamba': DateTime.wednesday,
  'persembe': DateTime.thursday,
  'cuma': DateTime.friday,
  'cumartesi': DateTime.saturday,
  'pazar': DateTime.sunday,
  'monday': DateTime.monday,
  'tuesday': DateTime.tuesday,
  'wednesday': DateTime.wednesday,
  'thursday': DateTime.thursday,
  'friday': DateTime.friday,
  'saturday': DateTime.saturday,
  'sunday': DateTime.sunday,
};

final captureTimePattern = RegExp(
  r'(?:(?:saat|at)\s*)?(?<!\d)\d{1,2}:\d{2}(?!\d)\s*(?:am|pm)?|(?<![\d.,])\d{1,2}\s?(?:am|pm)(?![a-z])|saat\s*\d{1,2}[.:]\d{2}(?!\d)|saat\s*\d{1,2}(?![\d:.,])',
);

DateTime? captureDate(int y, int m, int d) {
  if (m < 1 || m > 12 || d < 1 || d > 31) return null;
  final dt = DateTime(y, m, d);
  return (dt.year == y && dt.month == m && dt.day == d) ? dt : null;
}

/// Metindeki gün bildirimi.
class CaptureDay {
  const CaptureDay._({
    this.date,
    this.open = false,
    this.elsewhere = false,
    this.past = false,
    this.mentioned = false,
    this.dateOnly = false,
    this.phrase = '',
  });

  /// Kesin yerel takvim günü. Gün söylenmediyse, düz "bugün"de ya da gün
  /// çözülemediyse null.
  final DateTime? date;

  /// Gün söylendi ama çözülemedi: kullanıcıya sorulur.
  final bool open;

  /// Bugünden başka (ya da çözülemeyen) bir gün söylendi.
  final bool elsewhere;

  /// Geçmiş bir gün söylendi ("dün", "geçen salı"); vade ("cuma günü") değil.
  final bool past;

  /// Herhangi bir gün söylendi ("bugün" dahil).
  final bool mentioned;

  /// Metin gün ifadesinden ibaret ("dün", "3 Kasım'da").
  final bool dateOnly;

  /// Bugün dışındaki gün sözcükleri, yazıldığı gibi.
  final String phrase;
}

/// Yerel takvimde [day]'den [days] gün önce. 24 saat ÇIKARILMAZ: yaz saati
/// geçişinde gün kaymaz.
DateTime captureDaysBefore(DateTime day, int days) =>
    DateTime(day.year, day.month, day.day - days);

/// [segment] hangi günü söylüyor? [now]'ın YEREL takvim gününe göre. [sleep]:
/// "dün gece uyudum" uyanılan güne, yani bugüne yazılır (ekranların "dün
/// gece"si). [monthNames]: arayüz dilinin ay adları (intl; 12'nin katı) — TR/EN
/// adları her zaman okunur.
CaptureDay captureDayOf(
  String segment, {
  required DateTime now,
  bool dayFirst = true,
  bool sleep = false,
  String? languageCode,
  List<String> monthNames = const [],
}) {
  final today = captureDaysBefore(now, 0);
  final scan = _DayScan(segment, today, dayFirst, languageCode, monthNames);
  if (scan.marks.isEmpty) return const CaptureDay._();
  final rest = _blank(segment, scan.marks, ' ');
  final dateOnly = !RegExp(r'[\p{L}\d]', unicode: true).hasMatch(rest);
  final phrase = [
    for (final (a, b) in scan.strip..sort((x, y) => x.$1 - y.$1))
      segment.substring(a, b),
  ].join(' ');
  if (sleep && scan.onlyLastNight(segment)) {
    return CaptureDay._(
      date: today,
      mentioned: true,
      dateOnly: dateOnly,
      phrase: phrase,
    );
  }
  final days = scan.dates;
  final open =
      scan.open ||
      scan.conflict ||
      (scan.nameLike && !scan.today) ||
      (scan.weekdays.isNotEmpty &&
          (days.length != 1 ||
              scan.weekdays.any((w) => w != days.first.weekday))) ||
      days.any((d) => d.isAfter(today));
  final date = open || days.isEmpty ? null : days.first;
  return CaptureDay._(
    date: date,
    open: open,
    elsewhere: open || (date != null && date != today),
    past: scan.past || days.any((d) => d.isBefore(today)),
    mentioned: true,
    dateOnly: dateOnly,
    phrase: phrase,
  );
}

String _blank(String s, List<(int, int)> ranges, String fill) {
  var out = s;
  for (final (a, b) in ranges) {
    out = out.replaceRange(a, b, fill * (b - a));
  }
  return out;
}

final _trMonthPat = captureAlternatives(captureTrMonths.keys);
final _enMonthPat = captureAlternatives(captureEnMonths.keys);
final _weekdayPat = captureAlternatives(
  captureWeekdays.keys.where((w) => w != 'pazar'),
);

/// Katlanmış metinde ([captureFold]) sözcük sınırlı kalıp; [cjk] sınırsızdır.
RegExp _dayRe(String alts, [String cjk = '']) => RegExp(
  '(?<![\\p{L}\\p{M}\\d])(?:$alts)(?![\\p{L}\\p{M}])$cjk',
  unicode: true,
);

// Dün sözcükleri: TR/EN ve ayrıştırıcı sözlüğünde ZATEN geçen diğer dillerin
// sözcükleri (quick_capture_lexicon.dart); yeni sözcük listesi değildir.
final _dayYesterday = _dayRe(
  'dun(?:ku)?(?:\\s+(?:gece|aksam|sabah|ogle\\p{L}*(?:\\s+sonra)?))?|'
      "yesterday(?:'s)?(?:\\s+(?:night|morning|evening|afternoon))?|"
      'gestern|ayer|ontem|hier|ieri|kemarin|wczoraj|أمس',
  '|昨日|昨天(?!晚上)|어제',
);
final _dayLastNight = _dayRe(
  'last\\s+night|anoche|semalam|tadi\\s+malam|letzte\\s+nacht|البارحة',
  '|昨夜|昨晚|昨天晚上|어젯밤|지난밤',
);
// Geçmişi söyleyen ama tek bir güne çözülmeyen kalıplar. Dün sözcüğünü İÇEREN
// ama dün demek olmayanlar da burada; "कल" hem dün hem yarındır. Sorulur.
final _dayPastVague = _dayRe(
  'dunden(?:\\s+beri)?|dune\\s+kadar|onceki\\s+gun\\p{L}*|'
      '(?:since|until|before)\\s+yesterday|'
      'vorgestern|anteayer|antes\\s+de\\s+(?:ayer|ontem)|anteontem|'
      "avant[\\s\\-]hier|avantieri|(?:l')?altro\\s+ieri|ieri\\s+l'altro|"
      'przedwczoraj|kemarin\\s+(?:dulu|lusa)|(?:أول|اول)\\s+أمس|'
      'أمس\\s+الأول|कल|'
      '[\\p{L}\\d]+\\s+(?:(?:gun|hafta|ay|yil|sene)\\s+(?:once|evvel)\\p{L}*|'
      '(?:days?|weeks?|months?|years?)\\s+ago)|'
      '(?:gecen|gectigimiz)\\s+(?:hafta\\p{L}*\\s+)?(?:(?:$_weekdayPat|pazar)\\p{L}*'
      "(?:'\\p{L}+)?(?:\\s+gun\\p{L}*)?|gun\\p{L}*|hafta\\p{L}*|"
      'ay(?:in|ki|da)?|yil\\p{L}*|sene\\p{L}*|gece\\p{L}*|aksam\\p{L}*)|'
      'last\\s+(?:$_weekdayPat|week|weekend|month|year)|'
      'the\\s+other\\s+(?:day|night)',
  '|一昨日',
);
// Diğer dillerin "N gün önce" kalıbı: gün sayısı yazılıysa kesin gündür.
final _dayAgoOther = _dayRe(
  'vor\\s+(\\d{1,3})\\s+tag(?:en)?|hace\\s+(\\d{1,3})\\s+d[ií]as?|'
      'il\\s+y\\s+a\\s+(\\d{1,3})\\s+jours?|(\\d{1,3})\\s+giorn[oi]\\s+fa|'
      '(?:ha|há|faz)\\s+(\\d{1,3})\\s+dias?(?:\\s+atr[aá]s)?|'
      '(\\d{1,3})\\s+dias?\\s+atr[aá]s|'
      '(\\d{1,3})\\s+hari\\s+(?:yang\\s+)?lalu|'
      '(\\d{1,3})\\s+(?:dni|dzień)\\s+temu|(\\d{1,3})\\s*दिन\\s+पहले|'
      '(?:قبل|منذ)\\s+(\\d{1,3})\\s+(?:يوم[\\p{L}\\p{M}]*|أيام|ايام)',
  '|(?<!\\d)(\\d{1,3})\\s*(?:日前|天(?:之|以)?前|일\\s*전)',
);
final _dayTwoBefore = _dayRe(
  'evvel[sk]i\\s+gun\\p{L}*|(?:the\\s+)?day\\s+before\\s+yesterday',
);
// Yazıyla gün sayısı: "iki gün önce", "two days ago".
const _dayCounts = {
  'iki': 2,
  'uc': 3,
  'dort': 4,
  'bes': 5,
  'alti': 6,
  'two': 2,
  'three': 3,
  'four': 4,
  'five': 5,
  'six': 6,
};
final _daySpelledAgo = _dayRe(
  '(iki|uc|dort|bes|alti)\\s+gun\\s+(?:once|evvel)|'
  '(two|three|four|five|six)\\s+days\\s+ago',
);
final _dayAgo = _dayRe(
  '(\\d{1,3})\\s*(?:(?:gun|(hafta))\\s+(?:once|evvel)\\p{L}*|'
  '(?:days?|(weeks?))\\s+ago)',
);
// Gelecek gün ya da günsüz ay ("Kasım'da"): kayıt günü değil, sorulur.
final _dayVague = _dayRe(
  '(?:the\\s+)?day\\s+after\\s+tomorrow|obur\\s+gun|'
  "yarin(?!\\s+icin)|(?<!for\\s)(?:tomorrow|tmrw)(?!'s)|"
  "(?:$_trMonthPat)(?:'?[dt][ae]|\\s+ayi\\p{L}*)|"
  '(?:in|during|last)\\s+(?:$_enMonthPat)',
);
final _dayToday = _dayRe(
  'bugun(?:ku)?|today|tonight|this\\s+(?:morning|afternoon|evening)|'
      'bu\\s+(?:sabah|aksam|gece|ogle\\p{L}*)|heute|hoy|hoje|oggi|'
      "aujourd'hui|hari\\s+ini|dzisiaj|dzis|dziś|आज|اليوم",
  '|今日|今天|오늘',
);
// "salı pazarı", tek başına "pazar" (alışveriş yeri) ve "TGI Fridays" gün
// değildir.
final _dayWeekday = _dayRe(
  "($_weekdayPat)(?!'s)(?:'?(?:da|de|ta|te|ya|ye|den|dan|ki|si|leri|lari))?"
  '(?:\\s+gun\\p{L}*)?(?!\\s+pazar(?:i|lari)?(?!\\p{L}))|'
  '(pazar)\\s+(?:gun\\p{L}*|sabah\\p{L}*|aksam\\p{L}*|gecesi)',
);
const _dayYear = "(?:,?\\s*((?:19|20)\\d{2})(?![\\d.,]*\\d)(?:'\\p{L}{1,4})?)?";
final _dayMonth = _dayRe(
  '(\\d{1,2})(?:st|nd|rd|th|\\.)?\\s*(?:of\\s+)?(?:'
  "($_trMonthPat)(?:'\\p{L}{1,4}|[dt][ae](?:n|ki)?|$_dayYear)|"
  '($_enMonthPat)\\.?$_dayYear)',
);
final _monthDay = _dayRe(
  '($_enMonthPat)\\.?\\s*(\\d{1,2})(?:st|nd|rd|th)?(?![.,]?\\d)$_dayYear',
);
final _cjkDate = RegExp(
  r'(?:(\d{4})\s*[年년]\s*)?(?<!\d)(\d{1,2})\s*[月월]\s*(\d{1,2})\s*[日号號일]',
);
// "12日": bu ayın günü. Yalnız boşluk, ek, tutar ya da metin sonu önünde;
// "3号线", "2日分", "1日乗車券", "3日間", "3일 동안" gün değildir.
const _cjkDayEnd = r'(?=[\s\d¤¥￥$€₩、，,。.]|$';
final _cjkDay = RegExp(
  r'(?<!\d)(\d{1,2})\s*(?:'
  '[日號号](?!\\s*[間间分目前以曜])$_cjkDayEnd|[にはのもが在的])|'
  '일(?!\\s*(?:전|간|째|차|분|동안|연속))$_cjkDayEnd|에|은|날))',
);
// "12日ランチ": gün mü süre mi belli değil, sorulur.
final _cjkDayUnclear = RegExp(
  r'(?<!\d)\d{1,2}\s*日(?!\s*[間间分目前以曜乗券])(?=\p{L})',
  unicode: true,
);
final _dayNumeric = RegExp(
  r'(?<![\d/.,])(\d{1,2})([/.])(\d{1,2})(?:[/.](\d{4}|\d{2}))?(?![\d/]|[.,]\d)'
  r"('\p{L}+|\s+tarih\p{L}*)?",
  unicode: true,
);
// "12.11-14.11", "3-5 Kasım": tek gün değildir, sorulur.
final _dayRange = _dayRe(
  '(\\d{1,2})[./](\\d{1,2})\\.?(?:[./]\\d{2,4})?\\s*-\\s*'
  '(\\d{1,2})[./](\\d{1,2})\\.?(?:[./]\\d{2,4})?|'
  '\\d{1,2}\\.?\\s*-\\s*\\d{1,2}\\.?\\s+(?:$_trMonthPat|$_enMonthPat)'
  "(?:'?\\p{L}{1,4})?(?:\\s+(?:19|20)\\d{2}(?!\\d))?",
);
// "ayın 3'ünde", "geçen ayın 3'ü", "Kasım'ın 3'ünde", "3'ünde", "on the 3rd".
final _dayOfMonth = _dayRe(
  "(?:(?:(gecen|gectigimiz|(?:bir\\s+)?onceki|gelecek|onumuzdeki)\\s+|bu\\s+)?ayin|($_trMonthPat)"
  "(?:'?[iu]n|\\s+ayinin))\\s+(\\d{1,2})'?(?:si|i|u)\\p{L}*|"
  "(\\d{1,2})'?(?:inde|unde|unda|sinda|sinde)|"
  '(?:on\\s+)?(?:the\\s+)?(\\d{1,2})(?:st|nd|rd|th)\\s+of\\s+(?:(last)|this)'
  '\\s+month|(on\\s+)?the\\s+(\\d{1,2})(?:st|nd|rd|th)',
);
final _nightWord = _dayRe(
  'gece|night|nacht|noche|noite|notte|malam|nocy|noc|ليلة|الليل',
  '|晚上|夜|밤',
);
// Miktar + birim; "2000 ml", "2000 adım" bir yıl, "8 saat" bir saat değildir.
final _unitQuantity = _dayRe(
  '\\d+(?:[.,]\\d+)*\\s*(?:ml|mililitre|cl|litre|lit(?:er|re)s?|lt?|bardak|'
      'glass(?:es)?|saat|sa|hours?|hrs?|h|dakika|dk|minutes?|mins?|m|adim|'
      'steps?|kg|gr?|gram|km|kcal|adet|tane)',
  '|\\d+\\s*(?:毫升|公升|升|杯|リットル|ミリリットル|時間|小时|小時|시간|밀리리터|리터|잔)',
);
final _amountToken = RegExp(r'\d+(?:[.,]\d+)*|[.,]\d+');
// "Nov 3", "3 Kasım 2026", "12.11.2026", "11/3": sonundaki sayı tarihindir.
final _dateTail = RegExp(
  '(?<![\\p{L}\\p{M}])(?:(?:$_enMonthPat)\\.?\\s*\\d{1,2}(?:,?\\s*\\d{4})?|'
  '(?:$_trMonthPat|$_enMonthPat)\\.?,?\\s*\\d{4})\$|\\d[/.\\-]\\d{1,4}\$',
  unicode: true,
);

// Para işaretinden hemen önceki ondalık ya da binlik sayı tutardır
// ("12.50 lira 2 kahve", "1.250 TL 3 Kasım").
final _plainDecimal = RegExp(
  r'^(?:\d+[.,]\d{1,2}|\d{1,3}(?:[.,]\d{3})+(?:[.,]\d{1,2})?)$',
);
final _dayDotMonth = RegExp(r'^(?:0?[1-9]|[12]\d|3[01])\.(?:0[1-9]|1[0-2])$');
final _prefixSign = RegExp(r'^(?:[a-z]{3}|[$€¥₺₩₹£])$');
final _monthAhead = RegExp(
  '^\\.?\\s*(?:$_trMonthPat|$_enMonthPat)(?!\\p{L})',
  unicode: true,
);

/// "3.11 USD 450": 3.11 tarih de olabilir tutar da. İki sayı birden döner,
/// miktar uydurulmaz, sorulur; okuma tekse null.
List<RegExpMatch>? _twoReadings(
  String s,
  RegExpMatch c,
  List<RegExpMatch> tokens,
) {
  final sign = c[0]!.trim().toLowerCase();
  if (!_prefixSign.hasMatch(sign)) return null;
  final left = s.substring(0, c.start).trimRight().length;
  final right = s.length - s.substring(c.end).trimLeft().length;
  if (left == c.start || right == c.end) return null;
  final a = tokens.where((t) => t.end == left).firstOrNull;
  final b = tokens.where((t) => t.start == right).firstOrNull;
  if (a == null || b == null || !_dayDotMonth.hasMatch(a[0]!)) return null;
  final other = double.tryParse(b[0]!.replaceAll(',', '.')) ?? 0;
  // "3.10 EUR 2 Kaffee" adettir; "12.10 EUR 15 Nov" tarihtir.
  if (other < 10 || _monthAhead.hasMatch(captureFold(s.substring(b.end)))) {
    return null;
  }
  return [a, b];
}

/// Para işaretine bağlı sayılar: (sayı, işaret) konumları. İki yanı da sayıysa
/// ("Nov 3 \$450", "\$20 Nov 3") bitişik olan, sonra tarih olmayan seçilir.
List<({int start, int end, String number})> _moneySpans(String s) {
  final tokens = _amountToken.allMatches(s).toList();
  final used = <int>{};
  final out = <({int start, int end, String number})>[];
  for (final re in [_currency, _rupiah, _unsupportedCurrency]) {
    for (final c in re.allMatches(s)) {
      if (_twoReadings(s, c, tokens) case final both?) {
        for (final t in both) {
          out.add((start: t.start, end: t.end, number: t[0]!));
        }
        continue;
      }
      final from = c.start + c[0]!.length - c[0]!.trimLeft().length;
      final to = c.start + c[0]!.trimRight().length;
      final left = s.substring(0, from).trimRight().length;
      final right = s.length - s.substring(to).trimLeft().length;
      final before = tokens.indexWhere((t) => t.end == left);
      final after = tokens.indexWhere((t) => t.start == right);
      final takeAfter =
          before < 0 ||
          (after >= 0 &&
              left != from &&
              (right == to ||
                  (!_plainDecimal.hasMatch(tokens[before][0]!) &&
                      _dateTail.hasMatch(captureFold(s.substring(0, left))))));
      final i = takeAfter ? after : before;
      if (i < 0 || !used.add(i)) continue;
      final t = tokens[i];
      out.add((
        start: t.start < from ? t.start : from,
        end: t.end > to ? t.end : to,
        number: t[0]!,
      ));
    }
  }
  return out;
}

/// Bir parçadaki gün ifadelerini konumlarıyla toplar.
class _DayScan {
  _DayScan(this._raw, this._today, bool dayFirst, this._lang, this._monthNames)
    : _dayFirst = dayFirst && !const {'ja', 'zh', 'ko'}.contains(_lang) {
    _run();
  }

  final String _raw;
  final DateTime _today;
  final bool _dayFirst;
  final String? _lang;
  final List<String> _monthNames;
  String _text = '';

  /// Tüm gün ifadeleri / yalnız bugün dışındakiler.
  final marks = <(int, int)>[];
  final strip = <(int, int)>[];
  final dates = <DateTime>{};
  final weekdays = <int>{};
  bool open = false;
  bool past = false;
  bool today = false;
  bool nameLike = false;
  bool _lastNight = false;
  int _yesterdays = 0;

  /// Birbirini tutmayan iki gün ("bugün … dün …").
  bool get conflict =>
      dates.length > 1 || (today && dates.any((d) => d != _today));

  /// Tek gün ifadesi "dün gece" (ya da gece yarısını aşan "dün 23:30-07:00").
  bool onlyLastNight(String raw) {
    if (_yesterdays == 0 || _yesterdays != strip.length || today || nameLike) {
      return false;
    }
    if (_lastNight || _nightWord.hasMatch(captureFold(raw))) return true;
    final m = _clockRange.firstMatch(raw);
    return m != null &&
        int.parse(m[1]!) * 60 + int.parse(m[2]!) >
            int.parse(m[3]!) * 60 + int.parse(m[4]!);
  }

  void _add(DateTime? d) => d == null ? open = true : dates.add(d);

  /// Yılsız gün/ay: en yakın geçmiş. Yarım yıldan eskiye düşüyorsa büyük
  /// olasılıkla yaklaşan bir gün söylenmiştir: sorulur.
  DateTime? _nearest(int m, int d) {
    final dt = captureDate(_today.year, m, d);
    if (dt == null || !dt.isAfter(_today)) return dt;
    final before = captureDate(_today.year - 1, m, d);
    return before == null || before.isBefore(captureDaysBefore(_today, 183))
        ? null
        : before;
  }

  /// [use] false dönerse eşleşme gün değildir (metin olduğu gibi kalır).
  void _take(RegExp re, bool Function(RegExpMatch m) use, {bool other = true}) {
    for (final m in re.allMatches(_text).toList()) {
      if (!use(m)) continue;
      marks.add((m.start, m.end));
      if (other) strip.add((m.start, m.end));
      _hide([(m.start, m.end)], ' ');
    }
  }

  void _hide(List<(int, int)> ranges, String fill) =>
      _text = _blank(_text, ranges, fill);

  void _hideAll(Pattern re) =>
      _hide([for (final m in re.allMatches(_text)) (m.start, m.end)], '¤');

  bool _named(String? year, int m, int d) {
    if (d < 1 || d > 31 || m < 1 || m > 12) return false;
    _add(year == null ? _nearest(m, d) : captureDate(int.parse(year), m, d));
    return true;
  }

  bool _numeric(RegExpMatch m) {
    final a = int.parse(m[1]!), b = int.parse(m[3]!);
    final year = m[4];
    final tail = m[5];
    final slash = m[2] == '/';
    if (year == null) {
      // "ruh halim 4/5" puan, "24/7" deyimdir.
      if (slash &&
          ((_moodWords.hasMatch(_raw) && (b == 5 || b == 10)) ||
              (a == 24 && b == 7) ||
              (a == 7 && b == 24))) {
        return false;
      }
      // Noktalı kısa biçim yalnız "tarihinde" ile kesin gündür: ekle ya da
      // başta tek başına ("12.11 market 30 lira") saat/ondalık da olabilir.
      if (!slash && !(tail?.trimLeft().startsWith('tarih') ?? false)) {
        final written = m[3]!.length == 2 && a <= 31 && b >= 1 && b <= 12;
        // "am 3.5. 40 EUR": sonunda nokta olan kısa biçim de tarihtir.
        final dotted =
            _text.startsWith('.', m.end) && a <= 31 && b >= 1 && b <= 12;
        // Miktarı ayrıca yazılı metinde kalan "12.11" gün de olabilir.
        final spare =
            _moneySpans(_raw).isNotEmpty ||
            _unitQuantity.hasMatch(captureFold(_raw));
        if (!(written || dotted) || (tail == null && !spare)) return false;
        return open = true;
      }
      // "1/2 ekmek" kesir de olabilir: gün uydurulmaz.
      if (slash && a < b && b <= 4) return open = true;
    }
    if (a < 1 || b < 1 || a > 31 || b > 31 || (a > 12 && b > 12)) return false;
    // 12.11.26: yüzyıl belirsiz, sorulur.
    if (year?.length == 2) return open = true;
    final (d, mo) = _dayFirst ? (a, b) : (b, a);
    if (mo > 12) return open = true;
    return _named(year, mo, d);
  }

  bool _ofMonth(RegExpMatch m) {
    final d = int.parse(m[3] ?? m[4] ?? m[5] ?? m[8]!);
    if (d < 1 || d > 31) return false;
    // "the 5th \$40" gündür; "the 2nd coffee" sıra da olabilir: sorulur.
    if (m[8] != null && m[7] == null && !_free(m.end)) return open = true;
    if (m[2] != null) return _named(null, captureTrMonths[m[2]!]!, d);
    if (m[1] != null && !m[1]!.startsWith('gec')) return open = true;
    _add(_recentDay(d, lastMonth: m[1] != null || m[6] != null));
    return true;
  }

  /// Ayın [d]'i: bu ay geldiyse bu ayın, gelmediyse geçen ayın.
  DateTime? _recentDay(int d, {bool lastMonth = false}) {
    final back = lastMonth || d > _today.day ? 1 : 0;
    final month = DateTime(_today.year, _today.month - back);
    return captureDate(month.year, month.month, d);
  }

  /// Cümle ortasında büyük harfle yazılmış ve ardından büyük harfli sözcük
  /// gelen "Dün Kafe" bir ad olabilir.
  bool _looksLikeName(RegExpMatch m) {
    final word = _raw.substring(m.start, m.end);
    if (word.length < 2 || word.contains(' ')) return false;
    bool upper(String c) => c.toLowerCase() != c && c.toUpperCase() == c;
    if (!upper(word[0]) || upper(word[1])) return false;
    final before = _raw.substring(0, m.start).trimRight();
    if (before.isEmpty || '.!?:'.contains(before[before.length - 1])) {
      return false;
    }
    final after = _raw.substring(m.end).trimLeft();
    return after.isNotEmpty && upper(after[0]);
  }

  /// [at]'tan sonra sayı, tutar ya da metin sonu geliyor.
  bool _free(int at) =>
      RegExp(r'^[\s.,:;!?]*(?:[¤\d]|$)').hasMatch(_text.substring(at));

  /// Kısa ay adı günlük bir sözcük de olabilir ("2 ara sıcak"). true: tarih,
  /// false: değil, null: belirsiz (sorulur).
  bool? _shortMonth(RegExpMatch m, String word, {required bool marked}) {
    final suffix = RegExp(r"^(?:\.|'\p{L})", unicode: true);
    if (marked || suffix.hasMatch(_text.substring(m.end))) return true;
    final capital = _capital(m, word);
    final free = _free(m.end);
    if (capital && free) return true;
    return capital || free ? null : false;
  }

  bool _capital(RegExpMatch m, String word) {
    final c = _raw[m.start + m[0]!.indexOf(word)];
    return c.toLowerCase() != c;
  }

  /// İngilizce ay adı. İngilizcede kısa adlar da tarihtir ("may" fiili hariç);
  /// başka dilde [_shortMonth] kuralı geçer.
  bool? _englishMonth(RegExpMatch m, String word, {required bool marked}) {
    if (word.length > 4) return true;
    if (_lang == null || _lang == 'en') {
      return word != 'may' || marked || _capital(m, word) || _free(m.end)
          ? true
          : null;
    }
    return _shortMonth(m, word, marked: marked);
  }

  bool _monthName(bool? sure, String? year, int month, int day) {
    if (sure == false || day < 1 || day > 31) return false;
    return sure == null ? open = true : _named(year, month, day);
  }

  void _run() {
    _text = captureFold(_raw);
    // 1) Miktarlar ve saatler: sayıları gün aramasına girmez.
    _hide([for (final m in _moneySpans(_raw)) (m.start, m.end)], '¤');
    _hideAll(_unitQuantity);
    if (!_sleepWords.hasMatch(_raw)) {
      _take(_dayRange, (m) {
        // Noktalı biçim gün.aydır; "9.30-10.30" bu yüzden saattir.
        final slash = m[0]!.contains('/');
        bool date(int i) {
          final a = int.parse(m[i]!), b = int.parse(m[i + 1]!);
          return a >= 1 &&
              b >= 1 &&
              a <= 31 &&
              (b <= 12 || (slash && a <= 12 && b <= 31));
        }

        if (m[1] != null && !(date(1) && date(3))) return false;
        return open = true;
      });
    }
    _hideAll(_clockRange);
    _hideAll(captureTimePattern);
    // Tırnak içi ad gün değildir ("Dün" kafe 50 lira).
    if (!RegExp(r'^\s*["“«][^"”»]*["”»]\s*$').hasMatch(_text)) {
      _hideAll(RegExp('"[^"]*"|“[^”]*”|«[^»]*»'));
    }

    // 2) Yazılı tarihler.
    _take(captureIsoDate, (m) {
      _add(captureDate(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!)));
      return true;
    });
    _take(_cjkDate, (m) => _named(m[1], int.parse(m[2]!), int.parse(m[3]!)));
    _take(
      _dayMonth,
      (m) => _monthName(
        m[2] != null
            ? true
            : _englishMonth(
                m,
                m[4]!,
                marked: m[5] != null || m[0]!.endsWith('.'),
              ),
        m[3] ?? m[5],
        captureTrMonths[m[2]] ?? captureEnMonths[m[4]]!,
        int.parse(m[1]!),
      ),
    );
    _take(
      _monthDay,
      (m) => _monthName(
        _englishMonth(m, m[1]!, marked: m[3] != null || m[0]!.contains('.')),
        m[3],
        captureEnMonths[m[1]]!,
        int.parse(m[2]!),
      ),
    );
    // [_monthNames]: tam adlar (2 × 12), sonra kısa adlar.
    final names = <String, int>{};
    final short = <String>{};
    for (final (i, n) in _monthNames.indexed) {
      final name = captureFold(n).replaceAll('.', '');
      if (name.length < 3 || names.containsKey(name)) continue;
      names[name] = i % 12 + 1;
      if (i >= 24) short.add(name);
    }
    if (names.isNotEmpty) {
      final alts = captureAlternatives(names.keys.map(RegExp.escape));
      _take(
        _dayRe(
          '(\\d{1,2})(?:\\.|er|º)?\\s*(?:de\\s+)?($alts)(\\.)?'
          '(?:\\s+(?:de\\s+)?((?:19|20)\\d{2}))?',
        ),
        (m) => _monthName(
          short.contains(m[2])
              ? _shortMonth(m, m[2]!, marked: m[3] != null || m[4] != null)
              : true,
          m[4],
          names[m[2]]!,
          int.parse(m[1]!),
        ),
      );
    }
    _take(_dayNumeric, _numeric);
    _take(_dayOfMonth, _ofMonth);
    _take(_cjkDay, (m) {
      final d = int.parse(m[1]!);
      if (d < 1 || d > 31) return false;
      _add(_recentDay(d));
      return true;
    });
    _take(_cjkDayUnclear, (_) => open = true);

    // 3) Göreli günler; geniş kalıp içerdiği sözcükten önce denenir.
    _take(_daySpelledAgo, (m) {
      dates.add(captureDaysBefore(_today, _dayCounts[m[1] ?? m[2]]!));
      return true;
    });
    _take(_dayAgo, (m) {
      final n = int.parse(m[1]!) * (m[2] != null || m[3] != null ? 7 : 1);
      dates.add(captureDaysBefore(_today, n));
      return true;
    });
    _take(_dayAgoOther, (m) {
      final n = [for (var i = 1; i <= m.groupCount; i++) ?m[i]].single;
      dates.add(captureDaysBefore(_today, int.parse(n)));
      return true;
    });
    _take(_dayTwoBefore, (_) {
      dates.add(captureDaysBefore(_today, 2));
      return true;
    });
    _take(_dayPastVague, (_) => past = open = true);
    _take(_dayVague, (_) => open = true);
    _take(_dayVagueCommon, (_) => open = true);
    if (_dayVagueByLanguage[_lang] case final re?) {
      _take(re, (_) => open = true);
    }
    _take(_dayLastNight, (_) {
      dates.add(captureDaysBefore(_today, 1));
      _yesterdays++;
      return _lastNight = true;
    });
    _take(_dayYesterday, (m) {
      if (m[0] == 'hier' && _lang == 'de') return false;
      if (_looksLikeName(m)) {
        nameLike = true;
      } else {
        dates.add(captureDaysBefore(_today, 1));
      }
      _yesterdays++;
      return true;
    });
    _take(_dayWeekday, (m) {
      weekdays.add(captureWeekdays[m[1] ?? m[2]]!);
      return true;
    });
    _take(_dayToday, (_) => today = true, other: false);
  }
}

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
  '(?<![$_ltr])(tl|lira(?:l[ıi]k|ya|y[ıi]|dan|yd[ıi])?|try|usd|eur|dolar[$_ltr]*|dollars?|bucks|euro[$_ltr]*|avro[$_ltr]*|'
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
      'tl' || 'try' || '₺' => 'TRY',
      'usd' || 'dollar' || 'dollars' || 'bucks' || r'$' => 'USD',
      'eur' || '€' => 'EUR',
      'jpy' => 'JPY',
      'krw' || '₩' => 'KRW',
      'inr' || '₹' => 'INR',
      'brl' || r'r$' => 'BRL',
      'idr' => 'IDR',
      'pln' || 'zł' => 'PLN',
      'cny' || '元' => 'CNY',
      '¥' || '￥' => _yenOrYuan,
      final w when w.startsWith('lira') => 'TRY',
      final w when w.startsWith('dolar') => 'USD',
      final w when w.startsWith('euro') || w.startsWith('avro') => 'EUR',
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

final _incomeWords = _kw(
  r'gelir(?:im)?|maaş|maas|maaş[ıi]m|maas[ıi]m|income|salary|paycheck|wages?|'
  r'kazandım|kazandim|kazandık|earned',
);
final _sleepWords = RegExp(
  '(?<![$_ltr])(uyu[$_ltr]*|uyku|sleep|slept)|$quickCaptureSleepPattern',
  caseSensitive: false,
);
final _waterWords = _kw(r'su|water');
final _caffeineWords = _kw(
  r'kahve(?:si|m)?|coffees?|kafein|caffeine|espressos?|çay|cay|teas?|latte|'
  r'cappuccino|americano',
);
final _workoutWords = RegExp(
  '(?<![$_ltr])(koş[$_ltr]*|kos[$_ltr]*|run|ran|yürü[$_ltr]*|yuru[$_ltr]*|walk[$_ltr]*|antrenman|workout|spor|egzersiz|exercise|gym|'
  'yüz(?:dü|me|üş)[$_ltr]*|yuz(?:du|me)[$_ltr]*|swim|swam|swimming|plank|yoga|'
  'pilates|kardiyo|cardio|bisiklet[$_ltr]*|biked?|biking|cycled|cycling|'
  'jog|jogged|jogging|hiked?|hiking|fitness|rowed|rowing|lifted weights|'
  'weight training|crossfit|hiit|treadmill|stretching|esneme|spin class|'
  'stationary bike|bike ride|a[ğg][ıi]rl[ıi]k [cç]al[ıi][sş]t[ıi]m|ip atlad[ıi]m|'
  '(?:basketbol|futbol|tenis|voleybol|hal[ıi] saha) oynad[ıi]m|'
  'played (?:basketball|football|soccer|tennis|volleyball))(?![$_ltr])',
  caseSensitive: false,
);
final _stepsWords = _kw(r'adım|adim|steps?');
final _moodWords = _kw(r'mood|modum[ua]?|ruh hali|ruh halim|moral|moralim');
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
  r'uyudum|uyuyup|uyumuştum|uyumustum|uyuyabildim|uyuduk|uyumuşum|uyumusum|slept|sleep|sleeping|asleep|uyku|uykum',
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

/// Gün ifadesi ("dün", "3 Kasım'da") sayı/sözcük kurallarından ÖNCE çıkarılır:
/// gün sayısı hiçbir zaman tutar/miktar olmaz. Ham metin aynen saklanır.
CapturedEntry _parseSegment(String source, [String? languageCode]) {
  final spelled = readSpelledNumbers(_plainMood(captureDashAsSpace(source)));
  final plain = spelled.text;
  final scan = _DayScan(
    plain,
    captureDaysBefore(DateTime.now(), 0),
    true,
    null,
    const [],
  );
  final text = _blank(plain, scan.strip, ' ').trim();
  final e = _judged(
    _parseGrouped(text, languageCode),
    source,
    plain,
    text,
    openDay: scan.open,
  );
  // "bugün 20 dün 30 lira": ikinci miktar sessizce kaybolmaz, sorulur.
  final lost =
      spelled.unclear ||
      (scan.conflict && _numbers.allMatches(text).length > 1);
  return CapturedEntry(
    type: e.type,
    raw: source,
    amount: lost ? null : e.amount,
    unit: e.unit,
    confident: e.confident,
  );
}

/// Sayı ve tür okundu; cümle gerçekten bu kaydı söylüyor mu? Plan, olumsuz
/// cümle ve başkasının kaydı kayıt olmaz; şüpheli olan düşük güvenle sorulur.
///
/// "yarın 50 lira harcayacağım": günü açık para sözünde günü soran akış
/// ([openDay]) zaten sorar, kayıt gün seçilmeden yazılmaz.
CapturedEntry _judged(
  CapturedEntry e,
  String source,
  String plain,
  String text, {
  required bool openDay,
}) {
  if (e.type == CaptureType.unknown) return e;
  final claim = captureClaimOf(source);
  final money = e.type == CaptureType.expense || e.type == CaptureType.income;
  // Ruh hâli sözcükle de söylenir ("fena değil"): olumsuzluk orada anlamdır.
  final asksDay = money && openDay && claim == CaptureClaim.planned;
  if (e.type != CaptureType.mood &&
      (claim == CaptureClaim.notMine ||
          (claim == CaptureClaim.planned && !asksDay))) {
    return CapturedEntry(type: CaptureType.unknown, raw: e.raw);
  }
  var type = e.type;
  var sure = e.confident && (claim == CaptureClaim.made || asksDay);
  if (money && !quickCaptureIncomeWords.hasMatch(source)) {
    final meaning = captureMoneyMeaning(
      plain,
      incomeWord: _incomeWords.hasMatch(plain),
    );
    if (meaning == MoneyMeaning.none) {
      return CapturedEntry(type: CaptureType.unknown, raw: e.raw);
    }
    if (meaning == MoneyMeaning.ask) sure = false;
    if (meaning == MoneyMeaning.income) type = CaptureType.income;
  }
  if (type == CaptureType.caffeine && sure) sure = _caffeineSure(plain);
  if (type == CaptureType.sleep && sure) sure = _sleepSure(plain);
  if (type == CaptureType.steps && sure) sure = _stepsSure(plain);
  // İki sayı ("mood 5 ... 3", "2 kahve 3 çay"): hangisi, belli değil.
  if ((type == CaptureType.mood || type == CaptureType.caffeine) &&
      _numbers.allMatches(text).length > 1) {
    sure = false;
  }
  if (type == CaptureType.workout && captureOnlyWatched(source)) sure = false;
  if (type == CaptureType.mood && _otherMoodScale.hasMatch(plain)) sure = false;
  return CapturedEntry(
    type: type,
    raw: e.raw,
    amount: e.amount,
    unit: e.unit,
    confident: sure,
  );
}

// "10 üzerinden 7", "4/10": bu uygulamanın 1-5 ölçeği değildir.
final _otherMoodScale = RegExp(
  r'/\s*(?!5(?!\d))\d+|\d+\s*(?:üzerinden|uzerinden)|out of (?!5(?!\d))',
  caseSensitive: false,
);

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

/// Para işaretine bağlı tek sayı; hiç yoksa [first]. Birden çok tutar ya da
/// bölünmüş sayı ("1 250 TL") varsa null: uydurulmaz, sorulur.
double? _moneyNumber(String s, double? first) {
  final spans = _moneySpans(s);
  if (spans.isEmpty) return first;
  if (spans.length > 1) return null;
  final m = spans.single;
  if (RegExp(r'\d\s+$').hasMatch(s.substring(0, m.start)) &&
      RegExp(r'^\d{3}(?!\d)').hasMatch(m.number)) {
    return null;
  }
  return _firstNumber(m.number);
}

/// Binlik ayraçlı sayıları düz yazıp sınıflar; iki türlü okunan miktar boş
/// kalır (sorulur). Öbür dillerin gelir kalıpları ayraçlı sayıyı kendi eler.
CapturedEntry _parseGrouped(String raw, String? languageCode) {
  if (quickCaptureIncomeWords.hasMatch(raw)) return _parseUndated(raw);
  final n = readGroupedNumbers(
    raw,
    currencies: _explicitCurrencyCodes(raw),
    languageCode: languageCode,
  );
  final e = _parseUndated(n.text);
  if (!n.unclear) return e;
  final asked = switch (e.type) {
    CaptureType.expense || CaptureType.income || CaptureType.water => e.type,
    CaptureType.caffeine => CaptureType.unknown,
    _ => null,
  };
  return asked == null
      ? e
      : CapturedEntry(type: asked, raw: raw, unit: e.unit, confident: false);
}

CapturedEntry _parseUndated(String raw) {
  final first = _firstNumber(raw);
  final n = _hasCurrency(raw) ? _moneyNumber(raw, first) : first;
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
  // Tutarın yanındaki saat aralığı ("9.30-10.30 kurs 300 TL") eksi değildir.
  final signed = hasCurrency ? raw.replaceAll(_clockRange, ' ') : raw;
  if (RegExp(r'[-−]\s*(?:\d|[.,]\d)').hasMatch(signed) ||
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
  final steps = _stepsWords.hasMatch(raw) ? readStepCount(raw) : null;
  if (steps != null && steps >= 1) {
    return CapturedEntry(
      type: CaptureType.steps,
      amount: steps,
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
  // Birden çok tutar: tür belli, miktar sorulur ([_moneyNumber] null).
  final unclear = hasCurrency && n == null && first != null && first > 0;
  if (_incomeWords.hasMatch(raw) && (unclear || (n != null && n > 0))) {
    return CapturedEntry(
      type: CaptureType.income,
      amount: n,
      unit: 'tl',
      raw: raw,
    );
  }

  // 8) Harcama — para birimi işaretli her şey ("market 850 tl").
  if (hasCurrency && (unclear || (n != null && n > 0))) {
    return CapturedEntry(
      type: CaptureType.expense,
      amount: n,
      unit: 'tl',
      raw: raw,
    );
  }

  return CapturedEntry(type: CaptureType.unknown, raw: raw);
}
