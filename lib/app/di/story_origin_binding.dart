/// L2-063 — binds the memory of where each saved story record came from, and
/// makes a permanent delete of a record forget that record's origin.
/// Bound at start whatever the release switch says; the switch only decides
/// whether the story is offered.
library;

import 'package:flutter/foundation.dart';
import 'package:lifeos/application/story/story_origin_store.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/story/story_history_index.dart';
import 'package:lifeos/data/story/story_origin_memory.dart';
import 'package:lifeos/features/story/story_origin_line.dart';

/// Sets the origin store and wraps the already-set
/// [RecordErasureHook.ownedHandler]: after the existing handler the origin
/// entries of the erased record are forgotten. A failed forget never breaks
/// the erasure (only the error type is logged). Must run AFTER the handlers
/// are set.
void bindStoryOrigins() {
  StoryOriginStores.current = const PersonalMetaOriginStore();
  // L2-063: the same entries, read back at the record's own screen.
  StoryHistoryIndexes.current = const PersonalMetaHistoryIndex();
  final inner = RecordErasureHook.ownedHandler;
  RecordErasureHook.ownedHandler = (id, owner) async {
    if (inner != null) await inner(id, owner);
    try {
      await StoryOriginStores.current?.forgetRecord(owner, id);
    } catch (e) {
      debugPrint('story_origin_forget: hata ${e.runtimeType}');
    }
  };
}
