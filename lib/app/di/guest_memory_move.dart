/// L2-022: the guest area's memory (brain cells, their relations, memory facts
/// and insights) moves to an account only when the person says so, and only to
/// the account that owns the guest's other records (`GuestDataClaim.ownerOf`,
/// the first one of the phone). No later account is asked or can take it.
///
/// Order of a move: the answer is stored, the brain moves in one database step,
/// the facts move row by row, the answer is closed. Cut anywhere, [resume]
/// finishes it for the same account. Without a readable, lasting store nothing
/// is asked and nothing moves.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/app/di/account_rows_follow.dart';
import 'package:lifeos/app/di/legacy_hold_erasure_binding.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/capture_erase_intents.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/guest_legacy_rows.dart';
import 'package:lifeos/core/storage/guest_memory_job.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/journal_store.dart';
import 'package:lifeos/core/storage/people_card_keys.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/core/storage/user_profile_store.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_id_scope.dart';
import 'package:lifeos/features/brain/data/brain_owner_move.dart';
import 'package:lifeos/features/brain/data/guest_pending_erase.dart';
import 'package:lifeos/features/brain/data/people_store.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/story_day_cells.dart' show kStorySumKinds;
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';

/// What the question (or the card in Settings) is about.
@immutable
class GuestMemoryOffer {
  const GuestMemoryOffer({
    required this.scope,
    required this.cells,
    required this.facts,
    required this.answered,
    this.people = 0,
    this.staying = 0,
    this.unfinished = false,
    this.tookGuestRecords,
  });

  final String scope;

  /// Brain cells and visible facts that would move now.
  final int cells;
  final int facts;

  /// L2-083: the guest's people cards that would move now.
  final int people;

  /// Cells and visible facts that stay in the guest area even after a yes: the
  /// account has the same one already, or no room for more facts.
  final int staying;

  /// The person has answered before: do not ask again, offer it in Settings.
  final bool answered;

  /// The person said yes and the move is not finished yet.
  final bool unfinished;

  /// See [GuestDataClaim.tookGuestRecords].
  final bool? tookGuestRecords;

  int get total => cells + facts + people;
}

enum GuestMemoryMoveResult {
  moved,

  /// Begun and interrupted; it goes on by itself, for the same account.
  unfinished,

  /// Nothing was touched.
  notStarted,
}

class GuestMemoryMove {
  GuestMemoryMove(this._ref);

  /// `HealthEntryStore.boxName`, spelled out: the backup scope test reads box
  /// names from the file that opens them.
  static const String _healthBox = 'health_daily_entries';

  final Ref _ref;
  Future<void> _tail = Future<void>.value();

