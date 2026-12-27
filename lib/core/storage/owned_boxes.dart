import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/storage/bloodwork_entry_store.dart';
import 'package:lifeos/core/storage/health_records_store.dart';
import 'package:lifeos/core/storage/owned_archive_stores.dart';
import 'package:lifeos/core/storage/owned_box.dart';
import 'package:lifeos/core/storage/owned_record_stores.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/core/storage/user_profile_store.dart';

/// Every [OwnedBox] of the app: move, account deletion and export go through
/// this list.
abstract final class OwnedBoxes {
  static const names = <String>{
    BloodworkEntryStore.boxName,
    HealthRecordsStore.boxName,
    PersonalMetaBox.boxName,
    ...OwnedRecordStores.names,
    ...OwnedArchiveStores.names,
  };

  static final List<OwnedBox<dynamic>> all = [
    BloodworkEntryStore.store,
    HealthRecordsStore.store,
    PersonalMetaBox.store,
    ...OwnedRecordStores.all,
    ...OwnedArchiveStores.all,
  ];

  static OwnedBox<dynamic>? byName(String name) =>
      all.where((b) => b.name == name).firstOrNull;

  /// The keys of the open box [name] with keys by scope.
  static Iterable<dynamic> keysOf(String name) =>
      byName(name)?.openKeys ??
      (name == UserProfileStore.boxName
              ? Hive.box<dynamic>(name)
              : Hive.box<Map>(name))
          .keys;

  /// Does the open box [name] with keys by scope hold a record of anybody
  /// but [scope]? Each store reads its box with its own type; Hive refuses
  /// any other.
  static bool holdsOthers(String name, String scope) {
    final owned = byName(name);
    return keysOf(name).any(
      (k) =>
          '$k'.contains('::') && !'$k'.startsWith('$scope::') ||
          (owned?.isBareOfOthers(k, scope) ?? false),
    );
  }

  static Future<void> adopt(bool ready, void Function() notify) async {
    if (!ready) return;
    // The start waits for this: the disk is asked for all boxes at once.
    final onDisk = await Future.wait([
      for (final box in all)
        box.exists().then<bool?>((v) => v, onError: (Object _) => null),
    ]);
    for (final (i, box) in all.indexed) {
      await box.adopt(ready, notify, onDisk: onDisk[i]);
    }
  }

  /// Export: is [key] of box [name] a bare key that belongs to [scope] or to
  /// the device?
  static bool isOwnBare(String name, Object? key, String scope) {
    final box = byName(name);
    return box != null &&
        OwnedBox.isBare(key) &&
        !box.isBareOfOthers(key, scope);
  }
}
