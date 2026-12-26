// L2-080 — no kind is forgotten: every kind of the live list gets a history
// reader from the real start, and each reader offers both a correction and a
// deletion. A new kind without them fails here by itself.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/application/story/kinds/body_kind.dart';
import 'package:lifeos/application/story/kinds/category_kind.dart';
import 'package:lifeos/application/story/kinds/health_story_port.dart';
import 'package:lifeos/application/story/kinds/plan_kind.dart';
import 'package:lifeos/application/story/kinds/tracker_kind.dart';
import 'package:lifeos/application/story/kinds/vitals_kind.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  setUp(h.setUp);
  tearDown(h.tearDown);

  test('every listed kind can be read, corrected and deleted', () {
    final kinds = {for (final k in allListedKinds()) k.id};
    expect(kinds, isNotEmpty);
    final readers = StoryRecordReaders.current;
    expect(kinds.difference(readers.keys.toSet()), isEmpty);
    expect({
      for (final id in kinds)
        if (!readers[id]!.ops.containsAll({WriteOp.update, WriteOp.delete})) id,
    }, isEmpty);
    // A reader under an id no kind has would never be asked.
    expect(readers.keys.toSet().difference(kinds), isEmpty);
  });

  // A kind whose store is bound with its own release step saves nothing yet,
  // so it has nothing in the history. Bound, it leaves this list.
  test('the kinds that wait for their store are exactly these', () {
    expect(
      {
        if (TrackerStoryPorts.current == null) 'tracker',
        if (CategoryStoryPorts.current == null) 'category',
        if (PlanStoryPorts.current == null) 'tracker_plan',
        if (HealthStoryPorts.current == null) ...['workout', 'meal'],
        if (BodyStoryPorts.current == null) 'body',
        if (VitalsStoryPorts.current == null) 'vitals',
      },
      {
        'tracker',
        'category',
        'tracker_plan',
        'workout',
        'meal',
        'body',
        'vitals',
      },
    );
  });

  test('a reader of a missing record answers null, for every kind', () async {
    for (final e in StoryRecordReaders.current.entries) {
      for (final owner in const [storyBindingOwnerA, 'acct:user-b', 'guest']) {
        expect(
          await e.value.current(owner, '${e.key}:story:none'),
          isNull,
          reason: '${e.key} $owner',
        );
      }
    }
  });

  test('a reset of the start takes the readers away', () {
    WriteGateRuntime.resetForTest();
    expect(StoryRecordReaders.current, isEmpty);
  });
}
