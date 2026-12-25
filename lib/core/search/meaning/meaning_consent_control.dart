import 'package:lifeos/core/search/meaning/meaning_provider.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';

/// What a consent change came to.
enum MeaningConsentOutcome {
  /// Stored as asked.
  done,

  /// Withdrawn on the phone; the service has not confirmed the deletion
  /// yet. It stays marked in the store and is asked again by
  /// [MeaningConsentControl.retryForget].
  forgetPending,

  /// Nothing was stored; the state is as before.
  failed,
}

/// L2-190 — gives and withdraws the meaning consent of the signed-in
/// account. A withdrawal closes the gate first (stored), then throws the
/// meaning vectors and query vectors of the search index away (the words
/// stay), then asks the service to delete what it holds for the account.
class MeaningConsentControl {
  MeaningConsentControl({
    required this.provider,
    required this.isGranted,
    required this.grantedBefore,
    required this.grantStore,
    required this.withdrawStore,
    required this.deleteMeaning,
    required this.idle,
    required this.owedSince,
    required this.forgotten,
  });

  final MeaningProvider provider;

  /// Whether the owner of the scope consented to the text of now.
  final bool Function(String scope) isGranted;

  /// Whether the owner of the scope consented to any text version (it can
  /// still withdraw a consent to an older text).
  final bool Function(String scope) grantedBefore;

  /// Stores the consent of the owner of the scope.
  final Future<void> Function(String scope) grantStore;

  /// Stores the withdrawal of the owner of the scope, with the deletion
  /// marked as owed; returns the time that names this withdrawal.
  final Future<String> Function(String scope) withdrawStore;

  /// Throws the meaning part of the search index away.
  final void Function() deleteMeaning;

  /// Completes when every call to the service that was already on its way
  /// has ended, so that the deletion is asked for after them.
  final Future<void> Function() idle;

  /// Time of the withdrawal whose deletion the service still owes, for the
  /// owner of the scope; null when none.
  final String? Function(String scope) owedSince;

  /// Clears the owed mark of the withdrawal stored at that time.
  final Future<void> Function(String scope, String withdrawnAt) forgotten;

  /// The guest cannot give it: a deletion at the service needs an account.
  bool get canAsk => ScopeService.currentScope() != ScopeService.guestScope;

  bool get granted => canAsk && isGranted(ScopeService.currentScope());

  /// A consent was given, to this text or an older one: it can be withdrawn.
  bool get canWithdraw =>
      canAsk && grantedBefore(ScopeService.currentScope());

  Future<MeaningConsentOutcome> grant() async {
    final scope = ScopeService.currentScope();
    if (scope == ScopeService.guestScope) return MeaningConsentOutcome.failed;
    try {
      await grantStore(scope);
    } catch (_) {
      return MeaningConsentOutcome.failed;
    }
    return MeaningConsentOutcome.done;
  }

  Future<MeaningConsentOutcome> withdraw() async {
    final scope = ScopeService.currentScope();
    if (scope == ScopeService.guestScope) return MeaningConsentOutcome.failed;
    final String at;
    try {
      at = await withdrawStore(scope);
    } catch (_) {
      // The vectors go anyway; the consent stays as stored.
      deleteMeaning();
      return MeaningConsentOutcome.failed;
    }
    deleteMeaning();
    return await _forget(scope, at)
        ? MeaningConsentOutcome.done
        : MeaningConsentOutcome.forgetPending;
  }

  /// Asks the service again for a deletion of the signed-in account it did
  /// not confirm (the consent section calls it when it opens).
  Future<void> retryForget() async {
    final scope = ScopeService.currentScope();
    if (scope == ScopeService.guestScope) return;
    final at = owedSince(scope);
    if (at == null) return;
    await _forget(scope, at);
  }

  Future<bool> _forget(String scope, String at) async {
    try {
      // Texts already on their way reach the service before the deletion.
      await idle();
      await provider.forget(RecordErasureHook.ownerRefOfScope(scope));
    } catch (_) {
      return false;
    }
    try {
      await forgotten(scope, at);
    } catch (_) {
      // Asked again later; a second deletion does no harm.
    }
    return true;
  }
}
