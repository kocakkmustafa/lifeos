import 'dart:io';

import 'package:drift/drift.dart' show Variable;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/data/search/meaning_forget_debts.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/onboarding_repository.dart';
import 'package:lifeos/core/sync/sync_root_gate.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/database/finance_rollback_point.dart';
import 'package:lifeos/core/integrity/failure_journal.dart';
import 'package:lifeos/core/integrity/secure_wipe_service.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/privacy/usage_counting.dart' show UsageStateStore;
import 'package:lifeos/core/services/guest_only_proof.dart';
import 'package:lifeos/core/services/home_widget_service.dart';
import 'package:lifeos/core/services/owner_traces.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/river_sensitive_choice.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/age_lock.dart';
import 'package:lifeos/core/storage/account_erasure_ui.dart';
import 'package:lifeos/core/storage/app_temp_files.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/legacy_backup_cleanup.dart';
import 'package:lifeos/core/storage/gratitude_journal_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/journal_store.dart';
import 'package:lifeos/core/storage/people_card_keys.dart';
import 'package:lifeos/core/storage/one_per_person_boxes.dart';
import 'package:lifeos/core/storage/owned_boxes.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/core/storage/private_preferences_erasure.dart';
import 'package:lifeos/core/storage/resync_backup_store.dart';
import 'package:lifeos/core/transfer/set_aside_folders.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/finance/data/finance_owner_purge.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';

