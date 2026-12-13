/// LIFE-099c1 — günlük ters bilgisi için AES-256-GCM uyarlayıcısı.
///
/// Anahtar: uygulamanın yerel veri anahtarından (EncryptionKeyManager)
/// HKDF-SHA256 ile türetilen alt anahtar; bağlam [kInverseKeyContext].
/// AAD = `<bağlam>|<journalId>|<schemaVersion>`. Biçim: nonce(12) + şifreli +
/// etiket(16). Anahtar değeri hiçbir yere yazılmaz.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/domain/write_gate/inverse_cipher.dart';

const String kInverseKeyContext = 'lifeos-write-journal-inverse-v1';

/// Ana anahtar baytlarını verir; yoksa/okunamazsa fırlatır.
typedef InverseKeyMaterial = Future<List<int>> Function();

class AesGcmInverseCipher implements InverseCipher {
  AesGcmInverseCipher(this._material);

  /// Üretim: var olan yerel veri anahtarı. `encryptedDataPresent: true`
  /// anahtar yokken yenisini ÜRETMEZ (fırlatır → seal başarısız).
  factory AesGcmInverseCipher.fromLocalDataKey() =>
      AesGcmInverseCipher(() async {
        final k = await EncryptionKeyManager.getOrGenerateKey(
          encryptedDataPresent: true,
        );
        return utf8.encode(k);
      });

  final InverseKeyMaterial _material;
  static final AesGcm _aes = AesGcm.with256bits();

  Future<SecretKey> _subKey() async {
    final List<int> ikm;
    try {
      ikm = await _material();
    } on Object {
      throw const InverseKeyUnavailableException();
    }
    if (ikm.isEmpty) throw const InverseKeyUnavailableException();
    return Hkdf(hmac: Hmac.sha256(), outputLength: 32).deriveKey(
      secretKey: SecretKey(ikm),
      info: utf8.encode(kInverseKeyContext),
    );
  }

  List<int> _aad(String journalId, int schemaVersion) =>
      utf8.encode('$kInverseKeyContext|$journalId|$schemaVersion');

  @override
  Future<Uint8List> seal(
    Uint8List plain, {
    required String journalId,
    required int schemaVersion,
  }) async {
    final box = await _aes.encrypt(
      plain,
      secretKey: await _subKey(),
      aad: _aad(journalId, schemaVersion),
    );
    return Uint8List.fromList(box.concatenation());
  }

  @override
  Future<Uint8List> open(
    Uint8List sealed, {
    required String journalId,
    required int schemaVersion,
  }) async {
    final key = await _subKey();
    try {
      final box = SecretBox.fromConcatenation(
        sealed,
        nonceLength: 12,
        macLength: 16,
      );
      return Uint8List.fromList(
        await _aes.decrypt(
          box,
          secretKey: key,
          aad: _aad(journalId, schemaVersion),
        ),
      );
    } on Object {
      throw const FormatException('ters bilgi açılamadı');
    }
  }
}
