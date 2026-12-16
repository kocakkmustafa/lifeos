import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/services/auth_service.dart';

/// LIFE-181: the server refuses account deletion when the last sign-in is
/// older than 600 s. The flow asks for a fresh sign-in a little earlier so a
/// session that is about to expire does not reach the server.
const int accountDeletionMaxAuthAgeSeconds = 600;
const int accountDeletionPrecheckAgeSeconds = 540;

enum AccountDeletionFlowOutcome {
  /// Remote deletion confirmed (the local wipe ran inside the service).
  deleted,

  /// Generic failure: the account was not confirmed deleted.
  failed,

  /// Preflight rejection: nothing remote or local was started.
  ownerUnavailable,

  /// The user closed the fresh sign-in; the deletion did not continue.
  reauthenticationCancelled,

  /// The fresh sign-in was made with ANOTHER account; nothing was deleted.
  reauthenticatedAsOtherAccount,

  /// The server still asked for a fresh sign-in after one; no loop.
  reauthenticationStillRequired,
}

/// Runs one account deletion request with at most ONE fresh sign-in.
///
/// [reauthenticate] shows the existing sign-in and resolves true when the
/// user signed in; the flow then checks that the signed-in account is the
/// one being deleted. Each [delete] call makes its own idempotency key, so a
/// retry after a sign-in is a NEW request. Anonymous (and signed-out) users
/// are never asked to sign in again.
Future<AccountDeletionFlowOutcome> runAccountDeletionFlow({
  required AuthService auth,
  required Future<AccountDeletionReceipt> Function() delete,
  required Future<bool> Function() reauthenticate,
}) async {
  final user = auth.currentUser;
  final canReauthenticate = user != null && !user.isAnonymous;
  var reauthenticated = false;

  Future<AccountDeletionFlowOutcome?> signInAgain() async {
    reauthenticated = true;
    bool ok;
    try {
      ok = await reauthenticate();
    } catch (_) {
      // A sign-in screen that fails to open counts as not signed in.
      ok = false;
    }
    if (!ok) return AccountDeletionFlowOutcome.reauthenticationCancelled;
    if (auth.currentUser?.id != user!.id) {
      return AccountDeletionFlowOutcome.reauthenticatedAsOtherAccount;
    }
    return null;
  }

  if (canReauthenticate && auth is RecentSignInAuthService) {
    final age = (auth as RecentSignInAuthService).authAgeSeconds();
    if (age != null && age > accountDeletionPrecheckAgeSeconds) {
      final stop = await signInAgain();
      if (stop != null) return stop;
    }
  }

  for (;;) {
    try {
      final receipt = await delete();
      return receipt.remoteSucceeded
          ? AccountDeletionFlowOutcome.deleted
          : AccountDeletionFlowOutcome.failed;
    } on AccountOwnerPurgeUnavailable {
      return AccountDeletionFlowOutcome.ownerUnavailable;
    } on AccountReauthenticationRequired {
      if (!canReauthenticate) return AccountDeletionFlowOutcome.failed;
      if (reauthenticated) {
        return AccountDeletionFlowOutcome.reauthenticationStillRequired;
      }
      final stop = await signInAgain();
      if (stop != null) return stop;
    } catch (_) {
      return AccountDeletionFlowOutcome.failed;
    }
  }
}
