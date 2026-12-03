import 'package:flutter_riverpod/flutter_riverpod.dart';

/// LIFE-197 / LIFE-200 — arayüzün servisten istediği SÖZLEŞME.
///
/// Bu dosya arayüzün (LifeOS Arayüz) yazdığı sözleşme isteğidir: servis tarafı
/// (LifeOS Arka Uç, LIFE-186 servis bağlama: `lib/core/sync`, `lib/core/crypto`)
/// bu arayüzü uygular ve bileşik kökte `syncRecoveryUiServiceProvider`ı geçersiz
/// kılar. Arayüz `lib/core/sync` ya da `lib/core/crypto` dosyalarını doğrudan
/// çağırmaz; böylece kod doğrulanmadan eşitlemenin açılamaması (karar A) tek
/// yerde, servis kapısında kalır.
///
/// Hiçbir sonuç türü sır taşımaz. Kurtarma kodu yalnız [beginRecoveryCodeSetup]
/// dönüşünde, kullanıcıya gösterilmek üzere bir kez verilir.

/// İlk kurulumdaki (LIFE-200) ve ayarlardaki eşitleme seçimi.
enum SyncChoice {
  /// Şifreli eşitleme açık (kurtarma kodu doğrulanmış).
  encrypted,

  /// Yalnız bu telefonda tut.
  localOnly,
}

enum RecoveryVerifyResult {
  /// Kod, gösterilen kodla birebir aynı; doğrulanmış nesil kaydedildi.
  verified,

  /// Kod biçimi geçersiz (ön ek, uzunluk, sağlama toplamı).
  formatInvalid,

  /// Biçim geçerli ama gösterilen kod değil.
  mismatch,

  /// Servis hazır değil (ör. şifreli yol bu sürümde kapalı).
  unavailable,
}

enum RecoveryRestoreResult {
  restored,
  formatInvalid,

  /// Kod geçerli biçimde ama bu hesabın şifreli verisini açmadı.
  wrongCode,

  /// Hesapta kurtarılacak şifreli kayıt yok.
  noRecoveryRecord,
  network,
  unavailable,
}

/// Yeni cihazın eşleme isteği: eski cihaza girilecek kısa kod.
class PairingOffer {
  const PairingOffer({required this.displayCode, required this.expiresAt});

  /// Ekranda gösterilen kısa kod (ör. `K7Q2-9XMD`); gizli anahtar DEĞİLDİR.
  final String displayCode;
  final DateTime expiresAt;
}

enum PairingResult { paired, expired, rejected, network, unavailable }

enum PairingApproveResult {
  approved,
  codeInvalid,
  expired,
  alreadyUsed,
  network,
  unavailable,
}

/// Servis arayüzü. Hepsi `Future`; arayüz hataları sonuç türünden okur, istisna
/// beklemez (beklenmeyen istisnayı ekranlar "servis yok" gibi gösterir).
abstract interface class SyncRecoveryUiService {
  /// Kullanıcının bugünkü seçimi; hiç seçmediyse `null`.
  Future<SyncChoice?> currentChoice();

  /// "Yalnız bu telefonda tut": şifreli eşitlemeyi kapalı tutar ve seçimi yazar.
  Future<void> chooseLocalOnly();

  /// Yeni bir kurtarma kodu üretir ve KULLANICIYA GÖSTERMEK üzere döndürür.
  /// Hiçbir şey açılmaz; kod doğrulanana dek eşitleme kapalıdır.
  Future<String> beginRecoveryCodeSetup();

  /// Kullanıcının yeniden girdiği kodu denetler. `verified` dönerse servis
  /// doğrulanmış nesli kaydeder (kapı: kod doğrulanmadan eşitleme açılmaz).
  Future<RecoveryVerifyResult> verifyRecoveryCode(String enteredCode);

  /// Yalnız [verifyRecoveryCode] `verified` dönmüşse eşitlemeyi açar; aksi
  /// hâlde `false` döner ve hiçbir şeyi açmaz.
  Future<bool> enableEncryptedSync();

  /// Yeni telefonda kodla açma.
  Future<RecoveryRestoreResult> restoreWithRecoveryCode(String enteredCode);

  /// Yeni cihaz: eşleme isteği açar.
  Future<PairingOffer> startPairingAsNewDevice();

  /// Yeni cihaz: eski cihazın onayını (ya da süre dolumunu) bekler.
  Future<PairingResult> awaitPairing(PairingOffer offer);

  /// Eski cihaz: yeni cihazın gösterdiği kodu onaylar.
  Future<PairingApproveResult> approvePairing(String displayCode);
}

/// Varsayılan: servis bağlı değil. Bağlayan Arka Uç'tur; bağlanana dek ekranlar
/// yönlendirilmez ve çağrılırsa dürüstçe "kullanılamıyor" der, hiçbir şey açmaz.
class UnavailableSyncRecoveryUiService implements SyncRecoveryUiService {
  const UnavailableSyncRecoveryUiService();

  @override
  Future<SyncChoice?> currentChoice() async => null;

  @override
  Future<void> chooseLocalOnly() async {}

  @override
  Future<String> beginRecoveryCodeSetup() =>
      Future.error(StateError('sync recovery service not bound'));

  @override
  Future<RecoveryVerifyResult> verifyRecoveryCode(String enteredCode) async =>
      RecoveryVerifyResult.unavailable;

  @override
  Future<bool> enableEncryptedSync() async => false;

  @override
  Future<RecoveryRestoreResult> restoreWithRecoveryCode(
    String enteredCode,
  ) async => RecoveryRestoreResult.unavailable;

  @override
  Future<PairingOffer> startPairingAsNewDevice() =>
      Future.error(StateError('sync recovery service not bound'));

  @override
  Future<PairingResult> awaitPairing(PairingOffer offer) async =>
      PairingResult.unavailable;

  @override
  Future<PairingApproveResult> approvePairing(String displayCode) async =>
      PairingApproveResult.unavailable;
}

final syncRecoveryUiServiceProvider = Provider<SyncRecoveryUiService>(
  (ref) => const UnavailableSyncRecoveryUiService(),
);
