import 'package:flutter/foundation.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Which accounts' records are still being erased on this device (L2-021).
///
/// Written once the server confirmed the account deletion and BEFORE the first
/// local deletion; removed after the last local step. It lives outside Hive
/// and the databases, so every start can read it, and it holds account ids
/// only: the purge is owner-targeted and needs its exact target.
abstract final class AccountPurgeMarker {
  @visibleForTesting
  static const String key = 'account_purge_pending_user';

  /// One id per line. A deletion that is still open keeps its line when
  /// another account on this device is deleted.
  static Future<void> _store(SharedPreferences prefs, List<String> ids) async {
    final stored = ids.isEmpty
        ? await prefs.remove(key)
        : await prefs.setString(key, ids.join('\n'));
    if (!stored) throw StateError('marker not stored');
  }

  /// The guest space is no account and never a target.
  static List<String> _ids(SharedPreferences prefs) {
    final value = prefs.get(key);
    if (value is! String) return const [];
    return [
      for (final id in value.split('\n'))
        if (id.isNotEmpty && id != ScopeService.guestScope) id,
    ];
  }

  /// Never throws: without a marker the running purge still goes on, only an
  /// interruption would not be finished by the next start.
  static Future<void> write(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await _store(prefs, {..._ids(prefs), userId}.toList());
    } catch (_) {
      debugPrint('Account purge: marker not stored');
    }
  }

  static Future<List<String>> readAll() async {
    try {
      return _ids(await SharedPreferences.getInstance());
    } catch (_) {
      return const [];
    }
  }

  /// Never throws: a marker that stays repeats a purge that finds nothing.
  static Future<void> clear(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await _store(prefs, _ids(prefs)..remove(userId));
    } catch (_) {}
  }
}
