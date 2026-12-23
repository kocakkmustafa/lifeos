import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/storage/owned_box.dart';
import 'package:lifeos/core/storage/scope_key_move.dart';

/// L2-018: health records (stress answers, medicines, routines, plans,
/// programs, readings, records of a day) keep their owner.
abstract final class HealthRecordsStore {
  static const String boxName = 'health_v2_cache';

  static final store = OwnedBox<Map>(
    boxName,
    openEncrypted: () => EncryptedBoxOpener.open<Map>(boxName),
    claimUnit: 'healthRecords',
    combine: joinLists,
  );

  /// `{'list': [...]}` of both: entries of [own] first, then those only [bare]
  /// has. Another shape, or another version of one entry: [own] wins.
  static ({Map joined, bool whole}) joinLists(Map own, Map bare) {
    final a = own['list'];
    final b = bare['list'];
    if (a is! List || b is! List || own.length > 1 || bare.length > 1) {
      return (joined: own, whole: false);
    }
    Object? id(Object? e) => e is Map ? e['id'] : null;
    final joined = [...a];
    var whole = true;
    for (final e in b) {
      if (a.any((x) => ScopeKeyMove.deepEq(x, e))) continue;
      if (id(e) != null && a.any((x) => id(x) == id(e))) {
        whole = false;
      } else {
        joined.add(e);
      }
    }
    return (joined: {'list': joined}, whole: whole);
  }
}
