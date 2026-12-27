/// L2-063 — where each saved story record came from, kept per owner in the
/// personal meta of its scope (key [storyOriginsKey], encrypted box
/// `app_meta_personal`): another account on the same phone reads only its
/// own, a deleted account takes its entries with it.
library;

import 'package:hive_ce/hive.dart';
import 'package:lifeos/application/story/story_origin_store.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/domain/story/story_origin.dart';

/// Personal meta key. Value: one flat map, `'s:<inputId>'` -> the story and
/// `'r:<journal id>'` -> StoryOriginRef.toJson() without its story, so a
/// story with five records is kept once and the box's join of two owners'
/// values (a guest claimed by an account) keeps every entry of both.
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
    this.ensureOpen = PersonalMetaBox.ensureOpen,
  });

  /// [PersonalMetaBox.read]; tests give their own.
  final Map<String, dynamic> Function({String? scope}) read;

  /// [PersonalMetaBox.write]; tests give their own.
  final Future<void> Function(Map<String, dynamic> data, {String? scope}) write;

  /// Whether the box is open. Closed, a read gives nothing and a write after
  /// it would replace every entry: no change runs then.
  final bool Function() isOpen;

  /// Asked when the box is closed; false = it does not open now.
  final Future<bool> Function() ensureOpen;

  static bool _boxOpen() => Hive.isBoxOpen(PersonalMetaBox.boxName);

  static Future<void> _queue = Future<void>.value();

  /// Tests: a new queue. A widget test's queue belongs to its fake clock and
  /// would never answer the next test.
  static void debugReset() => _queue = Future<void>.value();

  (Map<String, String>, Map<String, Map<String, Object?>>) _stored(
    String scope,
  ) {
    final raw = read(scope: scope)[storyOriginsKey];
    final stories = <String, String>{};
    final refs = <String, Map<String, Object?>>{};
    if (raw is Map) {
      for (final e in raw.entries) {
        final k = '${e.key}', v = e.value;
        if (k.startsWith('s:') && v is String) stories[k.substring(2)] = v;
        if (k.startsWith('r:') && v is Map) {
          refs[k.substring(2)] = Map<String, Object?>.from(v);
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
      if (!isOpen() && !await ensureOpen()) {
        throw StateError('Personal meta box is not open.');
      }
      final (stories, refs) = _stored(scope);
      if (!f(stories, refs)) return;
      // A story no entry points at any more goes with its last entry.
      final used = {for (final r in refs.values) r['input']};
      stories.removeWhere((id, _) => !used.contains(id));
      await write({
        storyOriginsKey: {
          for (final e in stories.entries) 's:${e.key}': e.value,
          for (final e in refs.entries) 'r:${e.key}': e.value,
        },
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
        // A record without words (a source item) never empties the story of
        // an input that has one.
        final keep = ref.story.isEmpty && stories[ref.inputId] != null;
        if (old != null &&
            '$old' == '$json' &&
            (keep || stories[ref.inputId] == ref.story)) {
          return false;
        }
        if (!keep) stories[ref.inputId] = ref.story;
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
    if (!isOpen()) await ensureOpen();
    final (stories, refs) = _stored(storyScopeOf(ownerRef));
    final r = refs[journalId];
    final story = r == null ? null : stories[r['input']];
    if (r == null || story == null) return null;
    return StoryOriginRef.fromJson({...r, 'story': story});
  }
}
