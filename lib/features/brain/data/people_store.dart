import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/application/story/story_origin_store.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/people_card_keys.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/brain/domain/people_suggest.dart';
import 'package:lifeos/features/brain/domain/person_card.dart';

/// FK3 kişi kartları, L2-083: şifreli ana Hive kutusunda SAHİP BAŞINA bir
/// anahtar (`<scope>::people_cards_v1`). Eski tek anahtar
/// ([legacyKey], sahipsiz) korunan alanda olduğu gibi kalır: hiçbir hesaba
/// okunmaz, gösterilmez, sahiplenilmez ve silinmez. Bu sınıfın ağ yolu yok.
class PeopleStore {
  const PeopleStore({this.scope});

  /// The old bare key of one device: no owner, kept as it was.
  static const legacyKey = PeopleCardKeys.legacyKey;

  /// The cards of [scope] (`'guest'` or the account's scope).
  static String keyOf(String scope) => PeopleCardKeys.keyOf(scope);

  /// Test seam: the active scope (default [ScopeService.currentScope]).
  final String Function()? scope;

  String _now() => (scope ?? ScopeService.currentScope)();

  /// The cards of [scope]; the active owner's when null.
  List<PersonCard> list({String? scope}) =>
      _read(HiveService.readBox(keyOf(scope ?? _now())));

  static List<PersonCard> _read(Object? raw) {
    if (raw is! List) return const [];
    return [
      for (final m in raw)
        if (m is Map) PersonCard.fromJson(Map<String, Object?>.from(m)),
    ];
  }

  Future<void> _save(String scope, List<PersonCard> cards) =>
      HiveService.writeBox(keyOf(scope), [for (final c in cards) c.toJson()]);

  /// Adds the mention to the person's chosen cards. A suggestion with a name
  /// of an existing card joins that card only when the person picked it
  /// ([into]: suggestion name -> card id); otherwise it gets its own card,
  /// so two people with the same name never become one.
  Future<void> link(
    Set<PersonSuggestion> chosen, {
    required DateTime date,
    required String text,
    Map<String, String> into = const {},
  }) async {
    if (chosen.isEmpty) return;
    // The owner is the one of the moment of the call, also after an await.
    final scope = _now();
    final r = Random.secure();
    await _save(
      scope,
      linkPeople(
        list(scope: scope),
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

  Future<void> remove(String id) async {
    final scope = _now();
    await _save(scope, [
      for (final c in list(scope: scope))
        if (c.id != id) c,
    ]);
  }

  /// Erases the cards of [scope]; the bare key and other owners' cards
  /// stay. Returns how many keys were removed.
  static Future<int> deleteScope(Box<dynamic> box, String scope) =>
      PeopleCardKeys.deleteScope(box, scope);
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
  void onScopeChange() => ref.invalidateSelf();
  ScopeService.changes.addListener(onScopeChange);
  ref.onDispose(() => ScopeService.changes.removeListener(onScopeChange));
  return ref.watch(peopleStoreProvider).list();
});

/// Yazma sonrası listeyi tazelemek için.
final peopleRevisionProvider = StateProvider<int>((_) => 0);
