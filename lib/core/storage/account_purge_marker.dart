import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Which account's records are still being erased on this device (L2-021).
///
/// Written once the server confirmed the account deletion and BEFORE the first
/// local deletion; removed after the last local step. It lives outside Hive
/// and the databases, so every start can read it, and it holds the account id
/// only: the purge is owner-targeted and needs its exact target.
abstract final class AccountPurgeMarker {
  @visibleForTesting
  static const String key = 'account_purge_pending_user';

  /// Never throws: without a marker the running purge still goes on, only an
  /// interruption would not be finished by the next start.
  static Future<void> write(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (await prefs.setString(key, userId)) return;
    } catch (_) {}
    debugPrint('Account purge: marker not stored');
  }

  static Future<String?> read() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final value = prefs.get(key);
      return value is String && value.isNotEmpty ? value : null;
    } catch (_) {
      return null;
    }
  }

  /// Never throws: a marker that stays repeats a purge that finds nothing.
  static Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(key);
    } catch (_) {}
  }
}
