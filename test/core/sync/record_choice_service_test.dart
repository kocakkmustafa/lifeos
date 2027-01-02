// L2-230: an open choice of a record that two phones wrote differently: what
// the screens get of it, the one tap that settles it, and what every total
// makes of a record that waits. Real databases, handover, gate and providers;
// invented values; the server is one in memory.
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/life_plan_binding.dart';
import 'package:lifeos/application/providers/clock_provider.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/sync/record_arrivals.dart';
import 'package:lifeos/data/repositories/record_choice_service.dart';
import 'package:lifeos/core/sync/record_sync_hook.dart';
import 'package:lifeos/core/sync/record_sync_switch.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/legacy_copy_sources.dart';
import 'package:lifeos/data/repositories/legacy_handover.dart';
import 'package:lifeos/data/repositories/single_store_rows.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/core/clock.dart';
import 'package:lifeos/domain/migration/legacy_copy_plan.dart';
import 'package:lifeos/domain/migration/legacy_kind_map.dart';
import 'package:lifeos/domain/registry/record_forms.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/record_rules.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/finance/providers/cashflow_scenario_providers.dart';
import 'package:lifeos/features/finance/providers/finance_dashboard_provider.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';

import '../../support/record_phones_fixture.dart';

/// Table → a row, and what each phone makes of it.
const _forms =
    <
      String,
      (Map<String, Object?>, Map<String, Object?>, Map<String, Object?>)
    >{
      'finance_budgets': (
        {'category': 'food', 'monthly_limit': 900.0, 'currency': 'TRY'},
        {'monthly_limit': 1000.0},
        {'monthly_limit': 1100.0},
      ),
      'finance_goals': (
        {
          'name': 'boat',
          'target_amount': 5000.0,
          'current_amount': 10.0,
          'monthly_contribution': 5.0,
          'currency': 'TRY',
        },
        {'current_amount': 250.0},
        {'current_amount': 300.0},
      ),
      'subscriptions': (
        {
          'title': 'music',
          'amount': 60.0,
          'period': 'monthly',
          'category': 'fun',
          'next_charge_date': '2026-09-13',
          'currency': 'TRY',
          'kind': 'subscription',
          'tx_type': 'expense',
        },
        {'amount': 70.0},
        {'amount': 80.0},
      ),
      'assets': (
        {
          'asset_name': 'gold',
          'asset_type': 'metal',
          'quantity': 2.0,
          'avg_price': 100.0,
        },
        {'quantity': 3.0},
        {'quantity': 4.0},
      ),
      'physical_assets': (
        {
          'name': 'car',
          'kind': 'vehicle',
          'currency': 'TRY',
          'mileage_km': 9000.0,
        },
        {'mileage_km': 9990.0},
        {'mileage_km': 9995.0},
      ),
      'asset_maintenance_records': (
        {'type': 'service', 'amount': 40.0, 'date': '2026-03-04'},
        {'amount': 45.0},
        {'amount': 50.0},
      ),
      'goal_progress_logs': (
        {'date': '2026-09-13', 'progress_percent': 10.0},
        {'progress_percent': 20.0},
        {'progress_percent': 30.0},
      ),
    };

/// A second row of the table that never waits.
const _other = <String, Map<String, Object?>>{
  'finance_budgets': {'category': 'books'},
};

const _parents = {
  'asset_maintenance_records': ('physical_assets', 'asset_id'),
  'goal_progress_logs': ('long_term_goals', 'goal_id'),
};

const _goal = {
  'horizon': '1Y',
  'title': 'garden',
  'description': '',
  'target_date': '',
  'linked_module': 'life',
  'milestones_json': '[]',
};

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

class _Row extends Insertable<DataClass> {
  _Row(this.columns);
  final Map<String, Object?> columns;
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) => {
    for (final e in columns.entries) e.key: Variable<Object>(e.value),
  };
}

extension on RecordPhone {
  SingleStoreRows<Table, DataClass> of(String table) => SingleStoreRows(
    db,
    db.allTables.firstWhere((t) => t.actualTableName == table)
        as TableInfo<Table, DataClass>,
    nowMs: () => now,
  );

