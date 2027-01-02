import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/compute/quick_capture_claim.dart';
import 'package:lifeos/domain/compute/quick_capture_clear.dart';
import 'package:lifeos/domain/compute/quick_capture_in_words.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/domain/compute/quick_capture_spelled.dart';
import 'package:lifeos/domain/compute/quick_capture_subscription.dart';
import 'package:lifeos/domain/text/circumflex_mark.dart';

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
/// [askRepeats]: a payment that comes back ("ayda 40 TL") is asked, for a
/// reader that knows no subscription. False where the subscription is a
/// reading of its own (the story card).
///
/// [sourceRef] verilirse birden çok aday için `ref#i` olarak çoğaltılır; böylece
/// aynı toplu girdinin kendi parçaları birbirini "aynı kaynak" saymaz.
List<CaptureCandidate> parseCaptureCandidates(
  String input, {
  required DateTime now,
  CaptureSource source = CaptureSource.userManual,
  String? sourceRef,
  bool? dayFirst = true,
  String? languageCode,
  bool askRepeats = true,
}) {
  // A letter and its separate mark are read as the joined letter; the
  // candidates keep the words as they were typed.
  final joined = joinedCircumflex(input);
  if (joined != input) {
    return [
      for (final c in parseCaptureCandidates(
        joined,
        now: now,
        source: source,
        sourceRef: sourceRef,
        dayFirst: dayFirst,
        languageCode: languageCode,
        askRepeats: askRepeats,
      ))
        c.withWords(circumflexAsTyped(c.raw, input)),
    ];
  }
  List<CaptureCandidate> read(String text) => _parseCandidates(
    text,
    now: now,
    source: source,
    sourceRef: sourceRef,
    dayFirst: dayFirst,
    languageCode: languageCode,
    askRepeats: askRepeats,
  );
  final out = read(input);
  if (!captureReadsWhole) return out;
  final digits = captureNamesSumInWords(input);
  return digits == null ? out : _asInDigits(out, read(digits));
}

/// [words] is the reading of a text with a sum in words, [digits] of the same
/// text in digits. A closed sentence ([captureSumInWords]) is read as in
/// digits; elsewhere a record that the digits do not give as surely is asked.
List<CaptureCandidate> _asInDigits(
  List<CaptureCandidate> words,
  List<CaptureCandidate> digits,
) {
  CaptureCandidate as(CaptureCandidate w, CaptureCandidate d, double sure) =>
      CaptureCandidate(
        kind: d.kind,
        raw: w.raw,
        amount: d.amount,
        unit: d.unit,
        date: d.date,
        provenance: SourceProvenance(
          source: w.provenance.source,
          sourceRef: w.provenance.sourceRef,
          createdAt: w.provenance.createdAt,
          confidence: sure,
        ),
      );
  if (captureSumInWords != null) {
    if (words.length != 1 || digits.length != 1) return words;
    final d = digits.single;
    return [as(words.single, d, d.provenance.confidence)];
  }
  // 0 asked for good, 1 read once more by [captureAmountSure], 2 sure.
  int sureness(CaptureCandidate c) =>
      c.provenance.confidence >= CaptureCandidate.reviewThreshold
      ? 2
      : c.provenance.confidence > CaptureCandidate.contextDoubt &&
            (c.kind == CandidateKind.expense || c.kind == CandidateKind.income)
      ? 1
      : 0;
  final left = [...digits];
  final out = <CaptureCandidate>[];
  for (final w in words) {
    if (!_isMoneyKind(w.kind) && w.kind != CandidateKind.appointment) {
      out.add(w);
      continue;
    }
    final at = left.indexWhere((d) => d.kind == w.kind && d.amount == w.amount);
    final most = at < 0 ? 0 : sureness(left.removeAt(at));
    out.add(sureness(w) <= most ? w : as(w, w, CaptureCandidate.contextDoubt));
  }
  return out;
}

/// The words of [captureRepeats] are Turkish and English.
bool _readsNoRepeats(String? languageCode) =>
    languageCode != null &&
    !RegExp('^(?:tr|en)').hasMatch(languageCode.toLowerCase());

