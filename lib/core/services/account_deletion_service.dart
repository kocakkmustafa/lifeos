import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

/// Legacy local-wipe receipt shape retained for source compatibility.
/// The blocked account commands below do not issue this receipt.
class LocalWipeReceipt {
  const LocalWipeReceipt({
    required this.databaseFilesDeleted,
    required this.secureKeysCleared,
    required this.providerCredentials,
    this.hiveWipeFailed = false,
  });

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

/// Legacy combined receipt shape retained for source compatibility.
/// No completed account-erasure receipt is issued without a trusted owner purge.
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

/// Generic, content-free rejection before any account-erasure operation.
/// Login, a raw user ID, confirmation text and test callbacks are not evidence
/// that a device-wide purge belongs exclusively to the selected account.
final class AccountOwnerPurgeUnavailable implements Exception {
  const AccountOwnerPurgeUnavailable();

  @override
  String toString() => 'AccountOwnerPurgeUnavailable';
}

/// Account-only erasure is unavailable until a trusted owner-purge adapter can
/// authorize an immutable target/plan and validate it across every await.
///
/// There is no such adapter in this source. Reject before reading auth/storage,
/// allocating a request ID, holding the erasure UI or invoking remote deletion.
/// Do not fall back to the former device-global unlink/key-reset/retry path.
/// Explicit full-device recovery remains in SecureWipeService, unchanged.
class AccountDeletionService {
  // Former test seams remain named/type-compatible so existing tests can compile
  // and expose the intentional contract change. They are ignored, never treated
  // as authority and never invoked by either blocked entry point.
  AccountDeletionService(
    Ref ref, {
    @visibleForTesting DeleteProviderCredentials? deleteProviderCredentials,
    @visibleForTesting CloseDatabase? closeDatabase,
    @visibleForTesting DeleteDatabaseFiles? deleteDatabaseFiles,
    @visibleForTesting ResetEncryptionKeys? resetEncryptionKeys,
    @visibleForTesting DeleteSyncKeys? deleteSyncKeys,
    @visibleForTesting ClearWidget? clearWidget,
    @visibleForTesting CancelNotifications? cancelNotifications,
    @visibleForTesting WipeHiveScope? wipeHiveScope,
  });

  /// No owner-purge authority exists, so no remote request or local mutation is
  /// permitted. Test-only request/path values cannot turn this rejection into
  /// permission. There is no plan/target to retarget after a scope/ABA change.
  Future<AccountDeletionReceipt> deleteAccountAndWipe({
    @visibleForTesting String? idempotencyKeyOverride,
    @visibleForTesting Directory? documentsDir,
  }) => Future<AccountDeletionReceipt>.error(
    const AccountOwnerPurgeUnavailable(),
  );

  /// A user ID (including null/guest) is not authority for a global device wipe.
  /// This former account-local/retry entry point is blocked as well; callers
  /// cannot bypass the remote preflight by invoking it directly.
  Future<LocalWipeReceipt> wipeLocalDevice({
    String? userId,
    @visibleForTesting Directory? documentsDir,
  }) => Future<LocalWipeReceipt>.error(const AccountOwnerPurgeUnavailable());
}

final accountDeletionServiceProvider = Provider<AccountDeletionService>(
  (ref) => AccountDeletionService(ref),
);
