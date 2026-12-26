// L2-085 — a learned value of a kind with a prepare step, in the app's
// order (chat hook, then the strip's add; no prepare called here): a rule
// is applied before the strip merges and prepares, so the card shows what
// a choose would write. A task closes an open one only by a
// completion word of the sentence, so a rule alone closes nothing. Invented
// words.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/correction_learning.dart';
import 'package:lifeos/application/story/kinds/task_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/sources/source_duplicates.dart';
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

  /// Sends [text] the way the chat does.
  Future<void> send(ConfirmStrip s, String text, {String id = 'in-2'}) =>
      confirmStripHook(
        strip: s,
        ownerRefNow: owner,
        inputOf: (x, o) => typedStoryInput(
          x,
          o,
          appLanguage: 'tr',
          profileCurrency: 'TRY',
          now: h.now,
          inputId: id,
        ),
        clock: () => h.now,
      )(routeMessage(text, appLanguage: 'tr'), text);

  /// Saves the open task, keeps the rule raporu -> [state], then sends
  /// [text].
  Future<ConfirmStrip> sendWithRule(String state, String text) async {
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
      CorrectionRule(
        id: 'r-state',
        ownerRef: a,
        kindId: 'task',
        field: 'state',
        value: state,
        words: const {'raporu'},
        createdAt: 1,
      ),
    );
    final s = ConfirmStrip(
      commit: h.commit(kinds),
      kinds: kinds,
      clock: () => h.now,
    );
    await send(s, text);
    return s;
  }

  test('a rule that keeps a done task open: the item no longer shows the '
      'task it would have closed', () async {
    final s = await sendWithRule('storyTaskStateOpen', 'bugün raporu yazdım');
    final it = s.itemsOf(a).single;
    final p = it.proposal as TaskProposal;
    expect(p.field('state')?.value, 'storyTaskStateOpen');
    expect(p.closesField, isNull, reason: 'an open task closes nothing');
  });

  test('a rule that makes a task done without a completion word closes '
      'nothing, on the card and at the choose, and is not taken for the '
      'saved open task', () async {
    final s = await sendWithRule('storyTaskStateDone', 'bugün raporu yaz');
    final it = s.itemsOf(a).single;
    final p = it.proposal as TaskProposal;
    expect(p.field('state')?.value, 'storyTaskStateDone');
    expect(p.closesField, isNull);
    expect(it.duplicate, DuplicateVerdict.none);
    expect(it.existing, isNull, reason: 'the saved one is open');
    final again = await h.commit(kinds).prepare(it, h.now);
    expect(
      (again.proposal as TaskProposal).closesField,
      isNull,
      reason: 'the choose reads the same: the card promised nothing else',
    );
  });

  test('the same sentence twice with a rule stays one item', () async {
    final s = await sendWithRule('storyTaskStateDone', 'bugün raporu yaz');
    await send(s, 'bugün raporu yaz', id: 'in-3');
    expect(s.itemsOf(a), hasLength(1));
  });

  test('a rule that says what the sentence says keeps the close', () async {
    final s = await sendWithRule('storyTaskStateDone', 'bugün raporu yazdım');
    final p = s.itemsOf(a).single.proposal as TaskProposal;
    expect(p.field('state')?.value, 'storyTaskStateDone');
    expect(p.closesField?.value, isNotNull);
  });
}
