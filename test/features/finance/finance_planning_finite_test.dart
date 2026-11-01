// UNRUN candidate: real repository + AppDatabase + embedded SQLite in memory.
// No initdb/server/database account, native app or production database is used.
// Validation preflight is not DB-failure transactionality or owner isolation.
import 'dart:async';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';

enum _Field {
  budgetLimit,
  goalTarget,
  goalCurrent,
  goalContribution,
  assetQuantity,
  assetAvgPrice,
  assetOverride,
  subscriptionAmount,
}

String _argument(_Field field) => switch (field) {
  _Field.budgetLimit => 'monthlyLimit',
  _Field.goalTarget => 'targetAmount',
  _Field.goalCurrent => 'currentAmount',
  _Field.goalContribution => 'monthlyContribution',
  _Field.assetQuantity => 'quantity',
  _Field.assetAvgPrice => 'avgPrice',
  _Field.assetOverride => 'currentValueOverride',
  _Field.subscriptionAmount => 'amount',
};

String _existingId(_Field field) => switch (field) {
  _Field.budgetLimit => 'budget-original',
  _Field.goalTarget ||
  _Field.goalCurrent ||
  _Field.goalContribution => 'goal-original',
  _Field.assetQuantity ||
  _Field.assetAvgPrice ||
  _Field.assetOverride => 'asset-original',
  _Field.subscriptionAmount => 'subscription-original',
};

Future<void> _write(
  FinancePlanningRepository repo,
  _Field field,
  String id,
  double value,
) => switch (field) {
  _Field.budgetLimit => repo.upsertBudget(
    id: id,
    category: 'Changed budget',
    monthlyLimit: value,
    currency: 'EUR',
  ),
  _Field.goalTarget ||
  _Field.goalCurrent ||
  _Field.goalContribution => repo.upsertGoal(
    id: id,
    name: 'Changed goal',
    targetAmount: field == _Field.goalTarget ? value : 100.25,
    currentAmount: field == _Field.goalCurrent ? value : 10.5,
    monthlyContribution: field == _Field.goalContribution ? value : 2.125,
    targetDate: '2027-01-31',
    currency: 'TRY',
  ),
  _Field.assetQuantity ||
  _Field.assetAvgPrice ||
  _Field.assetOverride => repo.upsertAsset(
    id: id,
    assetName: 'Changed asset',
    assetType: 'cash',
    quantity: field == _Field.assetQuantity ? value : 2.5,
    avgPrice: field == _Field.assetAvgPrice ? value : 11.75,
    currentValueOverride: field == _Field.assetOverride ? value : 30.5,
  ),
  _Field.subscriptionAmount => repo.upsertSubscription(
    id: id,
    title: 'Changed recurring',
    amount: value,
    period: 'quarterly',
    category: 'Bills',
    nextChargeDate: '2027-02-01',
    currency: 'JPY',
    kind: 'bill',
    txType: 'income',
  ),
};

class _SqlProbe extends QueryInterceptor {
  final calls = <String>[];
  Completer<void>? holdBudgetRead;
  Completer<void>? budgetReadEntered;

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) async {
    calls.add('SELECT $statement');
    final gate = holdBudgetRead;
    if (gate != null && statement.toLowerCase().contains('finance_budgets')) {
      holdBudgetRead = null;
      budgetReadEntered!.complete();
      await gate.future;
    }
    return super.runSelect(executor, statement, args);
  }

  @override
  Future<int> runInsert(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    calls.add('INSERT $statement');
    return super.runInsert(executor, statement, args);
  }

  @override
  Future<int> runUpdate(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    calls.add('UPDATE $statement');
    return super.runUpdate(executor, statement, args);
  }

  @override
  Future<int> runDelete(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    calls.add('DELETE $statement');
    return super.runDelete(executor, statement, args);
  }

  @override
  Future<void> runCustom(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    calls.add('CUSTOM $statement');
    return super.runCustom(executor, statement, args);
  }

  @override
  Future<void> runBatched(
    QueryExecutor executor,
    BatchedStatements statements,
  ) {
    calls.add('BATCH');
    return super.runBatched(executor, statements);
  }
}

Future<Map<String, Object?>> _snapshot(AppDatabase db) async => {
  'budgets': [
    for (final row in await (db.select(
      db.financeBudgets,
    )..orderBy([(table) => OrderingTerm.asc(table.id)])).get())
      row.toJson(),
  ],
  'goals': [
    for (final row in await (db.select(
      db.financeGoals,
    )..orderBy([(table) => OrderingTerm.asc(table.id)])).get())
      row.toJson(),
  ],
  'assets': [
    for (final row in await (db.select(
      db.assets,
    )..orderBy([(table) => OrderingTerm.asc(table.id)])).get())
      row.toJson(),
  ],
  'subscriptions': [
    for (final row in await (db.select(
      db.subscriptions,
    )..orderBy([(table) => OrderingTerm.asc(table.id)])).get())
      row.toJson(),
  ],
};

