import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/guest_legacy_rows.dart';
import 'package:lifeos/core/storage/scope_key_move.dart';

/// L2-083 — keys of the people cards in the main box: one per owner
/// (`<scope>::people_cards_v1`).
///
/// The bare key of a device (written by 1.6.1 and earlier) has no owner
/// stamp. It belongs to the owner of the memory written before per-account
/// keys ([legacyOwner], the decision the memory facts use): ONE decision for
/// both, never a second one. That owner sees the bare cards; an account takes
/// them over once into its own key on its first change ([adoptLegacy]); the
/// guest edits them in place and they move only with the guest's memory
/// ([moveGuestCards]). Any other account never gets or sees them. Nothing is
/// dropped: a bare entry that is not a readable card keeps the bare key.
abstract final class PeopleCardKeys {
  static const legacyKey = 'people_cards_v1';

  /// The main box (`HiveService`) the keys stand in.
  static const boxName = 'lifeos';

  static String keyOf(String scope) => '$scope::$legacyKey';

  /// Owner of the bare key for a request of [scope]; null = nobody.
  static String? legacyOwner(String scope) =>
      GuestLegacyRows.memoryOwnerOf(scope);

  /// A people key: the bare one of the device or one of an owner.
  static bool isPeopleKey(Object? k) {
    final t = k.toString();
    return t == legacyKey || t.endsWith('::$legacyKey');
  }

  /// Export filter of the main box: a people key goes out only when it is
  /// [scope]'s, the bare key only to its owner; other owners' cards never.
  static bool ownedBy(
    String scope,
    Object? k, {
    String? Function(String scope) owner = legacyOwner,
  }) {
    if (!isPeopleKey(k)) return true;
    final t = k.toString();
    if (t == keyOf(scope)) return true;
    return t == legacyKey && owner(scope) == scope;
  }

  static List<Map<String, Object?>> _cards(Object? raw) => [
    if (raw is List)
      for (final m in raw)
        if (m is Map && m['id'] is String) Map<String, Object?>.from(m),
  ];

  /// L2-083: true when a key [scope] sees holds an entry that is no card
  /// (not a map with an id) or is no list at all. A rewrite of such a list
  /// would drop that entry: every writer refuses instead.
  static bool unreadable(
    Box<dynamic> box,
    String scope, {
    String? Function(String scope) owner = legacyOwner,
  }) {
    bool bad(Object? raw) =>
        raw != null &&
        (raw is! List ||
            raw.any((m) => m is! Map || m['id'] is! String || m['id'] == ''));
    if (bad(box.get(keyOf(scope)))) return true;
    return box.containsKey(legacyKey) &&
        owner(scope) == scope &&
        bad(box.get(legacyKey));
  }

  /// The cards [scope] sees: its own key, then the bare cards when [scope]
  /// owns the bare key and its own key has no card of that id (a take-over
  /// cut in the middle never shows a card twice).
  static List<Map<String, Object?>> read(
    Box<dynamic> box,
    String scope, {
    String? Function(String scope) owner = legacyOwner,
  }) {
    final mine = _cards(box.get(keyOf(scope)));
    if (!box.containsKey(legacyKey) || owner(scope) != scope) return mine;
    final ids = {for (final c in mine) c['id']};
    return [
      ...mine,
      for (final c in _cards(box.get(legacyKey)))
        if (ids.add(c['id'])) c,
    ];
  }

  /// Ids of the cards [read] shows from the bare key.
  static Set<String> bareIdsSeenBy(
    Box<dynamic> box,
    String scope, {
    String? Function(String scope) owner = legacyOwner,
  }) {
    if (!box.containsKey(legacyKey) || owner(scope) != scope) return const {};
    final mine = {for (final c in _cards(box.get(keyOf(scope)))) c['id']};
    return {
      for (final c in _cards(box.get(legacyKey)))
        if (!mine.contains(c['id'])) c['id']! as String,
    };
  }

