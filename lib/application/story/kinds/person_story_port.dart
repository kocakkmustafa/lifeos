/// L2-083 — the person kind's port to the people cards. The write itself is
/// [PersonCardWrites] (one journaled Hive step through the gate); this port
/// takes the owner once, refuses another owner, builds the card with the
/// people screen's own rule ([linkPeople]) and reads only the active owner's
/// cards.
library;

// Private fields, named constructor parameters.
// ignore_for_file: prefer_initializing_formals

import 'package:lifeos/application/story/circumflex.dart';
import 'package:lifeos/application/story/kinds/person_kind.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/repositories/write/person_card_writes.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/brain/data/people_store.dart';
import 'package:lifeos/features/brain/domain/people_suggest.dart';
import 'package:lifeos/features/brain/domain/person_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GatePersonStoryPort implements PersonStoryPort, PersonStoryEditor {
  GatePersonStoryPort({
    PersonCardWrites? writes,
    PeopleStore? store,
    String Function()? scope,
    SharedPreferences? prefs,
  }) : _writes = writes ?? PersonCardWrites(),
       _store = store ?? const PeopleStore(),
       _scope = scope ?? ScopeService.currentScope,
       _prefs = prefs;
  final PersonCardWrites _writes;
  final PeopleStore _store;
  final String Function() _scope;
  SharedPreferences? _prefs;

  /// The answers of memory, read once they are loaded ([bindPersonStoryPort]).
  set prefs(SharedPreferences p) => _prefs = p;

  @override
  Set<String> enabledSensitive() {
    final p = _prefs;
    if (p == null || !MemoryLearningPreference.isOn(p)) return const {};
    return MemoryCategoryPreferences.enabledIn(p);
  }

  String? _scopeOf(String ownerRef) {
    final s = _scope();
    return ownerRefForScope(s) == ownerRef ? s : null;
  }

  static String _fold(String s) => withoutCircumflex(s).trim().toLowerCase();

  @override
  Future<List<EntityRef>> cardsNamed(
    String ownerRef,
    String name, {
    String? except,
  }) async {
    final scope = _scopeOf(ownerRef);
    if (scope == null) return const [];
    final cards = namedBy(
      _store
          .readable(scope: scope)
          .where((c) => c.id.isNotEmpty && c.id != except),
      name,
      nameOf: (c) => c.name,
      key: _fold,
    );
    return [
      for (final c in cards)
        EntityRef(kind: EntityKind.person, id: c.id, label: _label(c)),
    ];
  }

  /// "Ayşe · 2026-12-20 · Ayşe ile kahve…": the name, the last day it was
  /// said and the start of its last words, so two of one name differ.
  static String _label(PersonCard c) {
    final last = c.mentions.isEmpty ? null : c.mentions.last;
    var words = last?.snippet ?? '';
    if (words.length > 40) words = '${words.substring(0, 40).trimRight()}…';
    return [
      c.name,
      last?.date ?? personDateKey(c.createdAt.toLocal()),
      if (words.isNotEmpty) words,
    ].join(' · ');
  }

  @override
  Future<WriteResult> write(
    KindWriteContext c, {
    required String name,
    required bool isRole,
    required String cardId,
    required bool isNew,
    required String day,
    required String snippet,
  }) async {
    if (_scopeOf(c.ownerRef) == null) {
      return const WriteResult(
        status: WriteStatus.rejected,
        error: kPersonForeignOwner,
      );
    }
    final date = DateTime.tryParse(day);
    if (date == null) {
      return const WriteResult(status: WriteStatus.rejected, error: 'day');
    }
    // An entry that is no card would be lost by a rewrite: refused.
    if (_store.unreadable(scope: _scopeOf(c.ownerRef))) {
      return const WriteResult(status: WriteStatus.rejected, error: 'unread');
    }
    // One change of a card at a time: two quick picks of one card both keep
    // their mention (the second reads what the first wrote).
    return _serial(
      cardId,
      () => _write(
        c,
        name: name,
        isRole: isRole,
        cardId: cardId,
        isNew: isNew,
        date: date,
        snippet: snippet,
      ),
    );
  }

  static const _cardKeys = {'id', 'name', 'isRole', 'createdAt', 'mentions'};

  /// The words on [card], as stored.
  static List<Map<String, Object?>> _said(Map<String, Object?> card) => [
    for (final m in card['mentions'] as List? ?? const [])
      Map<String, Object?>.from(m as Map),
  ];

  static bool _of(Map<String, Object?> mention, String recordId) =>
      mention['story'] == recordId;

  /// [recordId] made [card] and nothing else was put on it since.
  static bool _alone(Map<String, Object?> card, String recordId) =>
      card['id'] == personCardIdOf(recordId) &&
      card.keys.every(_cardKeys.contains) &&
      _said(card).every((m) => _of(m, recordId));

  /// The owner's card with the words of [recordId], as stored; null when no
  /// card has them.
  Future<Map<String, Object?>?> _cardOf(
    String ownerRef,
    String recordId,
  ) async {
    final scope = _scopeOf(ownerRef);
    if (scope == null) return null;
    for (final c in _store.readable(scope: scope)) {
      if (c.mentions.any((m) => m.story == recordId)) {
        return _writes.read(ownerRef, c.id);
      }
    }
    return null;
  }

  @override
  Future<PersonProposal?> saved(String ownerRef, String recordId) async {
    final card = await _cardOf(ownerRef, recordId);
    if (card == null) return null;
    final c = PersonCard.fromJson(card);
    final own = c.mentions.where((m) => m.story == recordId).firstOrNull;
    if (own == null) return null;
    final alone = _alone(card, recordId);
    return PersonProposal.saved(
      name: c.name,
      isRole: c.isRole,
      day: own.date,
      on: alone ? null : c.id,
      cards: alone ? const [] : await cardsNamed(ownerRef, c.name),
    );
  }

  static WriteResult _no(String why) =>
      WriteResult(status: WriteStatus.rejected, error: why);

  /// [change] on the card that holds the words of [c]'s record, with that
  /// card and [also] held for this change alone.
  Future<WriteResult> _change(
    KindWriteContext c,
    Future<WriteResult> Function(String id, Map<String, Object?> card) change, {
    String? also,
  }) async {
    final scope = _scopeOf(c.ownerRef);
    if (scope == null) return _no(kPersonForeignOwner);
    if (_store.unreadable(scope: scope)) return _no('unread');
    final id = (await _cardOf(c.ownerRef, c.recordId))?['id'];
    if (id is! String) return _no(kPersonCardGone);
    // Always in one order: two moves never wait for each other.
    final held = {id, ?also}.toList()..sort();
    Future<WriteResult> run(int i) async {
      if (i < held.length) return _serial(held[i], () => run(i + 1));
      final card = await _cardOf(c.ownerRef, c.recordId);
      return card == null || card['id'] != id
          ? _no(kPersonCardGone)
          : change(id, card);
    }

    return run(0);
  }

  Future<WriteResult> _put(
    KindWriteContext c,
    String id, {
    required Map<String, Object?> prior,
    Map<String, Object?>? card,
    ({Map<String, Object?> card, Map<String, Object?> prior})? second,
  }) => _writes.write(
    PersonCardWrite(
      ownerRef: c.ownerRef,
      idempotencyKey: c.key,
      op: card == null ? WriteOp.delete : WriteOp.update,
      cardId: id,
      source: c.source,
      occurredAt: c.occurredAt,
      card: card,
      prior: prior,
      second: second,
    ),
  );

  /// [card] without the words of [recordId]; everything else as stored.
  static Map<String, Object?> _without(
    Map<String, Object?> card,
    String recordId,
  ) => {
    ...card,
    'mentions': [
      for (final m in _said(card))
        if (!_of(m, recordId)) m,
    ],
  };

  @override
  Future<WriteResult> renameCard(
    KindWriteContext c, {
    required String name,
    required bool isRole,
  }) => _change(c, (id, card) async {
    if (!_alone(card, c.recordId)) return _no('kept');
    final scope = _scopeOf(c.ownerRef);
    final others = [
      if (scope != null)
        for (final o in _store.readable(scope: scope))
          if (o.id != id) o.name,
    ];
    if (renameMeets(name, '${card['name']}', others, _fold)) {
      return _no('exists');
    }
    return _put(
      c,
      id,
      prior: card,
      card: {...card, 'name': name, 'isRole': isRole},
    );
  });

  @override
  Future<WriteResult> move(KindWriteContext c, {required String cardId}) =>
      _change(c, also: cardId, (id, card) async {
        if (id == cardId || _alone(card, c.recordId)) return _no('kept');
        // Only the owner's own cards of this very name.
        final same = await cardsNamed(c.ownerRef, '${card['name']}');
        final to = same.any((e) => e.id == cardId)
            ? await _writes.read(c.ownerRef, cardId)
            : null;
        if (to == null) return _no(kPersonCardGone);
        final own = _said(card).firstWhere((m) => _of(m, c.recordId));
        final there = _said(to);
        // The same words of that day are on it already, or a full card would
        // lose its oldest words.
        if (there.length >= kMaxPersonMentions ||
            there.any(
              (m) => m['date'] == own['date'] && m['snippet'] == own['snippet'],
            )) {
          return _no('exists');
        }
        // Oldest first: after everything said up to that day.
        final at =
            there.lastIndexWhere(
              (m) => '${m['date']}'.compareTo('${own['date']}') <= 0,
            ) +
            1;
        return _put(
          c,
          cardId,
          prior: to,
          card: {...to, 'mentions': there..insert(at, own)},
          second: (card: _without(card, c.recordId), prior: card),
        );
      });

  @override
  Future<WriteResult> remove(KindWriteContext c) => _change(
    c,
    (id, card) => _put(
      c,
      id,
      prior: card,
      card: _alone(card, c.recordId) ? null : _without(card, c.recordId),
    ),
  );

  static final Map<String, Future<void>> _tails = {};

  static Future<T> _serial<T>(String key, Future<T> Function() run) {
    final before = _tails[key] ?? Future<void>.value();
    final result = before.then((_) => run());
    final tail = result.then<void>((_) {}, onError: (Object _) {});
    _tails[key] = tail;
    tail.whenComplete(() {
      if (identical(_tails[key], tail)) _tails.remove(key);
    });
    return result;
  }

  Future<WriteResult> _write(
    KindWriteContext c, {
    required String name,
    required bool isRole,
    required String cardId,
    required bool isNew,
    required DateTime date,
    required String snippet,
  }) async {
    final List<PersonCard> before;
    Map<String, Object?>? prior;
    final PersonSuggestion said;
    if (isNew) {
      before = const [];
      said = PersonSuggestion(name: name, isRole: isRole);
    } else {
      final saved = await _writes.read(c.ownerRef, cardId);
      if (saved == null) {
        return const WriteResult(
          status: WriteStatus.rejected,
          error: kPersonCardGone,
        );
      }
      prior = saved;
      final card = PersonCard.fromJson(saved);
      before = [card];
      // The mention joins the card the person picked, under its own name.
      said = PersonSuggestion(name: card.name, isRole: card.isRole);
    }
    final after = linkPeople(
      before,
      {said},
      date: date,
      text: snippet,
      newId: () => cardId,
      into: isNew ? const {} : {said.name: cardId},
      story: c.recordId,
    );
    final card = after.firstWhere((x) => x.id == cardId);
    return _writes.write(
      PersonCardWrite(
        ownerRef: c.ownerRef,
        idempotencyKey: c.key,
        op: isNew ? WriteOp.create : WriteOp.update,
        cardId: cardId,
        source: c.source,
        occurredAt: c.occurredAt,
        card: card.toJson(),
        prior: prior,
      ),
    );
  }
}