import 'package:lifeos/core/services/account_switch_barrier.dart';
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
    Ref ref, {
    @visibleForTesting DeleteProviderCredential? deleteProviderCredential,
  }) : _container = ref.container,
       _deleteProviderCredentialOverride = deleteProviderCredential;

  /// The container, not the `Ref`: a running sign-out outlives a rebuild of
  /// its provider and still reads services after its waits.
  final ProviderContainer _container;
  final DeleteProviderCredential? _deleteProviderCredentialOverride;

  Future<ProviderDeletionReceipt> _deleteProviderCredential(
    ProviderId provider,
  ) {
    final override = _deleteProviderCredentialOverride;
    if (override != null) return override(provider);
    return _container.read(providerCredentialServiceProvider).delete(provider);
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
    final auth = _container.read(authServiceProvider);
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

/// LIFE-181: the server refuses account deletion when the last sign-in is
/// older than 600 s. The client asks for a fresh sign-in a little earlier so a
/// session that is about to expire does not reach the server.
const int accountDeletionMaxAuthAgeSeconds = 600;
const int accountDeletionPrecheckAgeSeconds = 540;

final class AccountDeletionBlocked implements Exception {
  const AccountDeletionBlocked(this.providerCredentials);

  final List<ProviderDeletionReceipt> providerCredentials;
}

/// Local erasure receipt. Account deletion (LIFE-DEL-02) wipes ALL local data
/// of the device and reports [databaseFilesDeleted]/[secureKeysCleared]; the
/// local-only owner purge ([AccountDeletionService.wipeLocalDevice]) reports
/// [ownerRecordsDeleted] with the device-wide fields zero/false.
class LocalWipeReceipt {
  const LocalWipeReceipt({
    required this.databaseFilesDeleted,
    required this.secureKeysCleared,
    required this.providerCredentials,
    this.hiveWipeFailed = false,
    this.ownerRecordsDeleted = 0,
    this.rollbackPointDeleteFailed = false,
  });

  /// LIFE-P0-06d: true when the stale pre-v22 encrypted copy (it holds
  /// ownerless finance rows of the erased account) existed, the database was
  /// already migrated, and the copy still could not be deleted. Erasure itself
  /// succeeded; this says the device may still hold that copy. Recorded, not
  /// swallowed, like [hiveWipeFailed].
  final bool rollbackPointDeleteFailed;

  /// lifeos-02: records removed for the erased owner only (finance rows in
  /// every finance store, scoped Hive keys) by the local-only owner purge.
  /// Zero after account deletion: that path erases the whole device, files
  /// and keys included, so there is no per-record count.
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

/// Wipe-recovery marker values (FailureJournal). Only 'started' makes the next
/// boot resume a wipe; SecureWipeService writes 'completed' when it finishes.
const _wipeMarkerAborted = 'aborted';
const _wipeMarkerCompleted = 'completed';

/// L2-141: an account deletion has its own two marker values, never read by
/// the cold boot wipe (it acts on 'started' only):
/// - asked, answer not known yet: the start asks the server before anything
///   else; while there is no clear answer nothing on the device is erased;
/// - the server confirmed the account is gone: the start finishes erasing
///   that account's records on this device, and only them.
const accountDeletionAskedPrefix = 'account_pending:';
const accountDeletionGonePrefix = 'account_gone:';

/// Remote deletion could not be confirmed (or, LIFE-DEL-04, the recovery marker
/// that must precede it could not be persisted, so no remote call was made).
/// No local record was erased and the user can retry. Provider credentials
/// were already removed before the remote call (they are removed first, as
/// sign-out does); they are not restored.
final class AccountRemoteDeletionFailed implements Exception {
  const AccountRemoteDeletionFailed();
  @override
  String toString() => 'AccountRemoteDeletionFailed';
}

/// The answer to the deletion request was not clear and the account could
/// not be read afterwards either. Nothing on this device was erased; the
/// request stays marked as asked and the next start asks the server again.
/// An unclear answer never counts as a deletion.
final class AccountRemoteDeletionUnclear implements Exception {
  const AccountRemoteDeletionUnclear();
  @override
  String toString() => 'AccountRemoteDeletionUnclear';
}

/// The remote deletion did not happen, AND the durable "asked" marker could
/// not be withdrawn: the next start asks the server again before anything is
/// erased. Nothing may promise that the deletion did not happen.
final class AccountWipeMarkerStuck implements Exception {
  const AccountWipeMarkerStuck();
  @override
  String toString() => 'AccountWipeMarkerStuck';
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
    // L2-225: nobody signed in for the guest area.
    if (requestedUserId != current ||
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

  /// L2-225: the guest area is erased only while nobody is signed in. Asked
  /// again inside the wipe, right before the first record goes.
  void checkStillGuest(ProviderContainer container) {
    if (userId == null &&
        (ScopeService.currentUserId() != null ||
            container.read(authServiceProvider).currentUser != null)) {
      throw const AccountOwnerPurgeUnavailable();
    }
  }
}

/// Account deletion (LIFE-DEL-02, L2-141): the deleted account's records
/// leave this device; another account's records and the guest area stay.
/// When nobody else owns anything here, the whole device is wiped through the
/// recovery wipe ([SecureWipeService.wipeAllData]): database files, every
/// Hive box, secure storage keys, legacy preferences and the temp cache, and
/// the app boots from first-run onboarding.
///
/// Order: target captured synchronously → fresh sign-in check (YENI-73; a
/// stale or unreadable sign-in stops here with every local datum, provider
/// keys included, untouched) → provider credentials removed (as sign-out
/// does) → "asked" marker → remote deletion. A refusal, or a failure after
/// which the server still shows the account, withdraws the marker and erases
/// nothing. An answer that is not clear erases nothing and keeps the marker:
/// the next start asks again. Only a confirmed deletion (or the server's own
/// "this account does not exist") goes on: "gone" marker → local erasure
/// under the lifecycle wipe barrier → sign-out of that account. A local or
/// sign-out failure after that keeps the private UI detached and offers a
/// retry that repeats only the missing local work, never the remote call.
///
/// `wipeLocalDevice` is NOT changed: it is the owner-targeted purge of the
/// current scope without a remote call.
class AccountDeletionService {
  AccountDeletionService(
    Ref ref, {
    @visibleForTesting DeleteProviderCredentials? deleteProviderCredentials,
    // [clearWidget]/[cancelNotifications] are used by the account-deletion
    // device wipe (LIFE-DEL-02). The other device-global seams below are kept
    // for source compatibility and never invoked: the wipe is
    // SecureWipeService's single, shared implementation.
    @visibleForTesting CloseDatabase? closeDatabase,
    @visibleForTesting DeleteDatabaseFiles? deleteDatabaseFiles,
    @visibleForTesting ResetEncryptionKeys? resetEncryptionKeys,
    @visibleForTesting DeleteSyncKeys? deleteSyncKeys,
    @visibleForTesting ClearWidget? clearWidget,
    @visibleForTesting CancelNotifications? cancelNotifications,
    @visibleForTesting WipeHiveScope? wipeHiveScope,
    @visibleForTesting PurgeFinanceOwner? purgeFinanceOwner,
    @visibleForTesting PurgeScopeData? purgeScopeData,
    @visibleForTesting Future<int?> Function()? readUserVersion,
    @visibleForTesting Directory? supportDir,
    @visibleForTesting Directory? tempDir,
    @visibleForTesting Future<void> Function(String state)? setWipeMarker,
    @visibleForTesting Future<bool> Function(String userId)? purgeConsent,
    @visibleForTesting Future<bool> Function()? othersHaveData,
    @visibleForTesting this.clearLimit = const Duration(seconds: 5),
  }) : _container = ref.container,
       _setWipeMarkerOverride = setWipeMarker,
       _purgeConsentOverride = purgeConsent,
       _othersHaveDataOverride = othersHaveData,
       _clearWidgetOverride = clearWidget,
       _cancelNotificationsOverride = cancelNotifications,
       _supportDirOverride = supportDir,
       _tempDirOverride = tempDir,
       _deleteProviderCredentialsOverride = deleteProviderCredentials,
       _deleteSyncKeysOverride = deleteSyncKeys,
       _purgeFinanceOwnerOverride = purgeFinanceOwner,
       _purgeScopeDataOverride = purgeScopeData,
       _readUserVersionOverride = readUserVersion;

  /// The container, not the `Ref`: a running request outlives a rebuild of
  /// its provider and still reads stores after its waits.
  final ProviderContainer _container;
  static const _uuid = Uuid();
  final DeleteProviderCredentials? _deleteProviderCredentialsOverride;
  final DeleteSyncKeys? _deleteSyncKeysOverride;
  final PurgeFinanceOwner? _purgeFinanceOwnerOverride;
  final PurgeScopeData? _purgeScopeDataOverride;
  final Future<int?> Function()? _readUserVersionOverride;
  final Future<void> Function(String state)? _setWipeMarkerOverride;
  final Future<bool> Function(String userId)? _purgeConsentOverride;
  final Future<bool> Function()? _othersHaveDataOverride;
  final ClearWidget? _clearWidgetOverride;
  final CancelNotifications? _cancelNotificationsOverride;
  final Directory? _supportDirOverride;
  final Directory? _tempDirOverride;

  /// How long the deletion waits for each platform plugin.
  @visibleForTesting
  final Duration clearLimit;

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

  /// Runs the real owner purge (finance rows, own rows, brain cells).
  @visibleForTesting
  Future<int> purgeOwnerRecordsForTest(String ownerRef) =>
      BackupLifecycle.wipe(() => _purgeFinanceOwner(ownerRef));

  OwnerTraces _ownerTraces(AppDatabase db) => OwnerTraces(
    db,
    cellKeys: (owner) =>
        _container.read(brainStoreProvider).captureKeysOf(owner),
    brainHeldBy: (owner, ids) =>
        _container.read(brainStoreProvider).heldBy(owner, ids),
  );

  Future<int> _purgeFinanceOwner(String ownerRef) async {
    final override = _purgeFinanceOwnerOverride;
    if (override != null) return override(ownerRef);
    final db = _container.read(appDatabaseProvider);
    final scope = ownerRef == FinanceOwnerRefs.guest
        ? ScopeService.guestScope
        : ownerRef.replaceFirst('acct:', '');
    // First: the records still tell which of the traces are this person's.
    final traces = await _ownerTraces(db).erase(scope);
    final rows = await FinanceOwnerPurge(db).purge(ownerRef);
    final own = await OwnedRows.deleteOf(db, scope);
    final cells = await _container
        .read(brainStoreProvider)
        .purgeOwner(ownerRef);
    // Last: what the undo of those records would bring back.
    await DriftWriteJournalStore(db).deleteOwner(ownerRef);
    return traces + rows + own + cells;
  }

  Future<void> _cancelNotifications() async {
    try {
      final override = _cancelNotificationsOverride;
      if (override != null) return await override();
      await _container.read(routineNotificationServiceProvider).cancelAll();
    } catch (_) {
      // Best effort and content-free: never the reason erasure fails.
    }
  }

  Future<void> _clearWidget() async {
    try {
      final override = _clearWidgetOverride;
      if (override != null) return await override();
      await _container.read(homeWidgetServiceProvider).clear();
    } catch (_) {
      // Best effort and content-free.
    }
  }

  Future<void> _setWipeMarker(String state) =>
      (_setWipeMarkerOverride ?? FailureJournal.setWipeState)(state);

  /// Withdraws the "asked" marker (two attempts, content-free). False when it
  /// stays: the next start then asks the server again before anything is
  /// erased, so the caller reports [AccountWipeMarkerStuck], which promises
  /// nothing about the account.
  Future<bool> _withdrawWipeMarker() async {
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        await _setWipeMarker(_wipeMarkerAborted);
        return true;
      } catch (_) {}
    }
    debugPrint('[Wipe] Recovery marker could not be withdrawn.');
    return false;
  }

  /// Withdraws the marker, then throws [failure]; when the marker stays, a
  /// [AccountWipeMarkerStuck] instead (it promises nothing about the device).
  Future<Never> _withdrawAndThrow(Object failure) async {
    if (!await _withdrawWipeMarker()) throw const AccountWipeMarkerStuck();
    throw failure;
  }

  Future<int> _purgeScopeData(String scope) async {
    final override = _purgeScopeDataOverride;
    if (override != null) return override(scope);
    final removed = await HiveService.clearScopeData(scope);
    // Last: a file of copies that can not be opened keeps no record alive.
    final copies = await ResyncBackupStore.clearScope(scope);
    if (await OnePerPersonBoxes.anyUnread()) throw const HiveWipeIncomplete(1);
    return removed + copies;
  }

  /// LIFE-224: hesabın rıza geçmişi (olaylar + eşitleme kaydı) hesapla birlikte
  /// silinir; başka hesapların ve hesapsız kanıtların olayları kalır.
  Future<bool> _purgeConsent(String userId) =>
      _purgeConsentOverride?.call(userId) ??
      // Kuyruklu servis: eşzamanlı kararlarla sıralı, arayüz durumu tazelenir.
      _container.read(consentServiceProvider).purgeAccount(userId);

  Future<void> _deleteSyncKeys(String userId) =>
      _deleteSyncKeysOverride?.call(userId) ??
      SyncRootGate.deleteAllKeys(userId);

  Future<List<ProviderDeletionReceipt>>
  _requireProviderCredentialsRemoved() async {
    final receipts = await _deleteProviderCredentials();
    if (receipts.length != ProviderId.values.length ||
        receipts.any((receipt) => !receipt.complete)) {
      throw AccountDeletionBlocked(List.unmodifiable(receipts));
    }
    return receipts;
  }

  /// LIFE-P0-06d: drops the stale pre-v22 encrypted copy once the live
  /// database is at/after v22 (read from the running connection). Returns
  /// true when it should have been removed but could not be; never throws.
  Future<bool> _dropStaleRollbackPoint(Directory? documentsDir) async {
    try {
      final dir = documentsDir ?? await getApplicationDocumentsDirectory();
      final mainDb = File(p.join(dir.path, FinanceRollbackPoint.mainFileName));
      final point = FinanceRollbackPoint.pointFor(mainDb);
      final present = [point.path, '${point.path}.tmp'].any(
        (path) =>
            FileSystemEntity.typeSync(path, followLinks: false) !=
            FileSystemEntityType.notFound,
      );
      if (!present) return false; // nothing to drop; no DB read needed
      int? version;
      try {
        final override = _readUserVersionOverride;
        if (override != null) {
          version = await override();
        } else {
          final row = await _container
              .read(appDatabaseProvider)
              .customSelect('PRAGMA user_version')
              .getSingle();
          version = row.data.values.single as int?;
        }
      } catch (_) {
        version = null; // unreadable: keep the fallback copy
      }
      FinanceRollbackPoint.deleteAfterOwnerMigration(
        mainDb: mainDb,
        userVersion: version,
      );
      return false;
    } catch (error) {
      debugPrint(
        'Account erasure: pre-v22 copy not deleted (${error.runtimeType})',
      );
      return true;
    }
  }

  /// Files outside the owner-scoped stores, once the owner's records are gone.
  /// They carry no owner. A set-aside folder without a completion record may be
  /// somebody's only copy: it always stays, and the old backup folder goes only
  /// when no other account has data on this phone. Temporary files and
  /// set-aside folders that cannot be deleted are tried again at every start.
  ///
  /// Returns whether anybody else has records on this phone.
  Future<bool> _eraseLeftoverFiles(
    _OwnerPurgePlan plan,
    Directory? documentsDir, {
    required bool sharedPhone,
  }) async {
    final support = _supportDirOverride ?? documentsDir;
    // A "yes" given before the first deletion holds until the end.
    final others = sharedPhone || await _othersHaveData(plan);
    final keepBackups =
        others ||
        await SetAsideFolders.anyUnproven(
          documentsDir: documentsDir,
          supportDir: support,
        );
    await AppTempFiles.eraseListed(cacheDir: _tempDirFor(documentsDir));
    await SetAsideFolders.eraseForOwner(
      documentsDir: documentsDir,
      supportDir: support,
    );
    if (!keepBackups) {
      await BackupLifecycle.deleteManagedFiles(documentsDir: documentsDir);
      await LegacyBackupCleanup.deleteLeftoverSource(
        documentsDir: documentsDir,
      );
    }
    return others;
  }

  /// Every trace that decides whether only the guest ever used this phone.
  /// Asked before the first deletion, beside the question who has records here
  /// ([_othersHaveData]): an account that is known here but left no record may
  /// be the one old records without an owner are of.
  @visibleForTesting
  Map<String, TraceReader> get guestOnlyTraces {
    TraceAnswer read(bool whole) =>
        whole ? TraceAnswer.nothing : TraceAnswer.unreadable;
    return {
      ...GuestOnlyProof.marks,
      ...GuestOnlyProof.consents,
      // Also what was decided and could not be stored yet.
      'accounts of the consent store': () =>
          switch (_container.read(consentStoreProvider).knownAccounts()) {
            null => TraceAnswer.unreadable,
            final accounts when accounts.isEmpty => TraceAnswer.nothing,
            _ => TraceAnswer.something,
          },
      'boxes with one entry per person': () async =>
          read(!await OnePerPersonBoxes.anyUnread()),
      'owners in the finance boxes': () async =>
          read(await FinanceOwnerPurge.boxesNameOnly(FinanceOwnerRefs.guest)),
      'owners of the brain cells': () async => read(
        await _container
            .read(brainStoreProvider)
            .namesOnly(FinanceOwnerRefs.guest),
      ),
    };
  }

  /// L2-225: money records that carry no owner go with the guest when nobody
  /// else ever used the phone ([guestOnlyTraces]); otherwise they stay.
  Future<int> _eraseUnownedMoney() async {
    final db = _container.read(appDatabaseProvider);
    final rows = await FinanceOwnerPurge(db).purgeUnowned();
    // Once more: the profile such a record hangs on had stayed for it.
    final own = await OwnedRows.deleteOf(db, ScopeService.guestScope);
    final cells = await _container
        .read(brainStoreProvider)
        .purgeUnownedFinance(FinanceOwnerRefs.guest);
    return rows + own + cells;
  }

  /// L2-225: what the guest leaves in places that name no owner: gratitude
  /// lines, personal choices, the rest of the undo history, and that the first
  /// setup was done. The app then begins as on its first start. The age
  /// declaration stays: erasing must not open the age lock. So do the consent
  /// decisions, kept as proof (the health consent is withdrawn before).
  Future<void> _eraseGuestTraces() async {
    await const GratitudeJournalStore().deleteAll();
    await PrivatePreferencesErasure.wipeGuest();
    final db = _container.read(appDatabaseProvider);
    await DriftWriteJournalStore(db).deleteAll();
    await OnboardingRepository(db).forget();
  }

  /// Reminders planned with the phone and the home-screen widget: they show
  /// what the records said and outlive them.
  Future<void> _clearOutsideApp() async {
    for (final clear in [_cancelNotifications, _clearWidget]) {
      await clear().timeout(clearLimit, onTimeout: () {});
    }
  }

  /// A pending transfer restore still needs its folders: checked BEFORE the
  /// first deletion, so a refusal leaves every record in place.
  Future<void> _requireNoPendingRestore(Directory? documentsDir) async {
    final support =
        _supportDirOverride ??
        documentsDir ??
        await getApplicationSupportDirectory();
    if (SetAsideFolders.restorePending(support)) {
      throw const AccountOwnerPurgeUnavailable();
    }
  }

  /// Does any other account, or the guest area, own a record on this phone?
  /// Rows without an owner (the unclaimed archive) do not count. Anything that
  /// cannot be read counts as "yes": the caller then keeps more.
  Future<bool> _othersHaveData(_OwnerPurgePlan plan) async {
    try {
      final own = '${plan.scope}::';
      for (final name in HiveService.allAccountScopedBoxNames) {
        if (!Hive.isBoxOpen(name)) {
          // The staging file of the encrypted opener holds records too.
          if (await Hive.boxExists(name) ||
              await Hive.boxExists('${name}__enc')) {
            return true;
          }
          continue;
        }
        if (OwnedBoxes.holdsOthers(name, plan.scope)) return true;
      }
      final mainOpen = Hive.isBoxOpen('lifeos');
      if (!mainOpen && await Hive.boxExists('lifeos')) return true;
      if (mainOpen &&
          Hive.box<dynamic>('lifeos').keys.whereType<String>().any(
            (k) =>
                (k.endsWith('::${JournalStore.baseKey}') ||
                    // L2-083: another owner's people cards, or the bare 1.6.1
                    // ones (kept when they could be this account's).
                    PeopleCardKeys.isPeopleKey(k)) &&
                !k.startsWith(own),
          )) {
        return true;
      }
      // The guest slice of app_meta exists on every phone; accounts count.
      // A store that is not open throws here instead of answering null, which
      // would pass for "no other account"; the catch below keeps the files.
      final scopes = HiveService.readAppMeta(orThrow: true)?['scopes'];
      if (scopes != null &&
          (scopes is! Map ||
              scopes.keys.any(
                (k) => k != plan.scope && k != ScopeService.guestScope,
              ))) {
        return true;
      }
      // Text said in the chat that is not saved yet is somebody's too.
      if (HiveService.secureSettingKeys.any(
        (k) =>
            (k.startsWith('${HiveService.chatPendingNotesBaseKey}::') ||
                k.startsWith(HiveService.chatRawDraftsKeyFor(''))) &&
            !k.endsWith('::${plan.scope}'),
      )) {
        return true;
      }
      final db = _container.read(appDatabaseProvider);
      // Sentences this account told as a guest are not another person's.
      final claimed = await _ownerTraces(db).claimedSentences(plan.scope);
      final told = await db
          .customSelect(
            'SELECT "id" FROM "capture_candidates" '
            'WHERE owner_ref NOT IN (?, ?)',
            variables: [
              Variable.withString(plan.financeOwnerRef),
              Variable.withString(FinanceOwnerRefs.unclaimed),
            ],
          )
          .get();
      if (told.any((r) => !claimed.contains(r.read<String>('id')))) return true;
      for (final table in [
        ...financeRollbackTables,
        'pending_capture_drafts',
        ...OwnedRows.roots.keys,
      ]) {
        final rows = await db
            .customSelect(
              // '*' is the cursor row of the copy's progress (L2-045),
              // never a person; in any other table it is an unknown owner.
              'SELECT 1 FROM "$table" WHERE owner_ref NOT IN '
              '(?, ?${table == 'legacy_copy_runs' ? ", '*'" : ''}) LIMIT 1',
              variables: [
                Variable.withString(plan.financeOwnerRef),
                Variable.withString(FinanceOwnerRefs.unclaimed),
              ],
            )
            .get();
        if (rows.isNotEmpty) return true;
      }
      // L2-225: somebody may have nothing here but old records in the boxes.
      await OnePerPersonBoxes.open();
      if (await FinanceOwnerPurge.boxesHoldOthers(plan.financeOwnerRef) ||
          await OnePerPersonBoxes.holdOtherAccounts(plan.scope)) {
        return true;
      }
      final store = _container.read(brainStoreProvider);
      return await store.hasOtherOwners(plan.financeOwnerRef);
    } catch (_) {
      return true;
    }
  }

  Directory? _tempDirFor(Directory? documentsDir) =>
      _tempDirOverride ??
      (documentsDir == null
          ? null
          : Directory(p.join(documentsDir.path, 'cache')));

  /// Erases exactly the captured target's local records. Independent of the
  /// current scope, so a retry after sign-out still erases only that target.
  Future<({int removed, bool rollbackPointFailed})> _purgeLocal(
    _OwnerPurgePlan plan,
    Directory? documentsDir, {
    bool sharedPhone = false,
  }) => BackupLifecycle.wipe(() async {
    plan.checkStillGuest(_container);
    final copies = await OwnerTraces.copiesOfErase?.call(plan.scope);
    var whole = false;
    try {
      final done = await _purgeRecords(
        plan,
        documentsDir,
        sharedPhone: sharedPhone,
      );
      whole = done.whole;
      return (removed: done.removed, rollbackPointFailed: done.failed);
    } finally {
      await copies?.call(whole: whole);
    }
  });

  Future<({int removed, bool failed, bool whole})> _purgeRecords(
    _OwnerPurgePlan plan,
    Directory? documentsDir, {
    required bool sharedPhone,
  }) async {
    // L2-190: the consent record goes with the records below; the deletion
    // the outside meaning service owes for it is kept and asked for after.
    await MeaningForgetDebts.noteOwner(plan.scope);
    // Compared while the records are still there; asked for again below.
    await LegacyBackupCleanup.compareLeftoverSource(
      documentsDir: documentsDir,
      database: () => _container.read(appDatabaseProvider),
    );
    await OnePerPersonBoxes.open();
    // While every trace is still there; no deletion may answer for one.
    final guestOnly =
        plan.userId == null && await GuestOnlyProof.holds(guestOnlyTraces);
    // L2-173: before the first deletion, so a refusal leaves every record.
    if (plan.userId == null &&
        !await _container
            .read(consentServiceProvider)
            .withdrawGuestHealth(source: 'guest.erase')) {
      throw StateError('health consent withdrawal was not confirmed');
    }
    var removed = await _purgeFinanceOwner(plan.financeOwnerRef);
    removed += await OwnerTraces.erasePlaces(
      plan.scope,
      () => _purgeScopeData(plan.scope),
    );
    final userId = plan.userId;
    if (userId != null) await _deleteSyncKeys(userId);
    if (userId != null && !await _purgeConsent(userId)) {
      throw StateError('consent history purge was not confirmed');
    }
    if (userId != null) await UsageStateStore.forget(userId);
    await RiverSensitiveChoice.forget(plan.scope);
    final others = await _eraseLeftoverFiles(
      plan,
      documentsDir,
      sharedPhone: sharedPhone,
    );
    if (userId == null && !others) {
      if (guestOnly) removed += await _eraseUnownedMoney();
      await _eraseGuestTraces();
    }
    final failed = await _dropStaleRollbackPoint(documentsDir);
    return (removed: removed, failed: failed, whole: guestOnly && !others);
  }

  /// Erases EVERY local datum of the device (LIFE-DEL-02) through the single
  /// recovery wipe. [SecureWipeService.wipeAllData] owns the lifecycle wipe
  /// barrier (do not wrap it: wipes queue behind each other), closes the open
  /// databases first, throws unless every step is confirmed, and keeps a
  /// durable marker so an interrupted wipe resumes at the next boot.
  ///
  /// When a test supplies [documentsDir] without the constructor's
  /// supportDir/tempDir, the Hive and cache folders are taken from it too, so
  /// a test can never reach the real platform directories. Production passes
  /// none of them.
  Future<int> _wipeDevice(
    _OwnerPurgePlan plan, {
    Directory? documentsDir,
  }) async {
    // OS-scheduled routine/mentor notifications (title = routine name) and the
    // home-screen widget summary outlive the database: remove them first, while
    // the providers are still alive (the wipe invalidates them). Both services
    // swallow their own failures without logging content.
    // The remote account is gone by now: a plugin that never answers must not
    // hold the wipe.
    await _clearOutsideApp();
    // Deleting an account does not open the age lock.
    await AgeLock.keepOverErase();
    final userId = plan.userId;
    if (userId != null) await _deleteSyncKeys(userId);
    return SecureWipeService.wipeAllData(
      documentsDir: documentsDir,
      tempDir: _tempDirFor(documentsDir),
      supportDir: _supportDirOverride ?? documentsDir,
    );
  }

  /// YENI-73: the server's fresh sign-in rule (LIFE-181), checked on the
  /// device BEFORE any local step. The server's 403 comes only after the
  /// provider keys are removed (they go first, fail closed), so without this
  /// check a refused or cancelled deletion left the keys deleted. Same inputs
  /// as the server: the newest non-anonymous `amr` time; unknown counts as
  /// stale. Anonymous users and auth services without the capability are not
  /// checked (the server exempts anonymous users too).
  ///
  /// [afterFreshSignIn] skips only the AGE comparison (a device clock running
  /// ahead must not block deletion forever); an unreadable sign-in time is
  /// still refused, because the server refuses it too and no clock is
  /// involved.
  void _requireRecentSignIn(
    AuthService auth, {
    required bool afterFreshSignIn,
  }) {
    if (auth is! RecentSignInAuthService) return;
    final user = auth.currentUser;
    if (user == null || user.isAnonymous) return;
    final age = (auth as RecentSignInAuthService).authAgeSeconds();
    if (age == null ||
        (!afterFreshSignIn && age > accountDeletionPrecheckAgeSeconds)) {
      throw const AccountReauthenticationRequired();
    }
  }

  /// [afterFreshSignIn]: the caller confirmed a fresh sign-in of the same
  /// account just before this request (see `runAccountDeletionFlow`). Only
  /// then is the device-side age comparison skipped and the server alone
  /// decides; a device clock running ahead must not block deletion forever.
  /// An unreadable sign-in time is refused either way.
  Future<AccountDeletionReceipt> deleteAccountAndWipe({
    bool afterFreshSignIn = false,
    @visibleForTesting String? idempotencyKeyOverride,
    @visibleForTesting Directory? documentsDir,
  }) {
    if (_accountPending case final pending?) return pending;
    // A deletion left by an earlier run is being settled: its answer decides
    // the marker, so a new request waits for the next try.
    if (_localPending != null || _resolving) {
      return Future.error(const AccountOwnerPurgeUnavailable());
    }
    final plan = _OwnerPurgePlan.capture(container: _container, account: true);
    if (plan == null) {
      return Future.error(const AccountOwnerPurgeUnavailable());
    }
    return _accountPending = _deleteAccount(
      plan,
      idempotencyKeyOverride,
      documentsDir,
      afterFreshSignIn: afterFreshSignIn,
    ).whenComplete(() => _accountPending = null);
  }

  Future<AccountDeletionReceipt> _deleteAccount(
    _OwnerPurgePlan plan,
    String? idempotencyKeyOverride,
    Directory? documentsDir, {
    required bool afterFreshSignIn,
  }) async {
    final auth = _container.read(authServiceProvider);
    // Recheck after one async boundary, before ANY side effect.
    await Future<void>.value();
    plan.checkBeforeIrreversible();
    // YENI-73: before the first local step (provider keys).
    _requireRecentSignIn(auth, afterFreshSignIn: afterFreshSignIn);
    // Refusals that come after the server's answer would read as "nothing
    // happened": a pending transfer restore, or another account's deletion
    // still unsettled (its marker must not be overwritten), refuse here.
    await _requireNoPendingRestore(documentsDir);
    await _requireNoOtherDeletion(plan.userId!);
    final providerCredentials = await _requireProviderCredentialsRemoved();
    plan.checkBeforeIrreversible();
    final idempotencyKey = idempotencyKeyOverride ?? _uuid.v4();
    // LIFE-DEL-04, L2-141: the durable "asked" marker is written BEFORE the
    // remote deletion. If the app dies after the server deleted the account
    // but before the local erase ran, the next start asks the server
    // ([resolvePendingDeletion]) and erases only on a clear "gone". The cold
    // boot wipe never reads this marker. Fail closed: no marker, no remote
    // call. A path that ends with the account still there withdraws it.
    final userId = plan.userId!;
    try {
      await _setWipeMarker('$accountDeletionAskedPrefix$userId');
    } catch (_) {
      // The write may have reached the disk before the readback failed.
      await _withdrawAndThrow(const AccountRemoteDeletionFailed());
    }
    try {
      // The marker write awaited: re-check the target with NO await between
      // this check and the remote call.
      plan.checkBeforeIrreversible();
    } catch (error) {
      await _withdrawAndThrow(error);
    }
    try {
      await auth.deleteAccount(idempotencyKey: idempotencyKey);
    } on AccountReauthenticationRequired catch (error) {
      // LIFE-181: the server refused before any side effect; same rollback as
      // any remote failure, but the typed reason goes up so the UI can ask
      // for a fresh sign-in.
      await _withdrawAndThrow(error);
    } catch (_) {
      // No local record was erased (provider credentials already were). The
      // account may or may not exist now: ask once, never guess.
      switch (await _askAccountState(auth, userId)) {
        case RemoteAccountState.exists:
          await _withdrawAndThrow(const AccountRemoteDeletionFailed());
        case RemoteAccountState.unknown:
          throw const AccountRemoteDeletionUnclear();
        case RemoteAccountState.gone:
          break;
      }
    }
    await _markGone(userId);
    return _finishLocal(
      plan,
      auth,
      idempotencyKey: idempotencyKey,
      providerCredentials: providerCredentials,
      documentsDir: documentsDir,
    );
  }

  Future<void> _requireNoOtherDeletion(String userId) async {
    final String? state;
    try {
      state = await FailureJournal.getWipeState();
    } catch (_) {
      throw const AccountOwnerPurgeUnavailable();
    }
    for (final prefix in [
      accountDeletionAskedPrefix,
      accountDeletionGonePrefix,
    ]) {
      if (state != null &&
          state.startsWith(prefix) &&
          state.substring(prefix.length) != userId) {
        throw const AccountOwnerPurgeUnavailable();
      }
    }
  }

  Future<RemoteAccountState> _askAccountState(
    AuthService auth,
    String userId,
  ) async {
    if (auth is! RemoteAccountStateAuthService) {
      return RemoteAccountState.unknown;
    }
    try {
      return await (auth as RemoteAccountStateAuthService).remoteAccountState(
        userId,
      );
    } catch (_) {
      return RemoteAccountState.unknown;
    }
  }

  /// Best effort: when it fails the "asked" marker stays, and the next start
  /// asks the server, which answers "gone" as long as the token holds.
  Future<void> _markGone(String userId) async {
    try {
      await _setWipeMarker('$accountDeletionGonePrefix$userId');
    } catch (_) {}
  }

  /// This account's records leave the device. Others' records stay: when
  /// another account or the guest area owns anything here (or that cannot
  /// be read), only this account's records go; otherwise the whole device
  /// is wiped as before.
  ///
  /// [everything]: the person chose to erase the whole phone, whoever has
  /// records here. [onRecordsStay]: this account's records could not be erased
  /// on their own, for example because one of them cannot be read.
  Future<LocalWipeReceipt> _eraseAccountLocally(
    _OwnerPurgePlan plan,
    Directory? documentsDir,
    List<ProviderDeletionReceipt> providerCredentials, {
    required bool everything,
    required void Function() onRecordsStay,
  }) async {
    final others = _othersHaveDataOverride;
    if (everything ||
        !await (others == null ? _othersHaveData(plan) : others())) {
      final files = await _wipeDevice(plan, documentsDir: documentsDir);
      return LocalWipeReceipt(
        databaseFilesDeleted: files,
        secureKeysCleared: true,
        providerCredentials: List.unmodifiable(providerCredentials),
      );
    }
    await _requireNoPendingRestore(documentsDir);
    // Every scheduled reminder goes, also another owner's: they carry routine
    // names and cannot be told apart by owner here. The remaining owner's
    // reminders are scheduled again when the scope follows the sign-out
    // (account_rows_follow rehydrates them).
    await _clearOutsideApp();
    final ({int removed, bool rollbackPointFailed}) purged;
    try {
      purged = await _purgeLocal(plan, documentsDir, sharedPhone: true);
    } catch (_) {
      onRecordsStay();
      rethrow;
    }
    try {
      await _setWipeMarker(_wipeMarkerCompleted);
    } catch (_) {
      // The "gone" marker stays: the next start erases again (nothing left).
    }
    return LocalWipeReceipt(
      databaseFilesDeleted: 0,
      secureKeysCleared: false,
      providerCredentials: List.unmodifiable(providerCredentials),
      ownerRecordsDeleted: purged.removed,
      rollbackPointDeleteFailed: purged.rollbackPointFailed,
    );
  }

  /// At start (L2-141): a deletion left by an earlier run. "Asked" is first
  /// put to the server for the same signed-in account: still there, the
  /// marker is withdrawn and every record stays; gone, the account's records
  /// are erased; no clear answer, nothing changes until the next try.
  /// "Gone" erases that account's records without asking again.
  static bool _resolving = false;

  /// A new process in a test: nothing of an earlier run is pending.
  @visibleForTesting
  static void resetPendingForTesting() {
    _accountPending = null;
    _localPending = null;
    _resolving = false;
  }

  Future<void> resolvePendingDeletion({
    @visibleForTesting Directory? documentsDir,
  }) async {
    if (_resolving ||
        _accountPending != null ||
        _localPending != null ||
        BackupLifecycle.isWiping) {
      return;
    }
    _resolving = true;
    try {
      final state = await FailureJournal.getWipeState();
      if (state == null) return;
      final auth = _container.read(authServiceProvider);
      final String userId;
      if (state.startsWith(accountDeletionAskedPrefix)) {
        userId = state.substring(accountDeletionAskedPrefix.length);
        if (userId.isEmpty || auth.currentUser?.id != userId) return;
        final answer = await _askAccountState(auth, userId);
        // The answer took time: act only on the marker that was asked about.
        if (await FailureJournal.getWipeState() != state) return;
        switch (answer) {
          case RemoteAccountState.exists:
            await _withdrawWipeMarker();
            return;
          case RemoteAccountState.unknown:
            return;
          case RemoteAccountState.gone:
            await _markGone(userId);
        }
      } else if (state.startsWith(accountDeletionGonePrefix)) {
        userId = state.substring(accountDeletionGonePrefix.length);
        if (userId.isEmpty) return;
      } else {
        return;
      }
      await _finishLocal(
        _OwnerPurgePlan._(userId, BackupLifecycle.revision),
        auth,
        idempotencyKey: '',
        providerCredentials: const [],
        documentsDir: documentsDir,
      );
    } catch (_) {
      // The marker stays; the next start tries again.
    } finally {
      _resolving = false;
    }
  }

  Future<AccountDeletionReceipt> _finishLocal(
    _OwnerPurgePlan plan,
    AuthService auth, {
    required String idempotencyKey,
    required List<ProviderDeletionReceipt> providerCredentials,
    Directory? documentsDir,
  }) async {
    // Remote deletion is confirmed. From here the target is fixed and the
    // private UI stays detached until the local purge and sign-out finish.
    AccountErasureUi.hold();
    try {
      AccountErasureUi.recordRemoteDeletionResult(succeeded: true);
      LocalWipeReceipt? local;
      var signedOut = false;
      // The person's choice; from then on a retry erases the whole phone too.
      var everything = false;
      late Future<void> Function() eraseAll;
      Future<void> completeRemaining() async {
        local ??= await _eraseAccountLocally(
          plan,
          documentsDir,
          providerCredentials,
          everything: everything,
          onRecordsStay: () => AccountErasureUi.offerEraseAll(eraseAll),
        );
        if (!signedOut) {
          // Only the deleted account is signed out, never another one.
          if (auth.currentUser?.id == plan.userId) await auth.signOut();
          signedOut = true;
        }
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
      eraseAll = () {
        // A retry that runs already is not turned into something larger.
        if (retryPending == null) everything = true;
        return retry();
      };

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
        localWipe: local!,
      );
    } finally {
      AccountErasureUi.release();
    }
  }

  /// Every private provider starts anew on reopened databases, as after a
  /// transfer. Never the reason an erase counts as failed.
  Future<void> _forgetInMemory() async {
    for (final step in [
      PrivateDataResources.closeAll,
      PrivateDataResources.reopenAll,
    ]) {
      try {
        await step();
      } catch (error) {
        debugPrint('Guest erasure: stores not reopened (${error.runtimeType})');
      }
    }
    PrivateDataResources.invalidateAll();
    // Whoever signed in meanwhile was not heard: the app does not listen
    // during a wipe, and their next record would be written as the guest's.
    final signedIn = _container.read(authServiceProvider).currentUser?.id;
    if (signedIn != ScopeService.currentUserId()) {
      await AccountSwitchBarrier.switchTo(signedIn);
    }
  }

  /// Local-only owner-targeted purge of the CURRENT scope ([userId] must be
  /// exactly the current account, or null for the guest area).
  Future<LocalWipeReceipt> wipeLocalDevice({
    String? userId,
    @visibleForTesting Directory? documentsDir,
  }) {
    if (_accountPending != null || _localPending != null || _resolving) {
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
      await _requireNoPendingRestore(documentsDir);
      plan.checkBeforeIrreversible();
      final providerCredentials = await _requireProviderCredentialsRemoved();
      plan.checkBeforeIrreversible();
      final guest = plan.userId == null;
      if (guest) {
        await _clearOutsideApp();
        plan.checkBeforeIrreversible();
      }
      final ({int removed, bool rollbackPointFailed}) purged;
      try {
        purged = await _purgeLocal(plan, documentsDir);
        // Once more: a change of the records may have written them again.
        if (guest) await _clearOutsideApp();
      } finally {
        // The app goes on: what it holds in memory of the records goes too,
        // and what is left after a failure is read again.
        if (guest) await _forgetInMemory();
      }
      return LocalWipeReceipt(
        databaseFilesDeleted: 0,
        secureKeysCleared: false,
        providerCredentials: List.unmodifiable(providerCredentials),
        ownerRecordsDeleted: purged.removed,
        rollbackPointDeleteFailed: purged.rollbackPointFailed,
      );
    }().whenComplete(() => _localPending = null);
  }
}

final accountDeletionServiceProvider = Provider<AccountDeletionService>(
  (ref) => AccountDeletionService(ref),
);
