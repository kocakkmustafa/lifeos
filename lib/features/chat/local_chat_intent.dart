// LIFE-UI-08a — AI kapalıyken sohbet metnini CİHAZDA, kural tabanlı ayrıştırır.
//
// Saf Dart; ağ yok, AI yok. Yalnız aday çıkarır: yazma yetkisi onay kartından
// sonra CaptureCommitService'tedir. Miktarı belirsiz/eksik metne VARSAYILAN
// miktar uydurulmaz; [LocalChatParse.needAmount] ile kullanıcıya sorulur.
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_days.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show
        CaptureDay,
        CaptureType,
        captureDayOf,
        parseCaptureSegment,
        splitCaptureSegments;
import 'package:lifeos/domain/text/circumflex_mark.dart';

/// Bu dilimde (08a) sohbetten yerel yazılan türler.
const kLocalChatKinds = <CandidateKind>{
  CandidateKind.water,
  CandidateKind.sleep,
  CandidateKind.expense,
  CandidateKind.income,
  CandidateKind.mood,
};

class LocalChatParse {
  const LocalChatParse({
    this.ready = const [],
    this.needDay = const [],
    this.needAmount = const [],
    this.leftover = const [],
    this.elsewhere = false,
  });

  /// Onay kartına girecek, eksiksiz adaylar.
  final List<CaptureCandidate> ready;

  /// Miktarı tam, günü açık adaylar: gün seçilmeden onaylanamaz (L2-036-R1).
  final List<CaptureCandidate> needDay;

  /// Türü anlaşılan ama miktarı yazılmayan/belirsiz olanlar (sorulur).
  final List<CandidateKind> needAmount;

  /// Tanınmayan parçaların ham metni (bekleyen nota gider).
  final List<String> leftover;

  /// Mesajda (ya da bağlamında) bugünden başka bir gün söylendi.
  final bool elsewhere;

  /// Günü ya da miktarı sorulan türler.
  Set<CandidateKind> get askedKinds => {
    for (final c in needDay) c.kind,
    ...needAmount,
  };

  bool get recognized =>
      ready.isNotEmpty || needDay.isNotEmpty || needAmount.isNotEmpty;
}

final _water = RegExp(
  r'(^|[^\p{L}])(su|water|bardak|glass(es)?)($|[^\p{L}])',
  unicode: true,
  caseSensitive: false,
);
final _sleep = RegExp(
  r'uyku|uyudum|uyuyamadım|\bsleep|\bslept',
  unicode: true,
  caseSensitive: false,
);
final _expense = RegExp(
  r'harcad|harcama|\bspent\b|\bspend\b|\bpaid\b|ödedim',
  unicode: true,
  caseSensitive: false,
);
final _income = RegExp(
  r'maaş|\bsalary\b|\bearned\b|\bincome\b',
  unicode: true,
  caseSensitive: false,
);
final _mood = RegExp(
  r'ruh h[aâ]l|moralim|\bmood\b',
  unicode: true,
  caseSensitive: false,
);

const _kLongFreeText = 60;

CandidateKind? _ambiguousKind(String raw) {
  if (_sleep.hasMatch(raw)) return CandidateKind.sleep;
  if (_mood.hasMatch(joinedCircumflex(raw).text)) return CandidateKind.mood;
  if (_income.hasMatch(raw)) return CandidateKind.income;
  if (_expense.hasMatch(raw)) return CandidateKind.expense;
  if (_water.hasMatch(raw)) return CandidateKind.water;
  return null;
}

CaptureCandidate _dated(CaptureCandidate c, DateTime? date) => CaptureCandidate(
  kind: c.kind,
  raw: c.raw,
  amount: c.amount,
  unit: c.unit,
  date: date,
  provenance: SourceProvenance(
    source: c.provenance.source,
    sourceRef: c.provenance.sourceRef,
    createdAt: c.provenance.createdAt,
    confidence: 1,
  ),
);

/// [days]: her günü söyleyen parça sayısı.
typedef SaidDays = ({Map<DateTime, int> days, bool open});

/// Metnin söylediği günler (parça parça); AI'ın verdiği gün bunlarla
/// karşılaştırılır. [open]: günlerden biri çözülemedi. Gün yoksa [days] boştur.
SaidDays saidDays(
  String text, {
  required DateTime now,
  bool? dayFirst = true,
  String? languageCode,
  String? countryCode,
  List<String> monthNames = const [],
}) {
  final days = <DateTime, int>{};
  var open = false;
  for (final part in splitCaptureSegments(text, englishAnd: true)) {
    // "dün gece uyudum" hem dün hem uyanılan gün (bugün) olarak okunabilir;
    // uyku olmayan "dün gece 50 lira kahve" yalnız dündür.
    final here = <DateTime>{};
    final sleepPart =
        parseCaptureSegment(part, languageCode: languageCode).type ==
        CaptureType.sleep;
    for (final sleep in [false, if (sleepPart) true]) {
      final d = captureDayOf(
        part,
        now: now,
        dayFirst: dayFirst,
        languageCode: languageCode,
        countryCode: countryCode,
        monthNames: monthNames,
        sleep: sleep,
      );
      if (d.open) open = true;
      if (d.mentioned && !d.open) {
        here.add(d.date ?? DateTime(now.year, now.month, now.day));
      }
    }
    for (final d in here) {
      days[d] = (days[d] ?? 0) + 1;
    }
  }
  return (days: days, open: open);
}

