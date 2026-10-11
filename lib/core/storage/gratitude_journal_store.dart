import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/storage/backup_lifecycle.dart';

/// Owns the existing device-local journal namespace in both storage formats.
/// No account attribution or key migration is inferred for these legacy rows.
class GratitudeJournalStore {
  const GratitudeJournalStore();

  static const _prefix = 'gratitude_';
  static const _secure = FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: false),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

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
      final current = await _secure.read(key: key);
      operation.checkCurrent();
      // Preserve newer secure entries; only fill a genuinely absent value.
      if (current == null && legacy != null) {
        await _secure.write(key: key, value: legacy);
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
        await _secure.write(
          key: _key(day, index + 1),
          value: snapshot[index].trim(),
        );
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
    final secureEntries = await _secure.readAll();
    for (final key in secureEntries.keys.where(
      (key) => key.startsWith(_prefix),
    )) {
      await _secure.delete(key: key);
    }
    final prefs = await SharedPreferences.getInstance();
    for (final key in prefs.getKeys().where((key) => key.startsWith(_prefix))) {
      if (!await prefs.remove(key)) {
        throw StateError('Journal erasure did not complete');
      }
    }
    // A platform returning success without removing bytes is not a wipe receipt.
    final remaining = await _secure.readAll();
    await prefs.reload();
    if (remaining.keys.any((key) => key.startsWith(_prefix)) ||
        prefs.getKeys().any((key) => key.startsWith(_prefix))) {
      throw StateError('Journal erasure did not complete');
    }
  }
}
