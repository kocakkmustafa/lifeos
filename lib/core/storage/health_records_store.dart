import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/storage/owned_box.dart';
import 'package:lifeos/core/storage/owned_join.dart';

/// L2-018: health records (stress answers, medicines, routines, plans,
/// programs, readings, records of a day) keep their owner.
abstract final class HealthRecordsStore {
  static const String boxName = 'health_v2_cache';

  static final store = OwnedBox<Map>(
    boxName,
    openEncrypted: () => EncryptedBoxOpener.open<Map>(boxName),
    claimUnit: 'healthRecords',
    combine: joinLists,
    beforePut: _check,
  );

  /// Before [value] is saved under [key] of [scope]: a new or changed element
  /// of its list is a health value and needs the consent (asked here when it is
  /// missing; [HealthValueNotAllowed] without it). A list that only got shorter
  /// needs none. Called before the write starts, never inside it.
  static Future<void> consentTo(String scope, String key, Map value) async {
    if (_isNew(scope, store.get(scope, key), value)) {
      await HealthValueConsent.require(scope);
    }
  }

  /// The same at the write itself, for one that did not ask.
  static void _check(String scope, Map? before, Map value) {
    if (_isNew(scope, before, value)) HealthValueConsent.check(scope);
  }

  static bool _isNew(String scope, Map? before, Map value) =>
      HealthValueConsent.blocks(scope) &&
      HealthValueConsent.addsTo(before?['list'], value['list']);

  /// `{'list': [...]}` of both, joined by [OwnedJoin.lists].
  static ({Map joined, bool whole}) joinLists(Map own, Map bare) {
    final a = own['list'];
    final b = bare['list'];
    if (a is! List || b is! List || own.length > 1 || bare.length > 1) {
      return (joined: own, whole: false);
    }
    final (:joined, :whole) = OwnedJoin.lists(a, b);
    return (joined: {'list': joined}, whole: whole);
  }
}