  RecordChoiceService get choices => RecordChoiceService(db, nowMs: () => now);

  Future<void> handOver() async {
    for (final f in SingleStoreFamily.values) {
      final o = await LegacyHandover(db, enabled: true)
          .switchFamily(kPhonesOwner, f, [
            for (final t in db.allTables)
              if (legacyDriftEntry(t.actualTableName) case final e?
                  when e.outcome != LegacyOutcome.exempt)
                DriftTableCopySource(db, t.actualTableName, e),
            const _EmptyBrain('cells'),
            const _EmptyBrain('edges'),
          ]);
      expect(o.step, LegacyHandoverStep.switched, reason: o.reason);
    }
  }

  /// A row as an older version of the app kept it.
  Future<void> old(String table, String id, Map<String, Object?> row) async {
    if (_parents[table] case (final parent, _)?) {
      await old(
        parent,
        'parent',
        parent == 'long_term_goals' ? _goal : _forms[parent]!.$1,
      );
    }
    final whole = {
      'id': id,
      if (_parents[table] case (_, final column)?)
        column: 'parent'
      else
        'owner_ref': kPhonesOwner,
      ...row,
      'created_at': kPhonesStart ~/ 1000,
      'updated_at': kPhonesStart ~/ 1000,
    };
    await db.customStatement(
      'INSERT OR IGNORE INTO $table (${whole.keys.join(', ')}) '
      'VALUES (${List.filled(whole.length, '?').join(', ')})',
      [...whole.values],
    );
  }

  Future<void> change(String table, String id, Map<String, Object?> to) => of(
    table,
  ).update(kPhonesOwner, id, _Row({...to, 'updated_at': now ~/ 1000}));

  Future<Map<String, Object?>?> shows(String table, String id) async => {
    for (final r in await of(table).rawRows(kPhonesOwner))
      if (r['deleted_at'] == null) '${r['id']}': r,
  }[id];
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  TestWidgetsFlutterBinding.ensureInitialized();
  late RecordPhones home;
  late RecordPhone a, b;

  setUp(() async {
    RecordSyncSwitch.debugOverride = true;
    home = RecordPhones(forms: RecordSyncSwitch.formsWithChoices);
    await home.start();
    a = home.phone('a');
    b = home.phone('b');
  });
  tearDown(() async {
    JournaledWriters.current = null;
    RecordSyncSwitch.debugOverride = null;
    RecordSyncHook.storeOf = null;
    await home.stop();
  });

  /// The app runs on [p] now.
  void on(RecordPhone p) => JournaledWriters.current = DriftJournaledWriter(
    p.db,
    families: writeFamilies(p.db, extra: lifePlanFamilies(p.db)),
  );

  Future<OpenChoices> open(RecordPhone p) => p.choices.of(kPhonesOwner);

  /// Row 'x' of [table], known to both phones, then written by both apart.
  Future<String> apart(String table) async {
    final (row, mine, other) = _forms[table]!;
    for (final p in [a, b]) {
      await p.old(table, 'x', row);
      await p.handOver();
    }
    await home.settle();
    home.now += 60000;
    await a.change(table, 'x', mine);
    home.now += 60000;
    await b.change(table, 'x', other);
    home.now += 60000;
    await home.settle();
    return recordFormOfTable(table)!.form;
  }

  /// Row 'x' of [table] that the two phones always held differently, and a
  /// plain row 'y' beside it.
  Future<void> neverAlike(String table) async {
    final (row, mine, other) = _forms[table]!;
    for (final (p, own) in [(a, mine), (b, other)]) {
      await p.old(table, 'x', {...row, ...own});
      await p.old(table, 'y', {...row, ...?_other[table]});
      await p.handOver();
    }
    await home.settle();
  }

  test('the forms here are those that can wait for a choice', () {
    expect(
      {for (final t in _forms.keys) recordFormOfTable(t)!.form},
      {
        for (final f in RecordSyncSwitch.formsWithChoices)
          if (recordSyncFormOf(f)!.rule == RecordRule.value) f,
      },
    );
  });

