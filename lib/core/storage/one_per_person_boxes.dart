import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';

/// Boxes with one entry per person, whose key is the person: they show that
/// somebody else used this phone.
abstract final class OnePerPersonBoxes {
  // Written out, so that the box inventories can read them in the source; a
  // test holds them equal to the names of the classes that own the boxes.
  static const String _focusBox = 'today_focus';
  static const String _resyncBox = 'resync_backups';
  static const String _intentBox = 'restore_intent_v1';

  static const names = {_focusBox, _resyncBox, _intentBox};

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
      Hive.boxExists(_focusBox),
      _focusBox,
      () => EncryptedBoxOpener.open<dynamic>(_focusBox),
    );
    await attempt(
      Hive.boxExists(_resyncBox),
      _resyncBox,
      () => EncryptedBoxOpener.open<dynamic>(_resyncBox),
    );
    await attempt(
      Hive.boxExists(_intentBox),
      _intentBox,
      () => EncryptedBoxOpener.open<Map>(_intentBox),
    );
  }

  /// One that is on the disk and did not open may still hold an entry of
  /// whoever is erased: the erase must not count as done.
  static Future<bool> anyUnread() async {
    for (final name in names) {
      // The staging file of the encrypted opener holds an entry too.
      if (!Hive.isBoxOpen(name) &&
          (await Hive.boxExists(name) ||
              await Hive.boxExists('${name}__enc'))) {
        return true;
      }
    }
    return false;
  }

  /// An entry of an account other than [scope]? The guest area does not count:
  /// its records are asked for where they are. A box on the disk that is not
  /// open counts as "yes".
  static Future<bool> holdOtherAccounts(String scope) async {
    bool account(Iterable<dynamic> keys) =>
        keys.any((k) => k != ScopeService.guestScope && k != scope);
    return (Hive.isBoxOpen(_focusBox)
            ? account(Hive.box<dynamic>(_focusBox).keys)
            : await Hive.boxExists(_focusBox)) ||
        (Hive.isBoxOpen(_resyncBox)
            ? account(Hive.box<dynamic>(_resyncBox).keys)
            : await Hive.boxExists(_resyncBox)) ||
        (Hive.isBoxOpen(_intentBox)
            ? account(Hive.box<Map>(_intentBox).keys)
            : await Hive.boxExists(_intentBox));
  }
}
