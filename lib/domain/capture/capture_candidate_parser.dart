import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';

/// LIFE-P0-03 — çok alanlı doğal dilden aday kayıtlar (TR + EN). Saf Dart,
/// deterministik, modelsiz. Mevcut ölçüm/finans türleri [parseCaptureSegment]
/// kural setini aynen kullanır; yeni türler (fatura, randevu, garanti,
/// dekont/fiş) ve tarih çıkarımı burada eklenir.
///
/// Dürüstlük kuralları (ana talimat §5.2, §5.4):
/// - Hiçbir şey uydurulmaz: tarih bulunamazsa/çelişirse `date` null kalır ve
///   aday `missingFields` ile onaylanamaz (kullanıcıya sorulur).
/// - Belirsiz yorum (yıl çıkarımı, gün/ay belirsizliği, binlik ayırıcı
///   belirsizliği, çoklu tür/tutar) düşük güvenle işaretlenir.
/// - Hiçbir aday kendiliğinden onaylı gelmez; yazım [CaptureCandidate.canPersist]
///   kapısından geçer.

/// Girdiyi adaylara çevirir. [now] bağıl tarihler ve yıl çıkarımı içindir
/// (test edilebilirlik için dışarıdan verilir). [dayFirst] `12/11` gibi sayısal
/// tarihlerin gün/ay sırasıdır (TR true, EN false); iki sıra da geçerliyse aday
/// "gözden geçir" olarak işaretlenir.
///
/// [sourceRef] verilirse birden çok aday için `ref#i` olarak çoğaltılır; böylece
/// aynı toplu girdinin kendi parçaları birbirini "aynı kaynak" saymaz.
List<CaptureCandidate> parseCaptureCandidates(
  String input, {
  required DateTime now,
  CaptureSource source = CaptureSource.userManual,
  String? sourceRef,
  bool dayFirst = true,
}) {
  final today = DateTime(now.year, now.month, now.day);
  final segments = _mergeDateOnlySegments(
    splitCaptureSegments(input, englishAnd: true),
  );
  final out = <CaptureCandidate>[];
  for (var i = 0; i < segments.length; i++) {
    final seg = segments[i];
    final ref = sourceRef == null || sourceRef.trim().isEmpty
        ? null
        : (segments.length == 1 ? sourceRef : '$sourceRef#$i');
    final docKinds = _documentKinds(seg);
    if (docKinds.isEmpty) {
      out.add(
        CaptureCandidate.fromCapturedEntry(
          parseCaptureSegment(seg),
          createdAt: now,
          source: source,
          sourceRef: ref,
        ),
      );
    } else {
      out.add(
        _documentCandidate(
          seg,
          docKinds,
          now: now,
          today: today,
          source: source,
          sourceRef: ref,
          dayFirst: dayFirst,
        ),
      );
    }
  }
  return out;
}

/// Açık para birimi içeren finans benzeri aday, profil para birimiyle
/// eşleşiyor mu (ADR-0001 madde 7). Para birimi işareti yoksa profilin
/// varsayımı geçerlidir; desteklenmeyen ya da çelişen işaret `false` verir.
/// Tutar dönüştürülmez.
bool captureCandidateCurrencyMatches(
  CaptureCandidate candidate,
  String? currencyCode,
) {
  if (!_isMoneyKind(candidate.kind)) return true;
  return captureCurrencyMatches(
    CapturedEntry(type: CaptureType.expense, raw: candidate.raw),
    currencyCode,
  );
}

/// Aday için profil para birimi bilgisi gerekli mi (açık işaret var mı).
bool captureCandidateNeedsCurrencyContext(CaptureCandidate candidate) =>
    _isMoneyKind(candidate.kind) &&
    captureNeedsCurrencyContext(
      CapturedEntry(type: CaptureType.expense, raw: candidate.raw),
    );

bool _isMoneyKind(CandidateKind k) =>
    k == CandidateKind.expense ||
    k == CandidateKind.income ||
    k == CandidateKind.bill ||
    k == CandidateKind.receipt;

