/// L2-045 — an erased record leaves the protected copy of the old store too.
/// Bound at the start whatever the copy's switch says: with no copy there is
/// nothing to find, and a copy made before the switch was closed is cleaned.
library;

import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/legacy_copy_runtime.dart';
import 'package:lifeos/application/story/kinds/category_kind.dart';
import 'package:lifeos/application/story/kinds/person_kind.dart';
import 'package:lifeos/application/story/kinds/plan_kind.dart';
import 'package:lifeos/application/story/kinds/tracker_kind.dart';
import 'package:lifeos/core/services/owner_traces.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/owned_box.dart';
import 'package:lifeos/core/storage/owned_boxes.dart';
import 'package:lifeos/core/storage/people_card_keys.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/core/storage/user_profile_store.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/legacy_copy_brain.dart';
import 'package:lifeos/data/repositories/legacy_copy_sources.dart';
import 'package:lifeos/data/repositories/legacy_copy_store.dart'
    show LegacyCopier;
import 'package:lifeos/data/repositories/legacy_entry_lists.dart';
import 'package:lifeos/data/repositories/legacy_erasure_debts.dart';
import 'package:lifeos/data/repositories/legacy_hold_erasure.dart';
import 'package:lifeos/data/repositories/write_gate_startup.dart'
    show kInverseRetention;
import 'package:lifeos/domain/migration/legacy_copy_codec.dart';
import 'package:lifeos/domain/migration/legacy_copy_plan.dart';
import 'package:lifeos/domain/write_gate/item_list_undo.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/data/brain_id_scope.dart';
import 'package:lifeos/features/brain/data/brain_legacy_claim.dart';
import 'package:lifeos/features/finance/domain/finance_story_expense.dart'
    show storyRecordIdOfTx;

