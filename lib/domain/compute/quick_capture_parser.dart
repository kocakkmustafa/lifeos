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
///
/// Metin bugünden başka bir gün söylüyorsa sonuç DÜŞÜK güvenlidir: günü
/// ([captureDayOf]) okumayan yüzey onu sessizce bugüne yazmasın, göstersin.
CapturedEntry parseCaptureSegment(String segment) {
  final e = _parseSegment(segment);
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
// Çözülemeyen gün ("geçen salı", "31 Şubat", gelecek gün, iki ayrı gün) AÇIK
// kalır ve sorulur; hiçbir zaman sessizce bugün sayılmaz.

/// Metindeki gün bildirimi.
class CaptureDay {
  const CaptureDay._({
    this.date,
    this.open = false,
    this.elsewhere = false,
    this.mentioned = false,
    this.dateOnly = false,
  });

  /// Kesin yerel takvim günü. Gün söylenmediyse, düz "bugün"de ya da gün
  /// çözülemediyse null.
  final DateTime? date;

  /// Gün söylendi ama çözülemedi: kullanıcıya sorulur.
  final bool open;

  /// Bugünden başka (ya da çözülemeyen) bir gün söylendi.
  final bool elsewhere;

  /// Herhangi bir gün söylendi ("bugün" dahil).
  final bool mentioned;

  /// Metin gün ifadesinden ibaret ("dün", "3 Kasım'da").
  final bool dateOnly;

  static const unresolved = CaptureDay._(
    open: true,
    elsewhere: true,
    mentioned: true,
  );
}

/// [segment] hangi günü söylüyor? [now]'ın YEREL takvim gününe göre; 24 saat
/// çıkarılmaz (yaz saati ve gece yarısı güvenli). [sleep]: "dün gece uyudum"
/// uyanılan güne, yani bugüne yazılır (ekranların "dün gece"si). Dil kodu
/// yalnız iki dilde başka anlama gelen sözcük ("hier" de: burada) ve ay adları
/// tanınmayan dillerdeki açıklanamayan sayı içindir.
CaptureDay captureDayOf(
  String segment, {
  required DateTime now,
  bool dayFirst = true,
  bool sleep = false,
  String? languageCode,
}) {
  final today = DateTime(now.year, now.month, now.day);
  final scan = _DayScan(segment, today, dayFirst, languageCode);
  if (!scan.mentioned) {
    // Ay adları yalnız TR/EN okunur: başka dilde para tutarının yanında kalan
    // sayı yazılı bir tarihin günü olabilir ("3 de noviembre 450 EUR").
    final foreign =
        languageCode != null && languageCode != 'tr' && languageCode != 'en';
    if (foreign &&
        _hasCurrency(segment) &&
        _numbers.allMatches(segment).length > 1) {
      return CaptureDay.unresolved;
    }
    return const CaptureDay._();
  }
  final rest = _DayScan._blank(segment, scan.marks);
  final dateOnly = !RegExp(r'[\p{L}\d]', unicode: true).hasMatch(rest);
  if (sleep && scan.onlyLastNight(segment)) {
    return CaptureDay._(date: today, mentioned: true, dateOnly: dateOnly);
  }
  final days = scan.dates;
  final conflict =
      days.length > 1 ||
      (scan.today && days.isNotEmpty && days.first != today) ||
      (scan.weekdays.isNotEmpty &&
          (days.length != 1 ||
              scan.weekdays.any((w) => w != days.first.weekday)));
  if (scan.open ||
      conflict ||
      (scan.nameLike && !scan.today) ||
      days.any((d) => d.isAfter(today))) {
    return CaptureDay._(
      open: true,
      elsewhere: true,
      mentioned: true,
      dateOnly: dateOnly,
    );
  }
  final date = days.isEmpty ? null : days.first;
  return CaptureDay._(
    date: date,
    elsewhere: date != null && date != today,
    mentioned: true,
    dateOnly: dateOnly,
  );
}

/// Bugün dışındaki gün ifadeleri boşlukla değiştirilmiş metin.
String _withoutDay(String raw) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final scan = _DayScan(raw, today, true, null);
  return scan.strip.isEmpty ? raw : _DayScan._blank(raw, scan.strip).trim();
}

const _trMonthAlts =
    'ocak|subat|mart|nisan|mayis|haziran|temmuz|agustos|eylul|ekim|kasim|'
    'aralik';