// ── Katlama: TR harfleri tek karakterlik ASCII'ye (indeksler korunur) ───────
String _fold(String s) {
  const map = {
    'ı': 'i',
    'İ': 'i',
    'I': 'i',
    'ş': 's',
    'Ş': 's',
    'ğ': 'g',
    'Ğ': 'g',
    'ü': 'u',
    'Ü': 'u',
    'ö': 'o',
    'Ö': 'o',
    'ç': 'c',
    'Ç': 'c',
    '’': "'",
    '–': '-',
    '—': '-',
  };
  final b = StringBuffer();
  for (final r in s.runes) {
    final ch = String.fromCharCode(r);
    b.write(map[ch] ?? ch.toLowerCase());
  }
  return b.toString();
}

// ── Belge türü anahtar sözcükleri (katlanmış metin üzerinde) ─────────────────
const _b = r'(?<![a-z])';
const _e = r'(?![a-z])';
final _kwWarranty = RegExp(
  '$_b(garanti[a-z]*|warrant(?:y|ies)|guarantee[sd]?)$_e',
);
final _kwReceipt = RegExp(
  '$_b(dekont[a-z]*|makbuz[a-z]*|fis(?:i|im|imiz|ler|leri|e|te)?|receipts?)$_e',
);
final _kwBill = RegExp('$_b(fatura[a-z]*|bills?|invoices?)$_e');
final _kwAppointment = RegExp(
  '$_b(randevu[a-z]*|appointments?|appts?|toplanti[a-z]*|meetings?)$_e',
);

/// Öncelik sırası sabittir (çoklu eşleşmede ilk gelen seçilir, güven düşer).
List<CandidateKind> _documentKinds(String raw) {
  final f = _fold(raw);
  return [
    if (_kwWarranty.hasMatch(f)) CandidateKind.warranty,
    if (_kwReceipt.hasMatch(f)) CandidateKind.receipt,
    if (_kwBill.hasMatch(f)) CandidateKind.bill,
    if (_kwAppointment.hasMatch(f)) CandidateKind.appointment,
  ];
}

