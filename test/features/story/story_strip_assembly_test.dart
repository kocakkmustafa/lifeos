// L2-151 — the strip of a surface is assembled with the real journal reader
// and the stored confirm switch, bound by the real write gate start.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/data/story/story_confirm_switch_store.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/features/story/story_strip_assembly.dart';

import '../../app/di/story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  const a = storyBindingOwnerA;
  late StoryKinds kinds;

  setUp(() async {
    await h.setUp();
    kinds = StoryKinds.forTest([MeasureKind()]);
  });
  tearDown(h.tearDown);

  test('after a real gate undo the same key is answered undone, not saved',
      () async {
    final strip = buildStoryStrip(activeOwner: () => a, kinds: kinds);
    final item = h.items(kinds, 'dün 2 litre su içtim').single;
    final saved = await strip.commit.choose(item, ownerRefNow: a, now: h.now);
    expect(saved.state, StripItemState.saved, reason: '${saved.note}');
    await strip.commit.undo(saved, ownerRefNow: a);
    final again = await strip.commit.choose(item, ownerRefNow: a, now: h.now);
    expect(again.state, StripItemState.undone, reason: '${again.note}');
  });

  test('askFirst follows the stored switch of the owner', () async {
    final strip = buildStoryStrip(activeOwner: () => a, kinds: kinds);
    expect(await strip.askFirst!(a), isTrue);
    await const StoryConfirmSwitchStore().setAskFirst(a, false);
    expect(await strip.askFirst!(a), isFalse);
    expect(await strip.askFirst!('guest'), isTrue);
  });

  test('start binds the sources; a reset unbinds, then no reader answers',
      () async {
    expect(StoryStripSources.isUndone, isNotNull);
    expect(StoryStripSources.askFirst, isNotNull);
    WriteGateRuntime.resetForTest();
    expect(StoryStripSources.isUndone, isNull);
    final strip = buildStoryStrip(activeOwner: () => a, kinds: kinds);
    // No reader: the repeated-key path never answers saved; ask by default.
    expect(await strip.askFirst!(a), isTrue);
  });
}
