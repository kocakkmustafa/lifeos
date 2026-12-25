/// L2-190 — gives and withdraws the meaning consent; a withdrawal throws the
/// meaning part of the app's search index away and asks the service to
/// forget the account. Null while no service is bound (switch off).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/meaning_remote_binding.dart';
import 'package:lifeos/app/di/search_index_provider.dart';
import 'package:lifeos/core/search/meaning/meaning_consent_control.dart';

final meaningConsentControlProvider = Provider<MeaningConsentControl?>((ref) {
  final provider = ref.watch(meaningProviderProvider);
  if (provider == null) return null;
  final consent = ref.watch(meaningConsentStoreProvider);
  return MeaningConsentControl(
    provider: provider,
    isGranted: (scope) => consent.granted(scope: scope),
    store: (scope, granted) => granted
        ? consent.grant(scope: scope)
        : consent.withdraw(scope: scope),
    deleteMeaning: () => ref.read(searchIndexProvider).deleteMeaning(),
    forgetPending: (scope) => consent.forgetPending(scope: scope),
    forgotten: (scope) => consent.forgotten(scope: scope),
  );
});
