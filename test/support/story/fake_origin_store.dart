// L2-063 — an origin store and an entity directory in memory, for the story
// tests of this row and of the rows that link to an entity (L2-067, L2-080).
import 'package:lifeos/application/story/story_origin_store.dart';
import 'package:lifeos/domain/story/story_origin.dart';
import 'package:lifeos/domain/story/story_types.dart';

class FakeOriginStore implements StoryOriginStore {
  /// owner -> journal id -> ref.
  final refs = <String, Map<String, StoryOriginRef>>{};
  int puts = 0;

  /// The next put throws once (a cut between the write and its entry).
  bool failNextPut = false;

  /// Every call throws.
  bool broken = false;

  @override
  Future<void> put(
    String ownerRef,
    String journalId,
    StoryOriginRef ref,
  ) async {
    if (broken) throw StateError('store');
    if (failNextPut) {
      failNextPut = false;
      throw StateError('cut');
    }
    puts++;
    (refs[ownerRef] ??= {})[journalId] = ref;
  }

  @override
  Future<StoryOriginRef?> of(String ownerRef, String journalId) async {
    if (broken) throw StateError('store');
    return refs[ownerRef]?[journalId];
  }

  @override
  Future<void> forget(String ownerRef, String journalId) async {
    if (broken) throw StateError('store');
    refs[ownerRef]?.remove(journalId);
  }

  @override
  Future<void> forgetRecord(String ownerRef, String recordId) async {
    if (broken) throw StateError('store');
    refs[ownerRef]?.removeWhere((_, r) => r.recordId == recordId);
  }

  int get count => refs.values.fold(0, (n, m) => n + m.length);
}

class FakeEntityDirectory implements EntityDirectory {
  FakeEntityDirectory(this.byOwner);
  final Map<String, List<EntityRef>> byOwner;
  bool broken = false;
  final asked = <String>[];

  @override
  Future<List<EntityRef>> entitiesOf(String ownerRef) async {
    asked.add(ownerRef);
    if (broken) throw StateError('directory');
    return byOwner[ownerRef] ?? const [];
  }
}
