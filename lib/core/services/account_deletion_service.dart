import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/core/crypto/sync_key_service.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/supabase_service.dart';
import 'package:lifeos/core/storage/account_erasure_ui.dart';
import 'package:lifeos/core/storage/account_purge_marker.dart';
import 'package:lifeos/core/storage/app_temp_files.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/transfer/set_aside_folders.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/finance/data/finance_owner_purge.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';

import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/provider_credential_service.dart';
import 'package:lifeos/core/services/provider_credential_store.dart';
import 'package:lifeos/app/di/provider_credential_providers.dart';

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

/// Local erasure receipt. Account-only erasure issues it with
/// [ownerRecordsDeleted]; the legacy device-wide fields stay zero/false.
class LocalWipeReceipt {
  const LocalWipeReceipt({
    required this.databaseFilesDeleted,
    required this.secureKeysCleared,
    required this.providerCredentials,
    this.hiveWipeFailed = false,
    this.ownerRecordsDeleted = 0,
  });

  /// lifeos-02: records removed for the erased owner only (finance rows in
  /// every finance store, scoped Hive keys). Account-only erasure never
  /// deletes database files ([databaseFilesDeleted] is 0) nor resets the
  /// shared keys ([secureKeysCleared] is false).
  final int ownerRecordsDeleted;

  /// How many of the former device-wide database file targets existed and were
  /// deleted (main Drift DB + Brain DB + their sidecars/backup).
  final int databaseFilesDeleted;

  /// Legacy device-wide key-reset outcome. This is not an owner-purge proof.
  /// A source-compatible receipt cannot authorize or bypass the blocked command.
  final bool secureKeysCleared;

  /// True when a Hive pass threw and the rest of the wipe continued anyway.
  /// Recorded rather than swallowed: the user's local data may be partially
  /// intact even though every other step succeeded, and a receipt that cannot
  /// say so would be claiming more than it knows.
  final bool hiveWipeFailed;
  final List<ProviderDeletionReceipt> providerCredentials;
}

/// Combined receipt of a confirmed remote deletion and the account-only
/// local purge.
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
  /// never persisted after erasure. The current account command is blocked
  /// before either remote deletion or local mutation starts.
  final String? remoteError;

  final LocalWipeReceipt localWipe;
}

/// Generic, content-free rejection before any account-erasure operation: no
/// trusted target (not signed in, auth/scope mismatch, a wipe in progress,
/// or the target changed — including A -> B -> A — before the first
/// irreversible step). Nothing remote or local was changed.
final class AccountOwnerPurgeUnavailable implements Exception {
  const AccountOwnerPurgeUnavailable();

  @override
  String toString() => 'AccountOwnerPurgeUnavailable';
}

/// Owner-targeted local purge ports. Each receives an explicit, already
/// authorized target and returns how many records it removed.
typedef PurgeFinanceOwner = Future<int> Function(String ownerRef);
typedef PurgeScopeData = Future<int> Function(String scope);

/// Remote deletion could not be confirmed. Nothing local was erased; the
/// account and every on-device record are unchanged and the user can retry.
final class AccountRemoteDeletionFailed implements Exception {
  const AccountRemoteDeletionFailed();
  @override
  String toString() => 'AccountRemoteDeletionFailed';
}

/// The immutable erasure target, captured synchronously before any await:
/// the authenticated account that is also the current scope. Login alone,
/// a raw user ID argument or a test hook is never a target.
final class _OwnerPurgePlan {
  _OwnerPurgePlan._(this.userId, this.revision);

  /// Account: the signed-in user. Guest area: null.
  final String? userId;
  final int revision;

  String get scope => userId ?? ScopeService.guestScope;
  String get financeOwnerRef => FinanceOwnerRefs.forScope(scope);

  static _OwnerPurgePlan? capture({
    required ProviderContainer container,
    required bool account,
    String? requestedUserId,
  }) {
    if (BackupLifecycle.isWiping) return null;
    final current = ScopeService.currentUserId();
    if (account) {
      if (current == null) return null;
      final authUser = container.read(authServiceProvider).currentUser?.id;
      if (authUser != current) return null;
      return _OwnerPurgePlan._(current, BackupLifecycle.revision);
    }
    // Local-only entry: the requested target must be exactly the current
    // scope (an account must also be the authenticated user).
    if (requestedUserId != current) return null;
    if (current != null &&
        container.read(authServiceProvider).currentUser?.id != current) {
      return null;
    }
    return _OwnerPurgePlan._(current, BackupLifecycle.revision);
  }

