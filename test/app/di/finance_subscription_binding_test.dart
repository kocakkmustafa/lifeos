// L2-073 — the subscription kind is bound by the real start of the write
// gate: a subscription told in chat is one row of the subscriptions table
// (the subscriptions screen lists it) and never a money movement; a retry no
// second, undo takes it away, another owner is refused; a change touches
// only the owner's row in its own currency. Invented values only.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/application/story/kinds/subscription_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/story/finance_story_rows.dart';
import 'package:lifeos/data/story/finance_subscription_store.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';

import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late StoryKinds kinds;
  const a = storyBindingOwnerA;
  const text = r'my Spotify subscription is $10.99 a month';

  setUp(() async {
    await h.setUp();
    kinds = StoryKinds.forTest([SubscriptionKind()]);
  });
  tearDown(h.tearDown);

  Future<StripItem> told() => h
      .commit(kinds)
      .prepare(h.items(kinds, text, profileCurrency: 'USD').single, h.now);

  test('start binds the subscription port; a reset clears it', () {
    expect(
      FinanceSubscriptionPorts.current,
      isA<DriftFinanceSubscriptionPort>(),
    );
    WriteGateRuntime.resetForTest();
    expect(FinanceSubscriptionPorts.current, isNull);
  });

  test('create writes one subscription the screen lists and no movement, a '
      'retry no second, undo removes it', () async {
    final c = h.commit(kinds);
    final saved = await c.choose(await told(), ownerRefNow: a, now: h.now);
    expect(saved.state, StripItemState.saved, reason: '${saved.note}');
    final s = (await FinancePlanningRepository(h.db).getSubscriptions()).single;
    expect(s.title, 'Spotify');
    expect(s.amount, 10.99);
    expect(s.currency, 'USD');
    expect(s.period, 'monthly');
    expect(s.kind, 'subscription');
    expect(s.txType, 'expense');
    // An expected renewal is not a payment.
    expect(await h.db.select(h.db.financeTransactions).get(), isEmpty);

    final again = await c.choose(saved, ownerRefNow: a, now: h.now);
    expect(again.note, StripNote.duplicate);
    expect(await h.db.select(h.db.subscriptions).get(), hasLength(1));

    await c.undo(saved, ownerRefNow: a);
    expect(await FinancePlanningRepository(h.db).getSubscriptions(), isEmpty);
  });

  test('another owner than the signed-in one is refused', () async {
    final r = await h
        .commit(kinds)
        .choose(await told(), ownerRefNow: 'acct:user-b', now: h.now);
    expect(r.note, StripNote.foreignOwner);
    expect(await h.db.select(h.db.subscriptions).get(), isEmpty);
    expect(
      () => FinanceSubscriptionPorts.current!.subscriptions('acct:user-b'),
      throwsA(isA<FinanceStoryForeignOwner>()),
    );
  });

  test("a change touches only the owner's row, in its own currency, and "
      'keeps a saved next day when none is told', () async {
    final saved = await h
        .commit(kinds)
        .choose(await told(), ownerRefNow: a, now: h.now);
    expect(saved.state, StripItemState.saved, reason: '${saved.note}');
    final port = FinanceSubscriptionPorts.current!;
    final s = (await port.subscriptions(a)).single;
    SubscriptionRecord row(Money m, {String? next}) => SubscriptionRecord(
      id: s.id,
      name: s.name,
      amount: m,
      period: 'monthly',
      nextDate: next,
    );
    await port.put(
      a,
      s.id,
      row(const Money(1299, 'USD'), next: '2027-01-05'),
      create: false,
    );
    await port.put(a, s.id, row(const Money(1399, 'USD')), create: false);
    final now = (await port.subscriptions(a)).single;
    expect(now.amount, const Money(1399, 'USD'));
    expect(now.nextDate, '2027-01-05');
    expect(
      () => port.put(a, s.id, row(const Money(900, 'EUR')), create: false),
      throwsA(isA<FinanceStoryRowGone>()),
    );
    ScopeService.setCurrentUserId('user-b');
    expect(
      () => DriftFinanceSubscriptionPort(
        h.db,
      ).put('acct:user-b', s.id, row(const Money(1, 'USD')), create: false),
      throwsA(isA<FinanceStoryRowGone>()),
    );
    ScopeService.setCurrentUserId('user-a');
    expect(
      (await port.subscriptions(a)).single.amount,
      const Money(1399, 'USD'),
    );
  });
}
