/// L2-083 — the person kind's port to the people cards. The write itself is
/// [PersonCardWrites] (one journaled Hive step through the gate); this port
/// takes the owner once, refuses another owner, builds the card with the
/// people screen's own rule ([linkPeople]) and reads only the active owner's
/// cards.
library;

// Private fields, named constructor parameters.
// ignore_for_file: prefer_initializing_formals

import 'package:lifeos/application/story/kinds/person_kind.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/repositories/write/person_card_writes.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_origin.dart';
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
    Future<Iterable<StoryOriginRef>> Function(String ownerRef)? told,
  }) : _writes = writes ?? PersonCardWrites(),
       _store = store ?? const PeopleStore(),
       _scope = scope ?? ScopeService.currentScope,
       _prefs = prefs,
       _told = told;

  /// What the stories of an owner saved; without it no card is changed or
  /// deleted here.
  final Future<Iterable<StoryOriginRef>> Function(String ownerRef)? _told;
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

  static String _fold(String s) => s.trim().toLowerCase();

  @override
  Future<List<EntityRef>> cardsNamed(
    String ownerRef,
    String name, {
    String? except,
  }) async {
    final scope = _scopeOf(ownerRef);
    if (scope == null) return const [];
    final key = _fold(name);
    return [
      for (final c in _store.readable(scope: scope))
        if (c.id.isNotEmpty && c.id != except && _fold(c.name) == key)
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

  /// [card] holds one mention at most and nothing this app did not put there.
  static bool _bare(Map<String, Object?> card) {
    final said = card['mentions'];
    return card.keys.every(_cardKeys.contains) &&
        (said == null || (said is List && said.length <= 1));
  }

  /// A story of [ownerRef] made the card [cardId]: its id is made from the
  /// id of that story's record.
  Future<bool> _toldBy(String ownerRef, String cardId) async {
    final kept = await _told?.call(ownerRef);
    return kept != null &&
        kept.any(
          (e) =>
              e.kindId == PersonKind.kindId &&
              e.recordId != null &&
              personCardIdOf(e.recordId!) == cardId,
        );
  }

  @override
  Future<PersonProposal?> saved(String ownerRef, String cardId) async {
    if (_scopeOf(ownerRef) == null) return null;
    final card = await _writes.read(ownerRef, cardId);
    if (card == null || !_bare(card) || !await _toldBy(ownerRef, cardId)) {
      return null;
    }
    final c = PersonCard.fromJson(card);
    return PersonProposal.saved(
      name: c.name,
      isRole: c.isRole,
      day: c.lastSeen ?? personDateKey(c.createdAt.toLocal()),
    );
  }

  @override
  Future<WriteResult> rename(
    KindWriteContext c, {
    required String name,
    required bool isRole,
  }) => _change(c, (card) => {...card, 'name': name, 'isRole': isRole});

  @override
  Future<WriteResult> remove(KindWriteContext c) => _change(c, null);

  /// The card [c.recordId] as [edit] gives it, or taken away ([edit] null).
  Future<WriteResult> _change(
    KindWriteContext c,
    Map<String, Object?> Function(Map<String, Object?> card)? edit,
  ) {
    WriteResult no(String why) =>
        WriteResult(status: WriteStatus.rejected, error: why);
    final id = c.recordId;
    return _serial(id, () async {
      final scope = _scopeOf(c.ownerRef);
      if (scope == null) return no(kPersonForeignOwner);
      if (_store.unreadable(scope: scope)) return no('unread');
      final prior = await _writes.read(c.ownerRef, id);
      if (prior == null) return no(kPersonCardGone);
      if (!_bare(prior) || !await _toldBy(c.ownerRef, id)) return no('kept');
      final next = edit?.call(prior);
      if (next != null) {
        final name = '${next['name']}';
        final same = await cardsNamed(c.ownerRef, name, except: id);
        if (same.isNotEmpty && _fold(name) != _fold('${prior['name']}')) {
          return no('exists');
        }
      }
      return _writes.write(
        PersonCardWrite(
          ownerRef: c.ownerRef,
          idempotencyKey: c.key,
          op: c.op,
          cardId: id,
          source: c.source,
          occurredAt: c.occurredAt,
          card: next,
          prior: prior,
        ),
      );
    });
  }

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