  /// One at a time: a repeated tap waits and then finds nothing left to do.
  Future<T> _alone<T>(Future<T> Function() action) {
    final result = _tail.then((_) => action());
    _tail = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  MemoryFactsService get _facts => _ref.read(memoryFactsServiceProvider);

  /// The main box of the people cards; null when it is not open.
  static Box<dynamic>? _peopleBox() =>
      Hive.isBoxOpen('lifeos') ? Hive.box<dynamic>('lifeos') : null;

  static String _owner(String scope) => FinanceOwnerRefs.forScope(scope);
  static String get _guest => _owner(ScopeService.guestScope);

  bool get _brainLasts =>
      _ref.read(brainStorageModeProvider) == BrainStorageMode.encrypted;

  /// The guest's unfinished erases as a rule for its cells. Null: they cannot
  /// be read completely, so a row being erased could slip through.
  Future<BrainPendingErase?> _pendingErase() async {
    const guest = ScopeService.guestScope;
    final intents = CaptureEraseIntents.pendingNow(guest);
    if (intents == null) return null;
    final stored = await const CaptureEraseIntents().pending(guest);
    if (stored.length != intents.length) return null;
    final rows = <String, Map<dynamic, dynamic>>{};
    if (intents.any((x) => x.kind == 'water' || x.kind == 'sleep')) {
      if (!Hive.isBoxOpen(_healthBox)) return null;
      final box = Hive.box<Map>(_healthBox);
      const prefix = '$guest::';
      for (final key in box.keys) {
        if (key is! String || !key.startsWith(prefix)) continue;
        if (box.get(key) case final row?) {
          rows[key.substring(prefix.length)] = row;
        }
      }
    }
    return guestPendingErase(intents, rows);
  }

  /// Is [scope] the account the guest's other records belong to? Not known
  /// counts as no: nothing is offered until it is.
  static bool _isFirstAccount(String scope) {
    final meta = HiveService.readAppMeta();
    return meta != null && GuestDataClaim.ownerOf(meta) == scope;
  }

  /// Does [scope] have a profile, journal or health record?
  Future<bool> _hasRecords(String scope) async {
    bool has(Box<dynamic> box) =>
        box.keys.any((k) => '$k'.startsWith('$scope::'));
    final journal = HiveService.readBox(JournalStore.key(scope));
    return (journal is List && journal.isNotEmpty) ||
        has(Hive.box<Map>(_healthBox)) ||
        has(await UserProfileStore.open());
  }

  /// What the signed-in account may take over now. Null: nothing to offer, or
  /// it cannot be told.
  Future<GuestMemoryOffer?> offer() => _alone(() async {
    final scope = ScopeService.currentScope();
    if (scope == ScopeService.guestScope || !_brainLasts) return null;
    try {
      // Decides who has the guest's other records; safe to repeat.
      await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
      if (!_isFirstAccount(scope)) return null;
      await _releaseLegacyRule(scope);
      final erase = await _pendingErase();
      final state = _facts.guestMemoryState(scope);
      final meta = HiveService.readAppMeta();
      final peopleBox = _peopleBox();
      if (erase == null || state == null || meta == null || peopleBox == null) {
        return null;
      }
      if (state.otherUnfinished) return null;
      final plan = await _ref
          .read(brainStoreProvider)
          .previewOwnerMove(
            from: _guest,
            to: _owner(scope),
            pendingErase: erase,
          );
      final guestHasRecords = await _hasRecords(ScopeService.guestScope);
      // Next to an unfinished erase the claim leaves copies behind on purpose.
      final tookRecords =
          guestHasRecords &&
              CaptureEraseIntents.hasPending(ScopeService.guestScope)
          ? null
          : GuestDataClaim.tookGuestRecords(
              meta,
              scope,
              guestHasRecords: guestHasRecords,
              scopeHasRecords: await _hasRecords(scope),
            );
      if (scope != ScopeService.currentScope()) return null;
      final offer = GuestMemoryOffer(
        scope: scope,
        cells: plan.cells.length,
        facts: state.facts,
        people: PeopleCardKeys.guestCardsFor(peopleBox, scope).length,
        staying: plan.keptCells + state.staying,
        answered: state.job != null,
        unfinished: state.job?.isMoving ?? false,
        tookGuestRecords: tookRecords,
      );
      return offer.total > 0 || offer.unfinished ? offer : null;
    } catch (e) {
      debugPrint('Guest memory: no offer (${e.runtimeType})');
      return null;
    }
  });

  /// "Yes" for the account the question named. If somebody else is signed in
  /// by now, or it is not the first account, nothing moves.
  Future<GuestMemoryMoveResult> accept(String scope) => _alone(() async {
    var begun = false;
    try {
      return await AccountSwitchBarrier.hold(() async {
        if (scope == ScopeService.guestScope ||
            scope != ScopeService.currentScope() ||
            !_brainLasts ||
            !_isFirstAccount(scope)) {
          return GuestMemoryMoveResult.notStarted;
        }
        final erase = await _pendingErase();
        final peopleBox = _peopleBox();
        if (erase == null || peopleBox == null) {
          return GuestMemoryMoveResult.notStarted;
        }
        final plan = await _ref
            .read(brainStoreProvider)
            .previewOwnerMove(
              from: _guest,
              to: _owner(scope),
              pendingErase: erase,
            );
        final resumed = _facts.guestMemoryState(scope)?.job?.isMoving ?? false;
        final job = await _facts.beginGuestMove(
          scope,
          cells: plan.versions,
          people: PeopleCardKeys.guestCardsFor(peopleBox, scope).toList(),
        );
        if (job == null) return GuestMemoryMoveResult.notStarted;
        begun = true;
        return await _finish(job, resumed: resumed)
            ? GuestMemoryMoveResult.moved
            : GuestMemoryMoveResult.unfinished;
      });
    } catch (e) {
      debugPrint('Guest memory: move interrupted (${e.runtimeType})');
      // Also when only the write of the answer reported an error.
      return begun || (_facts.guestMemoryState(scope)?.job?.isMoving ?? false)
          ? GuestMemoryMoveResult.unfinished
          : GuestMemoryMoveResult.notStarted;
    } finally {
      _refresh();
    }
  });

  /// "No": only the answer is stored.
  Future<void> decline(String scope) => _alone(() async {
    if (scope != ScopeService.currentScope()) return;
    try {
      await _facts.declineGuestMove(scope);
    } catch (e) {
      debugPrint('Guest memory: answer not stored (${e.runtimeType})');
    }
    if (_ref.mounted) _ref.invalidate(guestMemoryOfferProvider);
  });

  /// Finishes interrupted moves, whichever account is signed in: the rows were
  /// promised to the one in the job. Not in the guest area: there the guest's
  /// own writers and erases run on the same cells. The barrier keeps it so.
  Future<void> resume() =>
      _alone(() => AccountSwitchBarrier.hold(_finishAllOpen));

  Future<void> _finishAllOpen() async {
    if (!_brainLasts ||
        ScopeService.currentScope() == ScopeService.guestScope) {
      return;
    }
    var finished = false;
    for (final job in _facts.unfinishedGuestMoves() ?? const []) {
      try {
        finished |= await _finish(job, resumed: true);
      } catch (e) {
        debugPrint('Guest memory: move still open (${e.runtimeType})');
      }
    }
    if (finished) _refresh();
  }

  Future<bool> _finish(GuestMemoryJob job, {required bool resumed}) async {
    // A wipe waits for this lease; it cannot run between the two parts.
    final lease = BackupLifecycle.begin();
    try {
      if (!job.brainDone) {
        final erase = await _pendingErase();
        if (erase == null) return false;
        // L2-100, L2-156: a day that adds up (water, caffeine, a workout) may
        // be joined with the account's own; its other writers wait.
        final plan = await RecordErasureHook.guard(
          [
            for (final id in job.cells?.keys ?? const <String>[])
              if (BrainIdScope.logical(_guest, id) case final day
                  when kStorySumKinds.contains(day.split(':').first))
                'cell:$day',
          ],
          () => _ref
              .read(brainStoreProvider)
              .moveOwner(
                from: _guest,
                to: _owner(job.scope),
                pendingErase: erase,
                eligible: resumed ? (cell) => _wasAnswered(job, cell) : null,
              ),
        );
        // Before the part is noted done: a cut run tells it again.
        await guestCellsWent?.call(
          job.cells?.keys ?? plan.cells.keys,
          _owner(job.scope),
        );
        // L2-083: the cards the answer was about, before the brain part is
        // noted done; repeated after a cut with the same result.
        if (job.people case final ids? when ids.isNotEmpty) {
          final box = _peopleBox();
          if (box == null) return false;
          await PeopleCardKeys.moveGuestCards(box, job.scope, ids.toSet());
        }
      }
      await _facts.finishGuestMove(job.scope);
      try {
        await _ref.read(ownerTracesProvider).settleMoved();
      } catch (e) {
        // Everything has moved; the next start goes on with this.
        debugPrint('Guest memory: undo data put off (${e.runtimeType})');
      }
    } finally {
      lease.close();
    }
    // L2-100: a story entry changed since is followed in the moved days.
    HealthEntryStore.changed();
    try {
      await _releaseLegacyRule(job.scope);
    } catch (e) {
      // Everything has moved; the next offer releases the rule.
      debugPrint('Guest memory: old rule stays (${e.runtimeType})');
    }
    return true;
  }

  /// What the guest writes after the yes stays with the guest, also when it
  /// replaces a cell the answer was about.
  static bool _wasAnswered(GuestMemoryJob job, Cell cell) =>
      switch (job.cells) {
        final cells? => cells[cell.id] == brainCellVersion(cell),
        null => !cell.recordedAt.isAfter(job.at),
      };

  Future<void> _releaseLegacyRule(String scope) async {
    final unscoped = _facts.hasUnscopedFacts();
    // L2-083: the bare 1.6.1 people cards follow the same decision; while the
    // guest still holds some, the old memory stays the guest's.
    final box = _peopleBox();
    final bareCards = box == null || PeopleCardKeys.hasLegacy(box);
    final unstamped = await _ref.read(brainStoreProvider).hasUnstampedCells();
    GuestLegacyRows.handOver(
      scope: scope,
      brainToken: _owner(scope),
      brainEmpty: !unstamped,
      factsEmpty: unscoped == false && !bareCards,
    );
  }

  void _refresh() {
    if (!_ref.mounted) return;
    _ref.invalidate(guestMemoryOfferProvider);
    _ref.invalidate(memoryFactsProvider);
    _ref.invalidate(personCardsProvider);
    _ref.invalidate(brainSessionProvider);
    _ref.read(appRefreshProvider.notifier).bump();
  }
}

final guestMemoryMoveProvider = Provider<GuestMemoryMove>(GuestMemoryMove.new);

/// The current offer, computed anew after every account change. Interrupted
/// moves are finished first.
final guestMemoryOfferProvider = FutureProvider<GuestMemoryOffer?>((ref) async {
  void onChange() => ref.invalidateSelf();
  ScopeService.changes.addListener(onChange);
  ref.onDispose(() => ScopeService.changes.removeListener(onChange));
  final move = ref.read(guestMemoryMoveProvider);
  await move.resume();
  return move.offer();
});
