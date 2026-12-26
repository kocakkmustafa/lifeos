/// L2-083 — one person card behind the write gate, in the store the people
/// screen reads (`PeopleStore`: the owner's key `<scope>::people_cards_v1`
/// of the main box, the 1.6.1 bare key by its one rule).
///
/// - [PersonCardHiveExecutor]: the gate's data executor for targets
///   `people_cards/<scope>/<cardId>`: ONE card, found by its `id`. A write
///   replaces that card whole (or adds it), a delete removes it; every other
///   card stays exactly as stored. Other targets go to the next executor.
/// - [PersonCardWrites.write]: ONE journaled write, a step per card (kind
///   [kPersonCardKind]), owner from the scope, taken once; its undo puts the
///   card back exactly as it was (or removes a created one). Without a bound
///   gate it writes nothing and answers `no_gate`.
library;

// Private fields, named constructor parameters.
// ignore_for_file: prefer_initializing_formals

import 'dart:convert';

import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/people_card_keys.dart';
import 'package:lifeos/data/repositories/gate_writes.dart';
import 'package:lifeos/data/repositories/hive_data_executor.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';
import 'package:lifeos/domain/write_gate/write_lock.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// Journal kind of one person card (Hive; never a `TxFamily` kind).
const kPersonCardKind = 'person_card';

/// Error of a write refused because the active scope is not the owner's.
const kPersonCardForeignOwner = 'owner';

/// Error of a write refused because no gate is bound: nothing was written.
const kPersonCardNoGate = 'no_gate';

/// Error of a change of a card the owner no longer has.
const kPersonCardGone = 'gone';

/// Error of a change built on a card that was changed since.
const kPersonCardChanged = 'changed';

/// A step of a card that cannot be carried out safely (storage closed, an
/// entry that is no card, a card changed since it was read): an
/// [Exception], so the gate takes the write back instead of letting it out.
class PersonCardRefused implements Exception {
  const PersonCardRefused(this.message);
  final String message;
  @override
  String toString() => 'PersonCardRefused: $message';
}

/// The cards [scope] sees, as stored (plain JSON).
typedef PersonCardsRead = List<Map<String, Object?>> Function(String scope);

/// Replaces the cards of [scope] (an account first takes its bare 1.6.1
/// cards over, once).
typedef PersonCardsWrite =
    Future<void> Function(String scope, List<Map<String, Object?>> cards);

Box<dynamic> _mainBox() {
  if (!Hive.isBoxOpen('lifeos')) {
    throw const PersonCardRefused(
      'People cards: storage is not open, nothing written.',
    );
  }
  return Hive.box<dynamic>('lifeos');
}

Map<String, Object?> _plain(Map raw) => {
  for (final e in raw.entries) '${e.key}': _plainValue(e.value),
};

Object? _plainValue(Object? v) => switch (v) {
  final Map m => _plain(m),
  final List l => [for (final x in l) _plainValue(x)],
  _ => v,
};

/// What the people screen shows [scope] (`PeopleStore.list` reads the same).
/// An entry that is no card refuses the read: a write built on it would
/// drop that entry.
List<Map<String, Object?>> _storeRead(String scope) {
  if (!Hive.isBoxOpen('lifeos')) return [];
  if (PeopleCardKeys.unreadable(_mainBox(), scope)) {
    throw const PersonCardRefused(
      'People cards unreadable; nothing read or written.',
    );
  }
  return [for (final m in PeopleCardKeys.read(_mainBox(), scope)) _plain(m)];
}

Future<void> _storeWrite(String scope, List<Map<String, Object?>> cards) async {
  final box = _mainBox();
  await PeopleCardKeys.adoptLegacy(box, scope);
  await PeopleCardKeys.write(box, scope, cards, put: HiveService.writeBox);
}

class PersonCardHiveExecutor implements StoreExecutor {
  PersonCardHiveExecutor({
    required StoreExecutor others,
    PersonCardsRead? read,
    PersonCardsWrite? write,
  }) : _others = others,
       _read = read ?? _storeRead,
       _write = write ?? _storeWrite;

  final StoreExecutor _others;

  /// The next executor of the gate's chain.
  StoreExecutor get others => _others;
  final PersonCardsRead _read;
  final PersonCardsWrite _write;

  static const box = 'people_cards';

  /// Card targets whose change was built on a card read before: target ->
  /// that card as read. Checked inside the card lock: a card removed or
  /// changed since (on the people screen) is not written again or
  /// overwritten; the step fails and nothing of it stays.
  static final Map<String, Map<String, Object?>> _expected = {};

