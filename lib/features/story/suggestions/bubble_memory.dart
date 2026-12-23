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
class PersonalMetaBubbleMemory implements BubbleMemory {
  const PersonalMetaBubbleMemory();

  @override
  Set<String> closed(String ownerRef) {
    final raw = PersonalMetaBox.read(
      scope: scopeOfOwnerRef(ownerRef),
    )[storyBubblesClosedKey];
    return raw is List ? {for (final e in raw) e.toString()} : <String>{};
  }

  @override
  Future<void> close(String ownerRef, String id) async {
    final now = closed(ownerRef);
    if (now.contains(id)) return;
    await PersonalMetaBox.write({
      storyBubblesClosedKey: [...now, id]..sort(),
    }, scope: scopeOfOwnerRef(ownerRef));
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
