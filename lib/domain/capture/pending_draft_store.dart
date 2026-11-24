import 'package:lifeos/domain/capture/capture_candidate.dart';

/// LIFE-UX-05d — kalıcı bekleyen taslağın saf (Drift'siz) değeri. KAYIT
/// DEĞİLDİR: onaylanana kadar hiçbir özet, sorgu ya da bakiye bunu okumaz.
class PendingDraftRecord {
  const PendingDraftRecord({
    required this.id,
    required this.sourceText,
    required this.candidate,
    required this.defaultDay,
    this.checked = false,
    this.twinWaiting = false,
  });

  /// Kalıcı satır kimliği (uuid); oturum içi sayaçtan bağımsızdır.
  final String id;

  /// Taslağın doğduğu, kullanıcının yazdığı tam cümle.
  final String sourceText;

  /// Onaysız aday (status pending).
  final CaptureCandidate candidate;

  /// Taslak doğduğunda seçili gün (yalnız gün kısmı anlamlı).
  final DateTime defaultDay;
  final bool checked;
  final bool twinWaiting;
}

/// Onaysız taslakların kalıcı deposu (ADR-D02). `domain/` kuralı gereği soyut;
/// Drift gerçeklemesi `data/` katmanındadır. Onaylı kayıt deposundan
/// ([CaptureCandidateStore]) bilerek AYRIDIR: bekleyen kayıt gerçekleşen
/// sayılmaz ve çift-yazma/ikiz denetimine girmez.
abstract interface class PendingDraftStore {
  /// [ownerRef] boş olamaz. Ekleme sırasıyla döner; tanınmayan tür/kaynak
  /// (gelecekteki sürümden) atlanır ama silinmez.
  Future<List<PendingDraftRecord>> load({required String ownerRef});

  /// Taslağı ekler ya da (aynı kimlik) günceller.
  Future<void> save(PendingDraftRecord draft, {required String ownerRef});

  /// Onay ya da ret sonrası taslağı siler (yoksa sessizce geçer).
  Future<void> remove(String id, {required String ownerRef});
}
