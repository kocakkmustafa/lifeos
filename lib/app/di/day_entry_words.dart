/// L2-214 — the way from a day entry (water, sleep) back to the sentence it
/// was made from. The sentence is already kept on the device with the
/// confirmed capture; nothing is stored here.
library;

import 'dart:async';

import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/features/finance/domain/providers/finance_owner_providers.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/capture_commit_service.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';

/// Entry id to the person's own words, for the current owner. An entry made
/// another way (by hand, from a device) is not in it. Empty when the words
/// cannot be read: the list of entries never waits for them.
final dayEntryWordsProvider = FutureProvider.autoDispose<Map<String, String>>((
  ref,
) async {
  ref.watch(financeOwnerEpochProvider);
  final owner = currentCaptureOwnerRef();
  try {
    final db = ref.watch(appDatabaseProvider);
    // The words are written right after the entry.
    final told = db
        .tableUpdates(TableUpdateQuery.onTable(db.captureCandidates))
        .listen((_) => ref.invalidateSelf());
    ref.onDispose(() => unawaited(told.cancel()));
    final captures = await ref
        .watch(captureCandidateStoreProvider)
        .confirmedFor(owner);
    return dayEntryWords(captures, owner);
  } on Object {
    return const {};
  }
});

/// The id of an entry is made of the key of its capture
/// (`captureHealthEntryOnce`).
Map<String, String> dayEntryWords(
  Iterable<CaptureCandidate> captures,
  String owner,
) => {
  for (final c in captures)
    if ((c.kind, c.provenance.effectiveRef) case (final kind, final ref?))
      if (switch (kind) {
            CandidateKind.water => TrackerTypes.hydrationMl,
            CandidateKind.sleep => TrackerTypes.sleepTstMin,
            _ => null,
          }
          case final type?)
        if (c.raw.trim().isNotEmpty)
          '${surfaceKey(owner, ref)}-$type': c.raw.trim(),
};
