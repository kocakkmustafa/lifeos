import 'package:lifeos/domain/capture/capture_candidate.dart';

/// [CaptureCandidateStore.write] sonucu.
enum CandidateWriteOutcome {
  /// Onaylı aday kalıcı depoya yazıldı.
  written,

  /// Aynı kaynak (`source` + `sourceRef`) zaten yazılmış: ikinci yazım
  /// reddedildi, hiçbir şey değişmedi (bakiye iki kez etkilenmez).
  duplicateSource,

  /// Olası ikiz (içerik parmak izi aynı): yazılmadı; karar kullanıcıda. Kullanıcı
  /// "yine de ekle" derse `allowTwin: true` ile yeniden çağrılır.
  possibleTwin,

  /// `canPersist` değil (onaysız, reddedilmiş ya da eksik alan): yazılmadı.
  notPersistable,
}

class CandidateWriteResult {
  const CandidateWriteResult(this.outcome, {this.id});
  final CandidateWriteOutcome outcome;

  /// Yalnız [CandidateWriteOutcome.written]: satır kimliği (geri alma için).
  final String? id;

  bool get written => outcome == CandidateWriteOutcome.written;
}

/// Onaylı adayların kalıcı deposu (ADR-0001 4b). `domain/` kuralı gereği
/// soyuttur; Drift gerçeklemesi `data/` katmanındadır.
///
/// Sözleşme: [write] çift-yazma denetimini ([checkDuplicate]) ve yazımı TEK
/// atomik işlemde yapar; kapı yazım anındadır, onay anında değil.
abstract interface class CaptureCandidateStore {
  /// [ownerRef] boş olamaz (`guest` ya da `acct:<scope>`). Yalnız aynı sahibin
  /// kayıtlarıyla karşılaştırılır. [checkTwin] false ise yalnız açık kaynak
  /// eşleşmesi engeller. [allowTwin] true ise olası ikiz kullanıcının bilinçli
  /// kararıyla yazılır.
  Future<CandidateWriteResult> write(
    CaptureCandidate candidate, {
    required String ownerRef,
    bool checkTwin = true,
    bool allowTwin = false,
  });

  /// Yazılmış bir satırı geri alır (aşağı akış yazımı başarısız olduğunda).
  Future<void> remove(String id, {required String ownerRef});

  /// Sahibin onaylı adayları (en yeni önce) — Bugün/Hafıza sorguları için.
  Future<List<CaptureCandidate>> confirmedFor(String ownerRef);
}

/// [CaptureCandidateAmender.amend] sonucu.
enum CandidateAmendOutcome {
  /// Satır yerinde güncellendi; eski değer düzeltme izinde.
  amended,

  /// Eşleşen onaylı satır yok (silinmiş ya da başka sahibin).
  notFound,

  /// Bu tür/değişiklik sonradan düzeltilemez (ölçüm/finans türleri mevcut
  /// yüzeylere de yazılmıştır; belge türleri yalnız bu depodadır).
  notAmendable,

  /// Gerçekleşen kayıt (fiş) gelecek tarihe taşınamaz (PO kuralı).
  futureNotAllowed,

  /// Tutar sonlu/pozitif değil ya da düzeltme izi önceki izi kapsamıyor.
  invalidValue,
}

/// Onaylı belge adaylarının (fatura, randevu, garanti, dekont) tutar/tarih
/// düzeltmesi. Şema değişmez: aynı satır, aynı sütunlar (LIFE-UX-05c).
abstract interface class CaptureCandidateAmender {
  /// [before] depoda okunan hâl, [after] `before.amended(...)` sonucu.
  Future<CandidateAmendOutcome> amend(
    CaptureCandidate before,
    CaptureCandidate after, {
    required String ownerRef,
  });
}

/// Düzeltmeyi desteklemeyen depolar için (yazım yok, dürüst sonuç).
class UnsupportedCandidateAmender implements CaptureCandidateAmender {
  const UnsupportedCandidateAmender();

  @override
  Future<CandidateAmendOutcome> amend(
    CaptureCandidate before,
    CaptureCandidate after, {
    required String ownerRef,
  }) async => CandidateAmendOutcome.notAmendable;
}
