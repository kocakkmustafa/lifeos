// L2-072 — the finance goal kind is bound by the real start of the write
// gate: a goal told in chat is one row of the finance goals table (the goals
// screen lists it, nothing saved yet), never a life goal; a retry no second,
// undo takes it away, another owner is refused; a change of the target
// touches only the owner's row in its own currency. Invented values only.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/application/story/kinds/finance_goal_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/story/finance_goal_store.dart';
import 'package:lifeos/data/story/finance_story_rows.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';

import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late StoryKinds kinds;
  const a = storyBindingOwnerA;
  const text = r'save up $2000 for a vacation';

  setUp(() async {
    await h.setUp();
    kinds = StoryKinds.forTest([FinanceGoalKind()]);
  });
  tearDown(h.tearDown);

  Future<StripItem> told() => h
      .commit(kinds)
      .prepare(h.items(kinds, text, profileCurrency: 'USD').single, h.now);

  test('start binds the goal port; a reset clears it', () {
    expect(FinanceGoalPorts.current, isA<DriftFinanceGoalPort>());
    WriteGateRuntime.resetForTest();
    expect(FinanceGoalPorts.current, isNull);
  });

  test('create writes one goal the screen lists, a retry no second, undo '
      'removes it', () async {
    final c = h.commit(kinds);
    final saved = await c.choose(await told(), ownerRefNow: a, now: h.now);
    expect(saved.state, StripItemState.saved, reason: '${saved.note}');
    final g = (await FinancePlanningRepository(h.db).getGoals()).single;
    expect(g.name, 'vacation');
    expect(g.targetAmount, 2000);
    expect(g.currency, 'USD');
    // Nothing saved yet, nothing guessed.
    expect(g.currentAmount, 0);
    expect(g.monthlyContribution, 0);
    expect(g.targetDate, isNull);
    // Never a life goal.
    expect(await h.db.select(h.db.longTermGoals).get(), isEmpty);

    final again = await c.choose(saved, ownerRefNow: a, now: h.now);
    expect(again.note, StripNote.duplicate);
    expect(await h.db.select(h.db.financeGoals).get(), hasLength(1));

    await c.undo(saved, ownerRefNow: a);
    expect(await FinancePlanningRepository(h.db).getGoals(), isEmpty);
  });

  test('another owner than the signed-in one is refused', () async {
    final r = await h
        .commit(kinds)
        .choose(await told(), ownerRefNow: 'acct:user-b', now: h.now);
    expect(r.note, StripNote.foreignOwner);
    expect(await h.db.select(h.db.financeGoals).get(), isEmpty);
    expect(
      () => FinanceGoalPorts.current!.goals('acct:user-b'),
      throwsA(isA<FinanceStoryForeignOwner>()),
    );
  });

  test("a change of the target touches only the owner's row, in its own "
      'currency', () async {
    final saved = await h
        .commit(kinds)
        .choose(await told(), ownerRefNow: a, now: h.now);
    expect(saved.state, StripItemState.saved, reason: '${saved.note}');
    final port = FinanceGoalPorts.current!;
    final g = (await port.goals(a)).single;
    FinanceGoalRecord row(Money m) =>
        FinanceGoalRecord(id: g.id, name: g.name, target: m);
    await port.put(a, g.id, row(const Money(250000, 'USD')), create: false);
    expect((await port.goals(a)).single.target, const Money(250000, 'USD'));
    // Another currency would put the saved amount under it: refused.
    expect(
      () => port.put(a, g.id, row(const Money(9000, 'EUR')), create: false),
      throwsA(isA<FinanceStoryRowGone>()),
    );
    ScopeService.setCurrentUserId('user-b');
    expect(
      () => DriftFinanceGoalPort(
        h.db,
      ).put('acct:user-b', g.id, row(const Money(1, 'USD')), create: false),
      throwsA(isA<FinanceStoryRowGone>()),
    );
    ScopeService.setCurrentUserId('user-a');
    expect((await port.goals(a)).single.target, const Money(250000, 'USD'));
  });
}
