// Package 8, follow-up G4 of L2-072: the undo of a change made from chat
// never takes back a value saved by hand after it. One case per kind of the
// package that updates a saved record (budget, rule, goal, subscription):
// create from chat, change from chat, a later save by hand, undo of the
// chat change = refused (`interfered`), the later value stays. In-memory
// SQLite; synthetic values only.
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/budget_kind.dart';
import 'package:lifeos/application/story/kinds/finance_goal_kind.dart';
import 'package:lifeos/application/story/kinds/finance_rule_kind.dart';
import 'package:lifeos/application/story/kinds/finance_story_words.dart';
import 'package:lifeos/application/story/kinds/subscription_kind.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import 'finance_story_support.dart';

int _scale(String currency) {
  var s = 1;
  for (var i = 0; i < minorDigitsOf(currency); i++) {
    s *= 10;
  }
  return s;
}

final _at = DateTime.utc(2026, 12, 23);

class _Budgets implements FinanceBudgetPort {
  _Budgets(this.db);
  final AppDatabase db;

  @override
  Future<List<BudgetRecord>> budgets(String ownerRef) async => [
    for (final r
        in await (db.select(db.financeBudgets)
              ..where((t) => t.ownerRef.equals(ownerRef))
              ..where((t) => t.deletedAt.isNull()))
            .get())
      BudgetRecord(
        id: r.id,
        category: r.category,
        limit: Money((r.monthlyLimit * _scale(r.currency)).round(), r.currency),
      ),
  ];

  @override
  Future<void> put(
    String ownerRef,
    String recordId,
    BudgetRecord row, {
    required bool create,
  }) async {
    final s = _scale(row.limit.currency);
    if (create) {
      await db
          .into(db.financeBudgets)
          .insert(
            FinanceBudgetsCompanion.insert(
              id: recordId,
              ownerRef: Value(ownerRef),
              category: row.category,
              monthlyLimit: row.limit.minor / s,
              currency: Value(row.limit.currency),
              createdAt: _at,
              updatedAt: _at,
            ),
          );
    } else {
      await (db.update(db.financeBudgets)
            ..where((t) => t.id.equals(recordId))
            ..where((t) => t.ownerRef.equals(ownerRef)))
          .write(
            FinanceBudgetsCompanion(monthlyLimit: Value(row.limit.minor / s)),
          );
    }
  }
}

class _Goals implements FinanceGoalPort {
  _Goals(this.db);
  final AppDatabase db;

  @override
  Future<List<FinanceGoalRecord>> goals(String ownerRef) async => [
    for (final r
        in await (db.select(db.financeGoals)
              ..where((t) => t.ownerRef.equals(ownerRef))
              ..where((t) => t.deletedAt.isNull()))
            .get())
      FinanceGoalRecord(
        id: r.id,
        name: r.name,
        target: Money(
          (r.targetAmount * _scale(r.currency)).round(),
          r.currency,
        ),
      ),
  ];

  @override
  Future<void> put(
    String ownerRef,
    String recordId,
    FinanceGoalRecord row, {
    required bool create,
  }) async {
    final s = _scale(row.target.currency);
    if (create) {
      await db
          .into(db.financeGoals)
          .insert(
            FinanceGoalsCompanion.insert(
              id: recordId,
              ownerRef: Value(ownerRef),
              name: row.name,
              targetAmount: row.target.minor / s,
              currency: Value(row.target.currency),
              createdAt: _at,
              updatedAt: _at,
            ),
          );
    } else {
      await (db.update(db.financeGoals)
            ..where((t) => t.id.equals(recordId))
            ..where((t) => t.ownerRef.equals(ownerRef)))
          .write(
            FinanceGoalsCompanion(targetAmount: Value(row.target.minor / s)),
          );
    }
  }
}

class _Subs implements FinanceSubscriptionPort {
  _Subs(this.db);
  final AppDatabase db;

  @override
  Future<List<SubscriptionRecord>> subscriptions(String ownerRef) async => [
    for (final r
        in await (db.select(db.subscriptions)
              ..where((t) => t.ownerRef.equals(ownerRef))
              ..where((t) => t.deletedAt.isNull()))
            .get())
      SubscriptionRecord(
        id: r.id,
        name: r.title,
        amount: Money((r.amount * _scale(r.currency)).round(), r.currency),
        period: r.period,
        nextDate: r.nextChargeDate,
      ),
  ];

  @override
  Future<void> put(
    String ownerRef,
    String recordId,
    SubscriptionRecord row, {
    required bool create,
  }) async {
    final s = _scale(row.amount.currency);
    if (create) {
      await db
          .into(db.subscriptions)
          .insert(
            SubscriptionsCompanion.insert(
              id: recordId,
              ownerRef: Value(ownerRef),
              title: row.name,
              amount: row.amount.minor / s,
              period: Value(row.period),
              currency: Value(row.amount.currency),
              createdAt: _at,
              updatedAt: _at,
            ),
          );
    } else {
      await (db.update(db.subscriptions)
            ..where((t) => t.id.equals(recordId))
            ..where((t) => t.ownerRef.equals(ownerRef)))
          .write(
            SubscriptionsCompanion(
              amount: Value(row.amount.minor / s),
              period: Value(row.period),
            ),
          );
    }
  }
}

class _Rules extends SqlJsonStore implements FinanceRuleStore {
  _Rules(AppDatabase db) : super(db, 'test_finance_rules');
}

