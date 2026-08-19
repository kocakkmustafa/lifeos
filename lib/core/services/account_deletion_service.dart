import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/crypto/sync_key_service.dart';
import 'package:lifeos/core/database/database_file_wipe.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/home_widget_service.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';

/// What LIFEOS-P0-03's local wipe actually did — returned so a caller
/// (settings UI, tests) has something concrete to show or assert on
/// instead of just trusting the wipe silently happened.
class LocalWipeReceipt {
  const LocalWipeReceipt({
    required this.databaseFilesDeleted,
    required this.secureKeysCleared,
  });

  /// How many of [DatabaseFileWipe.fileNames] actually existed and were
  /// deleted (main Drift DB + Brain DB + their sidecars/backup).
  final int databaseFilesDeleted;

  /// Whether [EncryptionKeyManager.resetAllKeys] ran. Always true if this
  /// receipt exists — [wipeLocalDevice] throws before returning one
  /// otherwise — kept as an explicit field so a serialized receipt still
  /// states it, not just "no error was thrown".
  final bool secureKeysCleared;
}

/// LIFEOS-P0-03: wipes every local trace of the current user — Drift DB,
/// Brain DB, Hive, the DB/sync encryption keys, home-screen widget cache,
/// and scheduled notifications.
///
/// Deliberately does NOT call `SecureWipeService.wipeAllData` (see DEFTER
/// L-146): that wipes the Hive box *cipher* key too, which would strand
/// the scoped box files `HiveService.clearAllUserData` intentionally
/// leaves behind on disk (they may still hold another scope's data) —
/// safe under corruption recovery's "start completely from zero"
/// semantics, not safe here, where the app must keep working afterward.
///
/// Remote deletion (the `delete-account` function) is a SEPARATE,
/// higher-level step — this class only ever touches this device, and
/// callers are expected to invoke it whether or not the remote call
/// already ran, since a user who cancels partway through a remote retry
/// still deserves a fully wiped device.
class AccountDeletionService {
  AccountDeletionService(this._ref);

  final Ref _ref;

  /// [documentsDir] is a test-only injection point (forwarded to
  /// [DatabaseFileWipe.deleteAll]) — production callers never pass it.
  Future<LocalWipeReceipt> wipeLocalDevice({
    String? userId,
    @visibleForTesting Directory? documentsDir,
  }) async {
    // 1. Close the live Drift connection BEFORE deleting its file — a
    // NativeDatabase left open past its file's deletion keeps writing to
    // an unlinked inode until closed, which would silently swallow writes
    // that happen in the narrow window before this function returns.
    // invalidate() alone doesn't guarantee synchronous disposal timing;
    // closing explicitly here does. appDatabaseProvider's own
    // ref.onDispose(db.close) re-closes the same (already-closed)
    // instance when the invalidation is actually processed — Drift's
    // close() is safe to call twice (idempotent no-op on an already
    // torn-down executor).
    await _ref.read(appDatabaseProvider).close();
    _ref.invalidate(appDatabaseProvider);

    // 2. Delete DB files (main Drift + Brain — see DatabaseFileWipe for
    // why this list lives in one shared place). Brain DB has no dynamic
    // re-provisioning (wired once at boot via persistentBrainOverrides,
    // not a provider) — its live connection, if any, is not closed here;
    // fully rehydrating brain access needs an app restart. Tracked
    // honestly (DEFTER), not silently glossed over: the data is genuinely
    // gone from disk either way, which is the privacy bar this task sets.
    final filesDeleted =
        await DatabaseFileWipe.deleteAll(documentsDir: documentsDir);

    // 3. Hive — every box the app has ever registered (L-145's fix),
    // not a hand-maintained list.
    await HiveService.clearAllUserData();

    // 4. Targeted secure-storage key resets — NOT SecureWipeService's
    // broad deleteAll (see class doc above).
    await EncryptionKeyManager.resetAllKeys();
    if (userId != null) {
      await SyncKeyService.deleteAllKeys(userId);
    }

    // 5. Widget cache + every scheduled notification.
    await _ref.read(homeWidgetServiceProvider).clear();
    await _ref.read(routineNotificationServiceProvider).cancelAll();

    return LocalWipeReceipt(
      databaseFilesDeleted: filesDeleted,
      secureKeysCleared: true,
    );
  }
}

final accountDeletionServiceProvider =
    Provider<AccountDeletionService>((ref) => AccountDeletionService(ref));