void main() {
  late AppDatabase db;
  late FinancePlanningRepository repo;
  late _SqlProbe probe;

  setUp(() async {
    probe = _SqlProbe();
    db = AppDatabase.forTesting(NativeDatabase.memory().interceptWith(probe));
    repo = FinancePlanningRepository(db);
    // Open/migrate the real embedded database before counting guard queries.
    await db.customSelect('SELECT 1').get();
    // A/1: a caller-chosen ID never creates a row, so the pre-existing rows
    // are seeded as the current (guest) owner's own records.
    final created = DateTime.utc(2026, 1, 2);
    await db
        .into(db.financeBudgets)
        .insert(
          FinanceBudgetsCompanion.insert(
            id: 'budget-original',
            ownerRef: const Value('guest'),
            category: 'Preserved budget',
            monthlyLimit: 10.25,
            currency: const Value('TRY'),
            createdAt: created,
            updatedAt: created,
          ),
        );
    await db
        .into(db.financeGoals)
        .insert(
          FinanceGoalsCompanion.insert(
            id: 'goal-original',
            ownerRef: const Value('guest'),
            name: 'Preserved goal',
            targetAmount: 100,
            currentAmount: const Value(15),
            monthlyContribution: const Value(3.5),
            targetDate: const Value('2028-12-31'),
            currency: const Value('EUR'),
            createdAt: created,
            updatedAt: created,
          ),
        );
    await db
        .into(db.assets)
        .insert(
          AssetsCompanion.insert(
            id: 'asset-original',
            ownerRef: const Value('guest'),
            assetName: 'Preserved asset',
            assetType: 'gold',
            quantity: const Value(2),
            avgPrice: const Value(25),
            currentValueOverride: const Value(55),
            createdAt: created,
            updatedAt: created,
          ),
        );
    await db
        .into(db.subscriptions)
        .insert(
          SubscriptionsCompanion.insert(
            id: 'subscription-original',
            ownerRef: const Value('guest'),
            title: 'Preserved recurring',
            amount: 12.5,
            period: const Value('yearly'),
            category: const Value('Original category'),
            nextChargeDate: const Value('2028-01-15'),
            currency: const Value('USD'),
            kind: const Value('rent'),
            txType: const Value('expense'),
            createdAt: created,
            updatedAt: created,
          ),
        );
    probe.calls.clear();
  });

  tearDown(() async {
    await db.close();
  });

  final invalids = <({String label, double value})>[
    (label: 'NaN', value: double.nan),
    (label: '+Infinity', value: double.infinity),
    (label: '-Infinity', value: double.negativeInfinity),
  ];
  for (final field in _Field.values) {
    for (final invalid in invalids) {
      for (final replace in [false, true]) {
        test(
          '${field.name} ${invalid.label} rejects ${replace ? 'replace' : 'insert'} before DB and preserves prior rows',
          () async {
            final before = await _snapshot(db);
            probe.calls.clear();
            await expectLater(
              _write(
                repo,
                field,
                replace ? _existingId(field) : 'new-${field.name}',
                invalid.value,
              ),
              throwsA(
                isA<ArgumentError>().having(
                  (error) => error.name,
                  'argument',
                  _argument(field),
                ),
              ),
            );
            expect(
              probe.calls,
              isEmpty,
              reason:
                  'Reject at the repository boundary, not via SQLite errors.',
            );
            expect(
              await _snapshot(db),
              before,
              reason:
                  'Every column, including metadata and unrelated rows, must remain unchanged.',
            );
          },
        );
      }
    }
  }

  for (final value in [0.0, -12.345, 12.345, 1e308]) {
    test(
      'all finite input fields keep the existing zero/negative/precision contract for $value',
      () async {
        await repo.upsertBudget(
          id: 'budget-original',
          category: 'Finite budget',
          monthlyLimit: value,
          currency: 'EUR',
        );
        await repo.upsertGoal(
          id: 'goal-original',
          name: 'Finite goal',
          targetAmount: value,
          currentAmount: value,
          monthlyContribution: value,
          targetDate: null,
          currency: 'TRY',
        );
        await repo.upsertAsset(
          id: 'asset-original',
          assetName: 'Finite asset',
          assetType: 'cash',
          quantity: value,
          avgPrice: value,
          currentValueOverride: value,
        );
        await repo.upsertSubscription(
          id: 'subscription-original',
          title: 'Finite recurring',
          amount: value,
          currency: 'JPY',
          period: 'quarterly',
          kind: 'salary',
          txType: 'income',
        );
        final budget = (await repo.getBudgets()).single;
        final goal = (await repo.getGoals()).single;
        final asset = (await repo.getAssets()).single;
        final subscription = (await repo.getSubscriptions()).single;
        expect(budget.monthlyLimit, value);
        expect(budget.currency, 'EUR');
        expect(goal.targetAmount, value);
        expect(goal.currentAmount, value);
        expect(goal.monthlyContribution, value);
        expect(goal.currency, 'TRY');
        expect(goal.targetDate, isNull);
        expect(asset.quantity, value);
        expect(asset.avgPrice, value);
        expect(asset.currentValueOverride, value);
        expect(subscription.amount, value);
        expect(subscription.currency, 'JPY');
        expect(subscription.period, 'quarterly');
        expect(subscription.kind, 'salary');
        expect(subscription.txType, 'income');
      },
    );
  }

  test(
    'nullable asset override remains nullable on both insert and replace',
    () async {
      final id = await repo.upsertAsset(
        assetName: 'Nullable',
        assetType: 'cash',
        quantity: -2.5,
        avgPrice: 1.125,
        currentValueOverride: null,
      );
      var row = await (db.select(
        db.assets,
      )..where((table) => table.id.equals(id))).getSingle();
      expect(row.currentValueOverride, isNull);
      expect(row.quantity, -2.5);
      expect(row.avgPrice, 1.125);
      await repo.upsertAsset(
        id: id,
        assetName: 'Nullable',
        assetType: 'cash',
        currentValueOverride: 0,
      );
      await repo.upsertAsset(
        id: id,
        assetName: 'Nullable',
        assetType: 'cash',
        currentValueOverride: null,
      );
      row = await (db.select(
        db.assets,
      )..where((table) => table.id.equals(id))).getSingle();
      expect(row.currentValueOverride, isNull);
    },
  );

  test('omitted optional finite fields keep their original defaults', () async {
    final goalId = await repo.upsertGoal(name: 'Defaults', targetAmount: 1);
    final assetId = await repo.upsertAsset(
      assetName: 'Defaults',
      assetType: 'cash',
    );
    final goal = await (db.select(
      db.financeGoals,
    )..where((table) => table.id.equals(goalId))).getSingle();
    final asset = await (db.select(
      db.assets,
    )..where((table) => table.id.equals(assetId))).getSingle();
    expect(goal.currentAmount, 0);
    expect(goal.monthlyContribution, 0);
    expect(goal.currency, 'USD');
    expect(asset.quantity, 0);
    expect(asset.avgPrice, 0);
    expect(asset.currentValueOverride, isNull);
  });

  for (final invalid in invalids) {
    test(
      'bad-last budget target ${invalid.label} prevents every prefix read/write',
      () async {
        final before = await _snapshot(db);
        probe.calls.clear();
        await expectLater(
          repo.applyBudgetTargets([
            ('Preserved budget', 99.125),
            ('Would otherwise be inserted', 7.5),
            ('Invalid last target', invalid.value),
          ]),
          throwsA(isA<ArgumentError>()),
        );
        expect(
          probe.calls,
          isEmpty,
          reason:
              'Validate ALL limits before getBudgets and before replacing/inserting a prefix.',
        );
        expect(await _snapshot(db), before);
      },
    );
  }

  test(
    'finite budget targets still update by category and retain existing currency',
    () async {
      await repo.applyBudgetTargets([
        ('Preserved budget', -5.125),
        ('New finite category', 0),
      ]);
      final budgets = await repo.getBudgets();
      final old = budgets.singleWhere(
        (row) => row.category == 'Preserved budget',
      );
      final added = budgets.singleWhere(
        (row) => row.category == 'New finite category',
      );
      expect(old.id, 'budget-original');
      expect(old.monthlyLimit, -5.125);
      expect(old.currency, 'TRY');
      expect(added.monthlyLimit, 0);
      expect(added.currency, 'USD');
    },
  );

  test(
    'caller mutation during the first budget read cannot bypass the validated target snapshot',
    () async {
      final targets = <(String, double)>[
        ('Preserved budget', 8.125),
        ('Snapshot target', 9.5),
      ];
      final gate = Completer<void>();
      probe.holdBudgetRead = gate;
      probe.budgetReadEntered = Completer<void>();
      final applying = repo.applyBudgetTargets(targets);
      await probe.budgetReadEntered!.future;
      targets[1] = ('Unexpected mutated target', double.infinity);
      targets.add(('Unexpected appended target', 123));
      gate.complete();
      await applying;
      final budgets = await repo.getBudgets();
      expect(
        budgets.map((row) => row.category),
        containsAll(['Preserved budget', 'Snapshot target']),
      );
      expect(
        budgets.map((row) => row.category),
        isNot(contains('Unexpected mutated target')),
      );
      expect(
        budgets.map((row) => row.category),
        isNot(contains('Unexpected appended target')),
      );
      expect(
        budgets
            .singleWhere((row) => row.category == 'Preserved budget')
            .monthlyLimit,
        8.125,
      );
      expect(
        budgets
            .singleWhere((row) => row.category == 'Snapshot target')
            .monthlyLimit,
        9.5,
      );
    },
  );
}
