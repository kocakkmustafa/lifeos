import 'package:lifeos/core/search/meaning/meaning_provider.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';

/// What a consent change came to.
enum MeaningConsentOutcome {
  /// Stored as asked.
  done,

  /// Withdrawn on the phone; the service has not confirmed the deletion
  /// yet, it is asked again at the next [MeaningConsentControl.retryForget].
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
    required this.store,
    required this.deleteMeaning,
  });

  final MeaningProvider provider;

  /// Whether the owner of the scope consented to the text of now.
  final bool Function(String scope) isGranted;

  /// Stores the consent of the owner of the scope.
  final Future<void> Function(String scope, bool granted) store;

  /// Throws the meaning part of the search index away.
  final void Function() deleteMeaning;

  final Set<String> _forgetPending = {};

  /// The guest cannot give it: a deletion at the service needs an account.
  bool get canAsk => ScopeService.currentScope() != ScopeService.guestScope;

  bool get granted => canAsk && isGranted(ScopeService.currentScope());

  Future<MeaningConsentOutcome> grant() async {
    final scope = ScopeService.currentScope();
    if (scope == ScopeService.guestScope) return MeaningConsentOutcome.failed;
    try {
      await store(scope, true);
    } catch (_) {
      return MeaningConsentOutcome.failed;
    }
    return MeaningConsentOutcome.done;
  }

  Future<MeaningConsentOutcome> withdraw() async {
    final scope = ScopeService.currentScope();
    if (scope == ScopeService.guestScope) return MeaningConsentOutcome.failed;
    final account = RecordErasureHook.ownerRefOfScope(scope);
    try {
      await store(scope, false);
    } catch (_) {
      // The vectors go anyway; the consent stays as stored.
      deleteMeaning();
      return MeaningConsentOutcome.failed;
    }
    deleteMeaning();
    return await _forget(account)
        ? MeaningConsentOutcome.done
        : MeaningConsentOutcome.forgetPending;
  }

  /// Asks the service again for the deletions it did not confirm.
  Future<void> retryForget() async {
    for (final account in _forgetPending.toList()) {
      await _forget(account);
    }
  }

  Future<bool> _forget(String account) async {
    try {
      await provider.forget(account);
      _forgetPending.remove(account);
      return true;
    } catch (_) {
      _forgetPending.add(account);
      return false;
    }
  }
}
