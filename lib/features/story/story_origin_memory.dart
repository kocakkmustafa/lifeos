/// L2-063 — where each saved story record came from, kept per owner in the
/// personal meta of its scope (key [storyOriginsKey], encrypted box
/// `app_meta_personal`): another account on the same phone reads only its
/// own, a deleted account takes its entries with it.
library;

import 'package:lifeos/application/story/story_origin_store.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/domain/story/story_origin.dart';

/// Personal meta key: a map journal id -> [StoryOriginRef.toJson].
const String storyOriginsKey = 'story_origins';

/// The scope of an owner key ('guest' or 'acct:<scope>').
String storyScopeOf(String ownerRef) {
  if (ownerRef == 'guest') return 'guest';
  if (ownerRef.startsWith('acct:') && ownerRef.length > 5) {
    return ownerRef.substring(5);
  }
  throw ArgumentError.value(ownerRef, 'ownerRef', 'not an owner key');
}

/// Puts and forgets run one after another (read, change, write), so two
/// quick saves never lose one.
class PersonalMetaOriginStore implements StoryOriginStore {
  const PersonalMetaOriginStore({
    this.read = PersonalMetaBox.read,
    this.write = PersonalMetaBox.write,
  });

  /// [PersonalMetaBox.read]; tests give their own.
  final Map<String, dynamic> Function({String? scope}) read;

  /// [PersonalMetaBox.write]; tests give their own.
  final Future<void> Function(Map<String, dynamic> data, {String? scope}) write;

  static Future<void> _queue = Future<void>.value();

  Map<String, Object?> _stored(String scope) {
    final raw = read(scope: scope)[storyOriginsKey];
    return raw is Map
        ? {for (final e in raw.entries) e.key.toString(): e.value}
        : <String, Object?>{};
  }

  Future<void> _change(
    String ownerRef,
    void Function(Map<String, Object?> m) f,
  ) {
    final scope = storyScopeOf(ownerRef);
    final done = _queue.then((_) async {
      final m = _stored(scope);
      final before = Map<String, Object?>.of(m);
      f(m);
      if (_same(before, m)) return;
      await write({storyOriginsKey: m}, scope: scope);
    });
    // The queue goes on after a failure; the caller sees the failure.
    _queue = done.then<void>((_) {}, onError: (Object _) {});
    return done;
  }

  @override
  Future<void> put(String ownerRef, String journalId, StoryOriginRef ref) =>
      _change(ownerRef, (m) => m[journalId] = ref.toJson());

  @override
  Future<void> forget(String ownerRef, String journalId) =>
      _change(ownerRef, (m) => m.remove(journalId));

  @override
  Future<StoryOriginRef?> of(String ownerRef, String journalId) async {
    await _queue;
    return StoryOriginRef.fromJson(
      _stored(storyScopeOf(ownerRef))[journalId],
    );
  }
}

bool _same(Map<String, Object?> a, Map<String, Object?> b) {
  if (a.length != b.length) return false;
  for (final e in a.entries) {
    if (!b.containsKey(e.key) || '${b[e.key]}' != '${e.value}') return false;
  }
  return true;
}
