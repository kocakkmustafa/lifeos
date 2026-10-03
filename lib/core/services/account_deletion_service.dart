import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/core/crypto/sync_key_service.dart';
import 'package:lifeos/core/database/database_file_wipe.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/home_widget_service.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/gratitude_journal_store.dart';
import 'package:lifeos/core/services/provider_credential_service.dart';
import 'package:lifeos/core/services/provider_credential_store.dart';
import 'package:lifeos/app/di/provider_credential_providers.dart';
import 'package:lifeos/app/di/private_data_erasure.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/core/storage/account_erasure_ui.dart';
import 'package:lifeos/core/storage/private_preferences_erasure.dart';

typedef DeleteProviderCredentials =
    Future<List<ProviderDeletionReceipt>> Function();
typedef DeleteProviderCredential =
    Future<ProviderDeletionReceipt> Function(ProviderId provider);
typedef CloseDatabase = Future<void> Function();
typedef DeleteDatabaseFiles = Future<int> Function(Directory? documentsDir);
typedef ResetEncryptionKeys = Future<void> Function();
typedef DeleteSyncKeys = Future<void> Function(String userId);
typedef ClearWidget = Future<void> Function();
typedef CancelNotifications = Future<void> Function();
typedef WipeHiveScope = Future<void> Function(String? userId);

final class ProviderSignOutBlocked implements Exception {
  const ProviderSignOutBlocked({
    required this.blockedProvider,
    required this.providerCredentials,
  });

  final ProviderId blockedProvider;
  final List<ProviderDeletionReceipt> providerCredentials;

  @override
  String toString() => 'ProviderSignOutBlocked(${blockedProvider.name})';
}

final class ProviderSignOutReceipt {
  const ProviderSignOutReceipt({
    required this.providerCredentials,
    required this.sessionSignedOut,
    this.remoteRevocationConfirmed = true,
  });

  final List<ProviderDeletionReceipt> providerCredentials;
  final bool sessionSignedOut;
  final bool remoteRevocationConfirmed;
}

final class ProviderSignOutService {
  ProviderSignOutService(
    this._ref, {
    @visibleForTesting DeleteProviderCredential? deleteProviderCredential,
  }) : _deleteProviderCredentialOverride = deleteProviderCredential;

  final Ref _ref;
  final DeleteProviderCredential? _deleteProviderCredentialOverride;

  Future<ProviderDeletionReceipt> _deleteProviderCredential(
    ProviderId provider,
  ) {
    final override = _deleteProviderCredentialOverride;
    if (override != null) return override(provider);
    return _ref.read(providerCredentialServiceProvider).delete(provider);
  }

  Future<ProviderSignOutReceipt> signOutPreservingLocalData() async {
    final receipts = <ProviderDeletionReceipt>[];
    for (final provider in ProviderId.values) {
      ProviderDeletionReceipt receipt;
      try {
        receipt = await _deleteProviderCredential(provider);
      } catch (_) {
        throw ProviderSignOutBlocked(
          blockedProvider: provider,
          providerCredentials: List.unmodifiable(receipts),
        );
      }
      receipts.add(receipt);
      if (receipt.provider != provider || !receipt.complete) {
        throw ProviderSignOutBlocked(
          blockedProvider: provider,
          providerCredentials: List.unmodifiable(receipts),
        );
      }
    }

    var remoteRevocationConfirmed = true;
    final auth = _ref.read(authServiceProvider);
    if (auth is SignOutReceiptAuthService) {
      final receiptAuth = auth as SignOutReceiptAuthService;
      final receipt = await receiptAuth.signOutWithReceipt();
      remoteRevocationConfirmed = receipt.remoteRevocationConfirmed;
    } else {
      await auth.signOut();
    }
    return ProviderSignOutReceipt(
      providerCredentials: List.unmodifiable(receipts),
      sessionSignedOut: true,
      remoteRevocationConfirmed: remoteRevocationConfirmed,
    );
  }
}

final providerSignOutServiceProvider = Provider<ProviderSignOutService>(
  (ref) => ProviderSignOutService(ref),
);

final class AccountDeletionBlocked implements Exception {
  const AccountDeletionBlocked(this.providerCredentials);

  final List<ProviderDeletionReceipt> providerCredentials;
}