  /// Expects [target] to hold [card] when its change is written.
  static void expect(String target, Map<String, Object?> card) =>
      _expected[target] = card;

  /// Forgets what [target] was expected to hold.
  static void release(String target) => _expected.remove(target);

  static String target(String scope, String cardId) => '$box/$scope/$cardId';

  /// (scope, cardId) of a card target; null for any other target. A card
  /// target with an empty part or a '::' throws.
  static (String, String)? route(StoreKind store, String target) {
    if (store != StoreKind.hive) return null;
    final (b, key) = HiveDataExecutor.parseTarget(target);
    if (b != box) return null;
    final parts = key.split('/');
    if (parts.length != 2 || parts.any((p) => p.isEmpty || p.contains('::'))) {
      throw FormatException('person target must be box/scope/id: $target');
    }
    return (parts[0], parts[1]);
  }

  @override
  Future<Map<String, Object?>?> read(StoreKind store, String target) async {
    final r = route(store, target);
    if (r == null) return _others.read(store, target);
    final (scope, id) = r;
    for (final c in _read(scope)) {
      if (c['id'] == id) return c;
    }
    return null;
  }

  @override
  Future<void> write(
    StoreKind store,
    String target,
    Map<String, Object?> payload,
  ) async {
    final r = route(store, target);
    if (r == null) return _others.write(store, target, payload);
    final (scope, id) = r;
    final card = <String, Object?>{...payload, 'id': id};
    // One change of the people cards at a time; every other card stays
    // exactly as stored.
    final expected = _expected[target];
    await PeopleCardKeys.serial(() async {
      final all = _read(scope);
      final i = all.indexWhere((c) => c['id'] == id);
      if (expected != null &&
          (i < 0 || jsonEncode(all[i]) != jsonEncode(expected))) {
        throw const PersonCardRefused(
          'People card changed or removed; nothing written.',
        );
      }
      if (i >= 0) {
        all[i] = card;
      } else {
        all.add(card);
      }
      await _write(scope, all);
      // It holds the new card now: taking this step back is no change of a
      // card read before.
      _expected.remove(target);
    });
  }

  @override
  Future<void> delete(StoreKind store, String target) async {
    final r = route(store, target);
    if (r == null) return _others.delete(store, target);
    final (scope, id) = r;
    final expected = _expected[target];
    await PeopleCardKeys.serial(() async {
      final all = _read(scope);
      // A deletion built on a card read before takes away only that card.
      final now = all.where((c) => c['id'] == id).firstOrNull;
      if (expected != null &&
          (now == null || jsonEncode(now) != jsonEncode(expected))) {
        throw const PersonCardRefused(
          'People card changed or removed; nothing written.',
        );
      }
      final kept = [
        for (final c in all)
          if (c['id'] != id) c,
      ];
      if (kept.length != all.length) await _write(scope, kept);
    });
  }

  @override
  Future<void> putJournal(JournalEntry entry) => _others.putJournal(entry);
  @override
  Future<JournalEntry?> getJournal(String journalId) =>
      _others.getJournal(journalId);
  @override
  Future<List<JournalEntry>> journalByStatus(JournalStatus status) =>
      _others.journalByStatus(status);
  @override
  Future<bool> isStepDone(String idempotencyKey, int stepNo) =>
      _others.isStepDone(idempotencyKey, stepNo);
  @override
  Future<void> markStepDone(String idempotencyKey, int stepNo) =>
      _others.markStepDone(idempotencyKey, stepNo);
}

/// One gate write of a person card.
class PersonCardWrite {
  const PersonCardWrite({
    required this.ownerRef,
    required this.idempotencyKey,
    required this.op,
    required this.cardId,
    required this.source,
    required this.occurredAt,
    this.card,
    this.prior,
    this.second,
  });

  /// `'guest'` or `'acct:<scope>'`; the active scope must be its.
  final String ownerRef;
  final String idempotencyKey;

  /// create (a new card [cardId]), update (the saved card [cardId]) or
  /// delete (that card, [prior] as read, no [card]).
  final WriteOp op;
  final String cardId;
  final WriteSource source;
  final DateTime occurredAt;

  /// The whole card as it is to be stored (`PersonCard.toJson`).
  final Map<String, Object?>? card;

  /// For an update or a delete: the card as read when it was decided. The
  /// write is refused when the stored card is no longer exactly this one.
  final Map<String, Object?>? prior;

