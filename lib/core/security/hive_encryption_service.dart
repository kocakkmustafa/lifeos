import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive/hive.dart';

/// Manages Hive encryption keys using flutter_secure_storage.
///
/// On first launch a 256-bit AES key is generated and persisted in the
/// platform keychain / keystore. Subsequent launches read the same key
/// so existing encrypted boxes can be opened.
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
    await _secureStorage.write(key: _keyName, value: encoded);
    return key;
  }

  /// Generates 32 random bytes using a secure random source.
  static Uint8List _generate256BitKey() {
    final random = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(32, (_) => random.nextInt(256)),
    );
  }
}
