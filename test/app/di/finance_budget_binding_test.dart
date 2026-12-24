// L2-071 — the budget kind is bound by the real start of the write gate: a
// budget told in chat is one row of the budgets table (the budget screen
// lists it), a retry no second, undo takes it away, another owner is
// refused; a change of the limit touches only the owner's active row.
// Invented values only.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/application/story/kinds/budget_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/story/finance_budget_store.dart';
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
  const text = r'set a monthly grocery budget of $400';

  setUp(() async {
    await h.setUp();
    kinds = StoryKinds.forTest([BudgetKind()]);
  });
  tearDown(h.tearDown);

  Future<StripItem> told() => h
      .commit(kinds)
      .prepare(h.items(kinds, text, profileCurrency: 'USD').single, h.now);

  test('start binds the budget port; a reset clears it', () {
    expect(FinanceBudgetPorts.current, isA<DriftFinanceBudgetPort>());
    WriteGateRuntime.resetForTest();
    expect(FinanceBudgetPorts.current, isNull);
  });

  test('create writes one budget the screen lists, a retry no second, undo '
      'removes it', () async {
    final c = h.commit(kinds);
    final saved = await c.choose(await told(), ownerRefNow: a, now: h.now);
    expect(saved.state, StripItemState.saved, reason: '${saved.note}');
    final listed = await FinancePlanningRepository(h.db).getBudgets();
    expect(listed.single.category, 'grocery');
    expect(listed.single.monthlyLimit, 400);
    expect(listed.single.currency, 'USD');
    expect(
      (await FinanceBudgetPorts.current!.budgets(a)).single.limit,
      const Money(40000, 'USD'),
    );

    final again = await c.choose(saved, ownerRefNow: a, now: h.now);
    expect(again.note, StripNote.duplicate);
    expect(await h.db.select(h.db.financeBudgets).get(), hasLength(1));

    await c.undo(saved, ownerRefNow: a);
    expect(await FinancePlanningRepository(h.db).getBudgets(), isEmpty);
  });

  test('another owner than the signed-in one is refused', () async {
    final r = await h
        .commit(kinds)
        .choose(await told(), ownerRefNow: 'acct:user-b', now: h.now);
    expect(r.note, StripNote.foreignOwner);
    expect(await h.db.select(h.db.financeBudgets).get(), isEmpty);
    expect(
      () => FinanceBudgetPorts.current!.budgets('acct:user-b'),
      throwsA(isA<FinanceStoryForeignOwner>()),
    );
  });

  test("a change of the limit touches only the owner's active row", () async {
    final saved = await h
        .commit(kinds)
        .choose(await told(), ownerRefNow: a, now: h.now);
    expect(saved.state, StripItemState.saved, reason: '${saved.note}');
    final port = FinanceBudgetPorts.current!;
    final b = (await port.budgets(a)).single;
    await port.put(
      a,
      b.id,
      BudgetRecord(
        id: b.id,
        category: b.category,
        limit: const Money(50000, 'USD'),
      ),
      create: false,
    );
    expect((await port.budgets(a)).single.limit, const Money(50000, 'USD'));
    // Another currency is never put under the saved limit.
    expect(
      () => port.put(
        a,
        b.id,
        BudgetRecord(
          id: b.id,
          category: b.category,
          limit: const Money(9, 'EUR'),
        ),
        create: false,
      ),
      throwsA(isA<FinanceStoryRowGone>()),
    );
    // Signed in as B: A's row is not B's to change.
    ScopeService.setCurrentUserId('user-b');
    final portB = DriftFinanceBudgetPort(h.db);
    expect(
      () => portB.put(
        'acct:user-b',
        b.id,
        BudgetRecord(id: b.id, category: 'x', limit: const Money(1, 'USD')),
        create: false,
      ),
      throwsA(isA<FinanceStoryRowGone>()),
    );
    ScopeService.setCurrentUserId('user-a');
    expect((await port.budgets(a)).single.limit, const Money(50000, 'USD'));
  });
}
