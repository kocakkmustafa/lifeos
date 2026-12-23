import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/storage/owned_box.dart';

/// L2-018: the records of one [scope] in an [OwnedBox], with the ids of the
/// records as keys. It stays with its scope: work begun for one account is
/// finished for that account.
class OwnedView<E> {
  const OwnedView(this._store, this.scope);

  final OwnedBox<E> _store;
  final String scope;

  Box<E> get _box => _store.openBox;

  bool get isOpen => Hive.isBoxOpen(_store.name);

  Future<void> open() => _store.open();

  /// Id and key in the box. A bare record counts for the one who owns those,
  /// unless it has a newer version.
  Map<String, Object> get _keys {
    final box = _box;
    final prefix = OwnedBox.key(scope, '');
    final keys = <String, Object>{};
    final bare = <Object>[];
    for (final Object k in box.keys) {
      final named = OwnedBox.isBare(k) ? _store.scopedKey?.call(k) : null;
      if (named != null) {
        if (named.startsWith(prefix)) {
          keys.putIfAbsent(named.substring(prefix.length), () => k);
        }
      } else if (_store.isBareRecord(k)) {
        bare.add(k);
      } else if ('$k'.startsWith(prefix) && !'$k'.endsWith('::aside')) {
        keys['$k'.substring(prefix.length)] = k;
      }
    }
    if (bare.isNotEmpty && OwnedBox.ownsBare(scope)) {
      for (final k in bare) {
        keys.putIfAbsent('$k', () => k);
      }
    }
    return keys;
  }

  Iterable<String> get keys => _keys.keys;

  Iterable<E> get values => records.values;

  Map<String, E> get records {
    final box = _box;
    return {
      for (final MapEntry(key: id, value: k) in _keys.entries) id: ?box.get(k),
    };
  }

  E? get(String id) => _store.get(scope, id);

  bool containsKey(String id) => get(id) != null;

  Future<void> put(String id, E value) => _store.put(scope, id, value);

  Future<void> delete(String id) => _store.remove(scope, id);

  /// Every change of the box, also one of somebody else: read again.
  Stream<BoxEvent> watch() => _box.watch();
}
