/// L2-066 — which bubbles an owner closed or used, so none comes back.
///
/// Kept per owner in the personal meta of its scope (key
/// [storyBubblesClosedKey], encrypted box `app_meta_personal`), so another
/// account on the same phone sees its own bubbles and a deleted account takes
/// its memory with it.
library;

import 'package:lifeos/core/storage/personal_meta_box.dart';

/// Personal meta key of the closed bubble ids (a list of strings).
const String storyBubblesClosedKey = 'story_bubbles_closed';

abstract interface class BubbleMemory {
  /// Ids [ownerRef] closed or used.
  Set<String> closed(String ownerRef);

  /// Remembers [id] for [ownerRef]; twice = once.
  Future<void> close(String ownerRef, String id);
}

/// The scope of an owner key ('guest' or 'acct:<scope>').
String scopeOfOwnerRef(String ownerRef) {
  if (ownerRef == 'guest') return 'guest';
  if (ownerRef.startsWith('acct:') && ownerRef.length > 5) {
    return ownerRef.substring(5);
  }
  throw ArgumentError.value(ownerRef, 'ownerRef', 'not an owner key');
}

/// The memory in the personal meta box of each owner's scope.
///
/// Closes run one after another (read, add, write), so two quick closes never
/// lose one. An id whose write failed stays closed for the rest of the process
/// and is written again with the next close of the same owner.
class PersonalMetaBubbleMemory implements BubbleMemory {
  const PersonalMetaBubbleMemory({
    this.read = PersonalMetaBox.read,
    this.write = PersonalMetaBox.write,
    this.ensureOpen = PersonalMetaBox.ensureOpen,
  });

  /// [PersonalMetaBox.read]; tests give a failing one.
  final Map<String, dynamic> Function({String? scope}) read;

  /// [PersonalMetaBox.write]; tests give a failing one.
  final Future<void> Function(Map<String, dynamic> data, {String? scope}) write;

  /// Before a read: a box that did not open at the start is opened now. While
  /// it stays closed, [PersonalMetaBox.write] replaces nothing unread.
  final Future<bool> Function() ensureOpen;

  static Future<void> _queue = Future<void>.value();

  /// Owner -> ids closed in this process whose write has not succeeded yet.
  static final Map<String, Set<String>> _unsaved = {};

  /// Tests: forget the ids of this process.
  static void debugReset() {
    _unsaved.clear();
    _queue = Future<void>.value();
  }

  Set<String> _stored(String ownerRef) {
    final raw = read(scope: scopeOfOwnerRef(ownerRef))[storyBubblesClosedKey];
    return raw is List ? {for (final e in raw) e.toString()} : <String>{};
  }

  @override
  Set<String> closed(String ownerRef) => {
    ..._stored(ownerRef),
    ...?_unsaved[ownerRef],
  };

  @override
  Future<void> close(String ownerRef, String id) {
    final scope = scopeOfOwnerRef(ownerRef);
    (_unsaved[ownerRef] ??= <String>{}).add(id);
    final done = _queue.then((_) async {
      await ensureOpen();
      final stored = _stored(ownerRef);
      final pending = {...?_unsaved[ownerRef]};
      final next = {...stored, ...pending};
      if (next.length != stored.length) {
        await write({
          storyBubblesClosedKey: next.toList()..sort(),
        }, scope: scope);
      }
      _unsaved[ownerRef]?.removeAll(pending);
    });
    // The queue goes on after a failure; the caller sees the failure.
    _queue = done.then<void>((_) {}, onError: (Object _) {});
    return done;
  }
}

/// In memory, for tests and for a surface without the box.
class InMemoryBubbleMemory implements BubbleMemory {
  final Map<String, Set<String>> _byOwner = {};

  @override
  Set<String> closed(String ownerRef) => {...?_byOwner[ownerRef]};

  @override
  Future<void> close(String ownerRef, String id) async =>
      (_byOwner[ownerRef] ??= <String>{}).add(id);
}
