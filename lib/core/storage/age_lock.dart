import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/storage/hive_service.dart';

/// The age lock (LIFE-036) as other parts of the app ask for it: while it
/// holds, only export, sign-in and deletion are open, nothing is synchronised
/// and no record changes its owner.
abstract final class AgeLock {
  /// [meta]: the device-wide `app_meta` map; null while storage is closed.
  static bool holds(Map<String, dynamic>? meta) =>
      meta?['ageDeclaration'] == 'under18';

  /// There only between an erase of the whole phone and the next opening of
  /// the storage. It says that the lock held, and nothing about a person.
  static const String preferenceKey = 'age_lock_kept';

  /// Before an account deletion erases the whole phone, the age declaration
  /// included. Throws when it cannot be noted: then nothing is erased yet.
  /// Never takes a note back, so a repeated erase keeps an earlier one.
  static Future<void> keepOverErase() async {
    if (!holds(HiveService.readAppMeta())) return;
    final prefs = await SharedPreferences.getInstance();
    final written = await prefs.setBool(preferenceKey, true);
    await prefs.reload();
    if (!written || prefs.getBool(preferenceKey) != true) {
      throw StateError('The age lock was not noted');
    }
  }

  /// At every start, once the storage is open and an interrupted erase is
  /// finished: the lock is there again before the first screen, then the note
  /// goes. Ended in between, the next start does the same.
  static Future<void> restoreAfterErase() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(preferenceKey)) return;
    if (!holds(HiveService.readAppMeta())) {
      await HiveService.writeAgeDeclaration('under18');
    }
    await prefs.remove(preferenceKey);
  }
}