/// What LIFEOS-P0-03's local wipe actually did — returned so a caller
/// (settings UI, tests) has something concrete to show or assert on
/// instead of just trusting the wipe silently happened.
class LocalWipeReceipt {
  const LocalWipeReceipt({
    required this.databaseFilesDeleted,
    required this.secureKeysCleared,
    required this.providerCredentials,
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
  final List<ProviderDeletionReceipt> providerCredentials;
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

  /// Sent to the `delete-account` function's body for an owner-bound audit
  /// receipt. A lost response after auth deletion cannot reliably replay
  /// because the caller's JWT may already be invalid.
  final String idempotencyKey;

  final bool remoteSucceeded;

  /// Set only when [remoteSucceeded] is false — an in-memory diagnostic,
  /// never persisted after erasure. The local wipe still runs either way (see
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
  AccountDeletionService(
    this._ref, {
    @visibleForTesting DeleteProviderCredentials? deleteProviderCredentials,
    @visibleForTesting CloseDatabase? closeDatabase,
    @visibleForTesting DeleteDatabaseFiles? deleteDatabaseFiles,
    @visibleForTesting ResetEncryptionKeys? resetEncryptionKeys,
    @visibleForTesting DeleteSyncKeys? deleteSyncKeys,
    @visibleForTesting ClearWidget? clearWidget,
    @visibleForTesting CancelNotifications? cancelNotifications,
    @visibleForTesting WipeHiveScope? wipeHiveScope,
  }) : _deleteProviderCredentialsOverride = deleteProviderCredentials,
       _closeDatabaseOverride = closeDatabase,
       _deleteDatabaseFilesOverride = deleteDatabaseFiles,
       _resetEncryptionKeysOverride = resetEncryptionKeys,
       _deleteSyncKeysOverride = deleteSyncKeys,
       _clearWidgetOverride = clearWidget,
       _cancelNotificationsOverride = cancelNotifications,
       _wipeHiveScopeOverride = wipeHiveScope;

  final Ref _ref;
  static const _uuid = Uuid();
  final DeleteProviderCredentials? _deleteProviderCredentialsOverride;
  final CloseDatabase? _closeDatabaseOverride;
  final DeleteDatabaseFiles? _deleteDatabaseFilesOverride;
  final ResetEncryptionKeys? _resetEncryptionKeysOverride;
  final DeleteSyncKeys? _deleteSyncKeysOverride;
  final ClearWidget? _clearWidgetOverride;
  final CancelNotifications? _cancelNotificationsOverride;
  final WipeHiveScope? _wipeHiveScopeOverride;
  Future<AccountDeletionReceipt>? _accountPending;
  Future<LocalWipeReceipt>? _localPending;
  String? _localUserId;

  Future<List<ProviderDeletionReceipt>> _deleteProviderCredentials() async {
    final override = _deleteProviderCredentialsOverride;
    if (override != null) return override();
    final service = _ref.read(providerCredentialServiceProvider);
    final receipts = <ProviderDeletionReceipt>[];
    for (final provider in ProviderId.values) {
      receipts.add(await service.delete(provider));
    }
    return List.unmodifiable(receipts);
  }

  Future<void> _closeDatabase() async {
    final override = _closeDatabaseOverride;
    if (override != null) return override();
    // The composition-root resource has already closed the live main DB.
    // Do not instantiate a new lazy connection merely to close it again.
  }

  Future<int> _deleteDatabaseFiles(Directory? directory) =>
      _deleteDatabaseFilesOverride?.call(directory) ??
      DatabaseFileWipe.deleteAll(documentsDir: directory);

  Future<void> _resetEncryptionKeys() =>
      _resetEncryptionKeysOverride?.call() ??
      EncryptionKeyManager.resetAllKeys();

  Future<void> _deleteSyncKeys(String userId) =>
      _deleteSyncKeysOverride?.call(userId) ??
      SyncKeyService.deleteAllKeys(userId);

  Future<void> _clearWidget() =>
      _clearWidgetOverride?.call() ??
      _ref.read(homeWidgetServiceProvider).clear();

  Future<void> _cancelNotifications() =>
      _cancelNotificationsOverride?.call() ??
      _ref.read(routineNotificationServiceProvider).cancelAll();

  Future<void> _wipeHiveScope(String? userId) async {
    final override = _wipeHiveScopeOverride;
    if (override != null) return override(userId);
    ScopeService.setCurrentUserId(userId);
    await HiveService.clearAllUserData();
  }

  /// The full "delete my data" flow: remote account deletion, followed by
  /// [wipeLocalDevice] regardless of the remote outcome. An interrupted
  /// remote request can remain unconfirmed after sign-out; the user must see
  /// that state and use support reconciliation rather than an assumed replay.
  ///
  /// [idempotencyKeyOverride]/[documentsDir] are test-only injection
  /// points — production callers never pass them.
  Future<AccountDeletionReceipt> deleteAccountAndWipe({
    @visibleForTesting String? idempotencyKeyOverride,
    @visibleForTesting Directory? documentsDir,
  }) {
    if (_accountPending case final pending?) return pending;
    if (_localPending != null) {
      return Future.error(const BackupOperationCancelled());
    }
    return _accountPending = _deleteAccountAndWipe(
      idempotencyKeyOverride: idempotencyKeyOverride,
      documentsDir: documentsDir,
    ).whenComplete(() => _accountPending = null);
  }

  Future<AccountDeletionReceipt> _deleteAccountAndWipe({
    String? idempotencyKeyOverride,
    Directory? documentsDir,
  }) async {
    AccountErasureUi.hold();
    try {
      final idempotencyKey = idempotencyKeyOverride ?? _uuid.v4();
      final auth = _ref.read(authServiceProvider);
      final userId = auth.currentUser?.id;

      var remoteSucceeded = false;
      String? remoteError;
      try {
        await auth.deleteAccount(idempotencyKey: idempotencyKey);
        remoteSucceeded = true;
      } catch (e) {
        remoteSucceeded = false;
        remoteError = e.toString();
      }
      AccountErasureUi.recordRemoteDeletionResult(succeeded: remoteSucceeded);

      LocalWipeReceipt? localWipe;
      Object? localFailure;
      StackTrace? localStack;
      try {
        localWipe = await _startLocalWipe(
          userId: userId,
          documentsDir: documentsDir,
        );
        if (localWipe.hiveWipeFailed) {
          localFailure = StateError('Local account deletion incomplete');
          localStack = StackTrace.current;
        }
      } catch (error, stack) {
        localFailure = error;
        localStack = stack;
      }

      var signedOut = false;
      Object? signOutFailure;
      StackTrace? signOutStack;
      try {
        await auth.signOut();
        signedOut = true;
      } catch (error, stack) {
        signOutFailure = error;
        signOutStack = stack;
      }

      if (localFailure != null || signOutFailure != null) {
        // The private tree must stay detached if either local erasure or
        // session invalidation failed. The retry performs only missing local
        // work, never repeats the remote deletion with a new key.
        var localComplete = localFailure == null;
        late Future<void> Function() retryCompletion;
        Future<void>? retryPending;
        Future<void> retryOnce() async {
          AccountErasureUi.hold();
          AccountErasureUi.recordRemoteDeletionResult(
            succeeded: remoteSucceeded,
          );
          AccountErasureUi.begin(retryCompletion);
          var completed = false;
          try {
            if (!localComplete) {
              final retryWipe = await wipeLocalDevice(
                userId: userId,
                documentsDir: documentsDir,
              );
              if (retryWipe.hiveWipeFailed) {
                throw StateError('Local account deletion incomplete');
              }
              localComplete = true;
            }
            if (!signedOut) {
              await auth.signOut();
              signedOut = true;
            }
            completed = true;
          } finally {
            AccountErasureUi.begin(retryCompletion);
            AccountErasureUi.finish(completed);
            AccountErasureUi.release();
          }
        }

        retryCompletion = () {
          if (retryPending case final pending?) return pending;
          return retryPending = retryOnce().whenComplete(() {
            retryPending = null;
          });
        };
        AccountErasureUi.begin(retryCompletion);
        AccountErasureUi.finish(false);
        if (localFailure != null) {
          Error.throwWithStackTrace(localFailure, localStack!);
        }
        Error.throwWithStackTrace(signOutFailure!, signOutStack!);
      }

      return AccountDeletionReceipt(
        idempotencyKey: idempotencyKey,
        remoteSucceeded: remoteSucceeded,
        remoteError: remoteError,
        localWipe: localWipe!,
      );
    } finally {
      AccountErasureUi.release();
    }
  }

  /// [documentsDir] is a test-only injection point (forwarded to
  /// [DatabaseFileWipe.deleteAll]) — production callers never pass it.
  Future<LocalWipeReceipt> wipeLocalDevice({
    String? userId,
    @visibleForTesting Directory? documentsDir,
  }) {
    if (_accountPending != null) {
      return Future.error(const BackupOperationCancelled());
    }
    return _startLocalWipe(userId: userId, documentsDir: documentsDir);
  }

  Future<LocalWipeReceipt> _startLocalWipe({
    String? userId,
    Directory? documentsDir,
  }) {
    if (_localPending case final pending?) {
      return userId == _localUserId
          ? pending
          : Future.error(const BackupOperationCancelled());
    }
    _localUserId = userId;
    return _localPending =
        _wipeLocalDevice(
          userId: userId,
          documentsDir: documentsDir,
        ).whenComplete(() {
          _localPending = null;
          _localUserId = null;
        });
  }

  Future<LocalWipeReceipt> _wipeLocalDevice({
    String? userId,
    Directory? documentsDir,
  }) async {
    AccountErasureUi.begin(() async {
      await wipeLocalDevice(userId: userId, documentsDir: documentsDir);
    });
    var complete = false;
    try {
      // A credential preflight failure must publish the same failed/retryable
      // privacy boundary as an error later in the local wipe.
      final providerCredentials = await _deleteProviderCredentials();
      if (providerCredentials.length != ProviderId.values.length ||
          providerCredentials.any((receipt) => !receipt.complete)) {
        throw AccountDeletionBlocked(List.unmodifiable(providerCredentials));
      }

      final erasure = _ref.read(privateDataErasureProvider);
      final receipt = await BackupLifecycle.wipe(() async {
        try {
          await PrivateDataResources.closeAll();
          await BackupLifecycle.deleteManagedFiles(documentsDir: documentsDir);

          // Additional fixture-owned resources use the same before-unlink seam.
          await _closeDatabase();

          // Both owned connections have drained and closed before file deletion.
          final filesDeleted = await _deleteDatabaseFiles(documentsDir);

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
          // 4. Targeted secure-storage key resets — NOT SecureWipeService's
          // broad deleteAll (see class doc above).
          await _resetEncryptionKeys();
          if (userId != null) {
            await _deleteSyncKeys(userId);
          }

          // 5. Widget cache + every scheduled notification.
          await _clearWidget();
          await _cancelNotifications();

          // Hive is last: deleting its durable deny ledger earlier is forbidden.
          var hiveWipeFailed = false;
          for (final scope in <String?>[?userId, null]) {
            try {
              await _wipeHiveScope(scope);
            } catch (error, stack) {
              hiveWipeFailed = true;
              debugPrint(
                'AccountDeletionService: Hive wipe failed for '
                'scope "${scope ?? 'guest'}": $error',
              );
              debugPrint(stack.toString());
            }
          }

          // This device-local journal is outside Hive and the targeted key resets.
          // A failure must propagate instead of returning a successful wipe receipt.
          await const GratitudeJournalStore().deleteAll();
          await PrivatePreferencesErasure.wipe();

          return LocalWipeReceipt(
            databaseFilesDeleted: filesDeleted,
            secureKeysCleared: true,
            hiveWipeFailed: hiveWipeFailed,
            providerCredentials: List.unmodifiable(providerCredentials),
          );
        } finally {
          // Even a failed wipe revokes old snapshots. Do not silently reopen the
          // old boot handle after its file/key may have been removed.
          try {
            await erasure.reopenBrain();
          } finally {
            erasure.invalidatePrivateState(
              preserve: {accountDeletionServiceProvider},
            );
          }
        }
      });
      complete = !receipt.hiveWipeFailed;
      return receipt;
    } finally {
      AccountErasureUi.finish(complete);
    }
  }
}

final accountDeletionServiceProvider = Provider<AccountDeletionService>(
  (ref) => AccountDeletionService(ref),
);
