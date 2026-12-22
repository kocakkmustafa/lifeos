// LIFE-UI-08a — AI kapalıyken sohbet metnini CİHAZDA, kural tabanlı ayrıştırır.
//
// Saf Dart; ağ yok, AI yok. Yalnız aday çıkarır: yazma yetkisi onay kartından
// sonra CaptureCommitService'tedir. Miktarı belirsiz/eksik metne VARSAYILAN
// miktar uydurulmaz; [LocalChatParse.needAmount] ile kullanıcıya sorulur.
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show CaptureDay, captureDayOf, parseQuickCapture;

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
  });

  /// Onay kartına girecek, eksiksiz adaylar.
  final List<CaptureCandidate> ready;

  /// Miktarı tam, günü açık adaylar: gün seçilmeden onaylanamaz (L2-036-R1).
  final List<CaptureCandidate> needDay;

  /// Türü anlaşılan ama miktarı yazılmayan/belirsiz olanlar (sorulur).
  final List<CandidateKind> needAmount;

  /// Tanınmayan parçaların ham metni (bekleyen nota gider).
  final List<String> leftover;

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
  if (_mood.hasMatch(raw)) return CandidateKind.mood;
  if (_income.hasMatch(raw)) return CandidateKind.income;
  if (_expense.hasMatch(raw)) return CandidateKind.expense;
  if (_water.hasMatch(raw)) return CandidateKind.water;
  return null;
}

/// Miktar yorumu güvenli mi. [parseCaptureCandidates] günü bilinmeyen satırın
/// güvenini de düşürür; sohbet günü kendisi okuduğu için onu saymaz.
bool _sure(CaptureCandidate c) {
  if (c.provenance.confidence >= CaptureCandidate.reviewThreshold) return true;
  final parts = parseQuickCapture(c.raw);
  return parts.length == 1 && parts.single.confident;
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

/// [context]: [text]'in geldiği daha geniş metin (başka bir yolun ayırdığı
/// parça ya da miktarı sorulan önceki mesaj). Orada bugünden başka bir gün
/// geçiyorsa günsüz kayıt bugün sayılmaz, günü sorulur.
LocalChatParse parseLocalChat(
  String text, {
  required DateTime now,
  bool dayFirst = true,
  String? languageCode,
  String? context,
}) {
  CaptureDay dayOf(String raw, {bool sleep = false}) => captureDayOf(
    raw,
    now: now,
    dayFirst: dayFirst,
    languageCode: languageCode,
    sleep: sleep,
  );
  final all = parseCaptureCandidates(text, now: now, dayFirst: dayFirst);
  // Belge (fatura, randevu) tarihi kaydın günü değildir.
  final elsewhere =
      (context != null && dayOf(context).elsewhere) ||
      all.any(
        (c) =>
            !c.kind.isDocument &&
            dayOf(c.raw, sleep: c.kind == CandidateKind.sleep).elsewhere,
      );
  final needDay = <CaptureCandidate>[];
  // "3 Kasım'da, 450 TL harcadım": yalnız gün söyleyen parça sonrakilere uyar.
  String? carried;
  final ready = <CaptureCandidate>[];
  final ask = <CandidateKind>[];
  final left = <String>[];
  for (final c in all) {
    if (c.kind == CandidateKind.unknown && dayOf(c.raw).dateOnly) {
      carried = c.raw;
      continue;
    }
    if (kLocalChatKinds.contains(c.kind)) {
      if (c.missingFields.isEmpty && _sure(c)) {
        final sleep = c.kind == CandidateKind.sleep;
        var day = dayOf(c.raw, sleep: sleep);
        if (!day.mentioned && carried != null) {
          day = dayOf(carried, sleep: sleep);
        }
        if (day.open || (!day.mentioned && elsewhere)) {
          needDay.add(_dated(c, null));
        } else {
          ready.add(day.date == null ? c : _dated(c, day.date));
        }
      } else {
        // Eksik miktar ya da düşük güven (ör. "ruh halim iyi değil", birimsiz
        // "kahve 45"): sözcükten sayı TÜRETİLMEZ, kullanıcıya sorulur. Düşük
        // güvenli parça serbest metin olabilir: ham metin bekleyen nota da gider.
        if (c.missingFields.isEmpty) left.add(c.raw);
        if (!ask.contains(c.kind)) ask.add(c.kind);
      }
      continue;
    }
    final k = c.kind == CandidateKind.unknown ? _ambiguousKind(c.raw) : null;
    if (k != null) {
      // Uzun serbest metin (günlük cümlesi) kaybolmasın: soru + ham metin
      // bekleyen notta. Kısa komutlar ("ruh halimi kaydet") not üretmez.
      if (text.trim().length > _kLongFreeText) left.add(c.raw);
      if (!ask.contains(k)) ask.add(k);
    } else {
      left.add(c.raw);
    }
  }
  return LocalChatParse(
    ready: ready,
    needDay: needDay,
    needAmount: ask,
    leftover: left,
  );
}
