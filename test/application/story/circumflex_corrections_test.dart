// A correction of a name is refused when another record has that spelling; a
// name that differs from another only by the circumflex is free. Subscription
// names are compared with or without it, like the other money names.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/asset_kind.dart';
import 'package:lifeos/application/story/kinds/asset_story_port.dart';
import 'package:lifeos/application/story/kinds/budget_kind.dart';
import 'package:lifeos/application/story/kinds/finance_goal_kind.dart';
import 'package:lifeos/application/story/kinds/portfolio_kind.dart';
import 'package:lifeos/application/story/kinds/subscription_kind.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/story/finance_budget_store.dart';
import 'package:lifeos/data/story/finance_goal_store.dart';
import 'package:lifeos/data/story/finance_portfolio_store.dart';
import 'package:lifeos/data/story/finance_subscription_store.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import 'kinds/finance_story_support.dart';

const _owners = {'guest': 'guest', 'an account': 'a'};

/// One kind of record over its own store: a saved one is put under an id, a
/// correction gives it another name.
class _Case {
  _Case(this.save, this.names, this.correct);
  final Future<void> Function(String id, String name) save;
  final Future<Map<String, String>> Function() names;
  final Future<KindWriteResult> Function(String id, String name) correct;
}

KindWriteContext _correction(
  AppDatabase db,
  String owner,
  String id,
  String kindId,
) => KindWriteContext(
  ownerRef: owner,
  key: 'story:in9:in9:0:0:1',
  recordId: id,
  source: WriteSource.chat,
  occurredAt: writtenAt,
  gate: gateOf(db),
  op: WriteOp.update,
  replaces: id,
  correction: true,
);

Proposal _said(StoryKind kind, String text, String owner) =>
    proposeAll(kind, inputOf(text, owner: owner)).single;

_Case _goal(AppDatabase db, String scope, String owner) {
  final port = DriftFinanceGoalPort(db, scope: () => scope);
  final kind = FinanceGoalKind(port: port, activeOwner: () => owner);
  return _Case(
    (id, name) => port.put(
      owner,
      id,
      FinanceGoalRecord(id: id, name: name, target: const Money(100000, 'TRY')),
      create: true,
    ),
    () async => {for (final r in await port.goals(owner)) r.id: r.name},
    (id, name) => kind.writer.write(
      _said(
        kind,
        'araba için 200.000 TL biriktirmek istiyorum',
        owner,
      ).withField('name', name),
      _correction(db, owner, id, financeGoalKind),
    ),
  );
}

_Case _budget(AppDatabase db, String scope, String owner) {
  final port = DriftFinanceBudgetPort(db, scope: () => scope);
  final kind = BudgetKind(port: port, activeOwner: () => owner);
  return _Case(
    (id, name) => port.put(
      owner,
      id,
      BudgetRecord(id: id, category: name, limit: const Money(100000, 'TRY')),
      create: true,
    ),
    () async => {for (final r in await port.budgets(owner)) r.id: r.category},
    (id, name) => kind.writer.write(
      _said(
        kind,
        'market için aylık 5000 TL bütçe koy',
        owner,
      ).withField('category', name),
      _correction(db, owner, id, budgetKind),
    ),
  );
}

_Case _holding(AppDatabase db, String scope, String owner) {
  final port = DriftFinancePortfolioPort(db, scope: () => scope);
  final kind = PortfolioKind(port: port, activeOwner: () => owner);
  return _Case(
    (id, name) => port.put(
      owner,
      id,
      PortfolioRecord(
        id: id,
        name: name,
        type: 'stock',
        quantity: 1,
        unitPrice: 0,
        value: null,
      ),
      create: true,
    ),
    () async => {for (final r in await port.holdings(owner)) r.id: r.name},
    (id, name) => kind.writer.write(
      _said(
        kind,
        r'I own 15 Microsoft shares worth $6000',
        owner,
      ).withField('name', name),
      _correction(db, owner, id, portfolioKind),
    ),
  );
}

_Case _thing(AppDatabase db, String scope, String owner) {
  final port = GateAssetStoryPort(db, scope: () => scope);
  final kind = AssetKind(port: port, activeOwner: () => owner);
  return _Case(
    (id, name) => port.createThing(owner, id, name: name, kind: 'vehicle'),
    () async => {for (final r in await port.things(owner)) r.id: r.name},
    (id, name) => kind.writer.write(
      _said(kind, 'yeni araba aldım', owner).withField('name', name),
      _correction(db, owner, id, assetKindId),
    ),
  );
}

