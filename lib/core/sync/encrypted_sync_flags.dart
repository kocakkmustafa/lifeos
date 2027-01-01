import 'package:lifeos/core/storage/hive_service.dart';

/// Controls whether the client-side-encrypted sync path
/// (`encrypted_sync_records`) is active — roadmap §6.2/§9 LIFEOS-P0-02's
/// staged migration ("dual-read migration ... plaintext write yalnız
/// migration rollback penceresinde açık").
///
/// OFF by default: merging the encrypted-sync code changes nothing about
/// current sync behaviour until a session deliberately flips this. No screen
/// shows it as a switch — it is not a user preference (unlike
/// [SyncEnabledNotifier]/`syncEnabledProvider`). In a build with the sync it is
/// turned on once the keys of the signed-in account are set up
/// (`sync_keys_binding.dart`).
///
/// Rollback is simply flipping this back to `false` — every transition is
/// logged via [HiveService.appendLog] so it is never a silent reversion
/// (roadmap: "event ile görünür olsun").
class EncryptedSyncFlags {
  static const String _metaKey = 'encryptedSyncEnabled';

  static bool get isEnabled {
    if (!HiveService.isInitialized) return false;
    try {
      final meta = HiveService.readScopedMeta();
      return meta[_metaKey] as bool? ?? false;
    } catch (_) {
      return false;
    }
  }

  /// [preference]: the sync switch of the person, written in the same write, so
  /// that no run can see the sync on without this path.
  static Future<void> setEnabled(bool enabled, {bool? preference}) async {
    final was = isEnabled;
    if (was == enabled) return;
    await HiveService.updateScopedMeta({
      _metaKey: enabled,
      'syncEnabled': ?preference,
    });
    await HiveService.appendLog({
      'level': 'info',
      'tag': 'encrypted_sync',
      'message': enabled
          ? 'encrypted_sync_enabled'
          : 'encrypted_sync_rolled_back',
      'timestamp': DateTime.now().toIso8601String(),
      'data': {'previous': was, 'next': enabled},
    });
  }
}