  /// The bare key's value without the cards [scope]'s own key already holds
  /// (a take-over cut before the bare key was rewritten); for the export.
  static Object? bareNotTakenOver(Box<dynamic> box, String scope) {
    final raw = box.get(legacyKey);
    if (raw is! List) return raw;
    final mine = {for (final c in _cards(box.get(keyOf(scope)))) c['id']};
    return [
      for (final m in raw)
        if (m is! Map || !mine.contains(m['id'])) m,
    ];
  }

  /// Writes [cards] as [scope]'s, as [read] would show them: a bare card the
  /// guest edits in place stays in the bare key; everything else goes to the
  /// owner's key. Bare entries that are not readable cards stay untouched.
  static Future<void> write(
    Box<dynamic> box,
    String scope,
    List<Map<String, Object?>> cards, {
    String? Function(String scope) owner = legacyOwner,
    Future<void> Function(String key, Object value)? put,
  }) async {
    final bare = bareIdsSeenBy(box, scope, owner: owner);
    if (bare.isNotEmpty) {
      final raw = box.get(legacyKey);
      final kept = [
        if (raw is List)
          for (final m in raw)
            if (m is! Map || m['id'] is! String || !bare.contains(m['id'])) m,
      ];
      await box.put(legacyKey, [
        ...kept,
        for (final c in cards)
          if (bare.contains(c['id'])) c,
      ]);
    }
    final own = [
      for (final c in cards)
        if (!bare.contains(c['id'])) c,
    ];
    await (put ?? box.put)(keyOf(scope), own);
  }

  /// An account takes the bare cards it owns over into its own key, once:
  /// write, flush, read back, then remove the bare key. A card of the same id
  /// already in its key wins (an earlier, cut take-over). Cut anywhere it is
  /// repeated with the same result; never twice, never lost. The guest never
  /// takes over: its claim is not final. Returns whether the bare key went.
  static Future<bool> adoptLegacy(
    Box<dynamic> box,
    String scope, {
    String? Function(String scope) owner = legacyOwner,
  }) async {
    if (scope == ScopeService.guestScope || !box.containsKey(legacyKey)) {
      return false;
    }
    if (owner(scope) != scope) return false;
    final key = keyOf(scope);
    final mine = _cards(box.get(key));
    final ids = {for (final c in mine) c['id']};
    final add = [
      for (final c in _cards(box.get(legacyKey)))
        if (ids.add(c['id'])) c,
    ];
    if (add.isNotEmpty) {
      final raw = box.get(key);
      await box.put(key, [if (raw is List) ...raw, ...add]);
      await box.flush();
    }
    final back = {for (final c in _cards(box.get(key))) c['id']};
    final raw = box.get(legacyKey);
    if (raw is! List) return false;
    bool taken(Object? m) =>
        m is Map && m['id'] is String && back.contains(m['id']);
    if (!raw.every(taken)) {
      // Entries that are not readable cards keep the bare key; the cards
      // taken over leave it, so a card the owner removes stays removed.
      if (raw.any(taken)) {
        await box.put(legacyKey, [
          for (final m in raw)
            if (!taken(m)) m,
        ]);
        await box.flush();
      }
      return false;
    }
    await box.delete(legacyKey);
    return true;
  }

  /// L2-022: after the person's yes, the guest's cards named in [ids] move to
  /// [to]: those under the guest's key and, while the guest owns the bare
  /// key, the bare ones. Two cards of one name stay two cards (moved by id).
  /// A card [to] already holds with the same content (a cut earlier run) is
  /// only removed from the guest area; one that differs stays there. Returns
  /// how many cards [to] received.
  static Future<int> moveGuestCards(
    Box<dynamic> box,
    String to,
    Set<String> ids, {
    String? Function(String scope) owner = legacyOwner,
  }) => serial(() => _moveGuestCards(box, to, ids, owner));

