import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/storage/owned_box.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';

/// L2-225: who wrote what lies in a place of the phone that names no owner (a
/// gratitude line, the mentor's manner). Beside each owner stands the name of
/// the place and a digest of what they put there, never the text. An erase of
/// that owner takes a place only while it still holds exactly that, and
/// nobody else put the same there. What has no mark (written by an earlier
/// version) belongs to nobody known and stays.
///
/// The marks lie in the owner's own part of [PersonalMetaBox]: they move with
/// the guest's records into the first account and go with the owner's.
abstract final class OwnMarks {
  static const key = 'own_marks';

  static String digest(String place, String value) =>
      sha256.convert(utf8.encode(jsonEncode([place, value]))).toString();

  static Map<String, String> _of(Object? raw) => {
    if (raw is Map)
      for (final e in raw.entries)
        if (e.value case final String v) '${e.key}': v,
  };

  /// A place changed from one's own [before] to [now] names both: a write that
  /// fails or is cut leaves the first one there, still one's own.
  static String changed(String before, String now) => '$before $now';

  /// Perhaps one's own, perhaps an undo of somebody else's: enough to keep it
  /// when they are erased, too little to take it with oneself.
  static String perhaps(String digest) => '?$digest';

  /// Does [mark] say that what gives [digest] is one's own?
  static bool names(String? mark, String digest) =>
      mark?.split(' ').contains(digest) ?? false;

  /// The marks of [scope]; none while the box is not open.
  static Map<String, String> of(String scope) =>
      _of(PersonalMetaBox.read(scope: scope)[key]);

  /// Does anybody but [scope] have the mark [digest] at [place]?
  static bool othersHave(String scope, String place, String digest) {
    if (!Hive.isBoxOpen(PersonalMetaBox.boxName)) return false;
    final box = PersonalMetaBox.store.openBox;
    return box.keys.any(
      (k) =>
          '$k' != OwnedBox.key(scope, key) &&
          '$k'.contains('::$key') &&
          (_of(box.get(k))[place]?.split(' ') ?? const []).any(
            (d) => d == digest || d == '?$digest',
          ),
    );
  }

  /// May an erase of [scope], whose mark there is [mark], take the [value]
  /// that stands at [place] now? Only when [scope] put exactly that there and
  /// nobody else did too. A mark can name two values: asked is always the one
  /// that stands there.
  static bool onlyOwn(String scope, String place, String value, String? mark) {
    final now = digest(place, value);
    return names(mark, now) && !othersHave(scope, place, now);
  }

  static Future<void> _tail = Future.value();

  /// Sets ([value]) or takes away (null) marks of [scope]. Never throws: a
  /// place without its mark is only left standing by an erase.
  static Future<void> note(String scope, Map<String, String?> changes) {
    if (changes.isEmpty) return Future.value();
    return _tail = _tail.then((_) async {
      try {
        if (!await PersonalMetaBox.ensureOpen()) return;
        final before = of(scope);
        final next = {...before};
        for (final MapEntry(:key, :value) in changes.entries) {
          value == null ? next.remove(key) : next[key] = value;
        }
        if (mapEquals(before, next)) return;
        if (next.isEmpty) {
          // An empty entry would count as records of [scope].
          await PersonalMetaBox.store.leaving(scope, key);
          await PersonalMetaBox.store.openBox.delete(OwnedBox.key(scope, key));
          return;
        }
        await PersonalMetaBox.write({key: next}, scope: scope);
      } catch (e) {
        debugPrint('OwnMarks: not noted: ${e.runtimeType}');
      }
    });
  }

  /// For an erase of [scope]: its marks, read from the disk if need be.
  /// Throws when they are there and cannot be read.
  static Future<Map<String, String>> forErase(String scope) async {
    if (!await PersonalMetaBox.store.exists()) return const {};
    await PersonalMetaBox.store.open();
    return of(scope);
  }
}
