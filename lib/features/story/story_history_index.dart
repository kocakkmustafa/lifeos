/// L2-080 — every kept origin entry of an owner, read (never written) from
/// the personal meta of the owner's scope where [PersonalMetaOriginStore]
/// keeps them. Another owner's scope is never read.
library;

import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/domain/story/story_origin.dart';
import 'package:lifeos/features/story/story_origin_memory.dart';

class PersonalMetaHistoryIndex implements StoryHistoryIndex {
  const PersonalMetaHistoryIndex({this.read = PersonalMetaBox.read});

  /// [PersonalMetaBox.read]; tests give their own.
  final Map<String, dynamic> Function({String? scope}) read;

  @override
  Future<Map<String, StoryOriginRef>> entriesOf(String ownerRef) async {
    final raw = read(scope: storyScopeOf(ownerRef))[storyOriginsKey];
    if (raw is! Map) return const {};
    final stories = <String, String>{};
    for (final e in raw.entries) {
      final k = '${e.key}', v = e.value;
      if (k.startsWith('s:') && v is String) stories[k.substring(2)] = v;
    }
    final out = <String, StoryOriginRef>{};
    for (final e in raw.entries) {
      final k = '${e.key}', v = e.value;
      if (!k.startsWith('r:') || v is! Map) continue;
      final story = stories[v['input']];
      if (story == null) continue;
      final ref = StoryOriginRef.fromJson({...v, 'story': story});
      if (ref != null) out[k.substring(2)] = ref;
    }
    return out;
  }
}
