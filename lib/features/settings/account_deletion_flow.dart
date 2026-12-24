import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/services/auth_service.dart';

export 'package:lifeos/core/services/account_deletion_service.dart'
    show accountDeletionMaxAuthAgeSeconds, accountDeletionPrecheckAgeSeconds;

enum AccountDeletionFlowOutcome {
  /// Remote deletion confirmed (the local wipe ran inside the service).
  deleted,

  /// The server deletion failed or could not be confirmed (also no
  /// network). The service erased no record on this device; only the
  /// person's own provider keys may already be removed.
  remoteFailed,

  /// Whether the account is gone is not known (an unclear answer, or a
  /// marker that could not be withdrawn). The records are still on this
  /// device; the app asks the server again and erases nothing before it
  /// answers that the account is gone.
  unconfirmed,

  /// Any other failure: nothing is promised about what remains.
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
///
/// YENI-73: [delete] receives `afterFreshSignIn: true` only for the request
/// made right after a confirmed fresh sign-in in this flow. Without it the
/// service checks the sign-in age itself BEFORE any local step (provider keys
/// included) and refuses with [AccountReauthenticationRequired]; with it the
/// server alone decides, so a device clock that runs ahead cannot block
/// deletion forever.
Future<AccountDeletionFlowOutcome> runAccountDeletionFlow({
  required AuthService auth,
  required Future<AccountDeletionReceipt> Function({
    required bool afterFreshSignIn,
  })
  delete,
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
      final receipt = await delete(afterFreshSignIn: reauthenticated);
      return receipt.remoteSucceeded
          ? AccountDeletionFlowOutcome.deleted
          : AccountDeletionFlowOutcome.failed;
    } on AccountOwnerPurgeUnavailable {
      return AccountDeletionFlowOutcome.ownerUnavailable;
    } on AccountRemoteDeletionFailed {
      return AccountDeletionFlowOutcome.remoteFailed;
    } on AccountRemoteDeletionUnclear {
      return AccountDeletionFlowOutcome.unconfirmed;
    } on AccountWipeMarkerStuck {
      return AccountDeletionFlowOutcome.unconfirmed;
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
