/// L2-063 — the memory of where each saved story record came from, and the
/// entities a story names.
library;

import 'package:lifeos/application/story/circumflex.dart';
import 'package:lifeos/domain/story/story_origin.dart';
import 'package:lifeos/domain/story/story_types.dart';

/// Per owner: journal id of a story write -> its [StoryOriginRef]. One entry
/// per journal id, so a retry or a restore never keeps a second one.
abstract interface class StoryOriginStore {
  /// Keeps [ref] for [journalId] of [ownerRef]; the same id again replaces.
  Future<void> put(String ownerRef, String journalId, StoryOriginRef ref);

  /// The reference of [journalId] of [ownerRef]; null when there is none or
  /// it belongs to another owner.
  Future<StoryOriginRef?> of(String ownerRef, String journalId);

  /// Forgets [journalId] of [ownerRef] (after its undo).
  Future<void> forget(String ownerRef, String journalId);

  /// Forgets every entry of [ownerRef] whose record is [recordId] (after a
  /// permanent delete of the record).
  Future<void> forgetRecord(String ownerRef, String recordId);
}

/// The store the app binds at start (null = none yet: nothing is kept, the
/// write is not changed by it).
abstract final class StoryOriginStores {
  static StoryOriginStore? current;
}

/// The owner's people, accounts and places, as their own stores name them.
abstract interface class EntityDirectory {
  /// Every entity of [ownerRef]; never another owner's.
  Future<List<EntityRef>> entitiesOf(String ownerRef);
}

/// The directory the app binds at start (null = no link is proposed).
abstract final class EntityDirectories {
  static EntityDirectory? current;
}

/// One name of [entities] found in [words]: where, and every entity of
/// that name (two or more = the person chooses).
class EntityMention {
  const EntityMention(this.start, this.end, this.candidates);
  final int start;
  final int end;
  final List<EntityRef> candidates;
}

/// Names of [entities] that stand in [words] as whole words (letters and
/// digits around them do not count), case folded. A name inside a longer
/// found name counts once with the longer one ("Ali" in "Ali Veli"). All
/// entities whose names stand in the words are candidates of the first
/// mention, so two different names are a choice too. Null when none stands.
EntityMention? entityMentionIn(String words, List<EntityRef> entities) {
  final free = circumflexFree(words);
  final low = _fold(free.text);
  final hits = <(int, int, EntityRef)>[];
  for (final e in entities) {
    final label = withoutCircumflex(e.label).trim();
    final name = _fold(label);
    if (name.isEmpty) continue;
    var from = 0;
    while (true) {
      final at = low.indexOf(name, from);
      if (at < 0) break;
      final end = at + name.length;
      if (_edge(low, at - 1) &&
          (_edge(low, end) || _thingTail(e, label, low, end))) {
        hits.add((at, end, e));
        break;
      }
      from = at + 1;
    }
  }
  // "hâlâ" names no Hala, and of two names at one place the one spelled as
  // the words are is meant.
  String written((int, int, EntityRef) h) =>
      words.substring(free.at[h.$1], free.at[h.$2]);
  bool exact((int, int, EntityRef) h) =>
      spelledKey(written(h)) == spelledKey(h.$3.label);
  hits.removeWhere((h) => isOtherWord(written(h), h.$3.label));
  hits.removeWhere(
    (h) =>
        !exact(h) && hits.any((o) => o.$1 == h.$1 && o.$2 == h.$2 && exact(o)),
  );
  if (hits.isEmpty) return null;
  // A hit inside a longer hit is that longer name's part, not a name.
  final kept = [
    for (final h in hits)
      if (!hits.any(
        (o) => o.$2 - o.$1 > h.$2 - h.$1 && o.$1 <= h.$1 && h.$2 <= o.$2,
      ))
        h,
  ]..sort((a, b) => a.$1.compareTo(b.$1));
  final first = kept.first;
  final seen = <EntityRef>{};
  return EntityMention(free.at[first.$1], free.at[first.$2], [
    for (final h in kept)
      if (seen.add(h.$3)) h.$3,
  ]);
}

/// L2-067: a thing's name of four letters or more takes a Turkish ending
/// ("arabaya", "buzdolabının", "arabamın"): plural, possessive and case
/// endings only, so "kitapçıda" or "arabacıya" are not the thing; a person's,
/// an account's or a place's name takes none ("Aliye" is not "Ali").
bool _thingTail(EntityRef e, String label, String low, int end) =>
    e.kind == EntityKind.thing &&
    label.length >= 4 &&
    _tail.hasMatch(low.substring(end));

const _v = '[ıiuü]', _a = '[ae]';
final _tail = RegExp(
  '^(?:l${_a}r)?'
  '(?:$_v?m$_v?z?|$_v?n$_v?z|$_v?n|s?$_v)?'
  '(?:y?$_a|y?$_v|n?${_v}n|n?[dt]$_a|n?[dt]${_a}n|yl$_a|n$_a)?'
  '(?:ki)?'
  r'(?![\p{L}\p{N}])',
  unicode: true,
);

bool _edge(String s, int i) =>
    i < 0 ||
    i >= s.length ||
    !RegExp(r'[\p{L}\p{N}]', unicode: true).hasMatch(s[i]);

/// Lower case, every form of the letter i (I, İ, ı, i) one letter, so a
/// name typed without Turkish letters still meets; length kept (indexes stay
/// those of [s]).
String _fold(String s) {
  final b = StringBuffer();
  for (final r in s.split('')) {
    b.write(switch (r) {
      'I' || 'İ' || 'ı' => 'i',
      _ => r.toLowerCase().length == 1 ? r.toLowerCase() : r,
    });
  }
  return b.toString();
}
