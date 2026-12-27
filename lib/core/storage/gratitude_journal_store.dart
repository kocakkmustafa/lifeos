import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/security/ios_simulator_keychain.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';

/// Owns the existing device-local journal namespace in both storage formats.
/// No account attribution or key migration is inferred for these legacy rows.
class GratitudeJournalStore {
  const GratitudeJournalStore({this._secure = secureStorage});

  static const _prefix = 'gratitude_';

  /// The key store options of the journal lines; the transfer package reads
  /// and writes them with the same options (L2-050).
  static const secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: false),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  final FlutterSecureStorage _secure;

  /// iOS Simulator DEBUG fallback (LIFE-QA-09): unsigned simulator builds have
  /// no keychain entitlement (-34018). Only while the shared gate is true the
  /// journal lives in this process memory (never disk); otherwise unchanged.
  static final Map<String, String> _simMemory = {};

  @visibleForTesting
  static void resetSimMemory() => _simMemory.clear();

  Future<bool> _sim() => iosSimulatorKeychainUnavailable(_secure);

  Future<String?> _read(String key) async =>
      await _sim() ? _simMemory[key] : await _secure.read(key: key);

  Future<void> _write(String key, String value) async {
    if (await _sim()) {
      _simMemory[key] = value;
      return;
    }
    await _secure.write(key: key, value: value);
  }

  String _key(String day, int line) => '$_prefix${day}_l$line';

  Future<List<String>> readDay(String day) => BackupLifecycle.run((
    operation,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    operation.checkCurrent();
    final result = <String>[];
    for (var line = 1; line <= 3; line++) {
      final key = _key(day, line);
      final legacy = prefs.getString(key);
      final current = await _read(key);
      operation.checkCurrent();
      // Preserve newer secure entries; only fill a genuinely absent value.
      if (current == null && legacy != null) {
        await _write(key, legacy);
        operation.checkCurrent();
      }
      if (legacy != null) {
        final removed = await prefs.remove(key);
        operation.checkCurrent();
        if (!removed) throw StateError('Journal migration did not complete');
      }
      result.add(current ?? legacy ?? '');
    }
    return result;
  });

  Future<void> writeDay(String day, List<String> values) {
    if (values.length != 3) throw ArgumentError('Expected three journal lines');
    final snapshot = List<String>.unmodifiable(values);
    return BackupLifecycle.run((operation) async {
      for (var index = 0; index < snapshot.length; index++) {
        operation.checkCurrent();
        await _write(_key(day, index + 1), snapshot[index].trim());
        operation.checkCurrent();
      }
    });
  }

  /// Called only inside a wipe, after its existing readers/writers drain.
  /// Includes every date and both formats, without deleting unrelated keys.
  Future<void> deleteAll() async {
    if (!BackupLifecycle.isWiping) {
      throw StateError('Journal erasure requires a wipe boundary');
    }
    if (await _sim()) {
      _simMemory.removeWhere((key, _) => key.startsWith(_prefix));
      await _erasePrefs();
      return;
    }
    final secureEntries = await _secure.readAll();
    for (final key in [
      ...secureEntries.keys.where((key) => key.startsWith(_prefix)),
    ]) {
      await _secure.delete(key: key);
    }
    await _erasePrefs();
    final prefs = await SharedPreferences.getInstance();
    // A platform returning success without removing bytes is not a wipe receipt.
    final remaining = await _secure.readAll();
    await prefs.reload();
    if (remaining.keys.any((key) => key.startsWith(_prefix)) ||
        prefs.getKeys().any((key) => key.startsWith(_prefix))) {
      throw StateError('Journal erasure did not complete');
    }
  }

  Future<void> _erasePrefs() async {
    final prefs = await SharedPreferences.getInstance();
    for (final key in [
      ...prefs.getKeys().where((key) => key.startsWith(_prefix)),
    ]) {
      if (!await prefs.remove(key)) {
        throw StateError('Journal erasure did not complete');
      }
    }
  }
}

/// L2-026: lines written before the encrypted storage lie as readable text in
/// the preferences, which are part of the iPhone's own backup. They used to
/// move only when their day was opened; now every day moves at the start.
extension GratitudeJournalMigration on GratitudeJournalStore {
  Future<void> migrateAllDays() async {
    if (await _sim()) return; // memory only there: nothing may move
    final prefs = await SharedPreferences.getInstance();
    final line = RegExp('^${GratitudeJournalStore._prefix}(.+)_l[1-3]\$');
    final days = {
      for (final key in prefs.getKeys()) ?line.firstMatch(key)?.group(1),
    };
    for (final day in days) {
      try {
        try {
          await readDay(day);
        } on BackupOperationCancelled {
          // The session was restored meanwhile. Once more; a wipe refuses it.
          await readDay(day);
        }
      } catch (e) {
        // The readable line stays until it is stored; next start tries again.
        debugPrint('GratitudeJournalStore: move deferred: ${e.runtimeType}');
      }
    }
  }
}
