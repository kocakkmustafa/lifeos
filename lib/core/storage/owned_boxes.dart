import 'package:lifeos/core/storage/bloodwork_entry_store.dart';
import 'package:lifeos/core/storage/health_records_store.dart';
import 'package:lifeos/core/storage/owned_box.dart';

/// Every [OwnedBox] of the app: move, account deletion and export go through
/// this list.
abstract final class OwnedBoxes {
  static const names = <String>{
    BloodworkEntryStore.boxName,
    HealthRecordsStore.boxName,
  };

  static final List<OwnedBox<dynamic>> all = [
    BloodworkEntryStore.store,
    HealthRecordsStore.store,
  ];

  static OwnedBox<dynamic>? byName(String name) =>
      all.where((b) => b.name == name).firstOrNull;

  static Future<void> adopt(bool ready, void Function() notify) async {
    for (final box in all) {
      await box.adopt(ready, notify);
    }
  }

  /// Export: is [key] of box [name] a bare key that belongs to [scope]?
  static bool isOwnBare(String name, Object? key, String scope) =>
      names.contains(name) && OwnedBox.isBare(key) && OwnedBox.ownsBare(scope);
}
