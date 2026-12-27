/// L2-080 — the sentence of the story a saved record was made from goes with
/// the record and comes back with its undo, also in a build where the story
/// is switched off: its entries are kept on the device whatever the switch
/// says ([StoryOriginStores]).
library;

import 'package:flutter/foundation.dart';
import 'package:lifeos/application/story/story_origin_store.dart';
import 'package:lifeos/domain/story/story_origin.dart';
import 'package:lifeos/shared/widgets/story_origin_line.dart'
    show StoryHistoryIndexes;

/// Entries of one owner: journal id -> where the record came from.
typedef StoryWords = Map<String, StoryOriginRef>;

/// The entries of [owner] that name one of [records], in the order they were
/// kept.
Future<StoryWords> storyWordsOf(String owner, Set<String> records) async {
  final all = await StoryHistoryIndexes.current?.entriesOf(owner);
  return {
    for (final MapEntry(:key, :value) in (all ?? const {}).entries)
      if (records.contains(value.recordId)) key: value,
  };
}

/// Forgets [words]; the first failure is thrown.
Future<void> takeStoryWords(String owner, StoryWords words) async {
  for (final id in words.keys) {
    await StoryOriginStores.current?.forget(owner, id);
  }
}

/// Puts [words] back; words that cannot be written do not hold the record
/// back.
Future<void> putStoryWords(String owner, StoryWords words) async {
  try {
    for (final MapEntry(:key, :value) in words.entries) {
      await StoryOriginStores.current?.put(owner, key, value);
    }
  } on Object catch (e) {
    debugPrint('story_words: not back: ${e.runtimeType}');
  }
}

/// Runs [undo] of a delete with [words] back in place; they go again when the
/// record does not stand afterwards.
Future<T> bringStoryWordsBack<T>(
  String owner,
  StoryWords words,
  Future<T> Function() undo, {
  required Future<bool> Function() stands,
}) async {
  if (words.isEmpty) return undo();
  await putStoryWords(owner, words);
  try {
    return await undo();
  } finally {
    try {
      if (!await stands()) await takeStoryWords(owner, words);
    } on Object catch (e) {
      debugPrint('story_words: unsettled: ${e.runtimeType}');
    }
  }
}