  /// Before any irreversible step: the target must still be current.
  /// A -> B -> A changes the lifecycle revision and fails here.
  void checkBeforeIrreversible() {
    if (BackupLifecycle.isWiping ||
        revision != BackupLifecycle.revision ||
        ScopeService.currentUserId() != userId) {
      throw const AccountOwnerPurgeUnavailable();
    }
  }
}

/// lifeos-02: account-only erasure that is safe on a shared device.
///
/// `deleteAccountAndWipe` deletes the signed-in account remotely, then erases
/// on this device ONLY that account's records: its finance rows in every
/// finance store (SQL, Hive, Brain finance cells), its scoped Hive data and
/// app-meta slice, and its sync keys; then signs out. The shared SQLite file,
/// the database/Hive encryption keys, other accounts, the guest area, the
/// unclaimed legacy archive and device-global data are never touched. A
/// separate, explicit full-device wipe remains in SecureWipeService.
///
/// Order: target captured synchronously → provider credentials removed (as
/// sign-out does) → remote deletion (any failure stops here, nothing local
/// erased) → local purge for the captured target under the lifecycle wipe
/// barrier → sign-out. A local or sign-out failure after remote success keeps
/// the private UI detached and offers a retry that repeats only the missing
/// local work for the SAME target, never the remote call.
///
/// If the app ends after the server's answer, [AccountPurgeMarker] still names
/// the target and `resumeInterruptedPurge` finishes the same work at the next
/// start. Temporary files carry no owner and hold no stored record: they go
/// with the purge. Set-aside restore folders and the old backup files may be
/// another account's only copy and always stay.
///
/// `wipeLocalDevice` is the same local purge without the remote call, for the
/// current scope only (an account or the guest area); it does not sign out.
class AccountDeletionService {
  AccountDeletionService(
    Ref ref, {
    @visibleForTesting DeleteProviderCredentials? deleteProviderCredentials,
    @visibleForTesting bool Function()? sessionReady,
    @visibleForTesting this.sessionWait = const Duration(seconds: 10),
    // Former device-global seams are kept for source compatibility and are
    // never invoked: account-only erasure must not close/unlink the shared
    // database, reset shared keys, clear the widget, cancel every
    // notification or wipe Hive wholesale.
    @visibleForTesting CloseDatabase? closeDatabase,
    @visibleForTesting DeleteDatabaseFiles? deleteDatabaseFiles,
    @visibleForTesting ResetEncryptionKeys? resetEncryptionKeys,
    @visibleForTesting DeleteSyncKeys? deleteSyncKeys,
    @visibleForTesting ClearWidget? clearWidget,
    @visibleForTesting CancelNotifications? cancelNotifications,
    @visibleForTesting WipeHiveScope? wipeHiveScope,
    @visibleForTesting PurgeFinanceOwner? purgeFinanceOwner,
    @visibleForTesting PurgeScopeData? purgeScopeData,
    @visibleForTesting Directory? supportDir,
    @visibleForTesting Directory? tempDir,
  }) : _container = ref.container,
       _deleteProviderCredentialsOverride = deleteProviderCredentials,
       _deleteSyncKeysOverride = deleteSyncKeys,
       _purgeFinanceOwnerOverride = purgeFinanceOwner,
       _purgeScopeDataOverride = purgeScopeData,
       _sessionReady = sessionReady ?? _clientSessionLoaded,
       _supportDirOverride = supportDir,
       _tempDirOverride = tempDir;

  /// The container, not the `Ref`: a running request outlives a rebuild of
  /// its provider and still reads stores after its waits.
  final ProviderContainer _container;
  static const _uuid = Uuid();
  final DeleteProviderCredentials? _deleteProviderCredentialsOverride;
  final DeleteSyncKeys? _deleteSyncKeysOverride;
  final PurgeFinanceOwner? _purgeFinanceOwnerOverride;
  final PurgeScopeData? _purgeScopeDataOverride;
  final bool Function() _sessionReady;

  /// How long a start waits for the stored session before it moves on.
  @visibleForTesting
  final Duration sessionWait;
  final Directory? _supportDirOverride;
  final Directory? _tempDirOverride;
  // Process-wide: a rebuilt provider or a second instance joins the running
  // request instead of issuing a second remote deletion.
  static Future<AccountDeletionReceipt>? _accountPending;
  static Future<LocalWipeReceipt>? _localPending;

  Future<List<ProviderDeletionReceipt>> _deleteProviderCredentials() async {
    final override = _deleteProviderCredentialsOverride;
    if (override != null) return override();
    final service = _container.read(providerCredentialServiceProvider);
    final receipts = <ProviderDeletionReceipt>[];
    for (final provider in ProviderId.values) {
      receipts.add(await service.delete(provider));
    }
    return List.unmodifiable(receipts);
  }