_Case _subscription(AppDatabase db, String scope, String owner) {
  final port = DriftFinanceSubscriptionPort(db, scope: () => scope);
  final kind = SubscriptionKind(port: port, activeOwner: () => owner);
  return _Case(
    (id, name) => port.put(
      owner,
      id,
      SubscriptionRecord(
        id: id,
        name: name,
        amount: const Money(22900, 'TRY'),
        period: 'monthly',
        nextDate: null,
      ),
      create: true,
    ),
    () async => {for (final r in await port.subscriptions(owner)) r.id: r.name},
    (id, name) => kind.writer.write(
      _said(
        kind,
        'Netflix aboneliğim aylık 229 TL',
        owner,
      ).withField('name', name),
      _correction(db, owner, id, subscriptionKind),
    ),
  );
}

void main() {
  late AppDatabase db;
  setUp(() => db = memoryDb());
  tearDown(() => db.close());

  for (final MapEntry(key: who, value: scope) in _owners.entries) {
    final owner = scope == 'guest' ? 'guest' : 'acct:$scope';
    for (final (label, build) in [
      ('goal', _goal),
      ('budget', _budget),
      ('holding', _holding),
      ('thing', _thing),
      ('subscription', _subscription),
    ]) {
      group('correcting a $label, $who', () {
        for (final (name, applied) in [
          ('Alem', false),
          ('ALEM', false),
          ('Âlem', true),
          ('A\u0302lem', true),
        ]) {
          test('"$name" beside "Alem"', () async {
            final c = build(db, scope, owner);
            await c.save('other', 'Alem');
            await c.save('mine', 'Zarf');
            final r = await c.correct('mine', name);
            expect(
              r.status,
              applied ? StoryWriteStatus.applied : StoryWriteStatus.rejected,
              reason: r.error,
            );
            expect(r.error, applied ? isNull : 'exists');
            final names = await c.names();
            expect(names['other'], 'Alem');
            expect(names['mine'], applied ? name : 'Zarf');
          });
        }

        test('"A\u0302lem" beside "Âlem" is that spelling', () async {
          final c = build(db, scope, owner);
          await c.save('other', 'Âlem');
          await c.save('mine', 'Zarf');
          final r = await c.correct('mine', 'A\u0302lem');
          expect(r.error, 'exists');
          expect((await c.names())['mine'], 'Zarf');
        });
      });
    }
  }

  test('"BTC" and "Bitcoin" stay one holding', () async {
    final c = _holding(db, 'a', ownerA);
    await c.save('other', 'BTC');
    await c.save('mine', 'Zarf');
    expect((await c.correct('mine', 'Bitcoin')).error, 'exists');
  });

  group('subscription names', () {
    late DriftFinanceSubscriptionPort port;
    late SubscriptionKind kind;
    setUp(() {
      port = DriftFinanceSubscriptionPort(db, scope: () => 'a');
      kind = SubscriptionKind(port: port, activeOwner: () => ownerA);
    });

    Proposal said(String name) => _said(
      kind,
      'Netflix aboneliğim aylık 229 TL',
      ownerA,
    ).withField('name', name);

    Future<void> save(String id, String name) =>
        _subscription(db, 'a', ownerA).save(id, name);

    for (final (saved, asked) in [
      ('Kağıt', 'Kâğıt'),
      ('Kâğıt', 'Kağıt'),
      ('Kâğıt', 'Ka\u0302ğıt'),
    ]) {
      test('$saved and $asked are one subscription', () async {
        await save('old', saved);
        final existing = await kind.existingOn(ownerA, '2026-12-24');
        expect(kind.same(said(asked), existing.single), isTrue);
        expect(kind.sameProposal(said(saved), said(asked)), isTrue);
        final r = await kind.writer.write(
          said(asked),
          writeContext(gateOf(db), subscriptionKind),
        );
        expect(r.error, 'exists');
        expect((await port.subscriptions(ownerA)).single.name, saved);
      });
    }

    test('two saved twins are each met by their own spelling', () async {
      await save('plain', 'Kar');
      await save('marked', 'Kâr');
      for (final (asked, id) in [
        ('Kar', 'plain'),
        ('Kâr', 'marked'),
        ('KÂR', 'marked'),
        ('Ka\u0302r', 'marked'),
      ]) {
        final twin = await savedTwin(kind, said(asked), ownerA);
        expect(twin?.recordId, id, reason: asked);
      }
    });

    test('a name typed with the separate mark is read as written', () {
      const words = 'Ka\u0302ğıt aboneliğim aylık 229 TL';
      final p = _said(kind, words, ownerA) as SubscriptionProposal;
      expect(p.name, 'Ka\u0302ğıt');
    });
  });
}
