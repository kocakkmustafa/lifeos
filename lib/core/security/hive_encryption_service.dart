import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/local_data_key_missing.dart';

import 'package:lifeos/core/security/ios_simulator_keychain.dart';

/// Manages Hive encryption keys using flutter_secure_storage.
///
/// On first launch a 256-bit AES key is generated and persisted in the
/// platform keychain / keystore. Subsequent launches read the same key
/// so existing encrypted boxes can be opened.
///
/// On macOS desktop builds without proper App Sandbox + provisioning
/// profile (i.e. local dev / ad-hoc signing), the platform keychain is
/// inaccessible (`errSecMissingEntitlement`, -34018). The service falls
/// back to a deterministic dev key so the app can boot. **This is NOT
/// secure** and is gated behind `kDebugMode` checks — production iOS /
/// Android builds always use the keychain.
/// v2 P0-2: şifreleme anahtarına ULAŞILAMADIĞINI bildirir.
///
/// Bu bir "hata" değil bir KARAR: anahtar okunamıyorsa yeni anahtar üretmek
/// mevcut şifreli kutuların içeriğini yok etmek demektir (Hive yanlış
/// cipher'da sessizce siler). Çağıranlar bu istisnayı görünce şifreli
/// depoya DOKUNMAMALI.
class HiveKeyUnavailableException implements Exception {
  const HiveKeyUnavailableException(this.reason);
  final String reason;

  @override
  String toString() => 'HiveKeyUnavailableException: $reason';
}

class HiveEncryptionService {
  HiveEncryptionService._();

  static const String _keyName = 'lifeos_hive_encryption_key';

