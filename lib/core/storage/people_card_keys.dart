import 'package:hive_ce/hive.dart';

/// L2-083 — keys of the people cards in the main box: one per owner
/// (`<scope>::people_cards_v1`). The old bare key of one device has no owner
/// and stays as it was: never read for an account, never dropped.
abstract final class PeopleCardKeys {
  static const legacyKey = 'people_cards_v1';

  static String keyOf(String scope) => '$scope::$legacyKey';

  /// A people key: the bare one of the device or one of an owner.
  static bool isPeopleKey(Object? k) {
    final t = k.toString();
    return t == legacyKey || t.endsWith('::$legacyKey');
  }

  /// Export filter of the main box: a people key goes out only when it is
  /// [scope]'s; the bare key and other owners' cards never.
  static bool ownedBy(String scope, Object? k) =>
      !isPeopleKey(k) || k.toString() == keyOf(scope);

  /// Erases the cards of [scope]; the bare key and other owners' cards stay.
  static Future<int> deleteScope(Box<dynamic> box, String scope) async {
    final key = keyOf(scope);
    if (!box.containsKey(key)) return 0;
    await box.delete(key);
    if (box.containsKey(key)) throw StateError('people cards survived');
    return 1;
  }
}
