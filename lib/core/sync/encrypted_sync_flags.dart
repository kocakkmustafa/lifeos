import 'package:lifeos/core/storage/hive_service.dart';

/// Controls whether the client-side-encrypted sync path
/// (`encrypted_sync_records`) is active — roadmap §6.2/§9 LIFEOS-P0-02's
/// staged migration ("dual-read migration ... plaintext write yalnız
/// migration rollback penceresinde açık").
///
/// OFF by default: merging the encrypted-sync code changes nothing about
/// current sync behaviour until a session deliberately flips this. Not
/// exposed in any UI — this is an internal migration control, not a user
/// preference (unlike [SyncEnabledNotifier]/`syncEnabledProvider`).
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

  static Future<void> setEnabled(bool enabled) async {
    final was = isEnabled;
    if (was == enabled) return;
    await HiveService.updateScopedMeta({_metaKey: enabled});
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
