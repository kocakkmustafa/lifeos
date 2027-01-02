import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/application/story/story_origin_store.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/people_card_keys.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/brain/domain/people_suggest.dart';
import 'package:lifeos/features/brain/domain/person_card.dart';

/// FK3 kişi kartları, L2-083: şifreli ana Hive kutusunda SAHİP BAŞINA bir
/// anahtar (`<scope>::people_cards_v1`). The old bare key of 1.6.1
/// ([legacyKey]) belongs to the owner of the old memory (one decision with
/// the memory facts, [PeopleCardKeys.legacyOwner]): that owner sees its
/// cards, an account takes them over once on its first change, nobody else
/// sees them. Bu sınıfın ağ yolu yok.
class PeopleStore {
  const PeopleStore({this.scope, this.legacyOwner});

  /// The old bare key of one device (1.6.1).
  static const legacyKey = PeopleCardKeys.legacyKey;

  /// The cards of [scope] (`'guest'` or the account's scope).
  static String keyOf(String scope) => PeopleCardKeys.keyOf(scope);

  /// Test seam: the active scope (default [ScopeService.currentScope]).
  final String Function()? scope;

  /// Test seam: owner of the bare key (default [PeopleCardKeys.legacyOwner]).
  final String? Function(String scope)? legacyOwner;

  String _now() => (scope ?? ScopeService.currentScope)();

  String? _owner(String s) => (legacyOwner ?? PeopleCardKeys.legacyOwner)(s);

  /// Null when storage is not open: nothing read, nothing written.
  static Box<dynamic>? _box() =>
      Hive.isBoxOpen('lifeos') ? Hive.box<dynamic>('lifeos') : null;

  /// L2-083: [scope] sees an entry that is no card: every write refuses.
  bool unreadable({String? scope}) {
    final box = _box();
    return box != null &&
        PeopleCardKeys.unreadable(box, scope ?? _now(), owner: _owner);
  }

  /// The cards of [scope] that can be read; an entry that cannot is
  /// skipped here (it stays stored, and no write rewrites it away).
  List<PersonCard> readable({String? scope}) {
    final box = _box();
    if (box == null) return const [];
    final out = <PersonCard>[];
    for (final m in PeopleCardKeys.read(box, scope ?? _now(), owner: _owner)) {
      try {
        out.add(PersonCard.fromJson(m));
      } on Object {
        // Unreadable card: not offered.
      }
    }
    return out;
  }

  /// The cards of [scope]; the active owner's when null.
  List<PersonCard> list({String? scope}) {
    final box = _box();
    if (box == null) return const [];
    return [
      for (final m in PeopleCardKeys.read(box, scope ?? _now(), owner: _owner))
        PersonCard.fromJson(m),
    ];
  }

  /// Runs [change] on the cards of the owner of the moment of the call; an
  /// account first takes its bare cards over (once).
  Future<void> _change(List<PersonCard> Function(List<PersonCard>) change) {
    // The owner is the one of the moment of the call, also after the queue.
    final scope = _now();
    return PeopleCardKeys.serial(() => _changeNow(scope, change));
  }

  Future<void> _changeNow(
    String scope,
    List<PersonCard> Function(List<PersonCard>) change,
  ) async {
    final box = _box();
    if (box == null) {
      throw StateError('People cards: storage is not open, nothing written.');
    }
    // A rewrite would drop an entry that is no card: refused, nothing lost.
    if (PeopleCardKeys.unreadable(box, scope, owner: _owner)) {
      throw StateError('People cards unreadable; nothing written.');
    }
    await PeopleCardKeys.adoptLegacy(box, scope, owner: _owner);
    final next = change(list(scope: scope));
    await PeopleCardKeys.write(
      box,
      scope,
      [for (final c in next) c.toJson()],
      owner: _owner,
      put: HiveService.writeBox,
    );
  }

