// L2-079 — the portfolio kind is bound by the real start of the write gate:
// a holding told in chat is one row of the assets table (the portfolio
// screen lists it) with the person's own numbers in the profile currency; a
// retry no second, undo takes it away, another owner is refused; without a
// profile currency nothing is written. Invented values only.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/application/story/kinds/portfolio_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/story/finance_portfolio_store.dart';
import 'package:lifeos/data/story/finance_story_rows.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';

import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late StoryKinds kinds;
  const a = storyBindingOwnerA;
  const text = r'I bought 0.5 BTC for $20,000';

  setUp(() async {
    await h.setUp();
    kinds = StoryKinds.forTest([PortfolioKind()]);
  });
  tearDown(h.tearDown);

  Future<void> profile(String owner, String currency) async {
    await h.db.customStatement(
      'INSERT OR IGNORE INTO user_profiles (id, created_at, updated_at, name, '
      "age, gender, height_cm, weight_kg) VALUES ('u', 0, 0, 'n', 30, 'x', "
      '1.0, 1.0)',
    );
    await h.db.customStatement(
      'INSERT INTO finance_profiles (owner_ref, user_id, monthly_income, '
      'monthly_fixed_expense, risk_profile, currency, created_at, updated_at) '
      "VALUES (?, 'u', 1.0, 1.0, 'balanced', ?, 0, 0)",
      [owner, currency],
    );
  }

  Future<StripItem> told() => h
      .commit(kinds)
      .prepare(h.items(kinds, text, profileCurrency: 'USD').single, h.now);

  test('start binds the portfolio port; a reset clears it', () {
    expect(FinancePortfolioPorts.current, isA<DriftFinancePortfolioPort>());
    WriteGateRuntime.resetForTest();
    expect(FinancePortfolioPorts.current, isNull);
  });

  test('create writes one holding the screen lists, a retry no second, undo '
      'removes it', () async {
    await profile(a, 'USD');
    expect(await FinancePortfolioPorts.current!.currency(a), 'USD');
    final c = h.commit(kinds);
    final saved = await c.choose(await told(), ownerRefNow: a, now: h.now);
    expect(saved.state, StripItemState.saved, reason: '${saved.note}');
    final r = (await FinancePlanningRepository(h.db).getAssets()).single;
    expect(r.assetName, 'BTC');
    expect(r.quantity, 0.5);
    // The person's own numbers: 20,000 in all, no price looked up.
    expect(r.currentValueOverride ?? r.quantity * r.avgPrice, 20000);

    final again = await c.choose(saved, ownerRefNow: a, now: h.now);
    expect(again.note, StripNote.duplicate);
    expect(await h.db.select(h.db.assets).get(), hasLength(1));

    await c.undo(saved, ownerRefNow: a);
    expect(await FinancePlanningRepository(h.db).getAssets(), isEmpty);
  });

  test(
    'without a profile currency, or in another one, nothing is written',
    () async {
      final none = await h
          .commit(kinds)
          .choose(await told(), ownerRefNow: a, now: h.now);
      expect(none.state, isNot(StripItemState.saved));
      await profile(a, 'EUR');
      final other = await h
          .commit(kinds)
          .choose(await told(), ownerRefNow: a, now: h.now);
      expect(other.state, isNot(StripItemState.saved));
      expect(await h.db.select(h.db.assets).get(), isEmpty);
    },
  );

  test('another owner than the signed-in one is refused', () async {
    await profile(a, 'USD');
    final r = await h
        .commit(kinds)
        .choose(await told(), ownerRefNow: 'acct:user-b', now: h.now);
    expect(r.note, StripNote.foreignOwner);
    expect(await h.db.select(h.db.assets).get(), isEmpty);
    expect(
      () => FinancePortfolioPorts.current!.holdings('acct:user-b'),
      throwsA(isA<FinanceStoryForeignOwner>()),
    );
    // Signed in as B: A's profile currency is not B's.
    ScopeService.setCurrentUserId('user-b');
    expect(
      await DriftFinancePortfolioPort(h.db).currency('acct:user-b'),
      isNull,
    );
  });
}
