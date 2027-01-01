/// L2-156 — the brain's store is open before the write gate starts.
///
/// Its provider is lazy: the first screen that shows the memory opened it. A
/// new person who imports a file first had no open store, so every mood of
/// the file was refused, and the gate's recovery met no brain rows. The same
/// opener is asked again after an erasure or a repeated start.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/legacy_hold_erasure_binding.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';

/// Call it once the brain's database is open (after the transfer gate, which
/// may close and reopen it).
void bindBrainStoreOpening(ProviderContainer container) {
  BrainStore.opener = () {
    if (BackupLifecycle.isWiping) return;
    try {
      container.read(brainStoreProvider);
    } catch (e) {
      // Closed for an erasure: whoever asked meets no store, as before.
      debugPrint('brain_store_opening: ${e.runtimeType}');
    }
  };
  BrainStore.current;
  // L2-045: an erasure asks the open brain what still stands there.
  LegacyLiveValues.brain = () => container.read(brainPersistenceOwnerProvider);
}
