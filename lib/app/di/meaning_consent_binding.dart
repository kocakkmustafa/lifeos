/// L2-190 — gives and withdraws the meaning consent; a withdrawal throws the
/// meaning part of the app's search index away and asks the service to
/// forget the account. Null while no service is bound (switch off).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/meaning_remote_binding.dart';
import 'package:lifeos/app/di/search_index_provider.dart';
import 'package:lifeos/core/search/meaning/meaning_consent_control.dart';
import 'package:lifeos/core/search/meaning/meaning_provider.dart';
import 'package:lifeos/data/search/meaning_forget_debts.dart';
import 'package:lifeos/data/search/meaning_phone_mark.dart';

final meaningConsentControlProvider = Provider<MeaningConsentControl?>((ref) {
  final provider = ref.watch(meaningProviderProvider);
  if (provider == null) return null;
  final consent = ref.watch(meaningConsentStoreProvider);
  return MeaningConsentControl(
    provider: provider,
    isGranted: (scope) => consent.granted(scope: scope),
    grantedBefore: (scope) => consent.grantedAnyVersion(scope: scope),
    grantStore: (scope) => consent.grant(scope: scope),
    withdrawStore: (scope) => consent.withdraw(scope: scope),
    deleteMeaning: () => ref.read(searchIndexProvider).deleteMeaning(),
    idle: () async {
      final embedder = ref.read(remoteMeaningEmbedderProvider);
      if (embedder is RemoteMeaningEmbedder) await embedder.idle();
    },
    owedSince: (scope) => consent.owedSince(scope: scope),
    forgotten: (scope, at) => consent.forgotten(scope: scope, withdrawnAt: at),
    owners: MeaningForgetDebts.ownersWithRecord,
    erasedOwed: MeaningForgetDebts.read,
    erasedPaid: MeaningForgetDebts.paid,
    changes: MeaningPhoneMark.changes,
  );
});