  /// Test seam (L2-083): the product stores a person only through the write
  /// gate (the person kind of the story, `PersonCardWrites`), never here.
  ///
  /// Adds the mention to the person's chosen cards. A suggestion with a name
  /// of an existing card joins that card only when the person picked it
  /// ([into]: suggestion name -> card id); otherwise it gets its own card,
  /// so two people with the same name never become one.
  @visibleForTesting
  Future<void> link(
    Set<PersonSuggestion> chosen, {
    required DateTime date,
    required String text,
    Map<String, String> into = const {},
  }) async {
    if (chosen.isEmpty) return;
    final r = Random.secure();
    await _change(
      (cards) => linkPeople(
        cards,
        chosen,
        date: date,
        text: text,
        into: into,
        newId: () => List.generate(
          16,
          (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0'),
        ).join(),
      ),
    );
  }

  /// Removes the card [id] of the owner of the moment of the call, and
  /// empties its undo data in the journal (L2-083): an undo of an earlier
  /// change of this card never brings the removed person back. Held under
  /// the erasure lock of the card, so a gate write of it waits.
  Future<void> remove(String id) {
    // The owner is taken once, at the call: an account change while the
    // erasure lock is awaited removes nothing of the next owner.
    final scope = _now();
    final owner = RecordErasureHook.ownerRefOfScope(scope);
    return RecordErasureHook.guard<void>([id], () async {
      await RecordErasureHook.erasing([id], ownerRef: owner);
      await PeopleCardKeys.serial(
        () => _changeNow(
          scope,
          (cards) => [
            for (final c in cards)
              if (c.id != id) c,
          ],
        ),
      );
      await RecordErasureHook.erased(id, ownerRef: owner);
    });
  }

  /// Erases the cards of [scope] and the bare cards it owns; other owners'
  /// cards stay. Returns how many keys were removed.
  static Future<int> deleteScope(
    Box<dynamic> box,
    String scope, {
    String? Function(String scope) owner = PeopleCardKeys.legacyOwner,
  }) => PeopleCardKeys.deleteScope(box, scope, owner: owner);
}

/// L2-083: the owner's people as entities of a story (an expense "with
/// Ayşe"). Only the owner's own cards; two cards with the same name are two
/// candidates the person chooses from.
class PeopleEntityDirectory implements EntityDirectory {
  const PeopleEntityDirectory([this._store = const PeopleStore()]);
  final PeopleStore _store;

  /// `'guest'` -> guest scope, `'acct:<scope>'` -> `<scope>`; anything else
  /// names no owner of this store.
  static String? scopeOfOwnerRef(String ownerRef) {
    if (ownerRef == 'guest') return ScopeService.guestScope;
    if (ownerRef.startsWith('acct:') && ownerRef.length > 5) {
      return ownerRef.substring(5);
    }
    return null;
  }

  @override
  Future<List<EntityRef>> entitiesOf(String ownerRef) async {
    final scope = scopeOfOwnerRef(ownerRef);
    if (scope == null) return const [];
    return [
      for (final c in _store.list(scope: scope))
        if (c.id.isNotEmpty)
          EntityRef(kind: EntityKind.person, id: c.id, label: c.name),
    ];
  }
}

final peopleStoreProvider = Provider<PeopleStore>((_) => const PeopleStore());

final personCardsProvider = Provider<List<PersonCard>>((ref) {
  ref.watch(peopleRevisionProvider);
  // L2-083: the cards belong to one owner; an account change reads again,
  // so the previous owner's cards never stay on screen.
  // A change through the write gate (a person told in a story, its undo)
  // reads again too.
  void onScopeChange() => ref.invalidateSelf();
  ScopeService.changes.addListener(onScopeChange);
  PeopleCardKeys.changes.addListener(onScopeChange);
  ref.onDispose(() {
    ScopeService.changes.removeListener(onScopeChange);
    PeopleCardKeys.changes.removeListener(onScopeChange);
  });
  return ref.watch(peopleStoreProvider).list();
});

/// Yazma sonrası listeyi tazelemek için.
final peopleRevisionProvider = StateProvider<int>((_) => 0);