List<CaptureCandidate> _parseCandidates(
  String input, {
  required DateTime now,
  required CaptureSource source,
  required String? sourceRef,
  required bool? dayFirst,
  required String? languageCode,
  required bool askRepeats,
}) {
  final today = DateTime(now.year, now.month, now.day);
  final segments = _mergeDateOnlySegments(
    _mergeBareQuantities(
      splitCaptureSegments(input, englishAnd: true, twoDeeds: true),
    ),
  );
  final out = <CaptureCandidate>[];
  (String, {bool own}) beside(int i) => (
    segments[i],
    own:
        _documentKinds(segments[i], languageCode: languageCode).isNotEmpty ||
        parseCaptureSegment(
              segments[i],
              languageCode: languageCode,
              now: now,
            ).type !=
            CaptureType.unknown,
  );
  for (var i = 0; i < segments.length; i++) {
    final seg = segments[i];
    final ref = sourceRef == null || sourceRef.trim().isEmpty
        ? null
        : (segments.length == 1 ? sourceRef : '$sourceRef#$i');
    final docKinds = _documentKinds(
      seg,
      languageCode: languageCode,
      now: today,
      dayFirst: dayFirst,
    );
    if (docKinds.isEmpty) {
      var entry = parseCaptureSegment(
        seg,
        languageCode: languageCode,
        now: now,
      );
      if (entry.type == CaptureType.expense &&
          i > 0 &&
          !RegExp(r'\d').hasMatch(readSpelledNumbers(segments[i - 1]).text) &&
          capturePlanDenies(segments[i - 1], seg)) {
        entry = CapturedEntry(type: CaptureType.unknown, raw: entry.raw);
      }
      var cand = CaptureCandidate.fromCapturedEntry(
        entry,
        createdAt: now,
        source: source,
        sourceRef: ref,
      );
      final money =
          entry.type == CaptureType.expense || entry.type == CaptureType.income;
      if ((entry.type == CaptureType.expense &&
              i > 0 &&
              capturePlanClouds(segments[i - 1], seg)) ||
          // "coffee 5 euros, 1 euro discount": what was paid is asked.
          (entry.type != CaptureType.unknown &&
              entry.type != CaptureType.mood &&
              captureChangedBeside(
                seg,
                money: money,
                before: i == 0 ? null : beside(i - 1),
                after: i + 1 >= segments.length
                    ? null
                    : i + 2 < segments.length &&
                          captureOnlyTakenBack(segments[i + 1])
                    // "spent \$30, no wait, \$36".
                    ? (
                        '${segments[i + 1]}, ${segments[i + 2]}',
                        own: beside(i + 2).own,
                      )
                    : beside(i + 1),
              )) ||
          (askRepeats &&
              entry.type == CaptureType.expense &&
              (captureRepeats(seg, bareRenewal: false) ||
                  _readsNoRepeats(languageCode) && captureNamesRhythm(seg) ||
                  captureClearRenewal(input))) ||
          (money &&
              (i > 0 && captureOldPrice(segments[i - 1], seg) ||
                  captureSureOnlyAlone(seg))) ||
          (entry.type == CaptureType.caffeine &&
              captureCupsApart(seg, [
                ...segments.take(i),
                ...segments.skip(i + 1),
              ]))) {
        cand = CaptureCandidate(
          kind: cand.kind,
          raw: cand.raw,
          amount: cand.amount,
          unit: cand.unit,
          provenance: SourceProvenance(
            source: source,
            sourceRef: ref,
            createdAt: now,
            confidence: CaptureCandidate.contextDoubt,
          ),
        );
      }
      out.add(cand);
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
          languageCode: languageCode,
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
    k == CandidateKind.receipt ||
    k == CandidateKind.subscription;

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

/// Randevu sözü olmadan randevu: yalnız ileri bir gün söylenince ve para,
/// plan ya da olmuş bir iş yoksa ("dentist tomorrow at 9", "vize görüşmesi
/// 5 Ocak'ta", "Jan 7 eye exam").
final _kwVisit = RegExp(
  '$_b(dentist|doctors?|physio|therapist|orthodontist|optician|gynecologist|'
  'dermatologist|(?:my )?(?:accountant|lawyer|notary)|eye (?:exam|test|doctor)|'
  'exam|check-?up|haircut|interview|conference|consultation|viewing|'
  'gorusme(?:m|miz|si|ye)?|mulakat(?:im|i|a)?|muayene(?:m|si|ye)?|disci(?:ye|de|m|mle)?|'
  'doktor(?:a(?!\\s+(?:ders|tez|sinav|program|ogren)[a-z]*)|um|umla|la|da|u|una|unda|undayim)?|bulusma(?:m|miz|si)?|kuafor(?:e|de|um)?|'
  'noter(?:e|de)?|veteriner(?:e|de|imiz)?)$_e',
);
// Ziyaret değil (film, sonuç, reklam), kapalı ya da başkasının işi.
final _notVisit = RegExp(
  '$_b(?:doctor who|(?:doctor|doktor) strange|results?|sonuc[a-z]*|week|haftasi|day off|prep|watching|'
  'reklam[a-z]*|movie|film[a-z]*|sinema[a-z]*|closed|kapali|izinli|tatilde|on leave|away|cancel[a-z]*|iptal|'
  "(?:sister|brother|mom|mum|dad|friend|wife|husband|son|daughter|roommate|cousin|boss)'s|"
  '(?:anne|baba|es|kardes|abla|abi|koca|kari|arkadas|ogl|kiz)[iu]?m[iu]n)$_e',
);
// "before the meeting", "toplantıda": başka bir işin zamanı, randevu değil.
final _duringMeeting = RegExp(
  '$_b(?:(?:before|after|during|in|at) (?:the |my |a |our )?(?:[a-z]+ )?meetings?|'
  'toplanti(?:da|dan|larda|dayken|nin)|toplanti (?:oncesi|sonrasi|sirasinda))$_e',
);
final _anyDeed = RegExp(
  // "eğitim", "optik", "otomatik" ad: iş değil.
  '$_b(?:(?!egitim|yonetim|[a-z]*(?:matik|optik|lastik|stetik|litik|netik|estik)$_e)[a-z]+[dt][iu][mk]|[a-z]{2,}(?<!e)ed(?<!booked)(?<!scheduled)|went|had|'
  'was|were|took|saw|gittim|vardi|oldu|bitti)$_e',
);

// "14,500 steps on Wednesday at the conference": yer, randevu değil.
final _atVisit = RegExp(
  '$_b(?:at|after|before|during|from|to) (?:the|my|a|an) (?:[a-z]+ )?${_kwVisit.pattern}',
);

bool _visitAhead(String raw, String f, DateTime today, bool? dayFirst) =>
    _kwVisit.hasMatch(f.replaceAll(_atVisit, ' ')) &&
    !_notVisit.hasMatch(f) &&
    !_anyDeed.hasMatch(f) &&
    !_hasMoney.hasMatch(f) &&
    captureClaimOf(raw) == CaptureClaim.made &&
    _scanDates(
      f,
      today: today,
      past: false,
      dayFirst: dayFirst,
    ).dates.any((d) => !d.isBefore(today));
final _kwAppointment = RegExp(
  '$_b(randevu[a-z]*|gorusmem|mulakatim|job interview|appointments?|appts?|toplanti[a-z]*|meetings?)$_e',
);

/// Öncelik sırası sabittir (çoklu eşleşmede ilk gelen seçilir, güven düşer).
List<CandidateKind> _documentKinds(
  String raw, {
  String? languageCode,
  DateTime? now,
  bool? dayFirst = true,
}) {
  final today = now ?? DateTime(2000);
  final f = captureFold(raw);
  // "fatura ödedim, 250 TL" bir giderdir; tutarsız olanı belge olarak kalır.
  final paid = capturePaid(raw) && RegExp(r'\d').hasMatch(f);
  return [
    if (_kwWarranty.hasMatch(f)) CandidateKind.warranty,
    if (_kwReceipt.hasMatch(f)) CandidateKind.receipt,
    if (!paid &&
        (_kwBill.hasMatch(f) ||
            capturePaymentDue(raw, languageCode: languageCode)))
      CandidateKind.bill,
    // "2 coffees before the meeting": kahvenin zamanı. Başka bir kayıt yoksa
    // ("I'm in a meeting tomorrow at 10") toplantının kendisidir.
    if ((_kwAppointment.hasMatch(
              _duringMeeting.hasMatch(f) &&
                      parseCaptureSegment(raw).type != CaptureType.unknown
                  ? f.replaceAll(_duringMeeting, ' ')
                  : f,
            ) &&
            !captureMeetingOver(raw)) ||
        _visitAhead(raw, f, today, dayFirst))
      CandidateKind.appointment,
  ];
}

// ── Tarih ────────────────────────────────────────────────────────────────────

/// Ay adı: TR tam adlar ek alabilir ("kasım'da", "martta"); EN adlar/kısaltmalar
/// yalnız tam sözcük ("12 market" tarih değildir).
final String _monthPat =
    "(?:(?:${captureAlternatives(captureTrMonths.keys)})(?:'?[a-z]{0,4})?|(?:${captureAlternatives(captureEnMonths.keys)})\\.?)(?![a-z])";

int? _monthOf(String word) {
  final w = word.replaceAll('.', '');
  final tr = captureTrMonths.keys.where(w.startsWith).toList()
    ..sort((a, b) => b.length.compareTo(a.length));
  if (tr.isNotEmpty) return captureTrMonths[tr.first];
  if (captureEnMonths.containsKey(w)) return captureEnMonths[w];
  return null;
}

const _curTail = r'(?!\s*(?:tl|lira|try|usd|eur|\$|€|₺))';
final _dMonY = RegExp(
  '(?<!\\d)(\\d{1,2})(?:st|nd|rd|th|\\.)?\\s*(?:of\\s+)?($_monthPat)(?:\\s*,?\\s*((?:19|20)\\d{2})(?!\\d)$_curTail)?',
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

final _weekdayPat = RegExp(
  "$_b(${captureAlternatives(captureWeekdays.keys)})(?:'?(?:da|de|ta|te|ya|ye))?$_e",
);
final _inDays = RegExp(
  '$_b(?:(\\d{1,2})\\s+(gun|hafta)\\s+(?:sonra[a-z]*|icinde)|'
  'in\\s+(\\d{1,2})\\s+(days?|weeks?))$_e',
);
// "önümüzdeki salı": bu haftanın mı, gelecek haftanın mı günü?
final _nextWeekday = RegExp(
  '$_b(?:onumuzdeki|gelecek|haftaya|next)\\s+'
  '(?:${captureAlternatives(captureWeekdays.keys)})',
);
// "ayın 28'ine", "on the 29th", "by the 20th": bu ay geçtiyse gelecek ay.
final _dayOfMonth = RegExp(
  // Gelecek ay bir sonraki aydır; geçen ayın ve her ayın günü sorulur.
  "$_b(?:(?:(bu|onumuzdeki|gelecek|gecen|gectigimiz|onceki|her) )?ayin\\s+(\\d{1,2})(?!\\d)'?[a-z]{1,5}|"
  // "the 3rd floor", "saat 3'ünde" ayın günü değildir.
  "the\\s+(\\d{1,2})(?:st|nd|rd|th)(?:\\s+of\\s+(next|last|this|the)\\s+month)?(?!\\s+(?!(?:at|for|in|of|and|from|with|to|by|before|after|is|it|i|we)$_e)[a-z])|"
  "(?<!saat )(\\d{1,2})'(?:i|u|si)?n[dt]?[ae](?:n|ki)?)$_e",
);
final _relPat = RegExp(
  '$_b(obur gun|day after tomorrow|bugun|today|yarin|tomorrow|tmrw|dun|yesterday)$_e',
);

/// Yılsız gün/ay: [past] true ise bugüne en yakın geçmiş (dekont), değilse en
/// yakın gelecek (fatura/randevu/garanti). 29 Şubat için geçerli yıl aranır.
DateTime? _inferYear(int m, int d, DateTime today, {required bool past}) {
  if (past) {
    for (var off = 0; off >= -8; off--) {
      final dt = captureDate(today.year + off, m, d);
      if (dt != null && !dt.isAfter(today)) return dt;
    }
  } else {
    for (var off = 0; off <= 8; off++) {
      final dt = captureDate(today.year + off, m, d);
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
  required bool? dayFirst,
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
    if (y != null) return captureDate(y, m, d);
    scan.inferred = true;
    return _inferYear(m, d, today, past: past);
  }

  // "5 gün sonra", "in 3 days"
  take(_inDays, (m) {
    final n = int.parse(m[1] ?? m[3]!);
    final week = (m[2] ?? m[4]!).startsWith(RegExp('hafta|week'));
    return DateTime(today.year, today.month, today.day + n * (week ? 7 : 1));
  });
  take(captureIsoDate, (m) {
    return captureDate(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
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
    final first = dayFirst ?? a > 12;
    final day = first ? a : b;
    final mon = first ? b : a;
    // Her iki sıra da geçerli ve farklıysa gün/ay belirsizdir; yer de
    // bilinmiyorsa (L2-059) gün uydurulmaz, sorulur.
    if (a != b && a <= 12 && b <= 12) {
      scan.ambiguous = true;
      if (dayFirst == null) return null;
    }
    return hasYear
        ? captureDate(int.parse(m[3]!), mon, day)
        : withYear(null, mon, day);
  }

  take(_dayOfMonth, (m) {
    final d = int.parse(m[2] ?? m[3] ?? m[5]!);
    scan.inferred = true;
    switch (m[1] ?? m[4]) {
      case 'onumuzdeki' || 'gelecek' || 'next':
        return captureDate(
          DateTime(today.year, today.month + 1).year,
          DateTime(today.year, today.month + 1).month,
          d,
        );
      case 'gecen' || 'gectigimiz' || 'onceki' || 'her' || 'last':
        return null;
    }
    // Bu ay geçtiyse bir sonraki; orada o gün yoksa (30 Şubat) sorulur.
    for (var off = 0; off < 2; off++) {
      final month = DateTime(today.year, today.month + (past ? -off : off));
      final dt = captureDate(month.year, month.month, d);
      if (dt != null && (past ? !dt.isAfter(today) : !dt.isBefore(today))) {
        return dt;
      }
    }
    return null;
  });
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
  if (_nextWeekday.hasMatch(scan.rest)) scan.ambiguous = true;
  take(_weekdayPat, (m) {
    // "pazar" hem Pazar günü hem pazar yeri: belirsiz say (satır kontrol edilir).
    if (m[1] == 'pazar') scan.ambiguous = true;
    final target = captureWeekdays[m[1]!]!;
    final delta = past
        ? (today.weekday - target) % 7
        : (target - today.weekday) % 7;
    // Bugünün adı: bugün mü, gelecek hafta mı? Kontrol edilir.
    if (delta == 0 && scan.dates.isEmpty) scan.ambiguous = true;
    final days = delta == 0 ? 7 : delta;
    return DateTime(today.year, today.month, today.day + (past ? -days : days));
  });
  return scan;
}

// "…, 1.750 TL", "…, 9 hours!", "…, 28 dk sürdü": kendi başına kayıt değil,
// önceki parçanın eksik miktarıdır.
const _amountPat = r'\d+(?:[.,]\d+)*';
const _moneyUnit =
    r'(?:tl|lira|try|usd|eur|gbp|dolar|dollars?|bucks|euros?|avro|pounds?|quid|'
    r'sterlin|reais|[$€₺£])';
final _bareMoney = RegExp(
  '^(?:(?:toplam|total|it was|(?:it )?(?:came to|cost)(?: me)?|(?:i )?paid|'
  '(?:i )?spent|(?:the )?total was|hesap|odedim|harcadim)\\s+)?'
  '(?:$_moneyUnit\\s*$_amountPat|$_amountPat\\s*$_moneyUnit)'
  '(?:\\s+(?:tuttu|total|odedim|verdim|gitti|harcadim|aldim|kazandim))?[\\s.!]*\$',
);
const _timeUnit = r'(?:saat|sa|dakika|dakka|dk|hours?|hrs?|h|minutes?|mins?)';
final _bareTime = RegExp(
  '^(?:(?:toplam|total|it (?:was|took|lasted)|(?:we |i )(?:played|did))\\s+)?'
  '(?:$_amountPat\\s*$_timeUnit\\s*)+(?:surdu|total|in total|straight)?[\\s.!]*\$',
);
final _timedWords = RegExp(
  r'(?<![a-z])(?:uyu|yat|kos|yuru|yuz|slept|ran|walked|swam|run|walk|swim|'
  'yoga|pilates|gym|spor|antrenman|workout|bisiklet|biked|cycled|jogged|hiked|'
  'oyna(?:dim|dik)|played|squash|pickleball|stretch|danced|skated|climbed|kardiyo|'
  'cardio|treadmill|napped|dozed|overslept|asleep|kestir|eliptik|zumba|boks|boxing|'
  'tabata|hiit|rowed|lifted|trained|kurek|tenis|tennis)',
);
final _agoWords = RegExp(
  r'\d+ (?:(?:days?|weeks?) ago|(?:gun|hafta) (?:once|evvel))(?![a-z])',
);
final _hasMoney = RegExp('$_moneyUnit\\s*\\d|\\d\\s*$_moneyUnit(?![a-z])');
final _hasTime = RegExp('\\d\\s*$_timeUnit(?![a-z])');

final _bareCups = RegExp(
  '^(?:so |yani |toplam |total )?\\d{1,2}\\s*(?:cups?|mugs?|fincan|bardak|kupa|tane)'
  '(?:\\s+(?:for me|today|total|bugun|ictim|toplam))?[\\s.!]*\$|'
  '^(?:so|yani|toplam|total) \\d{1,2}\\s*(?:coffees?|teas?|kahve|cay)[\\s.!]*\$',
);
final _cupWords = RegExp(
  r'(?<![a-z])(?:coffees?|teas?|kahve[a-z]*|cay[a-z]{0,3}|lattes?|espressos?)(?![a-z])',
);

/// "tea, 3 mugs so far", "finished my second coffee, so 2 cups today": how
/// many is said apart from the drink. Then the count is asked, not taken as one.
bool captureCupsApart(String drink, List<String> others) {
  String plain(String s) => captureFold(readSpelledNumbers(s).text);
  if (RegExp(r'\d').hasMatch(plain(drink))) return false;
  return others
      .map(plain)
      .any((o) => _countedCups.hasMatch(o) && !_otherDrink.hasMatch(o));
}

final _countedCups = RegExp(
  r'\d\s*(?:(?:big|small|large|more|buyuk|kucuk|tane|full)\s+)?'
  r'(?:cups?|mugs?|glass(?:es)?|pots?|refills?|shots?|fincan|bardak|kupa|demlik)(?![a-z])|'
  r'\d\s*(?:of them|tanesini|tane\s+ictim|tane\s+oldu)(?![a-z])',
);
final _otherDrink = RegExp(
  r'(?<![a-z])(?:water|milk|juice|wine|beer|soup|rice|flour|sugar|su(?:yu)?|'
  r'sut|ayran|sarap|bira|corba|pirinc|un|seker)(?![a-z])',
);

List<String> _mergeBareQuantities(List<String> segments) {
  String plain(String s) => captureFold(readSpelledNumbers(s).text).trim();
  final out = <String>[];
  for (final s in segments) {
    if (out.isNotEmpty) {
      final now = plain(s);
      final before = plain(out.last);
      final document = _documentKinds(out.last).isNotEmpty;
      // Başka bir sayısı olan parça ("2 kahve") kendi kaydıdır.
      final money =
          _bareMoney.hasMatch(now) &&
          !_hasMoney.hasMatch(before) &&
          (document ||
              !RegExp(r'\d').hasMatch(before.replaceAll(_agoWords, ' '))) &&
          RegExp('[a-z]').hasMatch(before);
      final time =
          _bareTime.hasMatch(now) &&
          !_hasTime.hasMatch(before) &&
          _timedWords.hasMatch(before);
      // "Had tea with Nora, two cups for me".
      final cups =
          _bareCups.hasMatch(now) &&
          !RegExp(r'\d').hasMatch(before) &&
          _cupWords.hasMatch(before);
      if (money || time || cups) {
        out[out.length - 1] = '${out.last}, $s';
        continue;
      }
    }
    out.add(s);
  }
  return out;
}

final _lastDayWords = RegExp(
  '$_b(?:due(?:\\s+(?:on|by))?|by|on|the|son (?:odeme|gun)(?:\\s+tarihi)?|vadesi|kadar)$_e',
);

/// Yalnızca tarih/saat içeren parça ("12 Kasım", "14:30"): komşu belge
/// parçasına katılır; böylece "12 Kasım, 14:30 randevu" tek aday olur.
List<String> _mergeDateOnlySegments(List<String> segments) {
  final today = DateTime(2000);
  bool dateOnly(String s) {
    final f = captureFold(s);
    final scan = _scanDates(f, today: today, past: false, dayFirst: true);
    if (scan.dates.isEmpty &&
        !scan.invalid &&
        !captureTimePattern.hasMatch(f)) {
      return false;
    }
    final rest = scan.rest
        .replaceAll(captureTimePattern, ' ')
        // "gas bill, 38 bucks, due Wednesday", "…, son ödeme 21 Aralık".
        .replaceAll(_lastDayWords, ' ')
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

final _billCame = RegExp(
  '$_b(?:arrived|received|issued|expected|billed|was|had|got|aldim|aldik)$_e',
);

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
  required bool? dayFirst,
  String? languageCode,
}) {
  final kind = kinds.first;
  final spelled = readSpelledNumbers(captureDashAsSpace(raw));
  final folded = captureFold(spelled.text);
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
  if (spelled.unclear ||
      captureSomeoneElses(raw) ||
      switch (captureClaimOf(raw)) {
        CaptureClaim.made => false,
        CaptureClaim.notMine => true,
        _ => !capturePaymentDue(raw, languageCode: languageCode),
      }) {
    lower(0.5); // olumsuz, koşullu ya da başkasının: sorulur
  }
  final distinct = {for (final d in scan.dates) d.millisecondsSinceEpoch};
  DateTime? date;
  if (distinct.length == 1 && !scan.invalid) {
    date = scan.dates.first;
    if (scan.inferred) {
      // Çıkarılan yıl bugünkü yıldan farklıysa (ör. "3 Kasım", Kasım geçmiş →
      // gelecek yıl) şaşırtıcıdır: varsayılan seçili gelmez, kullanıcı görür.
      // Yakındaki gün ("5 Ocak", Aralık ortasında) şaşırtıcı değildir.
      final near = date.difference(today).inDays.abs() <= 60;
      lower(date.year == today.year || near ? 0.8 : 0.6);
    }
    if (scan.ambiguous) lower(0.6);
  } else {
    lower(0.5); // tarih yok, çelişkili ya da geçersiz → sorulur
  }

  // Tutar: yalnız fatura/dekont; tarih ve saat ayıklandıktan sonra.
  // "settled the …", "faturayı hallettim": yapılmış iş, bekleyen fatura değil.
  if (kind == CandidateKind.bill &&
      captureBillSettled(folded.replaceAll(_billCame, ' '))) {
    lower(0.5);
  }
  double? amount;
  String? unit;
  if (kind == CandidateKind.bill || kind == CandidateKind.receipt) {
    final rest = captureThousandSuffix(
      scan.rest.replaceAll(captureTimePattern, ' ').replaceAll(_notMoney, ' '),
    );
    final toks = _moneyTok.allMatches(rest).map((m) => m.group(0)!).toList();
    if (toks.length == 1 &&
        captureAmountSeparatorAmbiguous(raw, amountToken: rest)) {
      // YENİ-70a: "₹1,50,000", "¥1,500": tutar uydurulmaz, sorulur.
      lower(0.5);
    } else if (toks.length == 1) {
      final money = _parseMoney(toks.single);
      if (money.value != null &&
          money.value!.isFinite &&
          money.value! > 0 &&
          captureValueWhole(raw, money.value!, money: true)) {
        amount = money.value;
        unit = _unitOf(folded, raw);
        // "2.700 TL" Türkçede, "$2,700" İngilizcede tek türlü okunur.
        final own = switch (languageCode) {
          'tr' => toks.single.contains('.'),
          'en' => toks.single.contains(','),
          _ => false,
        };
        if (money.ambiguous && !own) lower(0.6);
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
