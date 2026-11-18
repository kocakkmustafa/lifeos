// LIFE-UI-08a — AI kapalıyken sohbet metnini CİHAZDA, kural tabanlı ayrıştırır.
//
// Saf Dart; ağ yok, AI yok. Yalnız aday çıkarır: yazma yetkisi onay kartından
// sonra CaptureCommitService'tedir. Miktarı belirsiz/eksik metne VARSAYILAN
// miktar uydurulmaz; [LocalChatParse.needAmount] ile kullanıcıya sorulur.
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';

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
    this.needAmount = const [],
    this.leftover = const [],
  });

  /// Onay kartına girecek, eksiksiz adaylar.
  final List<CaptureCandidate> ready;

  /// Türü anlaşılan ama miktarı yazılmayan/belirsiz olanlar (sorulur).
  final List<CandidateKind> needAmount;

  /// Tanınmayan parçaların ham metni (bekleyen nota gider).
  final List<String> leftover;

  bool get recognized => ready.isNotEmpty || needAmount.isNotEmpty;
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

LocalChatParse parseLocalChat(
  String text, {
  required DateTime now,
  bool dayFirst = true,
}) {
  final ready = <CaptureCandidate>[];
  final ask = <CandidateKind>[];
  final left = <String>[];
  for (final c in parseCaptureCandidates(text, now: now, dayFirst: dayFirst)) {
    if (kLocalChatKinds.contains(c.kind)) {
      if (c.missingFields.isEmpty &&
          c.provenance.confidence >= CaptureCandidate.reviewThreshold) {
        ready.add(c);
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
  return LocalChatParse(ready: ready, needAmount: ask, leftover: left);
}
