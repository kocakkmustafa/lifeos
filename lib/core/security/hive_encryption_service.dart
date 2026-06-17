import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_ce/hive.dart';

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
class HiveEncryptionService {
  HiveEncryptionService._();

  static const String _keyName = 'lifeos_hive_encryption_key';

  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();

  static HiveAesCipher? _cipher;

  /// Returns the cached [HiveAesCipher], initialising it on the first call.
  ///
  /// Callers should await this once during startup and cache the result for
  /// the duration of the app session.
  static Future<HiveAesCipher> getEncryptionCipher() async {
    if (_cipher != null) return _cipher!;

    final encryptionKey = await _getOrCreateKey();
    _cipher = HiveAesCipher(encryptionKey);
    return _cipher!;
  }

  /// Reads the existing key from secure storage or generates a new one.
  static Future<Uint8List> _getOrCreateKey() async {
    // macOS desktop DEBUG-only fallback — keychain requires an entitlement we
    // can't ship with ad-hoc signing. Gated behind [kDebugMode] so a RELEASE
    // macOS build never ships this source-visible deterministic key; release
    // falls through to the real secure-storage path below like every other
    // platform. (Mirrors EncryptionKeyManager.getOrGenerateKey.)
    if (Platform.isMacOS && kDebugMode) {
      return _deterministicDevKey();
    }

    try {
      final stored = await _secureStorage.read(key: _keyName);
      if (stored != null && stored.isNotEmpty) {
        final decoded = base64Url.decode(stored);
        if (decoded.length == 32) {
          return decoded;
        }
        // Key is malformed — regenerate.
        debugPrint(
            'HiveEncryptionService: stored key has invalid length (${decoded.length}), regenerating.');
      }
    } catch (e) {
      debugPrint('HiveEncryptionService: failed to read key from secure storage: $e');
    }

    // Generate a cryptographically secure 256-bit key.
    final key = _generate256BitKey();
    final encoded = base64Url.encode(key);
    try {
      await _secureStorage.write(key: _keyName, value: encoded);
    } catch (e) {
      debugPrint(
          'HiveEncryptionService: failed to persist key to secure storage: $e — using in-memory key for this session.');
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