/// [context]: [text]'in geldiği mesajın tamamı (başka bir yolun ayırdığı
/// parça). Orada bugünden başka bir gün geçiyorsa günsüz kayıt bugün sayılmaz,
/// günü sorulur. [openKinds]: günü önceki bir mesajdan beri açık olan türler;
/// yalnız onların günsüz kaydı sorulur, kalan nota eski gün yazılmaz.
LocalChatParse parseLocalChat(
  String text, {
  required DateTime now,
  bool? dayFirst = true,
  String? languageCode,
  String? countryCode,
  List<String> monthNames = const [],
  String? context,
  Set<CandidateKind> openKinds = const {},
}) {
  CaptureDay dayOf(String raw, {bool sleep = false}) => captureDayOf(
    raw,
    now: now,
    dayFirst: dayFirst,
    languageCode: languageCode,
    countryCode: countryCode,
    monthNames: monthNames,
    sleep: sleep,
  );
  final all = parseCaptureCandidates(
    text,
    now: now,
    dayFirst: dayFirst,
    languageCode: languageCode,
  );
  // Mesajın bugünden başka günü. Belgenin (fatura, randevu) vadesi kaydın günü
  // değildir ama "dün fatura ödedim"deki geçmiş gün sayılır.
  CaptureDay? other;
  if (context != null) {
    final d = dayOf(context);
    if (d.elsewhere) other = d;
  }
  for (final c in all) {
    final d = dayOf(c.raw, sleep: c.kind == CandidateKind.sleep);
    final counts = c.kind.isDocument
        ? d.past && !(c.kind.looksAhead && d.open)
        : d.elsewhere;
    if (counts) other ??= d;
  }
  final needDay = <CaptureCandidate>[];
  // "3 Kasım'da, 450 TL harcadım": yalnız gün söyleyen parça sonrakilere uyar.
  String? carried;
  final ready = <CaptureCandidate>[];
  final ask = <CandidateKind>[];
  final left = <String>[];
  // Bekleyen nota giden parça mesajın gününü yanında taşır.
  void leave(String raw) => left.add(
    other == null || dayOf(raw).mentioned
        ? raw
        : '${carried ?? other.phrase} $raw',
  );
  for (final c in all) {
    if (c.kind == CandidateKind.unknown && dayOf(c.raw).dateOnly) {
      carried = c.raw;
      continue;
    }
    if (kLocalChatKinds.contains(c.kind)) {
      if (c.missingFields.isEmpty &&
          captureAmountSure(c, languageCode: languageCode)) {
        final sleep = c.kind == CandidateKind.sleep;
        var day = dayOf(c.raw, sleep: sleep);
        if (!day.mentioned && carried != null) {
          day = dayOf(carried, sleep: sleep);
        }
        if (day.open ||
            (!day.mentioned && (other != null || openKinds.contains(c.kind)))) {
          needDay.add(_dated(c, null));
        } else {
          ready.add(day.date == null ? c : _dated(c, day.date));
        }
      } else {
        // Eksik miktar ya da düşük güven (ör. "ruh halim iyi değil", birimsiz
        // "kahve 45"): sözcükten sayı TÜRETİLMEZ, kullanıcıya sorulur. Düşük
        // güvenli parça serbest metin olabilir: ham metin bekleyen nota da gider.
        if (c.missingFields.isEmpty) leave(c.raw);
        if (!ask.contains(c.kind)) ask.add(c.kind);
      }
      continue;
    }
    final k = c.kind == CandidateKind.unknown ? _ambiguousKind(c.raw) : null;
    if (k != null) {
      // Uzun serbest metin (günlük cümlesi) kaybolmasın: soru + ham metin
      // bekleyen notta. Kısa komutlar ("ruh halimi kaydet") not üretmez.
      if (text.trim().length > _kLongFreeText) leave(c.raw);
      if (!ask.contains(k)) ask.add(k);
    } else {
      leave(c.raw);
    }
  }
  return LocalChatParse(
    ready: ready,
    needDay: needDay,
    needAmount: ask,
    leftover: left,
    elsewhere: other != null,
  );
}
