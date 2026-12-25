import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as pkg_crypto;
import 'package:cryptography/cryptography.dart';

/// L2-167: the parts of the code grant the app makes when the person approves
/// a client's request. The server keeps only the digest of the code and the
/// snapshot key sealed with it, so only the `/token` exchange of the client
/// that holds the code can open the key (`supabase/functions/mcp/token.ts`).
abstract final class McpCodeGrant {
  static final AesGcm _algorithm = AesGcm.with256bits();

  /// A new code: 32 random bytes, base64url without padding (43 characters).
  static String newCode([Random? random]) {
    final r = random ?? Random.secure();
    return _b64url(List.generate(32, (_) => r.nextInt(256)));
  }

  /// What the server stores in place of the code.
  static String codeSha256Hex(String code) =>
      pkg_crypto.sha256.convert(utf8.encode(code)).toString();

  /// S256 of a PKCE verifier (RFC 7636), as the client sends it.
  static String challengeOf(String verifier) =>
      _b64url(pkg_crypto.sha256.convert(ascii.encode(verifier)).bytes);

  /// The snapshot key sealed with the code: base64 of nonce (12), key (32)
  /// and tag (16); 80 characters. [nonce] only for the shared test vector.
  static Future<String> wrapKey({
    required String code,
    required String tokenId,
    required List<int> key,
    List<int>? nonce,
  }) async {
    final seal = SecretKey(
      pkg_crypto.sha256.convert(utf8.encode('lifeos-mcp-code|v1|$code')).bytes,
    );
    final box = await _algorithm.encrypt(
      key,
      secretKey: seal,
      nonce: nonce ?? _algorithm.newNonce(),
      aad: utf8.encode('lifeos-mcp-code|v1|$tokenId'),
    );
    return base64Encode(
      Uint8List.fromList([...box.nonce, ...box.cipherText, ...box.mac.bytes]),
    );
  }

  static String _b64url(List<int> bytes) =>
      base64Url.encode(bytes).replaceAll('=', '');
}
