import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/resync_backup_store.dart';
import 'package:lifeos/core/storage/today_focus_box.dart';

/// Boxes with one entry per person, whose key is the person: they show that
/// somebody else used this phone.
abstract final class OnePerPersonBoxes {
  static const names = {
    TodayFocusBox.boxName,
    ResyncBackupStore.boxName,
    HiveService.restoreIntentBoxName,
  };

  /// Opens those that are on the disk: an entry in a closed box would be
  /// neither erased nor seen. Unreadable or unregistered ones stay closed.
  static Future<void> open() async {
    Future<void> attempt(
      Future<bool> exists,
      String name,
      Future<void> Function() open,
    ) async {
      try {
        if (await exists && await EncryptedBoxOpener.isCommitted(name)) {
          await open();
        }
      } catch (error) {
        debugPrint('OnePerPersonBoxes: not opened (${error.runtimeType})');
      }
    }

    await attempt(
      Hive.boxExists(TodayFocusBox.boxName),
      TodayFocusBox.boxName,
      () => EncryptedBoxOpener.open<dynamic>(TodayFocusBox.boxName),
    );
    await attempt(
      Hive.boxExists(ResyncBackupStore.boxName),
      ResyncBackupStore.boxName,
      () => EncryptedBoxOpener.open<dynamic>(ResyncBackupStore.boxName),
    );
    await attempt(
      Hive.boxExists(HiveService.restoreIntentBoxName),
      HiveService.restoreIntentBoxName,
      () => EncryptedBoxOpener.open<Map>(HiveService.restoreIntentBoxName),
    );
  }

  /// An entry of an account? The guest area does not count: its records are
  /// asked for where they are. A box on the disk that is not open counts as
  /// "yes".
  static Future<bool> holdAccounts() async {
    bool account(Iterable<dynamic> keys) =>
        keys.any((k) => k != ScopeService.guestScope);
    return (Hive.isBoxOpen(TodayFocusBox.boxName)
            ? account(Hive.box<dynamic>(TodayFocusBox.boxName).keys)
            : await Hive.boxExists(TodayFocusBox.boxName)) ||
        (Hive.isBoxOpen(ResyncBackupStore.boxName)
            ? account(Hive.box<dynamic>(ResyncBackupStore.boxName).keys)
            : await Hive.boxExists(ResyncBackupStore.boxName)) ||
        (Hive.isBoxOpen(HiveService.restoreIntentBoxName)
            ? account(Hive.box<Map>(HiveService.restoreIntentBoxName).keys)
            : await Hive.boxExists(HiveService.restoreIntentBoxName));
  }
}
