/// L2-063 — where each saved story record came from, kept per owner in the
/// personal meta of its scope (key [storyOriginsKey], encrypted box
/// `app_meta_personal`): another account on the same phone reads only its
/// own, a deleted account takes its entries with it.
library;

import 'package:hive_ce/hive.dart';
import 'package:lifeos/application/story/story_origin_store.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/domain/story/story_origin.dart';

/// Personal meta key. Value: `{'stories': {inputId: text}, 'refs': {journal
/// id: StoryOriginRef.toJson() without its story}}`: a story with five
/// records is kept once.
const String storyOriginsKey = 'story_origins';

/// The scope of an owner key ('guest' or 'acct:<scope>').
String storyScopeOf(String ownerRef) {
  if (ownerRef == 'guest') return 'guest';
  if (ownerRef.startsWith('acct:') && ownerRef.length > 5) {
    return ownerRef.substring(5);
  }
  throw ArgumentError.value(ownerRef, 'ownerRef', 'not an owner key');
}

/// Changes run one after another (read, change, write), so two quick saves
/// never lose one.
class PersonalMetaOriginStore implements StoryOriginStore {
  const PersonalMetaOriginStore({
    this.read = PersonalMetaBox.read,
    this.write = PersonalMetaBox.write,
    this.isOpen = _boxOpen,
  });

  /// [PersonalMetaBox.read]; tests give their own.
  final Map<String, dynamic> Function({String? scope}) read;

  /// [PersonalMetaBox.write]; tests give their own.
  final Future<void> Function(Map<String, dynamic> data, {String? scope}) write;

  /// Whether the box is open. Closed, a read gives nothing and a write after
  /// it would replace every entry: no change runs then.
  final bool Function() isOpen;

  static bool _boxOpen() => Hive.isBoxOpen(PersonalMetaBox.boxName);

  static Future<void> _queue = Future<void>.value();

  (Map<String, String>, Map<String, Map<String, Object?>>) _stored(
    String scope,
  ) {
    final raw = read(scope: scope)[storyOriginsKey];
    final stories = <String, String>{};
    final refs = <String, Map<String, Object?>>{};
    if (raw is Map) {
      final s = raw['stories'], r = raw['refs'];
      if (s is Map) {
        for (final e in s.entries) {
          if (e.value is String) stories['${e.key}'] = e.value as String;
        }
      }
      if (r is Map) {
        for (final e in r.entries) {
          if (e.value is Map) {
            refs['${e.key}'] = Map<String, Object?>.from(e.value as Map);
          }
        }
      }
    }
    return (stories, refs);
  }

  Future<void> _change(
    String ownerRef,
    bool Function(
      Map<String, String> stories,
      Map<String, Map<String, Object?>> refs,
    )
    f,
  ) {
    final scope = storyScopeOf(ownerRef);
    final done = _queue.then((_) async {
      if (!isOpen()) throw StateError('Personal meta box is not open.');
      final (stories, refs) = _stored(scope);
      if (!f(stories, refs)) return;
      // A story no entry points at any more goes with its last entry.
      final used = {for (final r in refs.values) r['input']};
      stories.removeWhere((id, _) => !used.contains(id));
      await write({
        storyOriginsKey: {'stories': stories, 'refs': refs},
      }, scope: scope);
    });
    // The queue goes on after a failure; the caller sees the failure.
    _queue = done.then<void>((_) {}, onError: (Object _) {});
    return done;
  }

  @override
  Future<void> put(String ownerRef, String journalId, StoryOriginRef ref) =>
      _change(ownerRef, (stories, refs) {
        final json = ref.toJson()..remove('story');
        final old = refs[journalId];
        if (old != null &&
            '$old' == '$json' &&
            stories[ref.inputId] == ref.story) {
          return false;
        }
        stories[ref.inputId] = ref.story;
        refs[journalId] = json;
        return true;
      });

  @override
  Future<void> forget(String ownerRef, String journalId) =>
      _change(ownerRef, (stories, refs) => refs.remove(journalId) != null);

  @override
  Future<void> forgetRecord(String ownerRef, String recordId) =>
      _change(ownerRef, (stories, refs) {
        final before = refs.length;
        refs.removeWhere((_, r) => r['record'] == recordId);
        return refs.length != before;
      });

  @override
  Future<StoryOriginRef?> of(String ownerRef, String journalId) async {
    await _queue;
    final (stories, refs) = _stored(storyScopeOf(ownerRef));
    final r = refs[journalId];
    final story = r == null ? null : stories[r['input']];
    if (r == null || story == null) return null;
    return StoryOriginRef.fromJson({...r, 'story': story});
  }
}