  Future<int> _purgeFinanceOwner(String ownerRef) async {
    final override = _purgeFinanceOwnerOverride;
    if (override != null) return override(ownerRef);
    final rows = await FinanceOwnerPurge(
      _container.read(appDatabaseProvider),
    ).purge(ownerRef);
    final cells = await _container
        .read(brainStoreProvider)
        .purgeFinanceOwner(ownerRef);
    return rows + cells;
  }

  Future<int> _purgeScopeData(String scope) =>
      _purgeScopeDataOverride?.call(scope) ?? HiveService.clearScopeData(scope);

  Future<void> _deleteSyncKeys(String userId) =>
      _deleteSyncKeysOverride?.call(userId) ??
      SyncKeyService.deleteAllKeys(userId);

  Future<List<ProviderDeletionReceipt>>
  _requireProviderCredentialsRemoved() async {
    final receipts = await _deleteProviderCredentials();
    if (receipts.length != ProviderId.values.length ||
        receipts.any((receipt) => !receipt.complete)) {
      throw AccountDeletionBlocked(List.unmodifiable(receipts));
    }
    return receipts;
  }

  /// Erases exactly the captured target's local records. Independent of the
  /// current scope, so a retry after sign-out still erases only that target.
  Future<int> _purgeLocal(_OwnerPurgePlan plan) =>
      BackupLifecycle.wipe(() async {
        var removed = await _purgeFinanceOwner(plan.financeOwnerRef);
        removed += await _purgeScopeData(plan.scope);
        final userId = plan.userId;
        if (userId != null) await _deleteSyncKeys(userId);
        await AppTempFiles.eraseListed(cacheDir: _tempDirOverride);
        return removed;
      });

  /// A pending transfer restore still needs its files and would bring records
  /// back: checked BEFORE the first deletion, so a refusal changes nothing.
  /// An unreadable folder cannot be judged and does not block.
  Future<void> _requireNoPendingRestore() async {
    final bool pending;
    try {
      pending = SetAsideFolders.restorePending(
        _supportDirOverride ?? await getApplicationSupportDirectory(),
      );
    } catch (_) {
      return;
    }
    if (pending) throw const AccountOwnerPurgeUnavailable();
  }

  /// The purge is only proven when the brain store on disk was reached: a
  /// start whose brain fell back to memory keeps the marker and the next start
  /// repeats the (idempotent) purge.
  Future<void> _clearMarkerIfProven(String userId) async {
    if (_container.read(brainStorageModeProvider) ==
        BrainStorageMode.encrypted) {
      await AccountPurgeMarker.clear(userId);
    }
  }

  /// The client starts beside the app: until it is up, "nobody is signed in"
  /// is not an answer.
  static bool _clientSessionLoaded() =>
      !SupabaseService.isConfigured || SupabaseService.isReady;

  /// Finishes an account deletion that the server had confirmed but this
  /// device had not completed. Runs at every start once the stores are open
  /// and before any screen reads them. Erases only the marked accounts; signs
  /// out only when such an account still holds the session. Never throws: what
  /// fails keeps the marker for the next start.
  Future<void> resumeInterruptedPurge() async {
    // One waiting time for all targets, so a start is delayed only once.
    final waited = Stopwatch();
    for (final userId in await AccountPurgeMarker.readAll()) {
      await _resumePurge(userId, waited);
    }
  }

