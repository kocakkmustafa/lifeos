/// L2-151 — gives the confirm strip its real sources at the write gate start:
/// the journal's undo rows and the stored confirm switch. Bound whatever the
/// release switch says.
library;

import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/data/story/story_confirm_switch_store.dart';
import 'package:lifeos/features/story/confirm_switch.dart';
import 'package:lifeos/features/story/story_strip_assembly.dart';
import 'package:lifeos/features/story/story_surface.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart'
    show currentCaptureOwnerRef;

void bindStoryStrip() {
  StoryStripSources.isUndone = (journalId) async {
    final rt = WriteGateRuntime.current;
    if (rt == null) throw StateError('write gate not started');
    return rt.journal.hasUndoOf(journalId);
  };
  const store = StoryConfirmSwitchStore();
  StoryStripSources.askFirst = store.askFirst;
  StoryStripSources.setAskFirst = (ownerRef, askFirst) =>
      AccountSwitchBarrier.hold(() async {
        // A switch or an erase applied while the barrier was closed is seen
        // here: nothing is kept for an owner who is gone.
        if (BackupLifecycle.isWiping || currentCaptureOwnerRef() != ownerRef) {
          throw StateError('Another owner is active.');
        }
        await store.setAskFirst(ownerRef, askFirst);
      });
  StorySurface.onSwitchCommand = const ConfirmSwitchTurn(
    ownerRefNow: currentCaptureOwnerRef,
  ).hook;
}
