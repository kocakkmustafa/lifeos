import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/storage/hive_service.dart';

/// Tracks integrity / DB-open failures and wipe state.
///
/// Failure details live in the encrypted `secure_settings` Hive box when
/// Hive is initialised. The content-free wipe marker always lives outside
/// Hive, in SharedPreferences, so deleting Hive cannot lose a pending recovery.
/// Because
/// this journal is also the place where DB-open failures are recorded, we
/// transparently fall back to SharedPreferences whenever Hive is not yet
/// available (cold start, test harness, or post-corruption recovery loop).
/// A lazy migration runs on the first access after a Hive-backed run: any
/// legacy failure-detail entries are copied into Hive and then wiped.
class FailureJournal {
  static const _keyRetryCount = 'integrity_retry_count';
  static const _keyLastFailureType = 'integrity_last_failure_type';
  static const _keyLastFailureTime = 'integrity_last_failure_time';
  static const wipeStatePreferenceKey = 'integrity_wipe_state';
  static const _keyWipeState = wipeStatePreferenceKey;

  /// Content-free counter; outside Hive because Hive itself may be the part
  /// that does not open.
  static const _keyStuckStarts = 'integrity_stuck_starts';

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

    if (legacyCount == null && legacyType == null && legacyTime == null) {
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

  /// One more app start that ended in a fault which may be permanent (L2-013);
  /// different such faults count together.
  /// Returns how many there were since the last good start; 0 when unknown.
  static Future<int> recordStuckStart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final seen = prefs.get(_keyStuckStarts);
      final count = (seen is int ? seen : 0) + 1;
      return await prefs.setInt(_keyStuckStarts, count) ? count : 0;
    } catch (_) {
      return 0;
    }
  }

  static Future<void> clearStuckStarts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.containsKey(_keyStuckStarts)) {
        await prefs.remove(_keyStuckStarts);
      }
    } catch (_) {
      // Best effort: the next good start clears it.
    }
  }

  static Future<void> setWipeState(String state) async {
    // This content-free recovery marker must survive deletion of Hive itself.
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(_keyWipeState, state)) {
      throw StateError('Recovery marker was not persisted');
    }
    await prefs.reload();
    if (prefs.get(_keyWipeState) != state) {
      throw StateError('Recovery marker readback failed');
    }
  }

  static Future<String?> getWipeState() async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.get(_keyWipeState);
    if (current is String) return current;
    // Adopt the old Hive-only marker before a recovery can delete that box.
    final raw = await _readRaw(_keyWipeState);
    if (raw is! String) return null;
    await setWipeState(raw);
    return raw;
  }
}
