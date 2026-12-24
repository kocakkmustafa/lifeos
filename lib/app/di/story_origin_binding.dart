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
import 'package:lifeos/features/finance/domain/finance_story_expense.dart'
    show storyRecordIdOfTx;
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
    try {
      if (inner != null) await inner(id, owner);
    } finally {
      await _forget(id, owner);
    }
  };
}

/// The person's sentence goes with the record even when the journal clean-up
/// before it failed.
Future<void> _forget(String id, String owner) async {
  try {
    final store = StoryOriginStores.current;
    await store?.forgetRecord(owner, id);
    // A story expense movement is kept in the origins under its story
    // record id (`expense:<key>`), not under the movement id.
    final story = storyRecordIdOfTx(id);
    if (story != null && story != id) await store?.forgetRecord(owner, story);
  } catch (e) {
    debugPrint('story_origin_forget: hata ${e.runtimeType}');
  }
}
