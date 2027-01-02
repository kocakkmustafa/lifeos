// LIFE-UX-04 adım B — onay → yazım. Mevcut sözleşme aynen: `CaptureCommitService`
// önce aday deposuna, sonra (ölçüm/finans) mevcut yüzeye yazar; yüzey reddederse
// aday satırı geri alınır.
//
// GÜN DAVRANIŞI (koddan): `commit(day: …)` gününü `QuickCaptureApplyService.apply`
// → sink'lere tarih olarak iletir (`capture_commit_service.dart:97-101`,
// `quick_capture_apply_service.dart:100-140`); sink'ler tarihi kullanır
// (`quick_capture_providers.dart:35-75`). Yani ölçüm/finans SEÇİLEN güne
// yazılabilir. Eski giriş çubuğunun bugüne yazması `todayDateProvider`'ı okumasından
// gelirdi; serviste kısıt değildir. Burada gün açıkça
// kartın gösterdiği gündür; `todayDateProvider`'a dokunulmaz.
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/features/nehir/nehir_abonelik.dart';
import 'package:lifeos/features/nehir/nehir_model.dart';
import 'package:lifeos/features/nehir/nehir_taslak.dart';
import 'package:lifeos/features/today/domain/capture_commit_service.dart';

enum NehirYazimSonucu {
  /// Aday deposuna (ve gerekiyorsa yüzeye) yazıldı.
  yazildi,

  /// Aynı kaynak zaten yazılmıştı; yazılmadı.
  tekrar,

  /// Olası ikiz: yazılmadı, kullanıcı "yine de ekle" diyebilir.
  ikiz,

  /// Onaylanamadı ya da yüzey değeri reddetti; hiçbir şey kalmadı.
  reddedildi,

  /// Bu adla bir abonelik zaten kayıtlı; yazılmadı.
  zatenVar,

  /// Profil para birimiyle uyuşmuyor; yazılmadı.
  paraBirimi,

  /// Hata; aday satırı geri alındı.
  hata,
}

/// Gerçekleşen kayıt (ölçüm/finans/fiş) gelecek güne yazılamaz; tarihli
/// belgeler (randevu/fatura/garanti) plandır ve yazılabilir.
bool nehirGelecekKayit(CandidateKind tur, DateTime gun, DateTime simdi) =>
    !tur.requiresDate &&
    tur != CandidateKind.subscription &&
    gun.isAfter(nehirGunu(simdi));

Future<NehirYazimSonucu> nehirYaz({
  required CaptureCommitService commit,
  required String ownerRef,
  required Future<String> Function() paraBirimi,
  required NehirTaslak taslak,
  bool ikizeIzin = false,
  bool ruhHaliDegissin = false,
  DateTime? simdi,
}) async {
  final c = taslak.onayAdayi(simdi ?? DateTime.now());
  final gun = taslak.yazimGunu;
  if (c == null || gun == null) return NehirYazimSonucu.reddedildi;
  // Gelecek güne KAYIT yok (yalnız plan: randevu/fatura/garanti). Kart da
  // düğmeyi pasif tutar; burası ikinci kilittir.
  if (nehirGelecekKayit(taslak.aday.kind, gun, simdi ?? DateTime.now())) {
    return NehirYazimSonucu.reddedildi;
  }
  if (c.kind == CandidateKind.subscription) {
    try {
      final r = await nehirAbonelikYaz(
        // The words' name and rhythm; [c] holds only the corrections.
        taslak.aday,
        ownerRef: ownerRef,
        anahtar:
            taslak.kaliciId ??
            'session-${taslak.aday.provenance.createdAt.microsecondsSinceEpoch}'
                '-${taslak.id}',
        paraBirimi: await paraBirimi(),
        simdi: simdi ?? DateTime.now(),
      );
      return switch (r) {
        NehirAbonelikSonucu.yazildi => NehirYazimSonucu.yazildi,
        NehirAbonelikSonucu.tekrar => NehirYazimSonucu.tekrar,
        NehirAbonelikSonucu.zatenVar => NehirYazimSonucu.zatenVar,
        NehirAbonelikSonucu.paraBirimi => NehirYazimSonucu.paraBirimi,
        NehirAbonelikSonucu.hata => NehirYazimSonucu.hata,
      };
    } on Object {
      return NehirYazimSonucu.hata;
    }
  }
  try {
    final kod = captureCandidateNeedsCurrencyContext(c)
        ? await paraBirimi()
        : null;
    if (!captureCandidateCurrencyMatches(c, kod)) {
      return NehirYazimSonucu.paraBirimi;
    }
    final r = await commit.commit(
      [c],
      day: gun,
      ownerRef: ownerRef,
      currencyCode: kod,
      allowTwinAt: ikizeIzin ? const {0} : const {},
      replaceMood: ruhHaliDegissin,
      // Each draft is committed alone: its own id keeps two equal lines of
      // one message two captures, and the same draft again one.
      draftIds: [taslak.kaliciId ?? 'nehir-session-${taslak.id}'],
    );
    if (r.heldTwins.isNotEmpty) return NehirYazimSonucu.ikiz;
    if (r.written > 0) return NehirYazimSonucu.yazildi;
    if (r.duplicates > 0) return NehirYazimSonucu.tekrar;
    return NehirYazimSonucu.reddedildi;
  } on MoodReplaceNeeded {
    rethrow; // kart sorar; hiçbir şey yazılmadı
  } on CaptureCurrencyChanged {
    return NehirYazimSonucu.paraBirimi;
  } on Object {
    return NehirYazimSonucu.hata;
  }
}
