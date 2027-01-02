import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/capture_erase_intents.dart';
import 'package:lifeos/core/storage/owned_box.dart';

/// L2-018: bloodwork rows keep their owner ([OwnedBox]).
class BloodworkEntryStore {
  BloodworkEntryStore._();

  static const String boxName = 'bloodwork_entries';

  static final store = OwnedBox<Map>(
    boxName,
    openEncrypted: () => EncryptedBoxOpener.open<Map>(boxName),
    claimUnit: 'bloodwork',
    beforeMove: _finishGuestErasures,
    beforePut: (scope, _, _) => HealthValueConsent.check(scope),
  );

  /// Its caller asks for the consent; without it nothing is saved.
  static Future<void> save(
    String scope,
    String id,
    Map<String, dynamic> row,
  ) async {
    final box = await store.open();
    HealthValueConsent.check(scope);
    await box.put(OwnedBox.key(scope, id), row);
  }

  /// Rows of [scope] only.
  static Future<List<Map<String, dynamic>>> read(String scope) async {
    final box = await store.open();
    final bare = OwnedBox.ownsBare(scope);
    return [
      for (final k in box.keys)
        if ('$k'.startsWith('$scope::') ||
            (bare &&
                OwnedBox.isBare(k) &&
                !box.containsKey(OwnedBox.key(scope, '$k'))))
          Map<String, dynamic>.from(box.get(k)!),
    ];
  }

  /// Removes one row of [scope] and returns it; null when [scope] has none.
  static Future<Map<dynamic, dynamic>?> remove(String scope, String id) async {
    final box = await store.open();
    return store.serial(box, () async {
      final keys = [
        OwnedBox.key(scope, id),
        if (OwnedBox.isBare(id) && OwnedBox.ownsBare(scope)) id,
      ].where(box.containsKey).toList();
      if (keys.isEmpty) return null;
      final row = box.get(keys.first);
      await store.leaving(scope, id);
      await box.deleteAll(keys);
      return row;
    });
  }

  /// Rows the guest was already deleting are removed, not moved. False when
  /// that cannot be read yet: try again later.
  static Future<bool> _finishGuestErasures(Box<Map> box) async {
    const guest = ScopeService.guestScope;
    final pending = CaptureEraseIntents.pendingNow(guest);
    if (pending == null) return false;
    for (final id in [for (final x in pending) ?x.entryId]) {
      await box.deleteAll([OwnedBox.key(guest, id), id]);
    }
    return true;
  }

  /// See [OwnedBox.deleteScope].
  static Future<int> deleteScope(String scope) => store.deleteScope(scope);
}