/// Sets [RecordErasureHook.copyHandler] and widens
/// [RecordErasureHook.pendingFilter] by the records the copy still holds.
/// Must run AFTER the filter of the gate is set.
void bindLegacyHoldErasure(AppDatabase db) {
  LegacyHoldEraser eraserOf(LegacyLiveValues values) => LegacyHoldEraser(
    db,
    live: values.read,
    ownsUnclaimed: _ownsUnclaimed,
    wentTo: _guestWentTo,
  );
  final eraser = eraserOf(LegacyLiveValues(db));
  final debts = LegacyErasureDebts(db);
  LegacyCopier.wentAway = (sourceRef, heldAt) {
    if (LegacyEntryLists.ownerRefOf(sourceRef) != 'guest') return false;
    final meta = HiveService.readAppMeta();
    final first = meta == null ? null : GuestDataClaim.ownerOf(meta);
    if (first == null) return false;
    final went = _guestWentTo(
      RecordErasureHook.ownerRefOfScope(first),
      sourceRef,
    );
    // People are told apart by their own id later, whoever has them.
    if (went == null || went.until == null && _isPeople(sourceRef)) {
      return false;
    }
    return went.until == null ||
        heldAt <= went.until! + LegacyHoldEraser.pageMs;
  };
  RecordErasureHook.copyNote = (ids, owner) =>
      debts.note(LegacyDebtSort.cut, ids, owner);
  RecordErasureHook.takenNote = (id, owner, journalId) =>
      debts.note(LegacyDebtSort.taken, [id], owner, at: journalId);
  ItemListUndo.takingOut = (ids, owner, undoId) async {
    for (final id in ids) {
      await RecordErasureHook.taken(id, owner, undoId);
    }
  };
  RecordErasureHook.leftNote = (place, id, owner) =>
      debts.note(LegacyDebtSort.left, ['$place/$id'], owner);
  RecordErasureHook.backNote = (place, id, owner) =>
      debts.settled(LegacyDebtSort.left, '$place/$id', owner);
  RecordErasureHook.standsNote = (ids, owner) async {
    for (final d in await debts.open()) {
      if (d.sort == LegacyDebtSort.taken &&
          d.ownerRef == owner &&
          ids.contains(d.id)) {
        await debts.settled(d.sort, d.id, owner);
      }
    }
  };
  RecordErasureHook.copyHandler = (id, owner) async {
    var settled = false;
    try {
      settled = await _forget(db, eraser, id, owner, null);
    } finally {
      // What could not be read or written now is asked again at the next start.
      await (settled
          ? debts.settled(LegacyDebtSort.cut, id, owner)
          : debts.note(LegacyDebtSort.cut, [id], owner));
      await debts.settled(LegacyDebtSort.seen, id, owner);
    }
  };
  _finish = (now) async {
    final cutoff = now.subtract(kInverseRetention).millisecondsSinceEpoch;
    final values = LegacyLiveValues(db, closed: {});
    final eraser = eraserOf(values);
    await _sweep(eraser, debts);
    for (final d in await debts.open()) {
      await RecordErasureHook.guard([d.id], () async {
        final (:proof, :wait) = await debts.proofOf(d, cutoff);
        if (wait) return;
        if (d.sort == LegacyDebtSort.left) {
          final [store, name, ...rest] = d.id.split('/');
          if (await eraser.leave(
            '$store/$name',
            rest.join('/'),
            d.ownerRef,
            proof!.ts,
          )) {
            await debts.settled(d.sort, d.id, d.ownerRef);
          }
          return;
        }
        var gone = false;
        final done = proof != null
            ? await _forget(
                db,
                eraser,
                d.id,
                d.ownerRef,
                proof,
                gone: () => gone = true,
              )
            : d.sort != LegacyDebtSort.cut ||
                  await eraser.renew(d.id, d.ownerRef);
        if (gone && d.sort == LegacyDebtSort.cut) {
          // Cut before its undo data went: nothing brings the record back.
          await RecordErasureHook.ownedHandler?.call(d.id, d.ownerRef);
        }
        if (done) await debts.settled(d.sort, d.id, d.ownerRef);
      });
      // Leave the screen its frame in between.
      await Future<void>.delayed(Duration.zero);
    }
    for (final m in await legacyMarkedOver(db, values.read)) {
      await eraser.eraseMarked(m.sourceRef, m.ownerRef);
    }
    await _follow(db, eraser, debts, now.millisecondsSinceEpoch);
  };
  guestCellsWent = (stored, to) => eraser.markMoved(stored, (id) async {
    final scoped = BrainIdScope.scoped(to, BrainIdScope.logical('guest', id));
    final v = await LegacyLiveValues(db).read('brain/cells/$scoped');
    return v?.value?.ownerRef == to;
  });
  OwnerTraces.earlierCopies = (scope, guestRows, movedRows) async {
    final owed = await eraser.eraseMovedOf(
      RecordErasureHook.ownerRefOfScope(scope),
      boxes: HiveService.allAccountScopedBoxNames,
      guestRows: guestRows,
      movedRows: movedRows,
    );
    await debts.note(LegacyDebtSort.cut, owed, 'guest');
  };
  OwnerTraces.copiesOfErase = (scope) async {
    final owner = RecordErasureHook.ownerRefOfScope(scope);
    final now = eraserOf(LegacyLiveValues(db, closed: {}));
    // An erase that was cut is settled first: what it took is not "missing".
    await _sweep(now, debts);
    final before = await now.unnamed();
    if (before == null) return ({required whole}) async {};
    await debts.wipeBegins(owner, before.missing);
    return ({required whole}) async {
      try {
        if (whole) await debts.wipeWhole(owner);
        await _sweep(
          eraserOf(LegacyLiveValues(db, closed: {})),
          debts,
          stood: before.stood,
        );
      } catch (e) {
        // The note stays: settled at the next start.
        debugPrint('legacy_hold_erasure: later: ${e.runtimeType}');
      }
    };
  };
  final inner = RecordErasureHook.pendingFilter;
  RecordErasureHook.pendingFilter = (ids) async => {
    ...inner == null ? ids : await inner(ids),
    ...await eraser.held(ids, RecordErasureHook.currentOwnerRef()),
  };
}

/// What erases of everything a person has took from the old stores leaves the
/// copies that name no owner. Open until every store could be read.
Future<void> _sweep(
  LegacyHoldEraser eraser,
  LegacyErasureDebts debts, {
  Map<String, String> stood = const {},
}) async {
  for (final w in await debts.wipes()) {
    final unread = await eraser.sweep(
      w.ownerRef,
      missing: w.missing,
      whole: w.whole,
      only: w.only,
      stood: stood,
    );
    await debts.wipeLeft(w.ownerRef, unread);
  }
}

