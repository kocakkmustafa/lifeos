import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/storage/hive_service.dart';

/// Tracks integrity / DB-open failures and wipe state.
///
/// Persistence note — prior to the security-hardening pass this lived in
/// SharedPreferences (plaintext on disk, readable on rooted/jailbroken
/// devices). It's now stored in the encrypted `secure_settings` Hive box
/// (AES-GCM via `HiveEncryptionService`). A lazy migration runs on the
/// first access after the upgrade: legacy values are copied into Hive
/// and then wiped from SharedPreferences.
class FailureJournal {
  static const _keyRetryCount = 'integrity_retry_count';
  static const _keyLastFailureType = 'integrity_last_failure_type';
  static const _keyLastFailureTime = 'integrity_last_failure_time';
  static const _keyWipeState = 'integrity_wipe_state';

  static bool _migrationDone = false;

  /// Run once: lift any legacy SharedPreferences values into encrypted Hive,
  /// then remove the plaintext copies.
  static Future<void> _ensureMigrated() async {
    if (_migrationDone) return;
    _migrationDone = true;

    // If any key already lives in Hive, assume a prior run migrated us.
    final alreadyHaveInHive = HiveService.readSecureSetting(_keyRetryCount) !=
            null ||
        HiveService.readSecureSetting(_keyLastFailureType) != null ||
        HiveService.readSecureSetting(_keyLastFailureTime) != null ||
        HiveService.readSecureSetting(_keyWipeState) != null;
    if (alreadyHaveInHive) return;

    final prefs = await SharedPreferences.getInstance();
    final legacyCount = prefs.getInt(_keyRetryCount);
    final legacyType = prefs.getString(_keyLastFailureType);
    final legacyTime = prefs.getString(_keyLastFailureTime);
    final legacyWipe = prefs.getString(_keyWipeState);

    if (legacyCount == null &&
        legacyType == null &&
        legacyTime == null &&
        legacyWipe == null) {
      return;
    }

    if (legacyCount != null) {
      await HiveService.writeSecureSetting(_keyRetryCount, legacyCount);
      await prefs.remove(_keyRetryCount);
    }
    if (legacyType != null) {
      await HiveService.writeSecureSetting(_keyLastFailureType, legacyType);
      await prefs.remove(_keyLastFailureType);
    }
    if (legacyTime != null) {
      await HiveService.writeSecureSetting(_keyLastFailureTime, legacyTime);
      await prefs.remove(_keyLastFailureTime);
    }
    if (legacyWipe != null) {
      await HiveService.writeSecureSetting(_keyWipeState, legacyWipe);
      await prefs.remove(_keyWipeState);
    }
  }

  static Future<void> recordFailure(String type) async {
    await _ensureMigrated();
    final current = HiveService.readSecureSetting(_keyRetryCount);
    final count = (current is int) ? current : 0;
    await HiveService.writeSecureSetting(_keyRetryCount, count + 1);
    await HiveService.writeSecureSetting(_keyLastFailureType, type);
    await HiveService.writeSecureSetting(
        _keyLastFailureTime, DateTime.now().toIso8601String());
  }

  static Future<void> reset() async {
    await _ensureMigrated();
    await HiveService.deleteSecureSetting(_keyRetryCount);
    await HiveService.deleteSecureSetting(_keyLastFailureType);
    await HiveService.deleteSecureSetting(_keyLastFailureTime);
  }

  static Future<int> getRetryCount() async {
    await _ensureMigrated();
    final raw = HiveService.readSecureSetting(_keyRetryCount);
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    return 0;
  }

  static Future<String?> getLastFailureType() async {
    await _ensureMigrated();
    final raw = HiveService.readSecureSetting(_keyLastFailureType);
    return raw is String ? raw : null;
  }

  static Future<void> setWipeState(String state) async {
    await _ensureMigrated();
    await HiveService.writeSecureSetting(_keyWipeState, state);
  }

  static Future<String?> getWipeState() async {
    await _ensureMigrated();
    final raw = HiveService.readSecureSetting(_keyWipeState);
    return raw is String ? raw : null;
  }
}