  for (final table in _forms.keys) {
    final changed = _forms[table]!.$3.keys.single;
    test('$table: one tap settles it on both phones, and is undone', () async {
      final form = await apart(table);
      for (final p in [a, b]) {
        final choices = await open(p);
        expect(choices.of(form, 'x'), hasLength(1), reason: p.name);
        expect(choices.leftOut(form), isEmpty);
        expect(choices.totalsOf(form).waiting, 1);
        expect(choices.totalsOf(form, only: {'y'}).waiting, 0);
        // The row holds the last common value meanwhile.
        expect(
          (await p.shows(table, 'x'))![changed],
          _forms[table]!.$1[changed],
        );
      }
      on(a);
      final choice = (await open(a)).of(form, 'x').single;
      final told = recordArrivals.value;
      home.now += 60000;
      expect(await a.choices.pick(choice, 1), isTrue);
      expect(recordArrivals.value, told + 1);
      expect((await open(a)).isEmpty, isTrue);
      final taken = (await a.shows(table, 'x'))![changed];
      expect([
        _forms[table]!.$2[changed],
        _forms[table]!.$3[changed],
      ], contains(taken));
      await home.settle();
      expect((await open(b)).isEmpty, isTrue);
      expect((await b.shows(table, 'x'))![changed], taken);
      // One journaled write, like every other.
      final journal = await a.db.select(a.db.writeJournals).get();
      home.now += 60000;
      final undone = await JournaledWriters.current!.undo(
        journal.last.journalId,
        ownerRef: kPhonesOwner,
      );
      expect(undone.ok, isTrue);
      await home.settle();
      final back = (await a.shows(table, 'x'))![changed];
      expect(back, _forms[table]!.$1[changed]);
      expect((await b.shows(table, 'x'))![changed], back);
    });
  }

  test('an edit settles it too', () async {
    final form = await apart('finance_goals');
    home.now += 60000;
    await a.change('finance_goals', 'x', {'current_amount': 777.0});
    expect((await open(a)).of(form, 'x'), isEmpty);
    await home.settle();
    expect((await open(b)).isEmpty, isTrue);
    expect((await b.shows('finance_goals', 'x'))!['current_amount'], 777.0);
  });

  test(
    'deleted or settled while the strip was open: nothing is written',
    () async {
      final form = await apart('finance_goals');
      on(a);
      final shown = (await open(a)).of(form, 'x').single;
      await a.change('finance_goals', 'x', {'deleted_at': a.now ~/ 1000});
      expect((await open(a)).isEmpty, isTrue);
      final told = recordArrivals.value;
      expect(await a.choices.pick(shown, 0), isFalse);
      expect(await a.shows('finance_goals', 'x'), isNull);
      on(b);
      final there = (await open(b)).of(form, 'x').single;
      expect(await b.choices.pick(there, 0), isTrue);
      expect(await b.choices.pick(there, 1), isFalse);
      expect(recordArrivals.value, told + 1);
      expect(await a.db.select(a.db.writeJournals).get(), isEmpty);
      expect(await b.db.select(b.db.writeJournals).get(), hasLength(1));
    },
  );

  test('two phones that take different values end equal', () async {
    final form = await apart('finance_budgets');
    for (final (p, i) in [(a, 0), (b, 1)]) {
      on(p);
      home.now += 60000;
      final choice = (await open(p)).of(form, 'x').single;
      expect(await p.choices.pick(choice, i), isTrue);
    }
    await home.settle();
    expect(
      await a.shows('finance_budgets', 'x'),
      await b.shows('finance_budgets', 'x'),
    );
    expect(
      (await open(a)).of(form, 'x').length,
      (await open(b)).of(form, 'x').length,
    );
  });

  test('without the sync of records nothing is asked', () async {
    final form = await apart('finance_goals');
    final shown = (await open(a)).of(form, 'x').single;
    RecordSyncSwitch.debugOverride = null;
    on(a);
    expect((await open(a)).isEmpty, isTrue);
    expect(await a.choices.pick(shown, 1), isFalse);
    expect(await a.db.select(a.db.writeJournals).get(), isEmpty);
  });

