// L2-085 — a learned value of a kind with a prepare step, in the app's
// order (chat hook, then the strip's add; no prepare called here): a rule
// that turns a task 'done' is read again by the task's prepare, so the item
// shows the open task it closes before anything is chosen. Invented words.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/correction_learning.dart';
import 'package:lifeos/application/story/kinds/task_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/correction_rule.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/story/confirm_strip.dart';
import 'package:lifeos/features/story/confirm_strip_hook.dart';
import 'package:lifeos/shared/widgets/correction_learning_ui.dart'
    show debugCorrectionLearningOn;
import 'package:shared_preferences/shared_preferences.dart';

import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late StoryKinds kinds;
  const a = storyBindingOwnerA;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'memory.learning': true});
    await h.setUp();
    kinds = StoryKinds.forTest([TaskKind()]);
    debugCorrectionLearningOn = true;
  });
  tearDown(() async {
    debugCorrectionLearningOn = false;
    await h.tearDown();
  });

  String owner() => ownerRefForScope(ScopeService.currentScope());

  test('a rule that makes a task done: the item shows the open task it '
      'closes', () async {
    final first = h.items(kinds, 'bugün raporu yaz', id: 'in-1').single;
    final saved = await h
        .commit(kinds)
        .choose(
          await h.commit(kinds).prepare(first, h.now),
          ownerRefNow: a,
          now: h.now,
        );
    expect(saved.note, isNot(StripNote.rejected));
    await CorrectionLearningPorts.store!.put(
      const CorrectionRule(
        id: 'r-done',
        ownerRef: a,
        kindId: 'task',
        field: 'state',
        value: 'storyTaskStateDone',
        words: {'raporu'},
        createdAt: 1,
      ),
    );
    final s = ConfirmStrip(
      commit: h.commit(kinds),
      kinds: kinds,
      clock: () => h.now,
    );
    const text = 'raporu yaz';
    await confirmStripHook(
      strip: s,
      ownerRefNow: owner,
      inputOf: (x, o) => typedStoryInput(
        x,
        o,
        appLanguage: 'tr',
        profileCurrency: 'TRY',
        now: h.now,
        inputId: 'in-2',
      ),
      clock: () => h.now,
    )(routeMessage(text, appLanguage: 'tr'), text);
    final p = s.itemsOf(a).single.proposal as TaskProposal;
    expect(p.field('state')?.value, 'storyTaskStateDone');
    expect(p.closesField?.value, isNotNull, reason: 'the task it closes');
  });
}
