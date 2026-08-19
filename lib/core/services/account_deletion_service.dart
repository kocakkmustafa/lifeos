import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/core/crypto/sync_key_service.dart';
import 'package:lifeos/core/database/database_file_wipe.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/home_widget_service.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';

/// What LIFEOS-P0-03's local wipe actually did — returned so a caller
/// (settings UI, tests) has something concrete to show or assert on
/// instead of just trusting the wipe silently happened.
class LocalWipeReceipt {
  const LocalWipeReceipt({
    required this.databaseFilesDeleted,
    required this.secureKeysCleared,
    this.hiveWipeFailed = false,
  });

  /// How many of [DatabaseFileWipe.fileNames] actually existed and were
  /// deleted (main Drift DB + Brain DB + their sidecars/backup).
  final int databaseFilesDeleted;

  /// Whether [EncryptionKeyManager.resetAllKeys] ran. Always true if this
  /// receipt exists — [wipeLocalDevice] throws before returning one
  /// otherwise — kept as an explicit field so a serialized receipt still
  /// states it, not just "no error was thrown".
  final bool secureKeysCleared;

  /// True when a Hive pass threw and the rest of the wipe continued anyway.
  /// Recorded rather than swallowed: the user's local data may be partially
  /// intact even though every other step succeeded, and a receipt that cannot
  /// say so would be claiming more than it knows.
  final bool hiveWipeFailed;
}

/// The single receipt LIFEOS-P0-03's "delete my data" flow produces —
/// roadmap §9's "tek orchestrated delete receipt". Combines what the
/// remote `delete-account` call did with what [LocalWipeReceipt] proves
/// happened on-device.
class AccountDeletionReceipt {
  const AccountDeletionReceipt({
    required this.idempotencyKey,
    required this.remoteSucceeded,
    required this.localWipe,
    this.remoteError,
  });

  /// Sent to the `delete-account` function's body — lets a retried call
  /// after a dropped response replay the same server-side outcome instead
  /// of re-running the deletion (see delete-account/index.ts).
  final String idempotencyKey;

  final bool remoteSucceeded;

  /// Set only when [remoteSucceeded] is false — the exception's message,
  /// for logging/support. The local wipe still runs either way (see
  /// [AccountDeletionService.deleteAccountAndWipe]).
  final String? remoteError;

  final LocalWipeReceipt localWipe;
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
  static const _uuid = Uuid();

  /// The full "delete my data" flow: remote account deletion (with an
  /// idempotency key so a dropped response is a safe retry, not a
  /// duplicate) followed by [wipeLocalDevice] — which runs REGARDLESS of
  /// whether the remote call succeeded. A user who asked to delete their
  /// data deserves the local wipe even if the network failed; the remote
  /// side can be reconciled separately (the server tolerates a retry with
  /// the same key).
  ///
  /// [idempotencyKeyOverride]/[documentsDir] are test-only injection
  /// points — production callers never pass them.
  Future<AccountDeletionReceipt> deleteAccountAndWipe({
    @visibleForTesting String? idempotencyKeyOverride,
    @visibleForTesting Directory? documentsDir,
  }) async {
    final idempotencyKey = idempotencyKeyOverride ?? _uuid.v4();
    final auth = _ref.read(authServiceProvider);
    final userId = auth.currentUser?.id;

    bool remoteSucceeded;
    String? remoteError;
    try {
      await auth.deleteAccount(idempotencyKey: idempotencyKey);
      remoteSucceeded = true;
    } catch (e) {
      remoteSucceeded = false;
      remoteError = e.toString();
    } finally {
      // Always end signed out locally — even a failed remote delete
      // shouldn't leave a live session token on a device the user just
      // asked to forget them from. SupabaseAuthService.deleteAccount
      // already signs out on its own success path; this is what covers
      // the failure path (best-effort — the local wipe below clears
      // Hive/DB/keys regardless of whether this succeeds).
      try {
        await auth.signOut();
      } catch (_) {}
    }

    final localWipe =
        await wipeLocalDevice(userId: userId, documentsDir: documentsDir);

    return AccountDeletionReceipt(
      idempotencyKey: idempotencyKey,
      remoteSucceeded: remoteSucceeded,
      remoteError: remoteError,
      localWipe: localWipe,
    );
  }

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

    // 3. Hive — every box the app has ever registered (L-145's fix), not
    // a hand-maintained list. Two explicit passes: the owner's scope (if
    // userId given) and the guest scope (pre-login local data) — mirrors
    // the settings_screen.dart behavior this replaces, rather than
    // trusting whatever ScopeService.currentScope() happens to already be
    // at call time (an auth-state-change listener elsewhere in the app
    // updates it in reaction to signOut(), asynchronously and on its own
    // schedule — not something this call should depend on).
    //
    // Each pass is best-effort so a Hive failure cannot cost the user the
    // steps that follow. clearAllUserData() guards its own tail, but its HEAD
    // — opening the scoped boxes, clearing onboarding, reading the registry —
    // can still throw, and anything escaping here would skip the key resets,
    // the widget cache clear and the notification cancel below. Those are the
    // parts that do not depend on Hive working, so they must not depend on
    // Hive working. Independent review, 2026-08-19.
    var hiveWipeFailed = false;
    Future<void> wipeScope(String? scope) async {
      ScopeService.setCurrentUserId(scope);
      try {
        await HiveService.clearAllUserData();
      } catch (e, st) {
        hiveWipeFailed = true;
        debugPrint('AccountDeletionService: Hive wipe failed for '
            'scope "${scope ?? 'guest'}": $e');
        debugPrint(st.toString());
      }
    }

    if (userId != null) {
      await wipeScope(userId);
    }
    await wipeScope(null);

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
      hiveWipeFailed: hiveWipeFailed,
    );
  }
}

final accountDeletionServiceProvider =
    Provider<AccountDeletionService>((ref) => AccountDeletionService(ref));