/// Once a day, while there is a copy: what it holds of records that stand
/// becomes what they are now, whoever wrote them and however, so that only
/// what is missing needs a proof. With the copy's switch on its own run does
/// the same and more.
Future<void> _follow(
  AppDatabase db,
  LegacyHoldEraser eraser,
  LegacyErasureDebts debts,
  int now,
) async {
  final any = await db.customSelect('SELECT 1 FROM legacy_holds LIMIT 1').get();
  if (any.isEmpty) return;
  final last = await debts.followedAt();
  if (last != null && now >= last && now - last < _followEvery) return;
  final undoable = await debts.undoable();
  prepareLegacyCopy();
  await LegacyCopier(db, moneyOf: legacyCopyMoney).follow(
    await legacyCopySources(db, brain: LegacyLiveValues.brain),
    undoable: undoable,
  );
  final meta = HiveService.readAppMeta();
  final first = meta == null ? null : GuestDataClaim.ownerOf(meta);
  if (first != null) {
    final to = RecordErasureHook.ownerRefOfScope(first);
    await eraser.follow(
      to,
      (ref) => ref.startsWith('brain/cells/')
          ? 'brain/cells/${BrainIdScope.scoped(to, BrainIdScope.logical('guest', ref.substring('brain/cells/'.length)))}'
          : ref.replaceFirst('/s:guest::', '/s:$first::'),
      undoable: undoable,
    );
  }
  await debts.followed(now);
}

const _followEvery = 24 * 60 * 60 * 1000;

Future<bool> _forget(
  AppDatabase db,
  LegacyHoldEraser eraser,
  String id,
  String owner,
  LegacyProof? proof, {
  void Function()? gone,
}) async {
  var settled = true;
  for (final one in {id, ...await _earlierIdsOf(db, id)}) {
    settled =
        await eraser.erase(one, owner, proof: proof, gone: gone) && settled;
    // A story expense stands in the story's own entries under another id.
    final story = storyRecordIdOfTx(one);
    if (story != null && story != one) {
      settled = await eraser.erase(story, owner, proof: proof) && settled;
    }
  }
  return settled;
}

Future<void> Function(DateTime now)? _finish;

/// Settles what was noted for the copy, whoever is signed in: erasures that
/// were cut and deletions whose undo time has ended, each only while it is
/// the last thing known about its record ([LegacyErasureDebts.proofOf]), and
/// rows that are only marked and cannot come back. After the gate's own
/// start; never throws.
Future<void> finishLegacyHoldErasures({DateTime? now}) async {
  try {
    await _finish?.call(now ?? DateTime.now());
  } catch (e) {
    debugPrint('legacy_hold_erasure: later: ${e.runtimeType}');
  }
}

/// Told by the move of the guest's memory which cells (stored ids) went to
/// the account `to`, before the move is noted as done: cut, it is told again.
/// Null = nothing is bound.
Future<void> Function(Iterable<String> stored, String to)? guestCellsWent;

bool _isPeople(String sourceRef) => PeopleCardKeys.isPeopleKey(sourceRef);

String _scopeOf(String owner) => owner == 'guest'
    ? ScopeService.guestScope
    : owner.substring('acct:'.length);

bool _ownsUnclaimed(String owner, {bool brain = false}) {
  if (!brain) return OwnedBox.ownsBare(_scopeOf(owner));
  final meta = HiveService.readAppMeta();
  return meta != null &&
      BrainLegacyClaim.decide(
            meta: meta,
            currentScope: _scopeOf(owner),
          ).claimant ==
          owner;
}

/// The rules of the moves themselves: `GuestDataClaim` for the boxes, the
/// person's answer for the memory (`GuestMemoryMove`). Trackers, their entries
/// and plans, lifestyle records and rows of the main database that name the
/// guest never move.
({int? until})? _guestWentTo(String owner, String sourceRef) {
  if (owner == 'guest') return null;
  final meta = HiveService.readAppMeta();
  final first = meta == null ? null : GuestDataClaim.ownerOf(meta);
  final [store, name, ...rest] = sourceRef.split('/');
  // Ids of facts and people are made once: nobody else has the same. The
  // cells are marked by their move.
  const byId = (until: null);
  final memory = store == 'hive' && name == 'ai_memory_facts';
  if (memory && first == null) return byId;
  if (meta == null || first != _scopeOf(owner)) return null;
  if (memory || store == 'brain') return byId;
  if (store != 'hive') return null;
  final key = rest.join('/');
  final unit = switch (name) {
    HealthEntryStore.boxName => GuestDataClaim.healthUnit,
    UserProfileStore.boxName => GuestDataClaim.profileUnit,
    'streak_day_statuses' || 'streak_user_status' => GuestDataClaim.streakUnit,
    PeopleCardKeys.boxName when PeopleCardKeys.isPeopleKey(key) => null,
    PeopleCardKeys.boxName when key.endsWith('::journal_entries') =>
      GuestDataClaim.journalUnit,
    _ => OwnedBoxes.byName(name)?.claimUnit ?? '',
  };
  if (unit == null) return byId;
  if (unit.isEmpty) return null;
  final state = meta[GuestDataClaim.metaKey];
  final moved =
      state is Map &&
          state[GuestDataClaim.decisionField] == GuestDataClaim.move ||
      unit == GuestDataClaim.journalUnit &&
          GuestDataClaim.journalLegacyInGuest(meta);
  return moved ? (until: GuestDataClaim.claimedAt(meta, unit)) : null;
}