KindWriteContext _update(JournaledWriter gate, String recordId) =>
    KindWriteContext(
      ownerRef: ownerA,
      key: 'story:in9:in9:0:0:1',
      recordId: recordId,
      source: WriteSource.chat,
      occurredAt: writtenAt,
      gate: gate,
      op: WriteOp.update,
      replaces: recordId,
    );

Proposal _one(StoryKind kind, String text, {String profile = 'TRY'}) {
  final ps = proposeAll(kind, inputOf(text, profileCurrency: profile));
  expect(ps, hasLength(1), reason: text);
  return ps.single;
}

void main() {
  late AppDatabase db;

  setUp(() => db = memoryDb());
  tearDown(() => db.close());

  /// Create and change from chat; then [hand]; then the undo of the change.
  Future<UndoResult> run(
    StoryKind kind,
    JournaledWriter gate,
    String create,
    String change,
    Future<void> Function(String recordId) hand,
  ) async {
    final first = writeContext(gate, kind.id);
    final made = await kind.writer.write(_one(kind, create), first);
    expect(made.status, StoryWriteStatus.applied);
    final changed = await kind.writer.write(
      _one(kind, change),
      _update(gate, first.recordId),
    );
    expect(changed.status, StoryWriteStatus.applied);
    await hand(first.recordId);
    return gate.undo(changed.journalId!, ownerRef: ownerA);
  }

  test('budget: a limit set by hand after the chat change stays', () async {
    final port = _Budgets(db);
    final kind = BudgetKind(port: port, activeOwner: () => ownerA);
    final undo = await run(
      kind,
      gateOf(db),
      'market için aylık 5000 TL bütçe',
      'market bütçesi aylık 6000 TL olsun',
      (id) => (db.update(db.financeBudgets)..where((t) => t.id.equals(id)))
          .write(const FinanceBudgetsCompanion(monthlyLimit: Value(7000))),
    );
    expect(undo.status, UndoStatus.interfered);
    expect(
      (await port.budgets(ownerA)).single.limit,
      const Money(700000, 'TRY'),
    );
  });

  test('goal: an amount saved by hand after the chat change stays', () async {
    final port = _Goals(db);
    final kind = FinanceGoalKind(port: port, activeOwner: () => ownerA);
    final undo = await run(
      kind,
      gateOf(db),
      'araba için 200000 TL biriktirmek istiyorum',
      'araba için 300000 TL biriktireceğim',
      (id) => (db.update(db.financeGoals)..where((t) => t.id.equals(id))).write(
        const FinanceGoalsCompanion(currentAmount: Value(1200)),
      ),
    );
    expect(undo.status, UndoStatus.interfered);
    final row = await (db.select(db.financeGoals)).getSingle();
    expect(row.currentAmount, 1200);
    expect(row.targetAmount, 300000);
  });

  test(
    'subscription: a day saved by hand after the chat change stays',
    () async {
      final port = _Subs(db);
      final kind = SubscriptionKind(port: port, activeOwner: () => ownerA);
      final undo = await run(
        kind,
        gateOf(db),
        'Netflix aboneliğim aylık 229 TL',
        'Netflix aboneliğim aylık 249 TL',
        (id) =>
            (db.update(db.subscriptions)..where((t) => t.id.equals(id))).write(
              const SubscriptionsCompanion(nextChargeDate: Value('2027-01-09')),
            ),
      );
      expect(undo.status, UndoStatus.interfered);
      final s = (await port.subscriptions(ownerA)).single;
      expect(s.nextDate, '2027-01-09');
      expect(s.amount, const Money(24900, 'TRY'));
    },
  );

  test('rule: a category set by hand after the chat change stays', () async {
    final store = _Rules(db);
    final kind = FinanceRuleKind(
      store: store,
      writer: FinanceRuleWriter(store, activeOwner: () => ownerA),
    );
    final gate = gateOf(db, extra: [FinanceRuleFamily(store)]);
    final first = writeContext(gate, financeRuleKind);
    Proposal ruleOf(String t) => previewFinanceRule(
      _one(kind, t) as FinanceRuleProposal,
      const [],
      const [],
    );
    final made = await kind.writer.write(
      ruleOf("Migros'u hep market kategorisine koy"),
      first,
    );
    expect(made.status, StoryWriteStatus.applied);
    final changed = await kind.writer.write(
      ruleOf("Migros'u hep gıda kategorisine koy"),
      _update(gate, first.recordId),
    );
    expect(changed.status, StoryWriteStatus.applied);
    final row = (await store.get(first.recordId))!;
    await store.put(first.recordId, {...row, 'targetCategory': 'ev'});
    final undo = await gate.undo(changed.journalId!, ownerRef: ownerA);
    expect(undo.status, UndoStatus.interfered);
    expect((await store.get(first.recordId))!['targetCategory'], 'ev');
  });

  test(
    'without a later save the undo of the change restores the value',
    () async {
      final port = _Budgets(db);
      final kind = BudgetKind(port: port, activeOwner: () => ownerA);
      final undo = await run(
        kind,
        gateOf(db),
        'market için aylık 5000 TL bütçe',
        'market bütçesi aylık 6000 TL olsun',
        (_) async {},
      );
      expect(undo.status, UndoStatus.undone);
      expect(
        (await port.budgets(ownerA)).single.limit,
        const Money(500000, 'TRY'),
      );
    },
  );
}
