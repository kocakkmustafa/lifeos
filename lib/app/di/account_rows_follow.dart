import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/data/repositories/legacy_handover.dart';
import 'package:lifeos/core/services/owner_refs.dart';
import 'package:lifeos/core/services/owner_traces.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/owned_box.dart';
import 'package:lifeos/features/brain/brain_providers.dart';

/// Lets the rows and the reminders of the main database follow the account:
/// at the start of the app and after every change of account.
class AccountRowsFollow {
  AccountRowsFollow(this._db, this._reminders, {this.settleMoved});

  /// Runs after the rows have followed (`OwnerTraces.settleMoved`).
  final Future<void> Function()? settleMoved;

  final GeneratedDatabase _db;
  final RoutineNotificationService _reminders;
  Future<void> _last = Future<void>.value();
  bool _disposed = false;

  /// Runs now and from then on after every change of account.
  Future<void> start() async {
    ScopeService.changes.addListener(_onChange);
    await run();
  }

  void dispose() {
    _disposed = true;
    ScopeService.changes.removeListener(_onChange);
  }

  // Deferred one turn so the account lifetime has already moved on.
  void _onChange() => unawaited(
    Future<void>(run).catchError((Object e) {
      debugPrint(
        'AccountRowsFollow: put off to the next start: '
        '${e.runtimeType}',
      );
    }),
  );

  /// Runs one after the other; an error does not stop the next run.
  Future<void> run() =>
      _last = _last.catchError((Object _) {}).then((_) => _run());

  /// An erasure must not meet a store that is opened again.
  bool get _stopped => _disposed || BackupLifecycle.isWiping;

  Future<void> _run() async {
    if (_stopped) return;
    // Decides who has the records without a named owner; safe to repeat.
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    if (_stopped) return;
    try {
      await OwnedRows.adopt(_db);
    } catch (e) {
      // The rows keep their place; the next start goes on. The reminders of
      // this account are armed all the same.
      debugPrint('AccountRowsFollow: rows put off: ${e.runtimeType}');
    }
    if (_stopped) return;
    try {
      await _adoptRecords();
    } catch (e) {
      debugPrint('AccountRowsFollow: records put off: ${e.runtimeType}');
    }
    if (_stopped) return;
    try {
      await settleMoved?.call();
    } catch (e) {
      debugPrint('AccountRowsFollow: undo data put off: ${e.runtimeType}');
    }
    final scope = ScopeService.currentScope();
    final others = await _db
        .customSelect(
          'SELECT id FROM routines '
          'WHERE NOT ${OwnedRows.condition('routines', scope)}',
        )
        .get();
    for (final row in others) {
      await _reminders.cancel(row.read<String>('id'));
    }
    // The next run arms the reminders of whoever is signed in by then.
    if (_stopped || scope != ScopeService.currentScope()) return;
    await _reminders.rehydrateAll();
  }

  /// L2-229: what a guest wrote as records before the phone had an account
  /// follows like the rows without a named owner ([OwnedRows.adopt]).
  Future<void> _adoptRecords() async {
    final db = _db;
    final meta = HiveService.readAppMeta();
    final first = meta == null ? null : GuestDataClaim.ownerOf(meta);
    if (db is! AppDatabase || first == null) return;
    final owner = FinanceOwnerRefs.forScope(first);
    final handover = LegacyHandover(db, enabled: false);
    await handover.holdsFollow(owner);
    final moved = await handover.takeGuestRecords(owner);
    if (moved > 0) OwnedBox.moves.value++;
  }
}

final ownerTracesProvider = Provider<OwnerTraces>(
  (ref) => OwnerTraces(
    ref.watch(appDatabaseProvider),
    cellKeys: (owner) => ref.read(brainStoreProvider).captureKeysOf(owner),
    brainHeldBy: (owner, ids) =>
        ref.read(brainStoreProvider).heldBy(owner, ids),
  ),
);

final accountRowsFollowProvider = Provider<AccountRowsFollow>((ref) {
  final follow = AccountRowsFollow(
    ref.watch(appDatabaseProvider),
    ref.watch(routineNotificationServiceProvider),
    settleMoved: ref.watch(ownerTracesProvider).settleMoved,
  );
  ref.onDispose(follow.dispose);
  return follow;
});
