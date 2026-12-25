// L2-062 — the expense kind is bound by the real start of the write gate:
// a chosen expense is one finance movement through the gate, a retry is no
// second movement, undo takes it away, another owner is refused. Invented
// values only.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/features/story/finance_expense_port.dart';

import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late StoryKinds kinds;
  const a = storyBindingOwnerA;
  const text = 'dün markette 250 dolar harcadım';

  setUp(() async {
    await h.setUp();
    kinds = StoryKinds.forTest([ExpenseKind()]);
  });
  tearDown(h.tearDown);

  Future<int> movements() async =>
      (await h.db.select(h.db.financeTransactions).get()).length;

  test('start binds the expense port; a reset clears it', () {
    expect(ExpenseMovementPorts.current, isA<FinanceExpensePort>());
    WriteGateRuntime.resetForTest();
    expect(ExpenseMovementPorts.current, isNull);
  });

  test(
    'create writes one movement, a retry no second, undo removes it',
    () async {
      final item = h.items(kinds, text, profileCurrency: 'USD').single;
      final c = h.commit(kinds);
      final saved = await c.choose(item, ownerRefNow: a, now: h.now);
      expect(saved.state, StripItemState.saved, reason: '${saved.note}');
      expect(await movements(), 1);
      final port = ExpenseMovementPorts.current!;
      expect(await port.spend(a, '2026-12-23', TotalPeriod.day), {
        'USD': 25000,
      });

      final again = await c.choose(item, ownerRefNow: a, now: h.now);
      expect(again.note, StripNote.duplicate);
      expect(await movements(), 1);
      expect(await h.db.select(h.db.writeJournals).get(), hasLength(1));

      await c.undo(saved, ownerRefNow: a);
      expect(
        (await h.db.select(h.db.financeTransactions).get()).where(
          (t) => t.deletedAt == null,
        ),
        isEmpty,
      );
      expect(await port.spend(a, '2026-12-23', TotalPeriod.day), {});
    },
  );

  test('another owner than the signed-in one is refused', () async {
    final item = h.items(kinds, text, profileCurrency: 'USD').single;
    final r = await h
        .commit(kinds)
        .choose(item, ownerRefNow: 'acct:user-b', now: h.now);
    expect(r.state, isNot(StripItemState.saved));
    expect(await movements(), 0);
  });
}
