import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/storage/hive_service.dart';

/// Tracks integrity / DB-open failures and wipe state.
///
/// Persistence note — values live in the encrypted `secure_settings` Hive box
/// (AES-GCM via `HiveEncryptionService`) when Hive is initialised. Because
/// this journal is also the place where DB-open failures are recorded, we
/// transparently fall back to SharedPreferences whenever Hive is not yet
/// available (cold start, test harness, or post-corruption recovery loop).
/// A lazy migration runs on the first access after a Hive-backed run: any
/// legacy SharedPreferences entries are copied into Hive and then wiped.
class FailureJournal {
  static const _keyRetryCount = 'integrity_retry_count';
  static const _keyLastFailureType = 'integrity_last_failure_type';
  static const _keyLastFailureTime = 'integrity_last_failure_time';
  static const _keyWipeState = 'integrity_wipe_state';

  static bool _migrationDone = false;

  static bool get _hiveReady {
    if (!HiveService.isInitialized) return false;
    try {
      // Touch the secure-settings accessor; throws if the box is not open.
      HiveService.readSecureSetting('__failure_journal_probe__');
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Run once: lift any legacy SharedPreferences values into encrypted Hive,
  /// then remove the plaintext copies.
  static Future<void> _ensureMigrated() async {
    if (_migrationDone) return;
    if (!_hiveReady) return; // migrate only when Hive is open
    _migrationDone = true;

    final alreadyHaveInHive =
        HiveService.readSecureSetting(_keyRetryCount) != null ||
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

  // ── Storage helpers (Hive when ready, SharedPreferences otherwise) ──

  static Future<Object?> _readRaw(String key) async {
    if (_hiveReady) {
      return HiveService.readSecureSetting(key);
    }
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(key)) return null;
    // SharedPreferences exposes typed getters that throw on mismatched types,
    // so probe for int first (via try) before falling back to string.
    try {
      final asInt = prefs.getInt(key);
      if (asInt != null) return asInt;
    } catch (_) {
      // Not an int — fall through to string lookup.
    }
    try {
      return prefs.getString(key);
    } catch (_) {
      return null;
    }
  }

  static Future<void> _writeRaw(String key, Object? value) async {
    if (_hiveReady) {
      await HiveService.writeSecureSetting(key, value);
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    if (value == null) {
      await prefs.remove(key);
    } else if (value is int) {
      await prefs.setInt(key, value);
    } else {
      await prefs.setString(key, value.toString());
    }
  }

  static Future<void> _delete(String key) => _writeRaw(key, null);

  // ── Public API ─────────────────────────────────────────────────────

  static Future<void> recordFailure(String type) async {
    await _ensureMigrated();
    final current = await _readRaw(_keyRetryCount);
    final count = (current is int)
        ? current
        : (current is num ? current.toInt() : 0);
    await _writeRaw(_keyRetryCount, count + 1);
    await _writeRaw(_keyLastFailureType, type);
    await _writeRaw(_keyLastFailureTime, DateTime.now().toIso8601String());
  }

  static Future<void> reset() async {
    await _ensureMigrated();
    await _delete(_keyRetryCount);
    await _delete(_keyLastFailureType);
    await _delete(_keyLastFailureTime);
  }

  static Future<int> getRetryCount() async {
    await _ensureMigrated();
    final raw = await _readRaw(_keyRetryCount);
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    return 0;
  }

  static Future<String?> getLastFailureType() async {
    await _ensureMigrated();
    final raw = await _readRaw(_keyLastFailureType);
    return raw is String ? raw : null;
  }

  static Future<void> setWipeState(String state) async {
    await _ensureMigrated();
    await _writeRaw(_keyWipeState, state);
  }

  static Future<String?> getWipeState() async {
    await _ensureMigrated();
    final raw = await _readRaw(_keyWipeState);
    return raw is String ? raw : null;
  }
}