  // A native read failure must remain an error, never deletion followed by
  // null: null legitimately creates a first-install key below.
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: false),
  );

  static HiveAesCipher? _cipher;

  /// Test seam: the macOS DEBUG dev key would hide the real storage path from
  /// tests that run on a macOS host.
  @visibleForTesting
  static bool disableDevFallbackForTesting = false;

  /// Full device recovery removed the box files and key material. Never reuse
  /// the old in-process cipher for the next clean initialization.
  static void forgetCachedCipherAfterErasure() => _cipher = null;

  /// Returns the cached [HiveAesCipher], initialising it on the first call.
  ///
  /// Callers should await this once during startup and cache the result for
  /// the duration of the app session.
  ///
  /// LIFE-142: [encryptedDataPresent] — the caller saw encrypted Hive data on
  /// disk. When true and the key is ABSENT (read succeeded, returned null),
  /// no replacement is minted ([LocalDataKeyMissingException]).
  static Future<HiveAesCipher> getEncryptionCipher({
    bool encryptedDataPresent = false,
  }) async {
    if (_cipher != null) return _cipher!;

    // Keep the existing debug fallback out of the real storage path so tests
    // can exercise Android channel options even on the macOS development host.
    if (!disableDevFallbackForTesting && Platform.isMacOS && kDebugMode) {
      return _cipher = HiveAesCipher(_deterministicDevKey());
    }
    // iOS Simulator DEBUG only (LIFE-QA-08): unsigned sim builds have no
    // keychain-access-groups entitlement (-34018). Never device/release.
    if (!disableDevFallbackForTesting &&
        await iosSimulatorKeychainUnavailable(_secureStorage)) {
      return _cipher = HiveAesCipher(_deterministicDevKey());
    }
    // LIFE-142: dolu şifreli veri varken anahtar yoksa yeni anahtar üretilmez.
    return getEncryptionCipherFromStorage(
      encryptedDataPresent: encryptedDataPresent,
    );
  }

  /// Actual secure-storage path; bypasses only the platform debug fallback.
  @visibleForTesting
  static Future<HiveAesCipher> getEncryptionCipherFromStorage({
    bool encryptedDataPresent = false,
  }) async {
    if (_cipher != null) return _cipher!;

    final encryptionKey = await _getOrCreateKey(
      encryptedDataPresent: encryptedDataPresent,
    );
    _cipher = HiveAesCipher(encryptionKey);
    return _cipher!;
  }

  /// Reads the existing key from secure storage or generates a new one.
  static Future<Uint8List> _getOrCreateKey({
    required bool encryptedDataPresent,
  }) async {
    // ⚠️ v2 P0-2 (adversarial tur 2026-07-29): OKUMA HATASI YUTULAMAZ.
    //
    // Eski hâlde `read` fırlatınca hata `debugPrint`'e düşüyor, akış aşağı
    // devam ediyor, YENİ rastgele anahtar üretilip keychain'e YAZILIYORDU —
    // yani mevcut anahtarın ÜZERİNE. Sonuç: aynı açılışta tüm şifreli
    // kutular YANLIŞ cipher'la açılır; Hive yanlış cipher'da fırlatmaz,
    // "Recovering corrupted box" deyip içeriği SESSİZCE SİLER (L-091) →
    // kan tahlili, sağlık günlüğü, finans ve `journal_entries` tek
    // açılışta boşalır, üstelik anahtar ezildiği için geri dönüş yoktur.
    //
    // Bilinen tetikleyiciler nadir ama gerçek: Android Keystore'un
    // yedekten-geri-yükleme sonrası BadPaddingException'ı, iOS'ta kilitli
    // cihazda erişilebilirlik hatası. Bu yollarda DOĞRU davranış "yeni
    // anahtar üret" değil, "bu oturumda şifre çözülemiyor" demektir.
    final String? stored;
    try {
      stored = await _secureStorage.read(key: _keyName);
    } catch (e) {
      throw HiveKeyUnavailableException(
        'secure storage read failed — refusing to mint a new key: $e',
      );
    }

    if (stored != null && stored.isNotEmpty) {
      final decoded = base64Url.decode(stored);
      if (decoded.length == 32) {
        return decoded;
      }
      // Anahtar bozuk. Yeni üretmek, o anahtarla yazılmış kutuları silmek
      // demektir — sessizce yapılamaz.
      throw HiveKeyUnavailableException(
        'stored key has invalid length (${decoded.length})',
      );
    }

    // LIFE-142: okuma BAŞARILI ama anahtar yok, üstelik diskte şifreli veri
    // var (telefon değişimi/yedek). Yeni anahtar üretip yazmak o veriyi
    // kalıcı olarak açılamaz kılar — üretme, bildir.
    if (encryptedDataPresent) {
      throw const LocalDataKeyMissingException('hive');
    }

    // Buraya YALNIZCA anahtar HİÇ YOKKEN gelinir (ilk kurulum ya da kullanıcı
    // verisini sildikten sonra) — yeni anahtar üretmek burada güvenlidir.
    final key = _generate256BitKey();
    final encoded = base64Url.encode(key);
    try {
      await _secureStorage.write(key: _keyName, value: encoded);
    } catch (e) {
      // Yazamadıysak bellek-içi anahtarla devam etmek, bir sonraki açılışta
      // "anahtar yok" → başka bir anahtar üretmek demektir; bu oturumda
      // yazılan şifreli veri okunamaz hâle gelir.
      throw HiveKeyUnavailableException(
        'failed to persist a freshly generated key: $e',
      );
    }
    return key;
  }

  /// Generates 32 random bytes using a secure random source.
  static Uint8List _generate256BitKey() {
    final random = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(32, (_) => random.nextInt(256)),
    );
  }

  /// Deterministic 256-bit key for macOS desktop dev builds. NOT SECURE —
  /// only used when the platform keychain is unreachable so the app can
  /// boot for local UI testing.
  static Uint8List _deterministicDevKey() {
    // Constant 32-byte sequence — same on every launch so encrypted Hive
    // boxes from previous runs can still be opened.
    return Uint8List.fromList(
      List<int>.generate(32, (i) => (i * 7 + 13) & 0xFF),
    );
  }
}
