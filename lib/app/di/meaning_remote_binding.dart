/// L2-190 — the outside meaning service of the record search, bound only
/// while [kMeaningSearch] and [kMeaningRemote] are on. Until the real
/// service exists (contract, cost, call) the stand-in on the phone is bound;
/// nothing is sent. Every call checks the signed-in account's own consent.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/search/meaning/fake_meaning_provider.dart';
import 'package:lifeos/core/search/meaning/meaning_provider.dart';
import 'package:lifeos/core/search/meaning/meaning_switch.dart';
import 'package:lifeos/core/search/meaning/meaning_vectors.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/search/meaning_consent_store.dart';
import 'package:lifeos/data/search/meaning_phone_mark.dart';

/// The service; null while either switch is off.
final meaningProviderProvider = Provider<MeaningProvider?>(
  (ref) => kMeaningSearch && kMeaningRemote ? FakeMeaningProvider() : null,
);

final meaningConsentStoreProvider = Provider<MeaningConsentStore>(
  (ref) => const MeaningConsentStore(),
);

/// The search index's vectors from the service, behind the consent; null
/// while no service is bound.
final remoteMeaningEmbedderProvider = Provider<MeaningEmbedder?>((ref) {
  final provider = ref.watch(meaningProviderProvider);
  if (provider == null) return null;
  final consent = ref.watch(meaningConsentStoreProvider);
  return RemoteMeaningEmbedder(
    provider,
    activeAccount: () {
      final scope = ScopeService.currentScope();
      return scope == ScopeService.guestScope
          ? null
          : RecordErasureHook.ownerRefOfScope(scope);
    },
    generation: () => ScopeService.generation,
    // The embedder asks only for the account signed in now (it compares
    // before and after the call), so the consent read is that owner's.
    allowed: (_) => consent.granted(scope: ScopeService.currentScope()),
    // The first search after a start: the mark of this phone is not read yet.
    ready: MeaningPhoneMark.load,
  );
});
