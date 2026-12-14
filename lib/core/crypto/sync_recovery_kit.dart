import 'dart:convert';

import 'package:crypto/crypto.dart' as digest;
import 'package:cryptography/cryptography.dart';

final class SyncRecoveryKitInvalid implements Exception {
  const SyncRecoveryKitInvalid();

  @override
  String toString() => 'SyncRecoveryKitInvalid';
}

/// User-held, offline recovery material. It is random, not password-derived.
final class SyncRecoveryKit {
  SyncRecoveryKit._(this._bytes);

  static const byteLengthRequired = 32;
  static const _prefix = 'lifeos-rk';
  static const _version = 'v1';
  static const _checksumDomain = 'lifeos.option-c.recovery-kit.v1\u0000';
  final List<int> _bytes;

  int get byteLength => _bytes.length;
  String get encoded => _canonicalEnvelope(_bytes);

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

  /// RK1 insan kodunun 16 baytını 32 baytlık kit malzemesine deterministik
  /// genişletir (HKDF-SHA256). Bayt uzunluğu kararı (kit 32→16) PR-C'de
  /// uygulanana dek mevcut [derive]/protokol 32 bayta dokunmadan çalışır.
  static Future<SyncRecoveryKit> fromHumanCodeBytes(List<int> codeBytes) async {
    if (codeBytes.length != 16) throw const SyncRecoveryKitInvalid();
    final expanded = await Hkdf(hmac: Hmac.sha256(), outputLength: 32)
        .deriveKey(
          secretKey: SecretKey(codeBytes),
          nonce: utf8.encode('lifeos.rk1.expand.v1'),
          info: utf8.encode('recovery-kit'),
        );
    final bytes = await expanded.extractBytes();
    if (!_isAcceptableSecret(bytes)) throw const SyncRecoveryKitInvalid();
    return SyncRecoveryKit._(List<int>.unmodifiable(bytes));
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
      info: utf8.encode('lifeos.option-c.$label.v1'),
    )).extractBytes();

    final wrapping = await bytesFor('wrap');
    final locator = await bytesFor('locator');
    final confirmation = await bytesFor('confirmation');
    return SyncRecoveryKitMaterial._(
      wrappingKey: SecretKey(wrapping),
      locator: List<int>.unmodifiable(locator),
      confirmation: List<int>.unmodifiable(confirmation),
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
  });

  final SecretKey wrappingKey;
  final List<int> locator;
  final List<int> confirmation;

  @override
  String toString() => 'SyncRecoveryKitMaterial(<redacted>)';
}