/// A record of a story or of an import that was undone and chosen again gets
/// the id of its next attempt (`<kind>:<write key>:<attempt>`, or one made of
/// it). The ids of its earlier attempts, which stand no more.
Future<Set<String>> _earlierIdsOf(AppDatabase db, String id) async {
  final direct = _attempt.firstMatch(id);
  if (direct != null) {
    return {
      for (var n = int.parse(direct[2]!) - 1; n > 0; n--) '${direct[1]}$n',
    };
  }
  if (id.contains(':')) return const {};
  final any = await db.customSelect('SELECT 1 FROM legacy_holds LIMIT 1').get();
  if (any.isEmpty) return const {};
  final again = await db
      .customSelect(
        "SELECT journal_id FROM write_journals WHERE (journal_id LIKE 'j-story:%' "
        "OR journal_id LIKE 'j-src:%') AND journal_id NOT LIKE '%:1'",
      )
      .get();
  for (final r in again) {
    final m = _attempt.firstMatch(
      r.read<String>('journal_id').replaceFirst('j-', 'x:'),
    );
    if (m == null) continue;
    final key = m[1]!.substring(2);
    for (final (kind, idOf) in _made) {
      if (idOf('$kind:$key${m[2]}') != id) continue;
      return {
        for (var n = int.parse(m[2]!) - 1; n > 0; n--) idOf('$kind:$key$n'),
      };
    }
  }
  return const {};
}

final _attempt = RegExp(r'^([^:]+:(?:story|src):.+:)(\d{1,4})$');

/// Kinds whose record has an id made of the story record id.
final _made = <(String, String Function(String))>[
  (TrackerKind.kindId, trackerIdOf),
  (CategoryKind.kindId, trackerIdOf),
  (PlanKind.kindId, planIdOf),
  (PersonKind.kindId, personCardIdOf),
];

/// The old store as an erasure asks it: one value under one source ref.
final class LegacyLiveValues {
  const LegacyLiveValues(this.db, {this.closed});
  final AppDatabase db;

  /// Boxes the app has not opened yet, read once as the copy reads them.
  /// Null: a closed box gives no answer.
  final Map<String, LegacyCopySource?>? closed;

  /// The open brain, set where the app opens it; null = not wired.
  static BrainPersistenceOwner? Function()? brain;

  /// Null when the store of [sourceRef] cannot be read now.
  Future<LegacyLive?> read(String sourceRef) async {
    final [store, name, ...rest] = sourceRef.split('/');
    final key = rest.join('/');
    switch (store) {
      case 'hive':
        final box = _boxNow(name);
        if (box == null) {
          final late = closed;
          if (late == null) return null;
          if (!late.containsKey(name)) late[name] = await legacyBoxSource(name);
          return switch (late[name]) {
            final HiveBoxCopySource s => (value: s.valueOf(sourceRef)),
            _ => null,
          };
        }
        return (value: HiveBoxCopySource(box).valueOf(sourceRef));
      case 'drift':
        final entry = legacyDriftEntry(name);
        final id = legacyDecode(key);
        if (entry == null || id is! List || id.isEmpty) return null;
        return (
          value: await DriftTableCopySource(
            db,
            name,
            entry,
            withoutOver: true,
          ).rowOf(id),
        );
      case 'brain':
        final owner = brain?.call();
        if (owner == null || owner.mode != BrainStorageMode.encrypted) {
          return null;
        }
        return (
          value: await BrainTableCopySource(owner.database, name).rowOf(key),
        );
      case 'setting' when name == 'preferences':
        return (
          value: await (await legacyPreferencesSource()).valueOf(sourceRef),
        );
    }
    return null;
  }

  /// The box when it is open with plain values; a closed one, or one of typed
  /// objects (the day summaries, which are computed), gives no answer.
  static Box<dynamic>? _boxNow(String name) {
    if (!Hive.isBoxOpen(name)) return null;
    final tries = <Box<dynamic> Function()>[
      () => Hive.box<dynamic>(name),
      () => Hive.box<Map>(name),
      () => Hive.box<String>(name),
    ];
    for (final get in tries) {
      try {
        return get();
      } on HiveError catch (_) {}
    }
    return null;
  }
}