  /// Another saved card changed by the same write (an update only), as it is
  /// to be stored and as it was read. Both change or none, and one undo puts
  /// both back.
  final ({Map<String, Object?> card, Map<String, Object?> prior})? second;
}

class PersonCardWrites {
  PersonCardWrites({
    StoreExecutor? Function()? executor,
    String Function()? scope,
    DateTime Function()? clock,
  }) : _executor = executor ?? (() => TrackerEntryGateWriter.executor),
       _scope = scope ?? ScopeService.currentScope,
       _clock = clock;

  final StoreExecutor? Function() _executor;
  final String Function() _scope;
  final DateTime Function()? _clock;

  static const _rejected = WriteStatus.rejected;

  /// The card [cardId] of the active owner, when it is [ownerRef]'s.
  Future<Map<String, Object?>?> read(String ownerRef, String cardId) async {
    final ex = _executor();
    final scope = _scope();
    if (ex == null || ownerRefForScope(scope) != ownerRef || cardId.isEmpty) {
      return null;
    }
    return ex.read(
      StoreKind.hive,
      PersonCardHiveExecutor.target(scope, cardId),
    );
  }

  /// ONE journaled write of [w]. The scope is taken once, here; the target
  /// carries it.
  Future<WriteResult> write(PersonCardWrite w) async {
    final ex = _executor();
    if (ex == null || JournaledWriters.current == null) {
      return const WriteResult(status: _rejected, error: kPersonCardNoGate);
    }
    final scope = _scope();
    if (ownerRefForScope(scope) != w.ownerRef) {
      return const WriteResult(
        status: _rejected,
        error: kPersonCardForeignOwner,
      );
    }
    final card = w.card;
    final prior = w.prior;
    // A deletion names the card as it was read: only that one goes.
    final fits = w.op == WriteOp.delete
        ? card == null && prior != null
        : card != null && card['id'] == w.cardId;
    final second = w.second;
    final secondId = second?.card['id'];
    final pair =
        second == null ||
        (w.op == WriteOp.update &&
            prior != null &&
            secondId is String &&
            secondId.isNotEmpty &&
            secondId != w.cardId &&
            second.prior['id'] == secondId);
    if (!fits || !pair || w.cardId.isEmpty) {
      return const WriteResult(status: _rejected, error: 'card');
    }
    final target = PersonCardHiveExecutor.target(scope, w.cardId);
    final other = second == null
        ? null
        : PersonCardHiveExecutor.target(scope, '$secondId');
    if (w.op != WriteOp.create) {
      final now = await ex.read(StoreKind.hive, target);
      if (now == null) {
        return const WriteResult(status: _rejected, error: kPersonCardGone);
      }
      // Built on a card that changed since: refused, nothing written.
      if (prior != null && jsonEncode(now) != jsonEncode(prior)) {
        return const WriteResult(status: _rejected, error: kPersonCardChanged);
      }
    }
    if (second != null && other != null) {
      final now = await ex.read(StoreKind.hive, other);
      if (now == null) {
        return const WriteResult(status: _rejected, error: kPersonCardGone);
      }
      if (jsonEncode(now) != jsonEncode(second.prior)) {
        return const WriteResult(status: _rejected, error: kPersonCardChanged);
      }
      PersonCardHiveExecutor.expect(other, second.prior);
    }
    if (prior != null) PersonCardHiveExecutor.expect(target, prior);
    try {
      return await _commit(w, ex, [
        (target, card ?? const {}),
        if (second != null && other != null) (other, second.card),
      ]);
    } finally {
      if (prior != null) PersonCardHiveExecutor.release(target);
      if (other != null) PersonCardHiveExecutor.release(other);
    }
  }

  Future<WriteResult> _commit(
    PersonCardWrite w,
    StoreExecutor ex,
    List<(String, Map<String, Object?>)> cards,
  ) {
    return GateWrites.steps(
      StepsWriteRequest(
        kind: kPersonCardKind,
        op: w.op,
        // Both cards: the undo data holds them, so the erasure of either
        // empties the row and waits for it.
        recordId: journalRecordIdOf([
          w.cardId,
          ?w.second?.card['id'] as String?,
        ]),
        ownerRef: w.ownerRef,
        source: w.source,
        occurredAt: w.occurredAt.millisecondsSinceEpoch,
        idempotencyKey: w.idempotencyKey,
        steps: [
          for (final (i, (target, card)) in cards.indexed)
            WriteStep(
              stepNo: i,
              store: StoreKind.hive,
              op: w.op,
              target: target,
              payload: card,
            ),
        ],
      ),
      ex,
      clock: _clock,
    );
  }
}