// ── Tarih ────────────────────────────────────────────────────────────────────
const _trMonths = {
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
const _enMonths = {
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

String _alt(Iterable<String> names) =>
    (names.toList()..sort((a, b) => b.length.compareTo(a.length))).join('|');

/// Ay adı: TR tam adlar ek alabilir ("kasım'da", "martta"); EN adlar/kısaltmalar
/// yalnız tam sözcük ("12 market" tarih değildir).
final String _monthPat =
    "(?:(?:${_alt(_trMonths.keys)})(?:'?[a-z]{0,4})?|(?:${_alt(_enMonths.keys)})\\.?)(?![a-z])";

int? _monthOf(String word) {
  final w = word.replaceAll('.', '');
  final tr = _trMonths.keys.where(w.startsWith).toList()
    ..sort((a, b) => b.length.compareTo(a.length));
  if (tr.isNotEmpty) return _trMonths[tr.first];
  if (_enMonths.containsKey(w)) return _enMonths[w];
  return null;
}

const _curTail = r'(?!\s*(?:tl|lira|try|usd|eur|\$|€|₺))';
final _isoDate = RegExp(r'(?<!\d)(\d{4})-(\d{1,2})-(\d{1,2})(?!\d)');
final _dMonY = RegExp(
  '(?<!\\d)(\\d{1,2})(?:st|nd|rd|th|\\.)?\\s*($_monthPat)(?:\\s*,?\\s*((?:19|20)\\d{2})(?!\\d)$_curTail)?',
);
final _monDY = RegExp(
  '(?<![a-z])($_monthPat)\\s*(\\d{1,2})(?:st|nd|rd|th)?(?!\\d)$_curTail(?:\\s*,?\\s*((?:19|20)\\d{2})(?!\\d)$_curTail)?',
);
final _numFull = RegExp(
  r'(?<![\d/.])(\d{1,2})[/.](\d{1,2})[/.](\d{4})(?![\d/])',
);
final _numTwoDigitYear = RegExp(
  r'(?<![\d/.])(\d{1,2})[/.](\d{1,2})[/.](\d{2})(?![\d/])',
);
final _numShort = RegExp(r'(?<![\d/.])(\d{1,2})/(\d{1,2})(?![\d/])');

const _weekdays = {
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
final _weekdayPat = RegExp(
  "$_b(${_alt(_weekdays.keys)})(?:'?(?:da|de|ta|te|ya|ye))?$_e",
);
final _relPat = RegExp(
  '$_b(obur gun|day after tomorrow|bugun|today|yarin|tomorrow|tmrw|dun|yesterday)$_e',
);
final _timePat = RegExp(
  r'(?:(?:saat|at)\s*)?(?<!\d)\d{1,2}:\d{2}(?!\d)\s*(?:am|pm)?|(?<![\d.,])\d{1,2}\s?(?:am|pm)(?![a-z])|saat\s*\d{1,2}[.:]\d{2}(?!\d)|saat\s*\d{1,2}(?![\d:.,])',
);

DateTime? _valid(int y, int m, int d) {
  if (m < 1 || m > 12 || d < 1 || d > 31) return null;
  final dt = DateTime(y, m, d);
  return (dt.year == y && dt.month == m && dt.day == d) ? dt : null;
}

/// Yılsız gün/ay: [past] true ise bugüne en yakın geçmiş (dekont), değilse en
/// yakın gelecek (fatura/randevu/garanti). 29 Şubat için geçerli yıl aranır.
DateTime? _inferYear(int m, int d, DateTime today, {required bool past}) {
  if (past) {
    for (var off = 0; off >= -8; off--) {
      final dt = _valid(today.year + off, m, d);
      if (dt != null && !dt.isAfter(today)) return dt;
    }
  } else {
    for (var off = 0; off <= 8; off++) {
      final dt = _valid(today.year + off, m, d);
      if (dt != null && !dt.isBefore(today)) return dt;
    }
  }
  return null;
}

class _DateScan {
  _DateScan(this.rest);
  String rest;
  final dates = <DateTime>[];
  bool inferred = false;
  bool ambiguous = false;
  bool invalid = false;
}

_DateScan _scanDates(
  String folded, {
  required DateTime today,
  required bool past,
  required bool dayFirst,
}) {
  final scan = _DateScan(folded);

  void take(RegExp re, DateTime? Function(Match) resolve) {
    scan.rest = scan.rest.replaceAllMapped(re, (m) {
      final dt = resolve(m);
      if (dt == null) {
        scan.invalid = true;
      } else {
        scan.dates.add(dt);
      }
      return ' ';
    });
  }

  DateTime? withYear(int? y, int m, int d) {
    if (y != null) return _valid(y, m, d);
    scan.inferred = true;
    return _inferYear(m, d, today, past: past);
  }

  take(_isoDate, (m) {
    return _valid(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
  });
  take(_dMonY, (m) {
    final mon = _monthOf(m[2]!);
    if (mon == null) return null;
    return withYear(
      m[3] == null ? null : int.parse(m[3]!),
      mon,
      int.parse(m[1]!),
    );
  });
  take(_monDY, (m) {
    final mon = _monthOf(m[1]!);
    if (mon == null) return null;
    return withYear(
      m[3] == null ? null : int.parse(m[3]!),
      mon,
      int.parse(m[2]!),
    );
  });
  DateTime? numeric(Match m, {required bool hasYear}) {
    final a = int.parse(m[1]!);
    final b = int.parse(m[2]!);
    final day = dayFirst ? a : b;
    final mon = dayFirst ? b : a;
    // Her iki sıra da geçerli ve farklıysa gün/ay belirsizdir.
    if (a != b && a <= 12 && b <= 12) scan.ambiguous = true;
    return hasYear
        ? _valid(int.parse(m[3]!), mon, day)
        : withYear(null, mon, day);
  }

  take(_numFull, (m) => numeric(m, hasYear: true));
  // 12.11.26: yıl belirsiz (2026 mı 1926 mı) → uydurma yok, sorulur.
  take(_numTwoDigitYear, (m) => null);
  take(_numShort, (m) => numeric(m, hasYear: false));
  take(_relPat, (m) {
    return switch (m[1]!) {
      'bugun' || 'today' => today,
      'yarin' ||
      'tomorrow' ||
      'tmrw' => DateTime(today.year, today.month, today.day + 1),
      'obur gun' ||
      'day after tomorrow' => DateTime(today.year, today.month, today.day + 2),
      _ => DateTime(today.year, today.month, today.day - 1),
    };
  });
  take(_weekdayPat, (m) {
    // "pazar" hem Pazar günü hem pazar yeri: belirsiz say (satır kontrol edilir).
    if (m[1] == 'pazar') scan.ambiguous = true;
    final target = _weekdays[m[1]!]!;
    final delta = past
        ? (today.weekday - target) % 7
        : (target - today.weekday) % 7;
    final days = delta == 0 ? 7 : delta;
    return DateTime(today.year, today.month, today.day + (past ? -days : days));
  });
  return scan;
}

/// Yalnızca tarih/saat içeren parça ("12 Kasım", "14:30"): komşu belge
/// parçasına katılır; böylece "12 Kasım, 14:30 randevu" tek aday olur.
List<String> _mergeDateOnlySegments(List<String> segments) {
  final today = DateTime(2000);
  bool dateOnly(String s) {
    final f = _fold(s);
    final scan = _scanDates(f, today: today, past: false, dayFirst: true);
    if (scan.dates.isEmpty && !scan.invalid && !_timePat.hasMatch(f)) {
      return false;
    }
    final rest = scan.rest
        .replaceAll(_timePat, ' ')
        .replaceAll(RegExp(r"[\s.,;:'/-]"), '');
    return rest.isEmpty;
  }

  final out = <String>[];
  for (var i = 0; i < segments.length; i++) {
    final s = segments[i];
    // "Nov 20th, 2026": virgül yılı ayrı parçaya böler; belge parçasına geri ekle.
    if (RegExp(r'^(?:19|20)\d{2}$').hasMatch(s) &&
        out.isNotEmpty &&
        _documentKinds(out.last).isNotEmpty) {
      out[out.length - 1] = '${out.last}, $s';
      continue;
    }
    if (dateOnly(s)) {
      if (i + 1 < segments.length &&
          _documentKinds(segments[i + 1]).isNotEmpty) {
        segments[i + 1] = '${segments[i + 1]} $s';
        continue;
      }
      if (out.isNotEmpty && _documentKinds(out.last).isNotEmpty) {
        out[out.length - 1] = '${out.last} $s';
        continue;
      }
    }
    out.add(s);
  }
  return out;
}

// Tutar olmayan sayılar: belge numarası (#4521, no 12) ve adet/süre
// ("3 aylık", "12 items").
final _notMoney = RegExp(
  '#\\s*\\d+|(?<![a-z])(?:no|nr|numara|number)\\.?\\s*\\d+|'
  '(?<![a-z0-9.,])\\d+\\s*(?:aylik|ay|gun|hafta|yil|adet|kalem|months?|days?|weeks?|years?|items?)$_e',
);

// ── Tutar ────────────────────────────────────────────────────────────────────
final _moneyTok = RegExp(
  r'(?<![a-z0-9.,])[+-]?(?:\d{1,3}(?:[.,]\d{3})+(?:[.,]\d+)?|\d+(?:[.,]\d+)?|[.,]\d+)',
);

class _Money {
  const _Money(this.value, {this.ambiguous = false});
  final double? value;
  final bool ambiguous;
}

_Money _parseMoney(String tok) {
  if (tok.startsWith('-')) return const _Money(null);
  final t = tok.replaceFirst('+', '');
  // 1.250,50 (TR) / 1,250.50 (EN)
  final tr = RegExp(r'^\d{1,3}(\.\d{3})+(,\d+)?$');
  final en = RegExp(r'^\d{1,3}(,\d{3})+(\.\d+)?$');
  if (tr.hasMatch(t)) {
    final v = double.tryParse(t.replaceAll('.', '').replaceAll(',', '.'));
    // "1.250": tek ayırıcı + tam üç hane → binlik mi ondalık mı belirsiz.
    final single = RegExp(r'^\d{1,3}\.\d{3}$').hasMatch(t);
    return _Money(v, ambiguous: single);
  }
  if (en.hasMatch(t)) {
    final v = double.tryParse(t.replaceAll(',', ''));
    final single = RegExp(r'^\d{1,3},\d{3}$').hasMatch(t);
    return _Money(v, ambiguous: single);
  }
  return _Money(double.tryParse(t.replaceAll(',', '.')));
}

String? _unitOf(String folded, String original) {
  final codes = <String>{};
  if (RegExp('$_b(tl|lira|try)$_e').hasMatch(folded) ||
      original.contains('₺')) {
    codes.add('tl');
  }
  // YENİ-70a: "R$" (BRL) USD sayılmaz; birim etiketi verilmez.
  if (RegExp('$_b(usd)$_e').hasMatch(folded) ||
      RegExp(r'(?<![rR])\$').hasMatch(original)) {
    codes.add('usd');
  }
  if (RegExp('$_b(eur)$_e').hasMatch(folded) || original.contains('€')) {
    codes.add('eur');
  }
  return codes.length == 1 ? codes.single : null;
}

CaptureCandidate _documentCandidate(
  String raw,
  List<CandidateKind> kinds, {
  required DateTime now,
  required DateTime today,
  required CaptureSource source,
  required String? sourceRef,
  required bool dayFirst,
}) {
  final kind = kinds.first;
  final folded = _fold(raw);
  final scan = _scanDates(
    folded,
    today: today,
    past: kind == CandidateKind.receipt,
    dayFirst: dayFirst,
  );

  var confidence = 1.0;
  void lower(double c) {
    if (c < confidence) confidence = c;
  }

  if (kinds.length > 1) lower(0.5); // örn. "garanti belgesi fatura"
  final distinct = {for (final d in scan.dates) d.millisecondsSinceEpoch};
  DateTime? date;
  if (distinct.length == 1 && !scan.invalid) {
    date = scan.dates.first;
    if (scan.inferred) {
      // Çıkarılan yıl bugünkü yıldan farklıysa (ör. "3 Kasım", Kasım geçmiş →
      // gelecek yıl) şaşırtıcıdır: varsayılan seçili gelmez, kullanıcı görür.
      lower(date.year == today.year ? 0.8 : 0.6);
    }
    if (scan.ambiguous) lower(0.6);
  } else {
    lower(0.5); // tarih yok, çelişkili ya da geçersiz → sorulur
  }

  // Tutar: yalnız fatura/dekont; tarih ve saat ayıklandıktan sonra.
  double? amount;
  String? unit;
  if (kind == CandidateKind.bill || kind == CandidateKind.receipt) {
    final rest = scan.rest.replaceAll(_timePat, ' ').replaceAll(_notMoney, ' ');
    final toks = _moneyTok.allMatches(rest).map((m) => m.group(0)!).toList();
    if (toks.length == 1 &&
        captureAmountSeparatorAmbiguous(raw, amountToken: rest)) {
      // YENİ-70a: "₹1,50,000", "¥1,500": tutar uydurulmaz, sorulur.
      lower(0.5);
    } else if (toks.length == 1) {
      final money = _parseMoney(toks.single);
      if (money.value != null && money.value!.isFinite && money.value! > 0) {
        amount = money.value;
        unit = _unitOf(folded, raw);
        if (money.ambiguous) lower(0.6);
      } else {
        lower(0.5);
      }
    } else if (toks.length > 1) {
      lower(0.5); // hangisi tutar? uydurma yok
    }
  }

  return CaptureCandidate(
    kind: kind,
    raw: raw,
    amount: amount,
    unit: unit,
    date: date,
    provenance: SourceProvenance(
      source: source,
      sourceRef: sourceRef,
      createdAt: now,
      confidence: confidence,
    ),
  );
}