  group('totals', () {
    ProviderContainer app(RecordPhone p) {
      final c = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(p.db),
          clockProvider.overrideWithValue(
            FixedClock(DateTime.fromMillisecondsSinceEpoch(p.now)),
          ),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    Future<T> read<T>(ProviderContainer c, FutureProvider<T> p) async {
      final sub = c.listen(p, (_, _) {});
      addTearDown(sub.close);
      return c.read(p.future);
    }

    test('a budget, goal, payment and holding without a common value stay '
        'out, and count once it was chosen', () async {
      for (final (p, i) in [(a, 1), (b, 2)]) {
        for (final t in [
          'finance_budgets',
          'finance_goals',
          'subscriptions',
          'assets',
        ]) {
          final (row, mine, other) = _forms[t]!;
          await p.old(t, 'x', {...row, ...i == 1 ? mine : other});
          await p.old(t, 'y', {...row, ...?_other[t]});
        }
        await p.handOver();
      }
      await home.settle();
      on(a);
      final c = app(a);
      Future<Set<String>> counted() async => {
        for (final r in await read(c, budgetsProvider))
          if (r.counted) 'budget ${r.id}',
        for (final r in await read(c, goalsProvider))
          if (r.counted) 'goal ${r.id}',
        for (final r in await read(c, subscriptionsProvider))
          if (r.counted) 'payment ${r.id}',
        for (final r in await read(c, dueSubscriptionsProvider)) 'due ${r.id}',
        for (final r in await read(c, assetsProvider))
          if (r.counted) 'holding ${r.id}',
      };
      expect(await counted(), {
        'budget y',
        'goal y',
        'payment y',
        'due y',
        'holding y',
      });
      expect(await read(c, budgetsProvider), hasLength(2));
      expect(await read(c, netWorthProvider), 200);
      expect((await read(c, financeDashboardVMProvider)).netWorth, 200);
      final flow = await read(c, cashflowScenario30Provider);
      expect(flow.unmappedIds, contains('x'));

      final holding = (await open(a)).of('finance_holding', 'x').single;
      expect(holding.common, isNull);
      expect(await a.choices.pick(holding, 0), isTrue);
      final taken = (await a.shows('assets', 'x'))!['quantity']! as double;
      await pumpEventQueue();
      expect(await read(c, netWorthProvider), 200 + taken * 100);
      expect(await counted(), contains('holding x'));
    });

    test('with a common value that one counts', () async {
      await apart('assets');
      expect(await read(app(a), netWorthProvider), 200);
      expect((await read(app(a), assetsProvider)).single.counted, isTrue);
    });

    test('a distance that waits makes nothing due', () async {
      final (row, mine, other) = _forms['physical_assets']!;
      for (final (p, own) in [(a, mine), (b, other)]) {
        for (final id in ['x', 'y']) {
          await p.old('physical_assets', id, {...row, if (id == 'x') ...own});
          await p.db.customStatement(
            'INSERT INTO asset_reminders (id, asset_id, kind, title, '
            "due_mileage_km, created_at, updated_at) VALUES ('r$id', '$id', "
            "'custom', 'oil', 8000, 1700000000, 1700000000)",
          );
        }
        await p.handOver();
      }
      await home.settle();
      final due = await read(app(a), assetDueItemsProvider);
      expect({for (final d in due) d.assetId}, {'y'});
    });

    test('off: every row counts and no choice is looked for', () async {
      await neverAlike('assets');
      RecordSyncSwitch.debugOverride = null;
      final c = app(a);
      expect((await read(c, assetsProvider)).every((r) => r.counted), isTrue);
      expect(c.exists(openChoicesProvider), isFalse);
    });
  });

  test('what a sync run brought is read again by who shows it', () async {
    final before = recordArrivals.value;
    await a.handOver();
    await b.handOver();
    final engine = a.engine();
    await engine.run();
    expect(engine.rowsChanged, isFalse);
    await b
        .of('finance_goals')
        .insert(
          kPhonesOwner,
          _Row({
            'id': 'x',
            'owner_ref': kPhonesOwner,
            ..._forms['finance_goals']!.$1,
            'created_at': b.now ~/ 1000,
            'updated_at': b.now ~/ 1000,
          }),
        );
    await b.sync();
    final next = a.engine();
    await next.run();
    expect(next.rowsChanged, isTrue);
    expect(recordArrivals.value, before);
  });
}
