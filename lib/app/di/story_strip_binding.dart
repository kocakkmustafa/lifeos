/// L2-151 — gives the confirm strip its real sources at the write gate start:
/// the journal's undo rows and the stored confirm switch. Bound whatever the
/// release switch says.
library;

import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/data/story/story_confirm_switch_store.dart';
import 'package:lifeos/features/story/story_strip_assembly.dart';

void bindStoryStrip() {
  StoryStripSources.isUndone = (journalId) async {
    final rt = WriteGateRuntime.current;
    if (rt == null) throw StateError('write gate not started');
    return rt.journal.hasUndoOf(journalId);
  };
  const store = StoryConfirmSwitchStore();
  StoryStripSources.askFirst = store.askFirst;
}