const _enMonthFull =
    'january|february|march|april|may|june|july|august|september|october|'
    'november|december';
const _enMonthPat =
    '$_enMonthFull|jan|feb|mar|apr|jun|jul|aug|sept|sep|oct|nov|dec';
const _enWeekdays = 'monday|tuesday|wednesday|thursday|friday|saturday|sunday';
const _trWeekdays = 'pazartesi|sali|carsamba|persembe|cumartesi|cuma';
const _weekdayNumbers = {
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

/// Katlanmış metinde ([_DayScan._fold]) sözcük sınırlı kalıp.
RegExp _dayRe(String alts, [String cjk = '']) => RegExp(
  '(?<![\\p{L}\\p{M}\\d])(?:$alts)(?![\\p{L}\\p{M}])$cjk',
  unicode: true,
);

// Dün sözcükleri: TR/EN ve ayrıştırıcı sözlüğünde ZATEN geçen diğer dillerin
// sözcükleri (quick_capture_lexicon.dart); yeni sözcük listesi değildir.
final _dayYesterday = _dayRe(
  'dun(?:ku)?(?:\\s+(gece|aksam|sabah|ogle\\p{L}*(?:\\s+sonra)?))?|'
      "yesterday(?:'s)?(?:\\s+(night|morning|evening|afternoon))?|"
      'gestern|ayer|ontem|hier|ieri|kemarin|wczoraj|أمس',
  '|昨日|昨天(?!晚上)|어제',
);
final _dayLastNight = _dayRe(
  'last\\s+night|anoche|semalam|tadi\\s+malam|letzte\\s+nacht|البارحة',
  '|昨夜|昨晚|昨天晚上|어젯밤|지난밤',
);
// Dün sözcüğünü İÇEREN ama dün demek olmayan kalıplar; "कल" hem dün hem
// yarındır. Çözülmez, sorulur.
final _dayNotYesterday = _dayRe(
  'dunden(?:\\s+beri)?|dune\\s+kadar|onceki\\s+gun\\p{L}*|'
      '(?:since|until|before)\\s+yesterday|'
      'vorgestern|anteayer|antes\\s+de\\s+(?:ayer|ontem)|anteontem|'
      "avant[\\s\\-]hier|avantieri|(?:l')?altro\\s+ieri|ieri\\s+l'altro|"
      'przedwczoraj|kemarin\\s+(?:dulu|lusa)|(?:أول|اول)\\s+أمس|'
      'أمس\\s+الأول|कल',
  '|一昨日',
);
final _dayTwoBefore = _dayRe(
  'evvel[sk]i\\s+gun\\p{L}*|(?:the\\s+)?day\\s+before\\s+yesterday',
);
final _dayFuture = _dayRe(
  '(?:the\\s+)?day\\s+after\\s+tomorrow|obur\\s+gun|'
  "yarin(?!\\s+icin)|(?<!for\\s)(?:tomorrow|tmrw)(?!'s)",
);
final _dayToday = _dayRe(
  'bugun(?:ku)?|today|tonight|this\\s+(?:morning|afternoon|evening)|'
      'bu\\s+(?:sabah|aksam|gece|ogle\\p{L}*)|heute|hoy|hoje|oggi|'
      "aujourd'hui|hari\\s+ini|dzisiaj|dzis|dziś|आज|اليوم",
  '|今日|今天|오늘',
);
final _dayAgo = _dayRe(
  '(\\d{1,3})\\s*(?:(gun|hafta)\\s+once\\p{L}*|(days?|weeks?)\\s+ago)',
);
final _dayAgoVague = _dayRe(
  '[\\p{L}\\d]+\\s+(?:(?:gun|hafta|ay|yil|sene)\\s+once\\p{L}*|'
  '(?:days?|weeks?|months?|years?)\\s+ago)',
);
final _dayLastVague = _dayRe(
  'gecen\\s+(?:hafta\\p{L}*\\s+)?(?:(?:$_trWeekdays|pazar)\\p{L}*'
  "(?:'\\p{L}+)?(?:\\s+gun\\p{L}*)?|gun\\p{L}*|hafta\\p{L}*|ay(?:in|ki|da)?|"
  'yil\\p{L}*|sene\\p{L}*|gece\\p{L}*|aksam\\p{L}*)|'
  'last\\s+(?:$_enWeekdays|week|weekend|month|year)|'
  'the\\s+other\\s+(?:day|night)',
);
// "salı pazarı" ve tek başına "pazar" (alışveriş yeri) gün değildir.
final _dayWeekday = _dayRe(
  "($_trWeekdays)(?:'?(?:da|de|ta|te|ya|ye|den|dan|ki|si|leri|lari))?"
  '(?:\\s+gun\\p{L}*)?(?!\\s+pazar)|'
  '(pazar)\\s+(?:gun\\p{L}*|sabah\\p{L}*|aksam\\p{L}*|gecesi)|'
  "($_enWeekdays)(?:s|'s)?",
);
// Aydan sonra gelen sayı para birimi taşıyorsa gün/yıl değil tutardır.
const _notMoneyTail =
    '(?!\\s*(?:tl|lira|try|usd|eur|dolar|dollar|euro|[\\\$€₺£¥￥₹₩]))';
const _yearTail =
    '(?:\\s*,?\\s*((?:19|20)\\d{2})(?!\\d|[.,]\\d)$_notMoneyTail'
    "(?:'\\p{L}{1,4})?)?";
final _dayMonth = RegExp(
  '(?<![\\p{L}\\d.,])(\\d{1,2})(?:st|nd|rd|th|\\.)?\\s*(?:of\\s+)?'
  "(?:($_trMonthAlts)(?:'\\p{L}{1,4}|[dt][ae](?:n|ki)?)?|($_enMonthPat)\\.?)"
  '(?![\\p{L}\\p{M}])$_yearTail',
  unicode: true,
);
final _monthDay = RegExp(
  '(?<![\\p{L}\\p{M}])($_enMonthPat)\\.?\\s*(\\d{1,2})(?:st|nd|rd|th)?'
  '(?![\\d\\p{L}]|[.,]\\d)$_notMoneyTail$_yearTail',
  unicode: true,
);
final _cjkDate = RegExp(
  r'(?:(\d{4})\s*[年년]\s*)?(?<!\d)(\d{1,2})\s*[月월]\s*(\d{1,2})\s*[日号號일]',
);
final _monthOnly = _dayRe(
  "(?:$_trMonthAlts)(?:'?[dt][ae]|\\s+ayi\\p{L}*)|"
  '(?:in|during|last)\\s+(?:$_enMonthFull)',
);
final _dayIso = RegExp(r'(?<!\d)(\d{4})-(\d{1,2})-(\d{1,2})(?!\d)');
final _dayNumeric = RegExp(
  r'(?<![\d/.,])(\d{1,2})[/.](\d{1,2})[/.](\d{4}|\d{2})(?![\d/]|[.,]\d)'
  r"(?:'\p{L}+)?",
  unicode: true,
);
final _daySlash = RegExp(
  r"(?<![\d/.,])(\d{1,2})/(\d{1,2})(?![\d/]|[.,]\d)(?:'\p{L}+)?|"
  r"(?<![\d/.,])(\d{1,2})\.(\d{1,2})'[dt][ae](?!\p{L})",
  unicode: true,
);
// "ayın 3'ünde", "3'ünde", "on the 3rd": en yakın geçmiş o gün.
final _dayOfMonth = RegExp(
  "(?<![\\p{L}\\d.,])(?:ayin\\s+(\\d{1,2})'?(?:si|i|u)\\p{L}*|"
  "(\\d{1,2})'?(?:inde|unde|unda|sinda|sinde)|"
  'on\\s+the\\s+(\\d{1,2})(?:st|nd|rd|th))(?![\\p{L}\\p{M}])',
  unicode: true,
);
final _nightWord = _dayRe(
  'gece|night|nacht|noche|noite|notte|malam|nocy|noc|ليلة|الليل',
  '|晚上|夜|밤',
);

/// Bir parçadaki gün ifadelerini konumlarıyla toplar.
class _DayScan {
  _DayScan(this._raw, this._today, this._dayFirst, this._lang) {
    _run();
  }

  final String _raw;
  final DateTime _today;
  final bool _dayFirst;
  final String? _lang;
  String _text = '';

  /// Tüm gün ifadeleri / yalnız bugün dışındakiler.
  final marks = <(int, int)>[];
  final strip = <(int, int)>[];
  final dates = <DateTime>{};
  final weekdays = <int>{};
  bool open = false;
  bool today = false;
  bool nameLike = false;
  bool _lastNight = false;
  int _yesterdays = 0;

  bool get mentioned => marks.isNotEmpty;

  /// Tek gün ifadesi "dün gece" (ya da gece yarısını aşan "dün 23:30-07:00").
  bool onlyLastNight(String raw) {
    if (_yesterdays == 0 || _yesterdays != strip.length || today || nameLike) {
      return false;
    }
    if (_lastNight || _nightWord.hasMatch(_fold(raw))) return true;
    final m = _clockRange.firstMatch(raw);
    return m != null &&
        int.parse(m[1]!) * 60 + int.parse(m[2]!) >
            int.parse(m[3]!) * 60 + int.parse(m[4]!);
  }

  static String _blank(String s, List<(int, int)> ranges) {
    var out = s;
    for (final (a, b) in ranges) {
      out = out.replaceRange(a, b, ' ' * (b - a));
    }
    return out;
  }

  /// Küçük harf + TR harf katlama; konumlar korunur (karakter başına bir).
  static String _fold(String s) {
    const from = 'İIıŞşĞğÜüÖöÇç’‘';
    const to = "iiissgguuoocc''";
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      final at = from.indexOf(s[i]);
      final low = at < 0 ? s[i].toLowerCase() : to[at];
      b.write(low.length == 1 ? low : s[i]);
    }
    return b.toString();
  }

  DateTime _back(int days) =>
      DateTime(_today.year, _today.month, _today.day - days);

  static DateTime? _valid(int y, int m, int d) {
    final dt = DateTime(y, m, d);
    return dt.year == y && dt.month == m && dt.day == d ? dt : null;
  }

  void _add(DateTime? d) => d == null ? open = true : dates.add(d);

  /// Yılsız gün/ay: en yakın geçmiş. Yarım yıldan eskiye düşüyorsa büyük
  /// olasılıkla yaklaşan bir gün söylenmiştir: sorulur.
  DateTime? _past(int m, int d) {
    final dt = _valid(_today.year, m, d);
    if (dt == null) return null;
    if (!dt.isAfter(_today)) return dt;
    final before = _valid(_today.year - 1, m, d);
    return before == null || before.isBefore(_back(183)) ? null : before;
  }

  static int _month(String? tr, String? en) => tr != null
      ? _trMonthAlts.split('|').indexOf(tr) + 1
      : _enMonthFull
                .split('|')
                .indexWhere((n) => n.startsWith(en!.substring(0, 3))) +
            1;

  /// [use] false dönerse eşleşme gün değildir (metin olduğu gibi kalır).
  void _take(RegExp re, bool Function(RegExpMatch m) use, {bool other = true}) {
    for (final m in re.allMatches(_text).toList()) {
      if (!use(m)) continue;
      marks.add((m.start, m.end));
      if (other) strip.add((m.start, m.end));
      _text = _blank(_text, [(m.start, m.end)]);
    }
  }

  bool _asOpen(RegExpMatch _) => open = true;

  bool _named(String? year, int m, int d) {
    if (d < 1 || d > 31 || m < 1 || m > 12) return false;
    _add(year == null ? _past(m, d) : _valid(int.parse(year), m, d));
    return true;
  }

  bool _numeric(int a, int b, int? y) {
    if (a < 1 || b < 1 || a > 31 || b > 31 || (a > 12 && b > 12)) return false;
    final (d, m) = _dayFirst ? (a, b) : (b, a);
    _add(m > 12 ? null : (y == null ? _past(m, d) : _valid(y, m, d)));
    return true;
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

  void _run() {
    _text = _fold(_raw);
    // Tırnak içi ad gün değildir ("Dün" kafe 50 lira).
    final unquoted = _text.replaceAllMapped(
      RegExp('"[^"]*"|“[^”]*”|«[^»]*»'),
      (m) => ' ' * m[0]!.length,
    );
    if (RegExp(r'\d').hasMatch(unquoted)) _text = unquoted;

    _take(_dayIso, (m) {
      _add(_valid(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!)));
      return true;
    });
    _take(_cjkDate, (m) => _named(m[1], int.parse(m[2]!), int.parse(m[3]!)));
    _take(_dayMonth, (m) => _named(m[4], _month(m[2], m[3]), int.parse(m[1]!)));
    _take(_monthDay, (m) => _named(m[3], _month(null, m[1]), int.parse(m[2]!)));
    _take(_dayNumeric, (m) {
      // 12.11.26: yüzyıl belirsiz, sorulur.
      if (m[3]!.length != 4) return open = true;
      return _numeric(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
    });
    _take(_daySlash, (m) {
      final slash = m[1] != null;
      final a = int.parse(m[1] ?? m[3]!);
      final b = int.parse(m[2] ?? m[4]!);
      // "ruh halim 4/5" bir puandır, tarih değil.
      if (slash && _moodWords.hasMatch(_raw) && (b == 5 || b == 10)) {
        return false;
      }
      // "1/2 ekmek" kesir de olabilir: gün uydurulmaz.
      if (slash && a < b && b <= 4) return open = true;
      return _numeric(a, b, null);
    });
    _take(_dayOfMonth, (m) {
      final d = int.parse(m[1] ?? m[2] ?? m[3]!);
      if (d < 1 || d > 31) return false;
      final back = d > _today.day ? 1 : 0;
      final month = DateTime(_today.year, _today.month - back);
      _add(_valid(month.year, month.month, d));
      return true;
    });
    _take(_monthOnly, _asOpen);
    _take(_dayAgo, (m) {
      final n = int.parse(m[1]!);
      final week = m[2] == 'hafta' || (m[3]?.startsWith('week') ?? false);
      dates.add(_back(week ? 7 * n : n));
      return true;
    });
    _take(_dayAgoVague, _asOpen);
    _take(_dayTwoBefore, (_) {
      dates.add(_back(2));
      return true;
    });
    _take(_dayFuture, _asOpen);
    _take(_dayNotYesterday, _asOpen);
    _take(_dayLastVague, _asOpen);
    _take(_dayLastNight, (_) {
      dates.add(_back(1));
      _yesterdays++;
      return _lastNight = true;
    });
    _take(_dayYesterday, (m) {
      if (m[0] == 'hier' && _lang == 'de') return false;
      if (_looksLikeName(m)) {
        nameLike = true;
      } else {
        dates.add(_back(1));
      }
      _yesterdays++;
      return true;
    });
    _take(_dayWeekday, (m) {
      weekdays.add(_weekdayNumbers[m[1] ?? m[2] ?? m[3]!]!);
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

/// Birden çok sayı varsa tutar, para birimine bitişik TEK sayıdır ("2 ekmek
/// 30 tl" → 30); belirlenemezse [first].
double? _moneyNumber(String s, double? first) {
  final numbers = _numbers.allMatches(s).toList();
  if (numbers.length < 2) return first;
  int skip(int at) {
    while (at < s.length && s[at] == ' ') {
      at++;
    }
    return at;
  }

  final hits = <String>{};
  for (var i = 0; i < numbers.length; i++) {
    final m = numbers[i];
    final marked =
        _currency.matchAsPrefix(s, skip(m.end)) != null ||
        _currency.matchAsPrefix(s, m.end) != null ||
        _rupiah.matchAsPrefix(s, m.end) != null;
    if (!marked) continue;
    // "85.000,50" / "1 250": aynı sayının devamı, ayrı tutar değil.
    if (i > 0 && s.substring(numbers[i - 1].end, m.start).trim().isEmpty) {
      return first;
    }
    hits.add(m.group(0)!);
  }
  if (hits.isEmpty) {
    for (final re in [_currency, _rupiah]) {
      for (final c in re.allMatches(s)) {
        final m = _numbers.matchAsPrefix(s, skip(c.end));
        if (m != null) hits.add(m.group(0)!);
      }
    }
  }
  return hits.length == 1 ? _firstNumber(hits.single) : first;
}

/// Gün ifadesi ("dün", "3 Kasım'da") sayı/sözcük kurallarından ÖNCE çıkarılır:
/// gün sayısı hiçbir zaman tutar/miktar olmaz. Ham metin aynen saklanır.
CapturedEntry _parseSegment(String source) {
  final e = _parseUndated(_withoutDay(source));
  return CapturedEntry(
    type: e.type,
    raw: source,
    amount: e.amount,
    unit: e.unit,
    confident: e.confident,
  );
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
