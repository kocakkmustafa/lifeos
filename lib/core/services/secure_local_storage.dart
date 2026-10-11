import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';

/// Supabase session store backed by `flutter_secure_storage`.
///
/// Supabase Flutter's default implementation (`SharedPreferencesLocalStorage`)
/// persists the auth token as plaintext in SharedPreferences, which is
/// readable on a rooted Android device and accessible via iOS backups. This
/// adapter pushes the token into the platform keychain / Keystore instead:
///
///   - Android: AES-GCM via flutter_secure_storage's Android Keystore-backed
///     cipher (the default once the now-deprecated `encryptedSharedPreferences`
///     option is removed; values are still encrypted at rest).
///   - iOS: Keychain with `first_unlock_this_device` accessibility — token is
///     unreadable until the device is unlocked at least once, and never
///     migrates to a new device via iCloud backup.
class SecureLocalStorage extends LocalStorage {
  static const String _kSessionKey = 'supabase.auth.token';

  static const FlutterSecureStorage _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: false),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  const SecureLocalStorage();

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasAccessToken() async => (await accessToken()) != null;

  @override
  Future<String?> accessToken() async {
    try {
      return await BackupLifecycle.run((_) => _storage.read(key: _kSessionKey));
    } on BackupOperationCancelled {
      // Never let a pre-erasure read feed recoverSession after sign-out.
      return null;
    }
  }

  @override
  Future<void> removePersistedSession() => _storage.delete(key: _kSessionKey);

  @override
  Future<void> persistSession(String persistSessionString) async {
    try {
      await BackupLifecycle.run(
        (_) => _storage.write(key: _kSessionKey, value: persistSessionString),
      );
    } on BackupOperationCancelled {
      // Supabase's event listener doesn't await this callback. A cancelled
      // publication is deliberately dropped, not an unhandled async error.
      // Any already-started platform write drains before the wipe deletes keys.
    }
  }
}
