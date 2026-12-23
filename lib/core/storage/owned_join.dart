import 'package:lifeos/core/storage/scope_key_move.dart';

/// L2-018: joins a bare value with a different one of its owner. The entries of
/// `own` win; `whole` is false when a part of `bare` is not in `joined`.
abstract final class OwnedJoin {
  /// Entries of [own] first, then those only [bare] has (by `id`).
  static ({List<dynamic> joined, bool whole}) lists(List own, List bare) {
    Object? id(Object? e) => e is Map ? e['id'] : null;
    final joined = <dynamic>[...own];
    var whole = true;
    for (final e in bare) {
      if (own.any((x) => ScopeKeyMove.deepEq(x, e))) continue;
      if (id(e) != null && own.any((x) => id(x) == id(e))) {
        whole = false;
      } else {
        joined.add(e);
      }
    }
    return (joined: joined, whole: whole);
  }

  /// Lists by [lists], maps by their keys; of any other value [own] stays.
  static ({dynamic joined, bool whole}) values(dynamic own, dynamic bare) {
    if (own is List && bare is List) return lists(own, bare);
    if (own is Map && bare is Map) {
      return (
        joined: {...bare, ...own},
        whole: bare.keys.every(
          (k) => !own.containsKey(k) || ScopeKeyMove.deepEq(own[k], bare[k]),
        ),
      );
    }
    return (joined: own, whole: false);
  }
}