  Future<bool> _waitForSession(Stopwatch waited) async {
    waited.start();
    try {
      while (!_sessionReady()) {
        if (waited.elapsed >= sessionWait) return false;
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      return true;
    } finally {
      waited.stop();
    }
  }

  Future<void> _resumePurge(String userId, Stopwatch waited) async {
    try {
      var purged = false;
      try {
        await _purgeLocal(_OwnerPurgePlan._(userId, BackupLifecycle.revision));
        purged = true;
      } catch (error) {
        debugPrint('Account purge: not finished (${error.runtimeType})');
      }
      final sessionLoaded = await _waitForSession(waited);
      final auth = _container.read(authServiceProvider);
      if (auth.currentUser?.id == userId) {
        try {
          await auth.signOut().timeout(const Duration(seconds: 10));
        } catch (_) {
          // The session below is the measure, not the network answer.
        }
      }
      final signedOut = auth.currentUser?.id != userId;
      if (signedOut && ScopeService.currentUserId() == userId) {
        ScopeService.setCurrentUserId(auth.currentUser?.id);
      }
      if (purged && sessionLoaded && signedOut) {
        await _clearMarkerIfProven(userId);
      }
    } catch (error) {
      debugPrint('Account purge: resume failed (${error.runtimeType})');
    }
  }

  Future<AccountDeletionReceipt> deleteAccountAndWipe({
    @visibleForTesting String? idempotencyKeyOverride,
    @visibleForTesting Directory? documentsDir,
  }) {
    if (_accountPending case final pending?) return pending;
    if (_localPending != null) {
      return Future.error(const AccountOwnerPurgeUnavailable());
    }
    final plan = _OwnerPurgePlan.capture(container: _container, account: true);
    if (plan == null) {
      return Future.error(const AccountOwnerPurgeUnavailable());
    }
    return _accountPending = _deleteAccount(
      plan,
      idempotencyKeyOverride,
    ).whenComplete(() => _accountPending = null);
  }

  Future<AccountDeletionReceipt> _deleteAccount(
    _OwnerPurgePlan plan,
    String? idempotencyKeyOverride,
  ) async {
    final auth = _container.read(authServiceProvider);
    // Recheck after one async boundary, before ANY side effect.
    await Future<void>.value();
    plan.checkBeforeIrreversible();
    await _requireNoPendingRestore();
    plan.checkBeforeIrreversible();
    final providerCredentials = await _requireProviderCredentialsRemoved();
    plan.checkBeforeIrreversible();
    final idempotencyKey = idempotencyKeyOverride ?? _uuid.v4();
    try {
      await auth.deleteAccount(idempotencyKey: idempotencyKey);
    } catch (_) {
      // Nothing local was erased; the account may still exist remotely.
      throw const AccountRemoteDeletionFailed();
    }

    // Remote deletion is confirmed. From here the target is fixed and the
    // private UI stays detached until the local purge and sign-out finish.
    AccountErasureUi.hold();
    try {
      AccountErasureUi.recordRemoteDeletionResult(succeeded: true);
      await AccountPurgeMarker.write(plan.userId!);
      var localDone = false;
      var signedOut = false;
      var removed = 0;
      Future<void> completeRemaining() async {
        if (!localDone) {
          removed = await _purgeLocal(plan);
          localDone = true;
        }
        if (!signedOut) {
          await auth.signOut();
          signedOut = true;
        }
        await _clearMarkerIfProven(plan.userId!);
      }

      Future<void>? retryPending;
      late Future<void> Function() retry;
      retry = () => retryPending ??= () async {
        AccountErasureUi.hold();
        AccountErasureUi.begin(retry);
        var ok = false;
        try {
          await completeRemaining();
          ok = true;
        } finally {
          AccountErasureUi.finish(ok);
          AccountErasureUi.release();
          retryPending = null;
        }
      }();

      AccountErasureUi.begin(retry);
      var ok = false;
      try {
        await completeRemaining();
        ok = true;
      } finally {
        AccountErasureUi.finish(ok);
      }
      return AccountDeletionReceipt(
        idempotencyKey: idempotencyKey,
        remoteSucceeded: true,
        localWipe: LocalWipeReceipt(
          databaseFilesDeleted: 0,
          secureKeysCleared: false,
          providerCredentials: List.unmodifiable(providerCredentials),
          ownerRecordsDeleted: removed,
        ),
      );
    } finally {
      AccountErasureUi.release();
    }
  }

  /// Local-only owner-targeted purge of the CURRENT scope ([userId] must be
  /// exactly the current account, or null for the guest area).
  Future<LocalWipeReceipt> wipeLocalDevice({
    String? userId,
    @visibleForTesting Directory? documentsDir,
  }) {
    if (_accountPending != null || _localPending != null) {
      return Future.error(const AccountOwnerPurgeUnavailable());
    }
    final plan = _OwnerPurgePlan.capture(
      container: _container,
      account: false,
      requestedUserId: userId,
    );
    if (plan == null) {
      return Future.error(const AccountOwnerPurgeUnavailable());
    }
    return _localPending = () async {
      await Future<void>.value();
      plan.checkBeforeIrreversible();
      await _requireNoPendingRestore();
      plan.checkBeforeIrreversible();
      final providerCredentials = await _requireProviderCredentialsRemoved();
      plan.checkBeforeIrreversible();
      final removed = await _purgeLocal(plan);
      return LocalWipeReceipt(
        databaseFilesDeleted: 0,
        secureKeysCleared: false,
        providerCredentials: List.unmodifiable(providerCredentials),
        ownerRecordsDeleted: removed,
      );
    }().whenComplete(() => _localPending = null);
  }
}

final accountDeletionServiceProvider = Provider<AccountDeletionService>(
  (ref) => AccountDeletionService(ref),
);
