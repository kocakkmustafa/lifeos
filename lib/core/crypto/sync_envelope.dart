import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:crypto/crypto.dart' as pkg_crypto;

/// Thrown when a [SyncEnvelope] cannot be decrypted — wrong key, tampered
/// associated data (any [SyncRecordContext] field), or corrupted/malformed
/// ciphertext all surface here. Deliberately a single failure type: AEAD by
/// design does not (and must not) distinguish "wrong key" from "tampered
/// data" to a caller, so neither does this.
class SyncEnvelopeException implements Exception {
  const SyncEnvelopeException(this.message);

  final String message;

  @override
  String toString() => 'SyncEnvelopeException: $message';
}

/// The record-identifying metadata that binds a [SyncEnvelope] to exactly
/// one row via AEAD associated data (AAD) — roadmap §6.2: AAD is
/// `user_id|record_type|id|schema_version|key_version|updated_at`. None of
/// this is secret (it mirrors the plaintext columns on
/// `encrypted_sync_records`), but the AEAD tag ensures none of it can be
/// swapped without detection — pointing a stolen/replayed ciphertext at a
/// different id, user, or timestamp fails to decrypt.
class SyncRecordContext {
  const SyncRecordContext({
    required this.userId,
    required this.recordType,
    required this.id,
    required this.schemaVersion,
    required this.keyVersion,
    required this.updatedAt,
  });

  final String userId;
  final String recordType;
  final String id;
  final int schemaVersion;
  final int keyVersion;
  final DateTime updatedAt;

  List<int> toAadBytes() {
    final aad = [
      userId,
      recordType,
      id,
      schemaVersion.toString(),
      keyVersion.toString(),
      updatedAt.toUtc().toIso8601String(),
    ].join('|');
    return utf8.encode(aad);
  }
}

/// An AEAD-sealed sync record payload — the wire format behind
/// `encrypted_sync_records.{nonce_b64, ciphertext_b64, content_hash}`.
///
/// Algorithm: AES-256-GCM. The 16-byte auth tag travels concatenated onto
/// the ciphertext (there is a single `ciphertext_b64` column, no separate
/// mac column), and [SyncRecordContext.toAadBytes] is authenticated but not
/// encrypted associated data.
class SyncEnvelope {
  const SyncEnvelope({
    required this.nonceB64,
    required this.ciphertextB64,
    required this.contentHash,
  });

  final String nonceB64;
  final String ciphertextB64;
  final String contentHash;

  static final AesGcm _algorithm = AesGcm.with256bits();
  static const int _macLengthBytes = 16;

  /// SHA-256 of the canonical (key-sorted) JSON encoding of [payload].
  /// Deterministic regardless of the map's construction order — the P0-02
  /// phone compares versions it has read with it. It never leaves the phone: a
  /// short value could be guessed from it. What is sent is [contentTag].
  static String hashPayload(Map<String, dynamic> payload) {
    return pkg_crypto.sha256.convert(_canonicalBytes(payload)).toString();
  }

  static const String _tagLabel = 'lifeos/sync/content-hash/v1';

  /// The `content_hash` of a row: tells two versions of one record apart, and
  /// means nothing without the key of the account. HMAC-SHA256 over kind, id
  /// and content, under a key derived from [key] with a label of its own. The
  /// server compares it only with itself, and no reader checks it: the content
  /// is authenticated by the envelope.
  static Future<String> contentTag({
    required Map<String, dynamic> payload,
    required SecretKey key,
    required SyncRecordContext context,
  }) async {
    final tagKey = pkg_crypto.Hmac(
      pkg_crypto.sha256,
      await key.extractBytes(),
    ).convert(utf8.encode(_tagLabel)).bytes;
    return pkg_crypto.Hmac(pkg_crypto.sha256, tagKey).convert([
      ...utf8.encode('${context.recordType}|${context.id}|'),
      ..._canonicalBytes(payload),
    ]).toString();
  }

  static Future<SyncEnvelope> encrypt({
    required Map<String, dynamic> payload,
    required SecretKey key,
    required SyncRecordContext context,
  }) async {
    final plaintextBytes = _canonicalBytes(payload);
    final secretBox = await _algorithm.encrypt(
      plaintextBytes,
      secretKey: key,
      aad: context.toAadBytes(),
    );
    final combined = Uint8List.fromList(
      secretBox.cipherText + secretBox.mac.bytes,
    );
    return SyncEnvelope(
      nonceB64: base64Encode(secretBox.nonce),
      ciphertextB64: base64Encode(combined),
      contentHash: await contentTag(
        payload: payload,
        key: key,
        context: context,
      ),
    );
  }

  Future<Map<String, dynamic>> decrypt({
    required SecretKey key,
    required SyncRecordContext context,
  }) async {
    final List<int> nonce;
    final List<int> combined;
    try {
      nonce = base64Decode(nonceB64);
      combined = base64Decode(ciphertextB64);
    } on FormatException {
      throw const SyncEnvelopeException('malformed base64');
    }
    if (combined.length < _macLengthBytes) {
      throw const SyncEnvelopeException('ciphertext shorter than auth tag');
    }
    final cipherBytes = combined.sublist(0, combined.length - _macLengthBytes);
    final macBytes = combined.sublist(combined.length - _macLengthBytes);
    final secretBox = SecretBox(cipherBytes, nonce: nonce, mac: Mac(macBytes));

    final List<int> plaintextBytes;
    try {
      plaintextBytes = await _algorithm.decrypt(
        secretBox,
        secretKey: key,
        aad: context.toAadBytes(),
      );
    } catch (e) {
      throw SyncEnvelopeException('authentication failed: $e');
    }

    try {
      final decoded = jsonDecode(utf8.decode(plaintextBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const SyncEnvelopeException('payload is not a JSON object');
      }
      return decoded;
    } on FormatException {
      throw const SyncEnvelopeException('decrypted payload is not valid JSON');
    }
  }
}

List<int> _canonicalBytes(Map<String, dynamic> payload) {
  return utf8.encode(jsonEncode(_canonicalize(payload)));
}

/// Recursively sorts map keys so the same logical payload always encodes to
/// the same bytes, independent of construction order.
Object? _canonicalize(Object? value) {
  if (value is Map) {
    final sortedKeys = value.keys.map((k) => k as String).toList()..sort();
    return {for (final k in sortedKeys) k: _canonicalize(value[k])};
  }
  if (value is List) {
    return value.map(_canonicalize).toList();
  }
  return value;
}
