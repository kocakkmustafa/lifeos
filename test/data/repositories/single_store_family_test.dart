// L2-229: budgets, saving goals and recurring payments in one store. For an
// owner without a mark everything is as before; after the handover the same
// rows come from the records, new ones go only there, and the old table is
// not written any more. Totals are equal per owner, an undo works across the
// handover, the way back is open until the first new write.
// Real database, real gate, invented values only.
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/application/story/kinds/budget_kind.dart';
import 'package:lifeos/application/story/kinds/finance_goal_kind.dart';
import 'package:lifeos/application/story/kinds/subscription_kind.dart';
import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/core/export/records_pdf_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/legacy_copy_sources.dart';
import 'package:lifeos/data/repositories/legacy_handover.dart';
import 'package:lifeos/data/repositories/single_store_rows.dart';
import 'package:lifeos/data/story/finance_budget_store.dart';
import 'package:lifeos/data/story/finance_goal_store.dart';
import 'package:lifeos/data/story/finance_story_rows.dart';
import 'package:lifeos/data/story/finance_subscription_store.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/migration/legacy_copy_plan.dart';
import 'package:lifeos/domain/migration/legacy_kind_map.dart';
import 'package:lifeos/domain/registry/record_forms.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/features/finance/data/finance_export_owner_scope.dart';
import 'package:lifeos/features/finance/domain/finance_owner_guard.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';

const _a = 'acct:user-a', _b = 'acct:user-b', _guest = 'guest';
const _family = SingleStoreFamily.moneyPlans;
const _uuidA = '11111111-1111-4111-8111-111111111111';

class _EmptyBrain implements LegacyCopySource {
  const _EmptyBrain(this.name);
  @override
  String get store => 'brain';
  @override
  final String name;
  @override
  Future<LegacyCopyPage> read({String? after, required int limit}) async =>
      const LegacyCopyPage([], null, done: true);
}