  static Future<int> _moveGuestCards(
    Box<dynamic> box,
    String to,
    Set<String> ids,
    String? Function(String scope) owner,
  ) async {
    const guest = ScopeService.guestScope;
    if (to == guest || ids.isEmpty) return 0;
    final bareOwner = box.containsKey(legacyKey) ? owner(guest) : '';
    if (bareOwner == null &&
        _cards(box.get(legacyKey)).any((c) => ids.contains(c['id']))) {
      // The decision cannot be read now: the move stays open, nothing of
      // the answer is skipped.
      throw StateError('People cards: the old memory owner is not readable.');
    }
    final bareIsGuests = bareOwner == guest;
    final key = keyOf(to);
    final theirs = {for (final c in _cards(box.get(key))) c['id']: c};
    final source = [
      ..._cards(box.get(keyOf(guest))),
      if (bareIsGuests) ..._cards(box.get(legacyKey)),
    ];
    final add = <Map<String, Object?>>[];
    for (final c in source) {
      if (!ids.contains(c['id']) || theirs.containsKey(c['id'])) continue;
      theirs[c['id']] = c;
      add.add(c);
    }
    if (add.isNotEmpty) {
      final raw = box.get(key);
      await box.put(key, [if (raw is List) ...raw, ...add]);
      await box.flush();
    }
    final back = {for (final c in _cards(box.get(key))) c['id']: c};
    bool there(Object? m) =>
        m is Map &&
        ids.contains(m['id']) &&
        ScopeKeyMove.deepEq(back[m['id']], Map<String, Object?>.from(m));
    for (final from in [keyOf(guest), if (bareIsGuests) legacyKey]) {
      final raw = box.get(from);
      if (raw is! List || !raw.any(there)) continue;
      await box.put(from, [
        for (final m in raw)
          if (!there(m)) m,
      ]);
    }
    await box.flush();
    return add.length;
  }

  /// Cards of the guest area that [moveGuestCards] would give [to] now.
  static Set<String> guestCardsFor(
    Box<dynamic> box,
    String to, {
    String? Function(String scope) owner = legacyOwner,
  }) {
    const guest = ScopeService.guestScope;
    final theirs = {for (final c in _cards(box.get(keyOf(to)))) c['id']};
    return {
      for (final c in [
        ..._cards(box.get(keyOf(guest))),
        if (box.containsKey(legacyKey) && owner(guest) == guest)
          ..._cards(box.get(legacyKey)),
      ])
        if (!theirs.contains(c['id'])) c['id']! as String,
    };
  }

  /// Does the bare key still hold anything?
  /// Does the bare key still hold a readable card? An entry that is not one
  /// shows nowhere and holds no decision back.
  static bool hasLegacy(Box<dynamic> box) =>
      _cards(box.get(legacyKey)).isNotEmpty;

  static Future<void> _tail = Future<void>.value();

  /// One change of the people cards at a time ([PeopleStore] and the guest
  /// move): no write is built on a list another one is replacing.
  static Future<T> serial<T>(Future<T> Function() change) {
    final result = _tail.then((_) => change());
    _tail = result
        .then<void>((_) {}, onError: (Object _) {})
        .whenComplete(() => _changes.value++);
    return result;
  }

  static final _changes = ValueNotifier<int>(0);

  /// Told after every change in the queue ([serial]): a gate write, its
  /// undo, a change on the people screen, the guest move. The list on
  /// screen reads again.
  static Listenable get changes => _changes;

  /// Erases the cards of [scope] and the bare cards when [scope] owns them;
  /// other owners' cards stay.
  static Future<int> deleteScope(
    Box<dynamic> box,
    String scope, {
    String? Function(String scope) owner = legacyOwner,
  }) async {
    var n = 0;
    final keys = [
      keyOf(scope),
      if (box.containsKey(legacyKey) && owner(scope) == scope) legacyKey,
    ];
    for (final key in keys) {
      if (!box.containsKey(key)) continue;
      await box.delete(key);
      if (box.containsKey(key)) throw StateError('people cards survived');
      n++;
    }
    return n;
  }
}
