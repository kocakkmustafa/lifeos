// Values of the old store that hold several records under one key (L2-045):
// a diary, the people, the lists of body values. Each entry is a record of
// its own there, so an entry the list no longer has stays in the copy until
// its own deletion is known and over, as a record with its own key does. And
// a row its table only marks as deleted, which can lose its words with it.
import 'package:lifeos/core/storage/health_records_store.dart';
import 'package:lifeos/core/storage/people_card_keys.dart';
import 'package:lifeos/data/repositories/tracker_hive_executor.dart';
import 'package:lifeos/data/repositories/write/body_record_writes.dart';

abstract final class LegacyEntryLists {
  static final _keys = {
    PeopleCardKeys.boxName: {
      TrackerHiveExecutor.journalListId,
      PeopleCardKeys.legacyKey,
    },
    HealthRecordsStore.boxName: BodyRecordHiveExecutor.lists,
  };

  /// Whether the value under [sourceRef] is such a list.
  static bool has(String sourceRef) {
    final [store, name, ...rest] = sourceRef.split('/');
    final key = rest.join('/');
    return store == 'hive' &&
        key.startsWith('s:') &&
        (_keys[name]?.contains(key.substring(2).split('::').last) ?? false);
  }

  /// Whose list it is, from its key; '' when the key names nobody.
  static String ownerRefOf(String sourceRef) {
    final key = sourceRef.split('/').skip(2).join('/').substring(2);
    final at = key.indexOf('::');
    if (at < 0) return '';
    final scope = key.substring(0, at);
    return scope == 'guest' ? scope : 'acct:$scope';
  }

  static List<Object?>? _listIn(Object? value) => switch (value) {
    final List<Object?> l => l,
    {'list': final List<Object?> l} => l,
    _ => null,
  };

  static Object? _idOf(Object? entry) => entry is Map ? entry['id'] : null;

  /// The ids of the entries of [value].
  static Set<String> ids(Object? value) => {
    for (final e in _listIn(value) ?? const [])
      if (_idOf(e) case final String id) id,
  };

  /// Whether [value] is a row that is only marked as deleted.
  static bool marked(String sourceRef, Object? value) =>
      sourceRef.startsWith('drift/') &&
      value is Map &&
      value['deleted_at'] != null;

  /// What the copy holds under [sourceRef] when the old store has [now] and
  /// the copy has [held]: [now] itself, unless a deletion would take
  /// something out of the copy before its time.
  static Object? heldOf(String sourceRef, Object? now, Object? held) {
    if (has(sourceRef)) return joined(now, held);
    return marked(sourceRef, now) && held is Map && held['deleted_at'] == null
        ? held
        : now;
  }

  /// [now] and behind it the entries only [held] still has. A value of
  /// another form is [now] as it is.
  static Object? joined(Object? now, Object? held) {
    final list = _listIn(now), before = _listIn(held);
    if (list == null || before == null) return now;
    final there = ids(now);
    final all = [
      ...list,
      for (final e in before)
        if (_idOf(e) case final String id when !there.contains(id)) e,
    ];
    if (all.length == list.length) return now;
    return now is Map ? {...now, 'list': all} : all;
  }
}