void main() {
  late AppDatabase db;
  late DriftJournaledWriter gate;

  void signIn(String owner) => ScopeService.setCurrentUserId(
    owner == _guest ? null : owner.substring('acct:'.length),
  );

  FinancePlanningRepository repo() => FinancePlanningRepository(db);

  List<LegacyCopySource> sources() => [
    for (final t in db.allTables)
      if (legacyDriftEntry(t.actualTableName) case final e?
          when e.outcome != LegacyOutcome.exempt)
        DriftTableCopySource(db, t.actualTableName, e),
    const _EmptyBrain('cells'),
    const _EmptyBrain('edges'),
  ];

  LegacyHandover handover({bool enabled = true}) =>
      LegacyHandover(db, enabled: enabled);

  Future<LegacyHandoverOutcome> move(String owner) =>
      handover().switchFamily(owner, _family, sources());

  /// Every family of [owner], as the start hands them over.
  Future<void> moved(String owner) async {
    for (final f in SingleStoreFamily.values) {
      final o = await handover().switchFamily(owner, f, sources());
      expect(o.step, LegacyHandoverStep.switched, reason: o.reason);
    }
  }

  Future<List<Map<String, Object?>>> all(String sql) async => [
    for (final r in await db.customSelect(sql).get()) r.data,
  ];

  /// The old tables, every column of every row.
  Future<String> oldTables() async => jsonEncode([
    for (final t in ['finance_budgets', 'finance_goals', 'subscriptions'])
      await all('SELECT * FROM $t ORDER BY rowid'),
  ]);

  Future<List<Map<String, Object?>>> records([String? owner]) => all(
    'SELECT * FROM records '
    '${owner == null ? '' : "WHERE owner_ref = '$owner' "}ORDER BY rowid',
  );

  Future<String> lastJournal() async =>
      (await all(
            'SELECT journal_id FROM write_journals ORDER BY ts DESC, rowid DESC '
            'LIMIT 1',
          )).single['journal_id']!
          as String;

  Future<void> goal(
    String owner,
    String id, {
    String name = 'boat',
    double target = 1000,
    double current = 10.5,
    int created = 1700000000,
    int? deleted,
  }) => db.customStatement(
    'INSERT INTO finance_goals (owner_ref, id, name, target_amount, '
    'current_amount, monthly_contribution, target_date, currency, '
    'created_at, updated_at, deleted_at) VALUES '
    "(?, ?, ?, ?, ?, 5, '2027-01-01', 'TRY', ?, ?, ?)",
    [owner, id, name, target, current, created, created + 5, deleted],
  );

  Future<void> budget(
    String owner,
    String id, {
    String category = 'food',
    double limit = 200,
    int created = 1700000000,
    int? deleted,
  }) => db.customStatement(
    'INSERT INTO finance_budgets (owner_ref, id, category, monthly_limit, '
    'currency, created_at, updated_at, deleted_at) VALUES '
    "(?, ?, ?, ?, 'TRY', ?, ?, ?)",
    [owner, id, category, limit, created, created + 5, deleted],
  );

  Future<void> recurring(
    String owner,
    String id, {
    String title = 'gym',
    double amount = 30.5,
    String? next = '2027-01-10',
    String kind = 'subscription',
    String tx = 'expense',
    int? deleted,
  }) => db.customStatement(
    'INSERT INTO subscriptions (owner_ref, id, title, amount, period, '
    'category, next_charge_date, currency, kind, tx_type, created_at, '
    "updated_at, deleted_at) VALUES (?, ?, ?, ?, 'monthly', 'other', ?, "
    "'TRY', ?, ?, 1700000000, 1700000005, ?)",
    [owner, id, title, amount, next, kind, tx, deleted],
  );

  /// What the screens show [owner]: every value of every row, in order.
  Future<List<Map<String, Object?>>> shown(String owner) async {
    signIn(owner);
    return [
      for (final b in await repo().getBudgets()) b.toJson(),
      for (final g in await repo().getGoals()) g.toJson(),
      for (final s in await repo().getSubscriptions()) s.toJson(),
    ];
  }

  Future<(int, double)> totals(String owner) async {
    signIn(owner);
    final b = await repo().getBudgets(), g = await repo().getGoals();
    final r = await repo().getSubscriptions();
    return (
      b.length + g.length + r.length,
      b.fold<double>(0, (s, x) => s + x.monthlyLimit) +
          g.fold<double>(0, (s, x) => s + x.targetAmount + x.currentAmount) +
          r.fold<double>(0, (s, x) => s + x.amount),
    );
  }

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    gate = DriftJournaledWriter(db, families: writeFamilies(db));
    JournaledWriters.current = gate;
    // The same id under two owners cannot stand in the old table (its key is
    // the id alone); two rows told in the chat carry ids that are no uuid.
    await goal(_a, _uuidA, name: 'boat');
    await goal(_a, 'finance_goal:story:1', name: 'car', target: 50.25);
    await goal(_a, 'gone', name: 'gone', deleted: 1700000100);
    await goal(_b, 'g-b', name: 'theirs', target: 7);
    await goal(_guest, 'g-guest', name: 'of a guest', target: 3);
    await goal('', 'g-old', name: 'nobody', target: 9);
    await budget(_a, 'b-1', category: 'rent', limit: 900);
    await budget(_a, 'b-2', category: 'books', limit: 40.4);
    await budget(_b, 'b-b', category: 'rent', limit: 1);
    await recurring(_a, 's-1');
    await recurring(_a, 's-2', title: 'attic', kind: 'rent', next: null);
    await recurring(
      _a,
      's-3',
      title: 'wage',
      kind: 'salary',
      tx: 'income',
      next: '2027-01-01',
    );
    await recurring(_a, 's-gone', title: 'old', deleted: 1700000100);
    await recurring(_b, 's-b', title: 'theirs');
    signIn(_a);
  });

  tearDown(() async {
    JournaledWriters.current = null;
    ScopeService.setCurrentUserId(null);
    await db.close();
  });

  group('handover', () {
    test('each owner sees exactly the same rows before and after, totals '
        'equal; the old rows and the other owners stay', () async {
      final before = {
        for (final o in [_a, _b, _guest]) o: await shown(o),
      };
      final sums = {
        for (final o in [_a, _b, _guest]) o: await totals(o),
      };
      expect(
        [for (final r in before[_a]!) r['id']],
        ['b-2', 'b-1', _uuidA, 'finance_goal:story:1', 's-2', 's-1', 's-3'],
      );
      final old = await oldTables();
      for (final o in [_a, _b, _guest]) {
        await moved(o);
        for (final other in [_a, _b, _guest]) {
          expect(await shown(other), before[other], reason: '$o: $other');
          expect(await totals(other), sums[other], reason: '$o: $other');
        }
      }
      expect(await oldTables(), old, reason: 'no old row is touched');
      // A deleted row came along as a deleted record; the unclaimed row went
      // to nobody and stays in the protected area.
      final mine = await records(_a);
      expect(mine, hasLength(9));
      expect(mine.where((r) => r['deleted'] == 1), hasLength(2));
      expect(await records(''), isEmpty);
      expect(
        await all(
          "SELECT owner_ref FROM records WHERE payload LIKE "
          "'%nobody%'",
        ),
        isEmpty,
      );
      expect(
        await all(
          'SELECT id FROM legacy_holds WHERE source_ref = '
          "'drift/finance_goals/[\"g-old\"]'",
        ),
        hasLength(1),
      );
    });

    test(
      'a record id is a uuid: the row\'s own when it is one, else a new '
      'one with the old id in the source; form and natural key are named',
      () async {
        await moved(_a);
        final uuid = RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-'
          r'[0-9a-f]{12}$',
        );
        final bySource = {
          for (final r in await records(_a)) r['source_ref']! as String: r,
        };
        for (final r in bySource.values) {
          expect(r['id'], matches(uuid));
        }
        expect(bySource['drift/finance_goals/["$_uuidA"]']!['id'], _uuidA);
        final car = bySource['drift/finance_goals/["finance_goal:story:1"]']!;
        expect(car['form'], 'finance_goal');
        expect(car['natural_key'], isNull);
        final rent = bySource['drift/finance_budgets/["b-1"]']!;
        expect(rent['form'], 'finance_budget');
        expect(rent['natural_key'], '4:rent;3:TRY;');
        expect(rent['updated_at'], 1700000005000);
        expect(rent['deleted_at'], isNull);
        expect(
          bySource['drift/finance_goals/["gone"]']!['deleted_at'],
          1700000100000,
        );
      },
    );

    test(
      'switched off, twice, or for nobody: refused, nothing written',
      () async {
        final off = await handover(
          enabled: false,
        ).switchFamily(_a, _family, sources());
        expect(off.step, LegacyHandoverStep.refused);
        expect(await records(), isEmpty);
        expect(
          (await handover().switchFamily('', _family, sources())).step,
          LegacyHandoverStep.refused,
        );
        await moved(_a);
        final was = await records();
        final again = await move(_a);
        expect(again.reason, 'already handed over');
        expect(await records(), was);
      },
    );

    test('one row that cannot become a record keeps the whole family on the '
        'old store', () async {
      await db.customStatement(
        "UPDATE finance_goals SET target_date = 'soon' WHERE id = '$_uuidA'",
      );
      // A stored time before 1970 is a time no record takes.
      await db.customStatement(
        "UPDATE finance_budgets SET created_at = -5 WHERE id = 'b-1'",
      );
      final before = await shown(_a);
      final o = await move(_a);
      expect(o.step, LegacyHandoverStep.refused, reason: o.reason);
      expect(o.reason, isNot(contains('rent')), reason: 'no word of a person');
      expect(await records(), isEmpty);
      expect(await SingleStoreMarks.isOn(db, _a, _family), isFalse);
      expect(await shown(_a), before);
      // The other owner is not held up by it.
      await moved(_b);
    });

    test('an id the other owner uses is in nobody\'s way', () async {
      await db.customStatement(
        'INSERT INTO records (id, owner_ref, source_ref, kind, kind_version, '
        'occurred_at, recorded_at, local_day, utc_offset_minutes, source, '
        "payload) VALUES ('$_uuidA', '$_b', 'new/x', 'event', 1, 0, 0, "
        "'1970-01-01', 0, 'userStated', '{}')",
      );
      final theirs = await records(_b);
      final before = await shown(_a);
      await moved(_a);
      expect(await shown(_a), before);
      expect(await records(_b), theirs);
      signIn(_a);
      await repo().deleteGoal(_uuidA);
      expect(await records(_b), theirs);
    });
  });

  for (final (name, on) in [('old table', false), ('record store', true)]) {
    group('in the $name', () {
      late String old;
      setUp(() async {
        if (on) await moved(_a);
        signIn(_a);
        old = await oldTables();
      });

      Future<void> untouched() async {
        if (on) {
          expect(await oldTables(), old, reason: 'the old writer is stopped');
        } else {
          expect(await records(), isEmpty);
        }
      }

      test('the screen adds, changes and deletes; order and values are the '
          'same', () async {
        final r = repo();
        final id = await r.upsertGoal(
          name: 'piano',
          targetAmount: 12.5,
          targetDate: '2027-05-01',
          currency: 'EUR',
        );
        final g = (await r.getGoals()).last;
        expect(g.id, id);
        expect(g.ownerRef, _a);
        expect(
          (g.name, g.targetAmount, g.currentAmount, g.monthlyContribution),
          ('piano', 12.5, 0.0, 0.0),
        );
        expect((g.targetDate, g.currency), ('2027-05-01', 'EUR'));
        await r.upsertGoal(id: id, name: 'cello', targetAmount: 13);
        final changed = (await r.getGoals()).last;
        expect((changed.name, changed.targetAmount), ('cello', 13.0));
        expect(changed.createdAt, g.createdAt, reason: 'kept by a change');
        expect(changed.targetDate, isNull);

        await r.upsertBudget(category: 'art', monthlyLimit: 1);
        expect(
          [for (final b in await r.getBudgets()) b.category],
          ['art', 'books', 'rent'],
        );
        await r.applyBudgetTargets([('rent', 950), ('new', 5)]);
        final budgets = {
          for (final b in await r.getBudgets()) b.category: b.monthlyLimit,
        };
        expect(budgets, {'art': 1, 'books': 40.4, 'new': 5, 'rent': 950});

        await r.deleteGoal(id);
        await r.deleteBudget('b-1');
        expect([for (final x in await r.getGoals()) x.name], ['boat', 'car']);
        expect(
          [for (final b in await r.getBudgets()) b.category],
          ['art', 'books', 'new'],
        );
        await untouched();
      });

      test(
        'a deleted, missing or foreign row is refused and changes nothing',
        () async {
          final before = (await records(), await oldTables());
          final r = repo();
          for (final id in ['gone', 'none', 'g-b', 'g-old']) {
            await expectLater(
              r.upsertGoal(id: id, name: 'x', targetAmount: 1),
              throwsA(isA<FinanceOwnerMutationDenied>()),
              reason: id,
            );
          }
          await r.deleteGoal('none');
          await r.deleteGoal('g-b');
          expect((await records(), await oldTables()).toString(), '$before');
          expect(await all('SELECT * FROM write_journals'), isEmpty);
        },
      );

      test('undo of an add, a change and a deletion, newest first', () async {
        final r = repo();
        final start = await shown(_a);
        final id = await r.upsertBudget(category: 'art', monthlyLimit: 1);
        final add = await lastJournal();
        final added = await shown(_a);
        await r.upsertBudget(id: id, category: 'art', monthlyLimit: 2);
        final change = await lastJournal();
        final changed = await shown(_a);
        await r.deleteBudget(id);
        final delete = await lastJournal();
        // An older change does not come back over a newer one.
        expect((await gate.undo(change, ownerRef: _a)).ok, isFalse);
        expect((await gate.undo(delete, ownerRef: _b)).ok, isFalse);
        expect((await gate.undo(delete, ownerRef: _a)).ok, isTrue);
        expect(await shown(_a), changed);
        expect((await gate.undo(change, ownerRef: _a)).ok, isTrue);
        expect(await shown(_a), added);
        expect((await gate.undo(add, ownerRef: _a)).ok, isTrue);
        expect(await shown(_a), start);
        await untouched();
        if (on) {
          // Of an undone add nothing but its id stays.
          final left = (await records(
            _a,
          )).singleWhere((x) => x['source_ref'] == 'new/$id');
          expect(left['deleted'], 1);
          expect(left['payload'], '{}');
          expect(left['natural_key'], isNull);
        }
      });

      test('recurring rows: what is due, the next day, a change, a deletion '
          'and its undo', () async {
        final r = repo();
        List<String> ids(List<SubscriptionData> l) => [for (final s in l) s.id];
        expect(ids(await r.getDueSubscriptions('2027-01-09')), ['s-3']);
        expect(ids(await r.getDueSubscriptions('2027-01-10')), ['s-3', 's-1']);
        expect(await r.earliestDueDate(), '2027-01-01');
        await r.advanceSubscription('s-3', '2027-02-01');
        expect(await r.earliestDueDate(), '2027-01-10');
        for (final id in ['s-gone', 's-b']) {
          await expectLater(
            r.advanceSubscription(id, '2027-02-01'),
            throwsA(isA<FinanceOwnerMutationDenied>()),
            reason: id,
          );
        }
        await r.upsertSubscription(title: 'milk', amount: 3);
        final before = await shown(_a);
        await r.deleteSubscription('s-1');
        final gone = await lastJournal();
        expect(
          [for (final s in await r.getSubscriptions()) s.title],
          ['attic', 'milk', 'wage'],
        );
        expect((await gate.undo(gone, ownerRef: _a)).ok, isTrue);
        expect(await shown(_a), before);
        await untouched();
      });

      test('the chat and the recurring rows: an income is none of them; '
          'another currency is refused', () async {
        final port = DriftFinanceSubscriptionPort(db);
        expect(
          {for (final s in await port.subscriptions(_a)) s.id},
          {'s-1', 's-2'},
        );
        SubscriptionRecord row(
          String id,
          String name,
          Money amount, {
          String? next,
        }) => SubscriptionRecord(
          id: id,
          name: name,
          amount: amount,
          period: 'yearly',
          nextDate: next,
        );
        const told = 'finance_subscription:story:1';
        await port.put(
          _a,
          told,
          row(told, 'paper', const Money(990, 'TRY'), next: '2027-03-01'),
          create: true,
        );
        // No next day told: the saved one stays.
        await port.put(
          _a,
          's-1',
          row('s-1', 'gym', const Money(4000, 'TRY')),
          create: false,
        );
        for (final (id, money) in [
          ('s-1', const Money(1, 'EUR')),
          ('s-3', const Money(1, 'TRY')),
          ('s-b', const Money(1, 'TRY')),
        ]) {
          await expectLater(
            port.put(_a, id, row(id, 'x', money), create: false),
            throwsA(isA<FinanceStoryRowGone>()),
            reason: id,
          );
        }
        await port.amend(
          _a,
          's-2',
          row('s-2', 'loft', const Money(3050, 'TRY')),
        );
        final seen = {for (final s in await repo().getSubscriptions()) s.id: s};
        final s1 = seen['s-1']!;
        expect(
          (s1.amount, s1.period, s1.nextChargeDate),
          (40.0, 'yearly', '2027-01-10'),
        );
        expect((seen['s-2']!.title, seen['s-2']!.kind), ('loft', 'rent'));
        expect(seen[told]!.amount, 9.9);
        expect(seen['s-3']!.amount, 30.5);
        await port.remove(_a, 's-2');
        expect(
          [for (final s in await repo().getSubscriptions()) s.id],
          ['s-1', told, 's-3'],
        );
        await untouched();
      });

      test('the chat reads, adds and changes the same rows', () async {
        final goals = DriftFinanceGoalPort(db);
        final budgets = DriftFinanceBudgetPort(db);
        expect(
          {for (final g in await goals.goals(_a)) g.id},
          {_uuidA, 'finance_goal:story:1'},
        );
        await goals.put(
          _a,
          'finance_goal:story:2',
          const FinanceGoalRecord(
            id: 'finance_goal:story:2',
            name: 'trip',
            target: Money(200000, 'USD'),
          ),
          create: true,
        );
        await goals.put(
          _a,
          'finance_goal:story:1',
          const FinanceGoalRecord(
            id: 'finance_goal:story:1',
            name: 'car',
            target: Money(6000, 'TRY'),
          ),
          create: false,
        );
        await expectLater(
          goals.put(
            _a,
            'finance_goal:story:1',
            const FinanceGoalRecord(
              id: 'finance_goal:story:1',
              name: 'car',
              target: Money(1, 'EUR'),
            ),
            create: false,
          ),
          throwsA(isA<FinanceStoryRowGone>()),
        );
        await budgets.amend(
          _a,
          'b-2',
          const BudgetRecord(
            id: 'b-2',
            category: 'paper',
            limit: Money(4040, 'TRY'),
          ),
        );
        await budgets.remove(_a, 'b-1');
        // The screen shows what the chat wrote, under the chat's id.
        final seen = {for (final g in await repo().getGoals()) g.id: g};
        expect(seen['finance_goal:story:2']!.targetAmount, 2000);
        expect(seen['finance_goal:story:1']!.targetAmount, 60);
        expect(seen['finance_goal:story:1']!.currentAmount, 10.5);
        final left = (await repo().getBudgets()).single;
        expect(
          (left.id, left.category, left.monthlyLimit),
          ('b-2', 'paper', 40.4),
        );
        await untouched();
      });
    });
  }

  test('a write from before the handover is undone after it, in the store '
      'that counts now', () async {
    final start = await shown(_a);
    await repo().upsertBudget(id: 'b-1', category: 'rent', monthlyLimit: 1);
    final change = await lastJournal();
    final id = await repo().upsertGoal(name: 'late', targetAmount: 4);
    final add = await lastJournal();
    await moved(_a);
    signIn(_a);
    final old = await oldTables();
    expect((await repo().getGoals()).last.id, id);
    expect((await gate.undo(add, ownerRef: _a)).ok, isTrue);
    expect((await gate.undo(change, ownerRef: _a)).ok, isTrue);
    final now = await shown(_a);
    expect(now, start);
    expect(await oldTables(), old);
  });

  test('the mark counts, not the build: a build without the switch still '
      'finds what was written after the handover', () async {
    await moved(_a);
    signIn(_a);
    await repo().upsertGoal(name: 'new', targetAmount: 1);
    // Reading and writing never ask the switch: there is none here.
    expect(
      [for (final g in await repo().getGoals()) g.name],
      ['boat', 'car', 'new'],
    );
    signIn(_b);
    await repo().upsertGoal(name: 'b', targetAmount: 1);
    expect(await records(_b), isEmpty, reason: 'b was not handed over');
  });

  test('a field this version does not know stays with the record', () async {
    await moved(_a);
    signIn(_a);
    await db.customStatement(
      "UPDATE records SET payload = json_set(payload, '\$.later', 'x') "
      "WHERE source_ref LIKE '%b-1%'",
    );
    await repo().upsertBudget(id: 'b-1', category: 'rent', monthlyLimit: 2);
    final r = (await records(
      _a,
    )).singleWhere((x) => '${x['source_ref']}'.contains('b-1'));
    final payload = jsonDecode(r['payload']! as String) as Map;
    expect(payload['later'], 'x');
    expect(payload['monthlyLimit'] ?? payload['limit'], 2);
    expect(r['revision'], 2);
  });

  test('two same writes at one moment: the later change is later, also when '
      'the clock went back', () async {
    await moved(_a);
    final rows = SingleStoreRows(db, db.financeBudgets, nowMs: () => 1000);
    int at(List<Map<String, Object?>> l) =>
        l.singleWhere(
              (x) => '${x['source_ref']}'.contains('b-1'),
            )['updated_at']!
            as int;
    final first = at(await records(_a));
    await rows.update(
      _a,
      'b-1',
      const FinanceBudgetsCompanion(monthlyLimit: Value(3)),
    );
    expect(at(await records(_a)), greaterThan(first));
  });

  group('way back', () {
    test('before the first new write: the old store as it was, the copies '
        'gone, and a second handover is equal again', () async {
      final before = await shown(_a);
      await moved(_a);
      await moved(_b);
      final theirs = await records(_b);
      final back = await handover().rollback(_a, 'test', family: _family);
      expect(back.step, LegacyHandoverStep.rolledBack);
      // Only this family goes back: the other one stays with the records.
      expect(
        {for (final r in await records(_a)) r['form']},
        {'recurring_payment'},
      );
      expect(await records(_b), theirs);
      expect(await shown(_a), before);
      await repo().upsertGoal(id: _uuidA, name: 'ship', targetAmount: 2);
      final changed = await shown(_a);
      expect((await move(_a)).step, LegacyHandoverStep.switched);
      expect(await shown(_a), changed);
    });

    for (final (what, write) in <(String, Future<void> Function())>[
      ('an add', () => repo().upsertGoal(name: 'n', targetAmount: 1)),
      (
        'a change',
        () => repo().upsertBudget(id: 'b-1', category: 'rent', monthlyLimit: 2),
      ),
      ('a deletion', () => repo().deleteGoal(_uuidA)),
    ]) {
      test('after $what: refused, nothing is lost', () async {
        await moved(_a);
        signIn(_a);
        await write();
        final was = (await records(_a), await shown(_a));
        final back = await handover().rollback(_a, 'test', family: _family);
        expect(back.step, LegacyHandoverStep.refused);
        expect((await records(_a), await shown(_a)).toString(), '$was');
      });
    }
  });

  test('the export holds the rows once, as the screens show them; so does '
      'the PDF', () async {
    final dir = await Directory.systemTemp.createTemp('single_store_export');
    Hive.init(dir.path);
    addTearDown(() async {
      await Hive.close();
      await dir.delete(recursive: true);
    });
    Future<Uint8List> zip({bool owner = true}) => FullExportService(
      databases: {'app_database': db},
      appVersion: 'test',
      financeScope: owner ? FinanceExportOwnerScope.capture : null,
    ).buildZip();
    Object? file(Uint8List z, String name) => jsonDecode(
      utf8.decode(
        ZipDecoder().decodeBytes(z).findFile(name)!.content as List<int>,
      ),
    );
    int printed(Uint8List z, String word) => RegExp(
      RegExp.escape(word),
    ).allMatches(const RecordsPdfService().read(z).allText.join('\n')).length;
    signIn(_a);
    final before = await zip();
    await moved(_a);
    signIn(_a);
    final after = await zip();
    for (final t in ['finance_budgets', 'finance_goals', 'subscriptions']) {
      expect(file(after, 'db/$t.json'), file(before, 'db/$t.json'), reason: t);
    }
    for (final word in ['boat', 'books', 'attic']) {
      expect(printed(before, word), 1, reason: '$word before');
      expect(printed(after, word), 1, reason: '$word after');
    }
    await repo().upsertGoal(name: 'zither', targetAmount: 1);
    await repo().upsertGoal(id: _uuidA, name: 'ship', targetAmount: 1);
    final later = await zip();
    expect(printed(later, 'zither'), 1);
    expect(printed(later, 'ship'), 1);
    expect(printed(later, 'boat'), 0);
    // Without a finance owner the tables are empty: the records stay in.
    expect(printed(await zip(owner: false), 'zither'), 1);
    expect(
      jsonEncode(file(later, 'db/finance_goals.json')),
      isNot(contains('theirs')),
    );
  });

  test(
    'a row nobody named is in no file, before and after the handover',
    () async {
      final dir = await Directory.systemTemp.createTemp('single_store_unnamed');
      await HiveService.initForTesting(
        dir.path,
        cipher: HiveAesCipher(List.generate(32, (i) => (i * 5 + 3) % 256)),
      );
      addTearDown(() async {
        await Hive.close();
        await dir.delete(recursive: true);
      });
      await HiveService.writeAppMeta({'schemaVersion': 1});
      await goal('', 'g-unnamed', name: 'nobody');
      await budget('', 'b-unnamed', category: 'nobody');
      await recurring('', 's-unnamed', title: 'nobody');
      // The guest of this phone is the one who would be given bare rows.
      await goal(_guest, 'g-kite', name: 'zither');
      Future<List<String>> files() async {
        signIn(_guest);
        final z = ZipDecoder().decodeBytes(
          await FullExportService(
            databases: {'app_database': db},
            appVersion: 'test',
            financeScope: FinanceExportOwnerScope.capture,
          ).buildZip(),
        );
        return [
          for (final t in ['finance_budgets', 'finance_goals', 'subscriptions'])
            utf8.decode(z.findFile('db/$t.json')!.content as List<int>),
        ];
      }

      final before = await files();
      await moved(_guest);
      final after = await files();
      for (final f in [before, after]) {
        expect('$f', isNot(contains('nobody')));
        expect('zither'.allMatches('$f'), hasLength(1));
      }
    },
  );

  test('deleting an account takes its records, marks and old rows, nobody '
      'else\'s', () async {
    final dir = await Directory.systemTemp.createTemp('single_store_delete');
    await HiveService.initForTesting(
      dir.path,
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 5 + 3) % 256)),
    );
    addTearDown(() async {
      await Hive.close();
      await dir.delete(recursive: true);
    });
    await moved(_a);
    await moved(_b);
    final theirs = (await records(_b), await shown(_b));
    signIn(_a);
    await OwnedRows.deleteOf(db, ScopeService.currentScope());
    expect(await records(_a), isEmpty);
    expect(await SingleStoreMarks.isOn(db, _a, _family), isFalse);
    expect((await records(_b), await shown(_b)).toString(), '$theirs');
  });

  Set<String> filesWith(RegExp direct) => {
    for (final f in Directory('lib').listSync(recursive: true))
      if (f is File &&
          f.path.endsWith('.dart') &&
          !f.path.endsWith('.g.dart') &&
          !f.path.contains('l10n') &&
          direct.hasMatch(f.readAsStringSync()))
        f.path.replaceAll(r'\', '/'),
  };

  test('who touches the old tables: only the files named here', () {
    final direct = RegExp(
      r'\bfinance(Budgets|Goals)\b|finance_(budgets|goals)|'
      r"\b_?db\s*\.\s*subscriptions\b|'subscriptions'",
    );
    expect(filesWith(direct), {
      // Ask the mark first (this file's tests).
      'lib/features/finance/providers/finance_planning_providers.dart',
      'lib/data/story/finance_budget_store.dart',
      'lib/data/story/finance_goal_store.dart',
      'lib/data/story/finance_subscription_store.dart',
      'lib/core/services/routine_notification_service.dart',
      'lib/data/write_families/families_043.dart',
      // Listens for changes of the table and of the records.
      'lib/app/notices_follow.dart',
      // By the name of the table only: delete goes through the repository.
      'lib/app/di/found_record_delete.dart',
      // Search: a row that has a record is left out (WithOldRecords).
      'lib/data/sources/old_entries_search_source.dart',
      // The same word for something else: the plan bought in the store, and
      // the name of a count in an answer.
      'lib/core/services/premium_service.dart',
      'lib/application/story/kinds/subscription_kind.dart',
      // The schema, the forms, the PDF's words, the rows kept before the
      // step to schema 22.
      'lib/data/database/app_database.dart',
      'lib/domain/registry/record_forms.dart',
      'lib/core/export/records_pdf_kinds.dart',
      'lib/core/database/finance_rollback_point.dart',
    });
  });

  test('the same for things, services and reminders', () {
    expect(
      filesWith(
        RegExp(
          r'\b(physicalAssets|assetMaintenanceRecords|assetReminders)\b|'
          r'\b(physical_assets|asset_maintenance_records|asset_reminders)\b'
          r'(?!\.dart)',
        ),
      ),
      {
        // Ask the mark first (single_store_things_test.dart).
        'lib/data/repositories/thing_rows.dart',
        'lib/data/repositories/write/asset_writes.dart',
        'lib/data/repositories/write/asset_story_writes.dart',
        'lib/data/write_families/families_042.dart',
        // Listens for changes of the tables and of the records.
        'lib/app/notices_follow.dart',
        // By the name of the table only: delete goes through the repository.
        'lib/app/di/found_record_delete.dart',
        // Search: a row that has a record is left out (WithOldRecords).
        'lib/data/sources/old_entries_search_source.dart',
        // The schema, whose rows they are, the forms, the PDF's words.
        'lib/data/database/app_database.dart',
        'lib/data/database/owned_rows.dart',
        'lib/domain/registry/record_forms.dart',
        'lib/core/export/records_pdf_kinds.dart',
      },
    );
  });

  test('the same for goals, steps and runs of programs', () {
    expect(
      filesWith(
        RegExp(
          r'\b(longTermGoals|goalProgressLogs|programEnrollments)\b|'
          r'\b(long_term_goals|goal_progress_logs|program_enrollments)\b',
        ),
      ),
      {
        // Ask the mark first (single_store_life_plans_test.dart).
        'lib/data/repositories/life_plan_rows.dart',
        'lib/data/repositories/write/life_plan_story_writes.dart',
        'lib/data/repositories/write/life_write_repository_impl.dart',
        'lib/data/repositories/write/program_writes.dart',
        'lib/data/write_families/families_042.dart',
        'lib/data/write_families/families_084.dart',
        // Which rows of a guest have moved: the table and the records.
        'lib/core/services/moved_records.dart',
        // By the name of the table only: delete goes through the writers.
        'lib/app/di/found_record_delete.dart',
        // Search: a row that has a record is left out (WithOldRecords); the
        // words of a goal, in its row or its record.
        'lib/data/sources/old_entries_search_source.dart',
        'lib/core/search/old_row_words.dart',
        // The schema, whose rows they are, the forms, the PDF's words, the
        // check of the tables after an update of the schema.
        'lib/data/database/app_database.dart',
        'lib/data/database/owned_rows.dart',
        'lib/domain/registry/record_forms.dart',
        'lib/core/export/records_pdf_kinds.dart',
        'lib/core/migration/migration_verifier.dart',
      },
    );
  });
}
