import 'dart:convert';

import 'package:crypto/crypto.dart' as digest;
import 'package:cryptography/cryptography.dart';

import 'package:lifeos/core/crypto/human_code.dart';

final class SyncRecoveryKitInvalid implements Exception {
  const SyncRecoveryKitInvalid();

  @override
  String toString() => 'SyncRecoveryKitInvalid';
}

/// User-held, offline recovery material. It is random, not password-derived.
///
/// Two spellings exist (docs/crypto/rk1-tc1-formats.md): the 32-byte
/// `lifeos-rk.v1` text, which must stay readable, and the 16-byte RK1 code
/// that people write down. Each has its own derivation labels, so one can
/// never open what the other closed.
final class SyncRecoveryKit {
  SyncRecoveryKit._(this._bytes) : _labelScope = 'lifeos.option-c';

  SyncRecoveryKit._fromCode(this._bytes) : _labelScope = 'lifeos.option-c.rk1';

  static const byteLengthRequired = 32;
  static const _prefix = 'lifeos-rk';
  static const _version = 'v1';
  static const _checksumDomain = 'lifeos.option-c.recovery-kit.v1\u0000';
  final List<int> _bytes;
  final String _labelScope;

  int get byteLength => _bytes.length;
  String get encoded => byteLength == RecoveryCode.byteLength
      ? RecoveryCode.encode(_bytes)
      : _canonicalEnvelope(_bytes);

  /// A new kit whose spelling is an RK1 code (16 bytes, 128 bits).
  factory SyncRecoveryKit.generateCode() => SyncRecoveryKit._fromCode(
    List<int>.unmodifiable(
      SecretKeyData.random(length: RecoveryCode.byteLength).bytes,
    ),
  );

  /// Reads an RK1 code. The 16 bytes enter HKDF as they are: they are not
  /// stretched to 32 bytes first, because that would add no strength.
  factory SyncRecoveryKit.parseCode(String code) {
    final bytes = RecoveryCode.parse(code);
    // One repeated byte is a broken generator, never a real code.
    if (bytes == null || bytes.every((byte) => byte == bytes.first)) {
      throw const SyncRecoveryKitInvalid();
    }
    return SyncRecoveryKit._fromCode(List<int>.unmodifiable(bytes));
  }

  factory SyncRecoveryKit.generate() {
    while (true) {
      final bytes = SecretKeyData.random(length: byteLengthRequired).bytes;
      if (_isAcceptableSecret(bytes)) {
        return SyncRecoveryKit._(List<int>.unmodifiable(bytes));
      }
    }
  }

  factory SyncRecoveryKit.parse(String encoded) {
    try {
      final parts = encoded.split('.');
      if (parts.length != 4 ||
          parts[0] != _prefix ||
          parts[1] != _version ||
          encoded.contains('=')) {
        throw const FormatException();
      }

      final bytes = _decodeCanonical(parts[2], byteLengthRequired);
      _decodeCanonical(
        parts[3],
        digest.sha256.convert(const <int>[]).bytes.length,
      );
      if (!_isAcceptableSecret(bytes) ||
          !_constantTimeEquals(encoded, _canonicalEnvelope(bytes))) {
        throw const FormatException();
      }
      return SyncRecoveryKit._(List<int>.unmodifiable(bytes));
    } catch (_) {
      throw const SyncRecoveryKitInvalid();
    }
  }

  Future<SyncRecoveryKitMaterial> derive({
    required String accountBinding,
    required int generation,
  }) async {
    if (generation < 1) throw const SyncRecoveryKitInvalid();
    final salt = utf8.encode(
      'lifeos.option-c.v1\u0000$accountBinding\u0000$generation',
    );
    final secret = SecretKey(_bytes);
    final hkdf = Hkdf(hmac: Hmac.sha256(), outputLength: 32);

    Future<List<int>> bytesFor(String label) async => (await hkdf.deriveKey(
      secretKey: secret,
      nonce: salt,
      info: utf8.encode('$_labelScope.$label.v1'),
    )).extractBytes();

    final wrapping = await bytesFor('wrap');
    final locator = await bytesFor('locator');
    final confirmation = await bytesFor('confirmation');
    final rotationProof = await bytesFor('rotation-proof');
    return SyncRecoveryKitMaterial._(
      wrappingKey: SecretKey(wrapping),
      locator: List<int>.unmodifiable(locator),
      confirmation: List<int>.unmodifiable(confirmation),
      rotationProof: List<int>.unmodifiable(rotationProof),
    );
  }

  @override
  String toString() => 'SyncRecoveryKit(<redacted>)';

  static String _canonicalEnvelope(List<int> bytes) {
    final checksum = digest.sha256.convert([
      ...utf8.encode(_checksumDomain),
      ...bytes,
    ]).bytes;
    return '$_prefix.$_version.${_base64UrlNoPadding(bytes)}.'
        '${_base64UrlNoPadding(checksum)}';
  }

  static String _base64UrlNoPadding(List<int> bytes) =>
      base64UrlEncode(bytes).replaceAll('=', '');

  static List<int> _decodeCanonical(String value, int expectedLength) {
    if (value.isEmpty || !RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(value)) {
      throw const FormatException();
    }
    final bytes = base64Url.decode(base64Url.normalize(value));
    if (bytes.length != expectedLength || _base64UrlNoPadding(bytes) != value) {
      throw const FormatException();
    }
    return bytes;
  }

  static bool _isAcceptableSecret(List<int> bytes) {
    if (bytes.length != byteLengthRequired) return false;
    final first = bytes.first;
    final repeated = bytes.every((byte) => byte == first);
    final passwordLike = bytes.every((byte) => byte >= 0x20 && byte <= 0x7e);
    return !repeated && !passwordLike;
  }

  static bool _constantTimeEquals(String left, String right) {
    var difference = left.length ^ right.length;
    final comparedLength = left.length < right.length
        ? left.length
        : right.length;
    for (var index = 0; index < comparedLength; index++) {
      difference |= left.codeUnitAt(index) ^ right.codeUnitAt(index);
    }
    return difference == 0;
  }
}

final class SyncRecoveryKitMaterial {
  const SyncRecoveryKitMaterial._({
    required this.wrappingKey,
    required this.locator,
    required this.confirmation,
    required this.rotationProof,
  });

  final SecretKey wrappingKey;
  final List<int> locator;
  final List<int> confirmation;

  /// The secret that proves this generation when the next one is written; the
  /// server keeps only its digest ([rotationVerifier]).
  final List<int> rotationProof;

  /// base64url, without padding, of SHA-256(`lifeos.option-c.rotation-
  /// verifier.v1` 0x00 [rotationProof]): what the server stores and compares
  /// a later proof with (migration 20261216900000).
  Future<String> rotationVerifier() async {
    final hash = await Sha256().hash([
      ...utf8.encode('lifeos.option-c.rotation-verifier.v1\u0000'),
      ...rotationProof,
    ]);
    return base64Url.encode(hash.bytes).replaceAll('=', '');
  }

  @override
  String toString() => 'SyncRecoveryKitMaterial(<redacted>)';
}
