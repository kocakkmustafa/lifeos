import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as pkg_crypto;
import 'package:cryptography/cryptography.dart';

/// K6-A özet zarfı: AES-256-GCM, 16 baytlık etiket şifreli metnin sonunda
/// (sunucu WebCrypto ile aynı biçimi açar). AAD `lifeos-mcp|v1|<tokenId>`:
/// bir tokenın zarfı başka bir tokenın kaydına taşınırsa açılmaz.
class McpEnvelope {
  const McpEnvelope({required this.nonceB64, required this.ciphertextB64});

  final String nonceB64;
  final String ciphertextB64;

  static final AesGcm _algorithm = AesGcm.with256bits();
  static const int _macLength = 16;

  static List<int> aad(String tokenId) => utf8.encode('lifeos-mcp|v1|$tokenId');

  /// Sunucuya giden doğrulama özeti; anahtarın kendisi gitmez.
  static String keySha256Hex(List<int> key) =>
      pkg_crypto.sha256.convert(key).toString();

  static Future<McpEnvelope> seal({
    required Map<String, Object?> snapshot,
    required List<int> key,
    required String tokenId,
  }) async {
    final box = await _algorithm.encrypt(
      utf8.encode(jsonEncode(snapshot)),
      secretKey: SecretKey(key),
      aad: aad(tokenId),
    );
    return McpEnvelope(
      nonceB64: base64Encode(box.nonce),
      ciphertextB64: base64Encode(
        Uint8List.fromList(box.cipherText + box.mac.bytes),
      ),
    );
  }

  /// Sunucu tarafının yaptığını yerelde doğrulamak için (testler).
  Future<Map<String, Object?>> open({
    required List<int> key,
    required String tokenId,
  }) async {
    final combined = base64Decode(ciphertextB64);
    if (combined.length < _macLength) {
      throw const FormatException('ciphertext shorter than tag');
    }
    final clear = await _algorithm.decrypt(
      SecretBox(
        combined.sublist(0, combined.length - _macLength),
        nonce: base64Decode(nonceB64),
        mac: Mac(combined.sublist(combined.length - _macLength)),
      ),
      secretKey: SecretKey(key),
      aad: aad(tokenId),
    );
    return (jsonDecode(utf8.decode(clear)) as Map).cast<String, Object?>();
  }
}
