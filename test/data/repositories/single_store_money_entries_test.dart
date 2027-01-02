// L2-229: a money entry (income, expense, saving, investment) in one store.
// For an owner without a mark everything is as before: each entry stands in
// the table of movements and in the box of the day's list. After the handover
// both read one record, every writer writes only it, and table and box are
// not written any more. Real database, real gate, real boxes, the providers
// of the app; invented values only.
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/account_rows_follow.dart';
import 'package:lifeos/app/di/found_record_delete.dart';
import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/app/di/search_index_provider.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/core/export/records_pdf_service.dart';
import 'package:lifeos/core/search/old_record_search.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/finance_entry_write_lock.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/data/repositories/legacy_handover.dart';
import 'package:lifeos/data/repositories/money_entry_rows.dart';
import 'package:lifeos/data/repositories/single_store_rows.dart';
import 'package:lifeos/data/sources/saved_movements.dart';
import 'package:lifeos/domain/capture/saved_record_change.dart';
import 'package:lifeos/domain/compute/import_model.dart';
import 'package:lifeos/domain/registry/record_forms.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/finance/data/finance_bridge_journal.dart';
import 'package:lifeos/features/finance/data/finance_export_owner_scope.dart';
import 'package:lifeos/features/finance/data/finance_owner_purge.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/domain/finance_entry_service.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';
import 'package:lifeos/features/finance/domain/providers/money_days_provider.dart';
import 'package:lifeos/features/finance/domain/recurring_service.dart';
import 'package:lifeos/features/finance/providers/cashflow_scenario_providers.dart';
import 'package:lifeos/features/finance/providers/finance_a_providers.dart';
import 'package:lifeos/features/finance/providers/finance_dashboard_provider.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/import/domain/import_apply_service.dart';
import 'package:lifeos/features/import/domain/import_providers.dart';
import 'package:lifeos/features/today/domain/capture_record_eraser.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/di/story_binding_harness.dart';
import '../../support/money_entries_handover.dart';

const _a = 'acct:user-a', _b = 'acct:user-b', _guest = 'guest';
const _family = SingleStoreFamily.moneyEntries;
const _uuid = '11111111-1111-4111-8111-111111111111';
const _boxName = 'finance_daily_entries';

class _NoReminders extends Fake implements RoutineNotificationService {
  @override
  Future<bool> cancel(String routineId) async => true;
  @override
  Future<void> rehydrateAll() async {}
}

String _iso(DateTime d) =>
    '${d.year}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}';

/// Dart files of the app without generated ones, by path.
final _sources = {
  for (final f in Directory('lib').listSync(recursive: true))
    if (f is File &&
        f.path.endsWith('.dart') &&
        !f.path.endsWith('.g.dart') &&
        !f.path.contains('l10n'))
      f.path.replaceAll(r'\', '/'): f.readAsStringSync(),
};

Set<String> _naming(RegExp word) => {
  for (final MapEntry(key: path, value: text) in _sources.entries)
    if (word.hasMatch(text)) path,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('who touches the two old stores: only the files named here', () {
    test('the table of movements', () {
      expect(
        _naming(
          RegExp(
            r'\bfinanceTransactions\s*[,;)\.\]]|\bFinanceTransactionsCompanion\b|'
            r'\$FinanceTransactionsTable\b|\bclass FinanceTransactions\b|'
            "['\"`\\s]finance_transactions\\b",
          ),
        ),
        {
          // The one place that asks the mark for it.
          'lib/data/repositories/money_entry_rows.dart',
          // The handover itself and what it reads.
          'lib/data/repositories/legacy_handover.dart',
          'lib/data/repositories/money_entry_handover.dart',
          // Name its columns or its kind and write through MoneyEntryRows.
          'lib/data/repositories/write/day_writes.dart',
          'lib/data/repositories/write/finance_saved_movement_store.dart',
          'lib/data/repositories/write/finance_story_expense_store.dart',
          'lib/data/repositories/write/finance_write_repository_impl.dart',
          'lib/data/write_families/families_043.dart',
          // Of a handed-over owner only the rows without a named owner.
          'lib/data/sources/saved_movements.dart',
          // Search: no old money row of a handed-over owner.
          'lib/data/sources/old_entries_search_source.dart',
          'lib/core/search/old_record_search.dart',
          // Hands a whole entry to the writer of the day's entries.
          'lib/features/today/domain/ai_entry_apply_service.dart',
          // By the name only: the copy, the list of searched tables; the
          // delete goes through the repository.
          'lib/app/di/found_record_delete.dart',
          'lib/data/repositories/legacy_copy_sources.dart',
          'lib/data/sources/old_tables_search_source.dart',
          // Turn a movement into a row and back; open nothing.
          'lib/data/mappers/finance/finance_mappers.dart',
          // The schema, the forms, the map, the copy, the PDF, the rows kept
          // before the step to schema 22.
          'lib/data/database/app_database.dart',
          'lib/data/database/tables/finance_tables.dart',
          'lib/domain/registry/record_forms.dart',
          'lib/domain/migration/legacy_record_convert.dart',
          'lib/core/export/records_pdf_kinds.dart',
          'lib/core/export/records_pdf_service.dart',
          'lib/core/database/finance_rollback_point.dart',
        },
      );
    });

    test('the box of the day\'s list', () {
      expect(
        _naming(RegExp('finance_daily_entries|FinanceRepository.entriesBox')),
        {
          // Asks the mark before each reading and writing.
          'lib/features/finance/data/repositories/finance_repository.dart',
          'lib/data/repositories/money_entry_handover.dart',
          // Erases, opens, exports, prints, maps and copies it.
          'lib/features/finance/data/finance_owner_purge.dart',
          'lib/core/storage/hive_service.dart',
          'lib/core/export/full_export_service.dart',
          'lib/core/export/records_pdf_kinds.dart',
          'lib/domain/migration/legacy_kind_map.dart',
          'lib/domain/migration/legacy_record_convert.dart',
          'lib/data/repositories/legacy_hold_erasure.dart',
          // In a comment.
          'lib/data/repositories/money_entry_rows.dart',
          'lib/data/sources/old_entries_search_source.dart',
        },
      );
    });

    test('nobody makes a day\'s list that knows only the box', () {
      final made = RegExp(r'\bFinanceRepository\(([^)]*)');
      for (final MapEntry(key: path, value: text) in _sources.entries) {
        for (final m in made.allMatches(text)) {
          if (path.endsWith('/finance_repository.dart')) continue;
          expect(m[1], contains('money:'), reason: path);
        }
      }
    });
  });

  final h = StoryBindingHarness();
  late AppDatabase db;
  late BrainDatabase brain;
  late BrainStore store;
  late String start;

  final day = DateTime(2026, 11, 3), next = DateTime(2026, 11, 4);
  DateTime today() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  void signIn(String owner) => ScopeService.setCurrentUserId(
    owner == _guest ? null : owner.substring('acct:'.length),
  );

  Box<Map> box() => Hive.box<Map>(_boxName);

  Future<List<Map<String, Object?>>> all(String sql) async => [
    for (final r in await db.customSelect(sql).get()) r.data,
  ];

  /// Both old stores, to the last byte.
  Future<String> oldStores() async => jsonEncode([
    await all('SELECT * FROM finance_transactions ORDER BY rowid'),
    {for (final k in box().keys) '$k': '${box().get(k)}'},
  ]);

  Future<List<Map<String, Object?>>> records([String? owner]) => all(
    'SELECT * FROM records '
    '${owner == null ? '' : "WHERE owner_ref = '$owner' "}ORDER BY rowid',
  );

  Future<String> lastJournal() async =>
      (await all(
            'SELECT journal_id FROM write_journals ORDER BY ts DESC, rowid '
            'DESC LIMIT 1',
          )).single['journal_id']!
          as String;

  const made = 1700000000;

  Future<void> inTable(
    String owner,
    String id, {
    DateTime? on,
    String type = 'expense',
    double amount = 12.34,
    String category = 'food',
    String note = '',
    int created = made,
    int? deleted,
  }) => db.customStatement(
    'INSERT INTO finance_transactions (owner_ref, id, date, type, amount, '
    'category, note, created_at, updated_at, deleted_at) '
    'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
    [
      owner,
      id,
      _iso(on ?? day),
      type,
      amount,
      category,
      note,
      created,
      created,
      deleted,
    ],
  );

  Future<void> inBox(
    String owner,
    String id, {
    DateTime? on,
    String type = 'expense',
    double amount = 12.34,
    String? category = 'food',
    String? note,
    String? asset,
    int created = made,
    Map<String, Object?> also = const {},
  }) => box().put(
    id,
    FinanceOwnerEnvelope.stamp({
      ...DailyFinanceEntry(
        id: id,
        date: on ?? day,
        type: type,
        amount: amount,
        category: category,
        note: note,
        targetAssetId: asset,
        createdAt: DateTime.fromMillisecondsSinceEpoch(created * 1000),
      ).toJson(),
      ...also,
    }, owner),
  );

  /// One entry as every writer of today leaves it: in both.
  Future<void> both(
    String owner,
    String id, {
    DateTime? on,
    String type = 'expense',
    double amount = 12.34,
    String category = 'food',
    String note = '',
    String? asset,
    int created = made,
  }) async {
    await inTable(
      owner,
      id,
      on: on,
      type: type,
      amount: amount,
      category: category,
      note: note,
      created: created,
    );
    await inBox(
      owner,
      id,
      on: on,
      type: type,
      amount: amount,
      category: category,
      note: note.isEmpty ? null : note,
      asset: asset,
      created: created,
    );
  }

  ProviderContainer app() {
    final c = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        brainStoreProvider.overrideWithValue(store),
        searchIndexProvider.overrideWithValue(
          SearchIndex(
            WithOldRecords(
              DatabaseSearchRecordSource(db),
              old: () => OldRecordSearch.of(db),
            ),
          ),
        ),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  Future<Set<String>> listed(DateTime d) async {
    final list = app().read(financeRepoProvider);
    await list.ensureBoxOpen();
    return {for (final e in await list.entriesOn(d)) e.id};
  }

  Future<Set<String>> moving(String owner, DateTime d) async => {
    for (final t in await MoneyEntryRows(
      db,
    ).movements(owner, from: _iso(d), to: _iso(d)))
      t.id,
  };

  /// What every screen with money shows [owner], to the last digit.
  Future<String> shown(String owner) async {
    signIn(owner);
    final c = app();
    final list = c.read(financeRepoProvider);
    await list.ensureBoxOpen();
    final repo = c.read(financePlanningRepoProvider);
    final out = <Object?>[];
    for (final d in {day, next, today()}) {
      await c.read(financeEntriesProvider(d).notifier).ready;
      final s = c.read(financeSummaryProvider(d));
      final now = c.read(financeEntriesProvider(d));
      out.addAll([
        '--- ${d == today() ? 'today' : _iso(d)}',
        for (final l in [await list.entriesOn(d), now])
          for (final e in l)
            (
              e.id,
              _iso(e.date),
              e.type,
              e.amount,
              e.category ?? 'general',
              e.targetAssetId,
              e.note ?? '',
              e.createdAt.millisecondsSinceEpoch ~/ 1000,
            ),
        (s.dailyIncome, s.dailyExpense, s.dailySavings, s.dailyNet),
        for (final t in await repo.getTransactionsForDate(_iso(d)))
          (t.id, t.date, t.type, t.amount, t.category, t.note, t.createdAt),
        for (final t
            in await c
                  .read(financeReadRepositoryProvider)
                  .getTransactionsForDate(_iso(d))
              // Read without an order: an undone deletion comes last there.
              ..sort((x, y) => x.id.compareTo(y.id)))
          (t.id, t.type, t.amount, t.category, t.note),
        for (final r in await SavedMovementsOn(
          db,
          currency: (_) async => 'USD',
        )(owner, _iso(d)))
          (r.recordId, r.summary),
      ]);
    }
    for (final m in {day, today()}) {
      final ym = _iso(m).substring(0, 7);
      final s = await c.read(financeMonthSummaryProvider(m).future);
      out.addAll([
        await repo.monthlyCategoryActuals(ym),
        await repo.monthlyIncomeTotal(ym),
        await repo.expenseTotalsBetween('$ym-01', '$ym-31'),
        (s.income, s.expense),
        for (final t in await c.read(
          financeMonthTransactionsProvider(m).future,
        ))
          (t.id, t.amount),
      ]);
    }
    final week = await c.read(weeklyReflectionProvider.future);
    final dashboard = await c.read(financeDashboardVMProvider.future);
    out.addAll([
      (week.total, week.topCategory),
      for (final b in await c.read(budgetsProvider.future))
        (b.category, b.limit, b.actual),
      await c.read(monthlyIncomeProvider.future),
      for (final t in await c.read(todayTransactionsProvider.future)) t.id,
      for (final e in await c.read(cashflowHistoryEntriesProvider.future))
        (e.id, e.amount),
      dashboard.netWorth,
    ]);
    return out.join('\n');
  }

  Future<Set<String>> days(String owner) async {
    signIn(owner);
    return (await app().read(moneyDaysProvider.future)).days ??
        {
          for (final raw in box().values)
            if (FinanceOwnerEnvelope.owns(raw, owner))
              (raw['date'] as String).substring(0, 10),
        };
  }

  Future<LegacyHandoverOutcome> back(String owner) => LegacyHandover(
    db,
    enabled: true,
  ).rollback(owner, 'test', family: _family);

  Future<void> cutting(String cut, Future<void> Function() body) async {
    await db.customStatement(
      "CREATE TRIGGER cut BEFORE $cut BEGIN SELECT RAISE(ABORT, 'cut'); END",
    );
    try {
      await body();
    } finally {
      await db.customStatement('DROP TRIGGER cut');
    }
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await h.setUp();
    db = h.db;
    RecordErasureHook.locker = recordEraseLocker;
    brain = BrainDatabase(NativeDatabase.memory());
    store = BrainStore(
      repository: DriftBrainRepository(brain),
      index: DriftSemanticIndex(brain),
      erase: brain.eraseAll,
      legacyClaimant: (o) => o,
    );
    await app().read(financeRepoProvider).ensureBoxOpen();
    await FinanceBridgeJournal().follows(FinanceOwner.capture());
    signIn(_a);
    await AccountRowsFollow(db, _NoReminders()).run();
    await both(_a, _uuid, note: 'bread', amount: 12.34);
    await both(
      _a,
      'e-pay',
      type: 'income',
      category: 'pay',
      amount: 1000.1,
      note: 'wages',
      created: made + 3,
    );
    await both(
      _a,
      'e-inv',
      type: 'investment_allocation',
      category: 'general',
      amount: 50,
      asset: 'holding-1',
      created: made - 9,
    );
    await both(_a, 'e-save', type: 'savings', amount: 0.3, on: next);
    await both(_a, 'e-now', amount: 7.7, on: today(), note: 'lunch');
    await inTable(_a, 'e-gone', note: 'gone', deleted: made + 9);
    await both(_b, 'e-b', note: 'theirs', amount: 3.3);
    await both(_guest, 'e-g', note: 'guests', amount: 4.4);
    await inTable('', 'e-old', note: 'nobody', amount: 99);
    await box().put('e-old', {
      'id': 'e-old',
      'date': day.toIso8601String(),
      'type': 'expense',
      'amount': 99.0,
    });
    await db
        .into(db.financeBudgets)
        .insert(
          FinanceBudgetsCompanion.insert(
            id: 'b-1',
            ownerRef: const Value(_a),
            category: 'food',
            monthlyLimit: 100,
            createdAt: h.now,
            updatedAt: h.now,
          ),
        );
    start = await oldStores();
  });

  tearDown(() async {
    RecordErasureHook.locker = null;
    await store.close();
    await brain.close();
    await h.tearDown();
  });

  group('handover', () {
    test('each owner sees the same entries, sums and days before and after; '
        'the old stores are not touched; what had no owner goes to '
        'nobody', () async {
      final owners = [_a, _b, _guest];
      final before = {for (final o in owners) o: await shown(o)};
      final dated = {for (final o in owners) o: await days(o)};
      expect(before[_a], contains('1000.1'));
      expect(before[_a], contains('holding-1'));
      for (final o in owners) {
        await moneyEntriesMoved(db, [o]);
        for (final other in owners) {
          expect(await shown(other), before[other], reason: '$o: $other');
          expect(await days(other), dated[other], reason: '$o: $other');
        }
      }
      expect(await oldStores(), start);
      final mine = await records(_a);
      expect({for (final r in mine) r['form']}, {'finance_entry'});
      // One for each, though each stood twice.
      expect(mine, hasLength(6));
      expect(mine.where((r) => r['deleted'] == 1), hasLength(1));
      expect('${await records()}', isNot(contains('nobody')));
    });

    test('switched off nothing moves', () async {
      final o = await handOverMoneyEntries(db, _a, enabled: false);
      expect(o.step, LegacyHandoverStep.refused);
      expect(await records(), isEmpty);
      expect(await oldStores(), start);
    });

    // Every state the two old stores can be in. [why]: null = handed over
    // with the same sums; else refused whole, and the reason.
    final states =
        <
          ({
            String what,
            Future<void> Function() make,
            String? why,
            Future<void> Function()? finish,
          })
        >[
          (
            what: 'in both, equal',
            make: () => both(_a, 'x', note: 'apple'),
            why: null,
            finish: null,
          ),
          (
            what: 'only in the table',
            make: () => inTable(_a, 'x', note: 'apple'),
            why: null,
            finish: null,
          ),
          (
            what: 'only in the box',
            make: () => inBox(_a, 'x', note: 'apple', category: null),
            why: null,
            finish: null,
          ),
          (
            what: 'no category in the box, the general one in the table',
            make: () async {
              await inTable(_a, 'x', category: 'general');
              await inBox(_a, 'x', category: null);
            },
            why: null,
            finish: null,
          ),
          for (final (field, make) in <(String, Future<void> Function())>[
            ('day', () => inBox(_a, 'x', on: next)),
            ('type', () => inBox(_a, 'x', type: 'income')),
            ('amount', () => inBox(_a, 'x', amount: 12.35)),
            ('category', () => inBox(_a, 'x', category: 'fun')),
            ('note', () => inBox(_a, 'x', note: 'pear')),
          ])
            (
              what: 'in both, another $field',
              make: () async {
                await inTable(_a, 'x');
                await make();
              },
              why: 'differs from its movement: $field',
              finish: null,
            ),
          (
            what: 'deleted in the table, standing in the box',
            make: () async {
              await inTable(_a, 'x', deleted: made + 1);
              await inBox(_a, 'x');
            },
            why: 'its movement is deleted',
            finish: () => app().read(financeRepoProvider).deleteEntry('x'),
          ),
          (
            what: 'deleted in both',
            make: () => inTable(_a, 'x', deleted: made + 1),
            why: null,
            finish: null,
          ),
          (
            what: 'a row of a file only in the table, its day not opened yet',
            make: () => inTable(_a, 'imp-run-1:0'),
            why: 'same sums once the day was opened',
            finish: null,
          ),
          (
            what: 'a row of a file only in the box: the file was taken back',
            make: () => inBox(_a, 'imp-run-1:0'),
            why: 'its movement was taken back',
            finish: () =>
                app().read(financeRepoProvider).deleteEntry('imp-run-1:0'),
          ),
          (
            what: 'a spending of its day that is not added yet',
            make: () => FinanceBridgeJournal().begin(
              mutationId: _uuid,
              owner: FinanceOwner.capture(),
              amount: 12.34,
              day: day,
            ),
            why: 'not finished',
            finish: () =>
                FinanceBridgeJournal().remove(_uuid, FinanceOwner.capture()),
          ),
          (
            what: 'a cut import',
            make: () =>
                FinanceBridgeJournal().beginImport('r', FinanceOwner.capture()),
            why: 'not finished',
            finish: () =>
                FinanceBridgeJournal().endImport('r', FinanceOwner.capture()),
          ),
          (
            what: 'an entry of the form that was cut between the two stores',
            make: () async {
              final c = app();
              final intent = c
                  .read(financeEntryServiceProvider)
                  .beginManual(type: 'expense', amount: 5, date: day);
              await FinanceEntryWriteLock.run(
                intent.id,
                (t) => c.read(financeRepoProvider).prepareManual(intent, t),
              );
            },
            why: 'a manual entry that is not finished',
            finish: () async {
              final s = app().read(financeEntryServiceProvider);
              await s.resumeManual((await s.pendingManual()).single.id);
            },
          ),
          (
            what: 'a box row that cannot be read',
            make: () => inBox(_a, 'x', also: {'amount': 'much'}),
            why: 'not readable',
            finish: null,
          ),
          (
            what: 'a table row that cannot be read',
            make: () => inTable(_a, 'x', created: -5),
            why: '',
            finish: null,
          ),
        ];
    for (final s in states) {
      test('from: ${s.what}', () async {
        signIn(_a);
        await s.make();
        final c = app();
        if (s.why == 'same sums once the day was opened') {
          // The list takes the row when its day is read; so here first.
          await c.read(financeImportMirrorProvider)!.mirrorDay(day);
          await box().delete('imp-run-1:0');
          final movements = await MoneyEntryRows(db).movements(_a);
          await moneyEntriesMoved(db, [_a]);
          expect(await listed(day), contains('imp-run-1:0'));
          expect(
            {for (final t in await MoneyEntryRows(db).movements(_a)) t.id},
            {for (final t in movements) t.id},
          );
          return;
        }
        final before = await shown(_a);
        final was = await oldStores();
        if (s.why case final why?) {
          final o = await handOverMoneyEntries(db, _a);
          expect(o.step, LegacyHandoverStep.refused, reason: o.reason);
          expect(o.reason, contains(why));
          for (final word in ['bread', 'apple', 'pear', 'much', '12.3']) {
            expect(o.reason, isNot(contains(word)), reason: 'no value');
          }
          expect(await records(), isEmpty);
          expect(await SingleStoreMarks.isOn(db, _a, _family), isFalse);
          expect(await shown(_a), before);
          expect(await oldStores(), was);
          // Nobody else waits for it.
          await moneyEntriesMoved(db, [_b, _guest]);
          signIn(_a);
          final finish = s.finish;
          if (finish == null) return;
          await finish();
        }
        final due = await shown(_a);
        await moneyEntriesMoved(db, [_a]);
        expect(await shown(_a), due);
      });
    }

    test('an entry that stood in one list stays in that one, until it is '
        'written whole again', () async {
      await inTable(_a, 't', note: 'table');
      await inBox(_a, 'b', note: 'box', asset: 'holding-2');
      await moneyEntriesMoved(db, [_a]);
      signIn(_a);
      expect(await listed(day), containsAll(['b', _uuid]));
      expect(await listed(day), isNot(contains('t')));
      expect(await moving(_a, day), containsAll(['t', _uuid]));
      expect(await moving(_a, day), isNot(contains('b')));
      // The delete of the day's list takes the one only it has, and its undo
      // brings it back there.
      await app()
          .read(financeWriteRepositoryProvider)
          .softDeleteTransaction('b');
      expect(await listed(day), isNot(contains('b')));
      final u = await JournaledWriters.current!.undo(
        await lastJournal(),
        ownerRef: _a,
      );
      expect(u.ok, isTrue, reason: '$u');
      expect(await listed(day), contains('b'));
      expect(await moving(_a, day), isNot(contains('b')));
    });

    test('a writer that has begun is waited for, one that comes later writes '
        'the record', () async {
      signIn(_a);
      await FinanceEntryWriteLock.run('any', (_) async {
        final o = await handOverMoneyEntries(db, _a);
        expect(o.step, LegacyHandoverStep.refused);
        expect(o.reason, contains('being written'));
      });
      await moneyEntriesMoved(db, [_a]);
    });

    test('a cut at each step leaves all as it was; the next try is '
        'whole', () async {
      final before = await shown(_a);
      for (final cut in [
        "INSERT ON records WHEN NEW.source_ref LIKE '%$_uuid%'",
        "INSERT ON records WHEN NEW.source_ref LIKE '%e-gone%'",
        "INSERT ON legacy_copy_runs WHEN NEW.name = 'on'",
      ]) {
        await cutting(
          cut,
          () => expectLater(
            handOverMoneyEntries(db, _a),
            throwsA(anything),
            reason: cut,
          ),
        );
        expect(await records(), isEmpty, reason: cut);
        expect(await shown(_a), before, reason: cut);
      }
      await moneyEntriesMoved(db, [_a]);
      expect(await shown(_a), before);
      expect(await oldStores(), start);
    });

    test('way back before the first write: the old stores as they were, and '
        'a second handover is equal', () async {
      final before = await shown(_a);
      await moneyEntriesMoved(db, [_b, _a]);
      final theirs = await records(_b);
      final o = await back(_a);
      expect(o.step, LegacyHandoverStep.rolledBack, reason: o.reason);
      expect(await records(_a), isEmpty);
      expect(await records(_b), theirs);
      expect(await shown(_a), before);
      signIn(_a);
      await app()
          .read(financeEntryServiceProvider)
          .record(type: 'expense', amount: 2.5, date: day, note: 'again');
      final changed = await shown(_a);
      await moneyEntriesMoved(db, [_a]);
      expect(await shown(_a), changed);
    });

    for (final what in ['an add', 'a correction', 'a deletion']) {
      test('way back after $what: refused, nothing is lost', () async {
        await moneyEntriesMoved(db, [_a]);
        signIn(_a);
        final c = app();
        switch (what) {
          case 'an add':
            await c
                .read(financeEntryServiceProvider)
                .record(type: 'expense', amount: 2.5, date: day);
          case 'a correction':
            await c.read(savedMoneyChangeProvider).correct(_uuid, 9);
          default:
            await c.read(savedMoneyChangeProvider).delete(_uuid);
        }
        final was = (await records(_a), await shown(_a)).toString();
        expect((await back(_a)).step, LegacyHandoverStep.refused);
        expect((await records(_a), await shown(_a)).toString(), was);
      });
    }

    test('the entries of a guest stay the guest\'s', () async {
      for (final first in [false, true]) {
        signIn(_guest);
        await AccountRowsFollow(db, _NoReminders()).run();
        if (first) await moneyEntriesMoved(db, [_guest]);
        signIn(_guest);
        await app()
            .read(financeEntryServiceProvider)
            .record(type: 'expense', amount: 1.5, date: day, note: 'coin');
        final guests = await shown(_guest);
        final mine = await shown(_a);
        await AccountRowsFollow(db, _NoReminders()).run();
        expect(await shown(_a), mine);
        signIn(_guest);
        await AccountRowsFollow(db, _NoReminders()).run();
        expect(await shown(_guest), guests);
      }
      expect(await moving(_guest, day), hasLength(3));
    });
  });

  for (final on in [false, true]) {
    group('in the ${on ? 'record store' : 'old stores'}', () {
      setUp(() async {
        if (on) await moneyEntriesMoved(db, [_a]);
        signIn(_a);
      });

      Future<void> untouched() async {
        if (on) {
          expect(await oldStores(), start, reason: 'no old store is written');
        } else {
          expect(await records(_a), isEmpty);
        }
      }

      /// Each list has exactly these new entries beside the first ones.
      Future<void> lists(
        Set<String> added, {
        Set<String> without = const {},
      }) async {
        final due = {_uuid, 'e-pay', 'e-inv', ...added}.difference(without);
        expect(await listed(day), due);
        expect(await moving(_a, day), due);
      }

      test('the form, quick capture and a fixed payment add one entry, in '
          'both lists', () async {
        final c = app();
        final s = c.read(financeEntryServiceProvider);
        final id = await s.record(
          type: 'investment_allocation',
          amount: 0.1,
          date: day,
          note: 'n',
          targetAssetId: 'holding-9',
        );
        await lists({id});
        final e = (await c.read(financeRepoProvider).entriesOn(day))
            .singleWhere((e) => e.id == id);
        expect((e.targetAssetId, e.note, e.amount), ('holding-9', 'n', 0.1));
        final intent = s.beginManual(type: 'expense', amount: 0.2, date: day);
        await s.saveManual(intent);
        // The same save again, as after a cut.
        await s.saveManual(intent);
        await lists({id, intent.id});
        await db
            .into(db.subscriptions)
            .insert(
              SubscriptionsCompanion.insert(
                id: 's-1',
                ownerRef: const Value(_a),
                title: 'rent',
                amount: 300,
                period: const Value('monthly'),
                nextChargeDate: Value(_iso(day)),
                createdAt: h.now,
                updatedAt: h.now,
              ),
            );
        final sub = (await c.read(subscriptionsProvider.future)).single;
        await c.read(recurringServiceProvider).confirm(sub, now: next);
        final paid = (await MoneyEntryRows(db).movements(
          _a,
          from: _iso(day),
          to: _iso(day),
        )).singleWhere((t) => t.amount == 300);
        expect(paid.note, 'rent');
        await lists({id, intent.id, paid.id});
        await untouched();
      });

      test('a file with the same row twice has two entries, as the person '
          'paid twice; the same file again adds nothing unless asked '
          'for', () async {
        final service = app().read(importApplyServiceProvider);
        Future<ImportPlan> plan() => service.planImport([
          for (final line in [2, 3, 4])
            ImportRow(
              kind: ImportRowKind.financeExpense,
              date: day,
              sourceLine: line,
              amount: line == 4 ? 6.5 : 5.5,
              note: 'row',
            ),
        ]);
        expect((await service.apply(await plan())).written, 3);
        final once = (await listed(day)).difference({_uuid, 'e-pay', 'e-inv'});
        expect(once, hasLength(3));
        await lists(once);
        expect((await service.apply(await plan())).written, 0);
        await lists(once);
        final all = await service.apply(await plan(), includeDuplicates: true);
        expect(all.written, 3);
        expect(await moving(_a, day), hasLength(9));
        await lists(
          (await moving(_a, day)).difference({_uuid, 'e-pay', 'e-inv'}),
        );
        await untouched();
      });

      test('correct and delete, each with its undo: number, sum and note '
          'come back; the note is gone while it is deleted', () async {
        final first = await shown(_a);
        signIn(_a);
        final change = app().read(savedMoneyChangeProvider);
        final c = await change.correct(_uuid, 20, shown: 12.34);
        expect(c.change, RecordChange.done);
        expect(await shown(_a), contains('20.0'));
        expect(await c.undo!(), RecordChange.done);
        expect(await shown(_a), first);
        final d = await change.delete(_uuid, shown: 12.34);
        expect(d.change, RecordChange.done);
        await lists({}, without: {_uuid});
        expect(
          on ? '${await records(_a)}' : await oldStores(),
          isNot(contains('bread')),
        );
        expect(await d.undo!(), RecordChange.done);
        expect(await shown(_a), first);
        await untouched();
      });

      test('a cut at each step of a write leaves the lists as they were or '
          'is finished; going on, each entry stands once', () async {
        final table = on ? 'records' : 'finance_transactions';
        final c = app();
        final s = c.read(financeEntryServiceProvider);
        final change = c.read(savedMoneyChangeProvider);
        for (final step in ['INSERT ON $table', 'INSERT ON write_journals']) {
          final was = await shown(_a);
          final i = s.beginManual(type: 'expense', amount: 1.1, date: day);
          await cutting(
            step,
            () => expectLater(s.saveManual(i), throwsA(anything)),
          );
          if (on) expect(await shown(_a), was, reason: step);
          if ((await s.pendingManual()).isNotEmpty) {
            await s.resumeManual(i.id);
          } else {
            await s.saveManual(i);
          }
          await lists({i.id});
          await change.delete(i.id);
          await lists({});
        }
        for (final step in ['UPDATE ON $table', 'INSERT ON write_journals']) {
          final was = await shown(_a);
          for (final write in [
            () => change.correct(_uuid, 20),
            () => change.delete(_uuid),
          ]) {
            await cutting(step, () async {
              final r = await write();
              expect(r.change, isNot(RecordChange.done), reason: step);
            });
            expect(await shown(_a), was, reason: step);
          }
        }
        final d = await change.delete(_uuid);
        await cutting('INSERT ON write_journals', () async {
          expect(await d.undo!(), isNot(RecordChange.done));
        });
        await lists({}, without: {_uuid});
        await untouched();
      });

      test('the search has each entry once, and the delete of a found one '
          'takes it', () async {
        final c = app();
        await c
            .read(financeEntryServiceProvider)
            .record(type: 'expense', amount: 3, date: day, note: 'zither');
        final source = WithOldRecords(
          DatabaseSearchRecordSource(db),
          old: () => OldRecordSearch.of(db),
        );
        Future<List<String>> having(String word) async => [
          for (final r in await source.recordsOf(_a))
            if (r.payload.contains(word)) r.id,
        ];
        for (final (word, n) in [
          ('bread', 1),
          ('zither', 1),
          ('gone', 0),
          ('theirs', 0),
          ('nobody', 0),
        ]) {
          expect(await having(word), hasLength(n), reason: word);
        }
        final deletes = c.read(foundRecordDeleteProvider);
        for (final word in ['bread', 'zither']) {
          final hit = (await c
              .read(searchIndexProvider)
              .open(
                (await having(word)).single,
                owner: _a,
                enabledMask: SearchSensitive.all,
              ))!;
          expect(await deletes.offered(hit), isTrue, reason: word);
          expect(
            await deletes.delete(hit, owner: _a),
            FoundDeleteResult.deleted,
            reason: word,
          );
          expect(await having(word), isEmpty, reason: word);
        }
        await lists({}, without: {_uuid});
      });

      test('a file of all records and the PDF have every entry once', () async {
        await app()
            .read(financeEntryServiceProvider)
            .record(type: 'expense', amount: 3, date: day, note: 'zither');
        final z = await FullExportService(
          databases: {'app_database': db},
          appVersion: 'test',
          financeScope: FinanceExportOwnerScope.capture,
        ).buildZip();
        final zip = ZipDecoder().decodeBytes(z);
        List<int> file(String n) => zip.findFile(n)!.content as List<int>;
        final j = jsonDecode(utf8.decode(file('db/finance_transactions.json')));
        final rows = j is List ? j : (j as Map).values.whereType<List>().first;
        final notes = [for (final r in rows) (r as Map)['note']];
        for (final word in ['bread', 'zither', 'lunch']) {
          expect(notes.where((n) => n == word), hasLength(1), reason: word);
        }
        final text = const RecordsPdfService().read(z).allText.join('\n');
        for (final word in ['bread', 'zither', 'lunch']) {
          expect(
            word.allMatches(text),
            // The two old stores are printed one after the other, as before.
            hasLength(on ? 1 : 2),
            reason: '$word in the PDF',
          );
        }
        for (final word in ['theirs', 'guests']) {
          expect(text, isNot(contains(word)));
        }
      });

      test('erased for good, an entry leaves no word in any store', () async {
        final done = await app()
            .read(captureRecordEraserProvider)
            .erase(
              CaptureRecordSpec(
                kind: EraseKind.income,
                day: day,
                amount: 1000.1,
                raw: 'wages',
                entryId: 'e-pay',
              ),
            );
        expect(done, CaptureEraseOutcome.erased);
        await lists({}, without: {'e-pay'});
        expect(await oldStores(), isNot(contains('wages')));
        expect('${await records()}', isNot(contains('wages')));
        expect(
          '${await all('SELECT * FROM legacy_holds')}',
          isNot(contains('wages')),
        );
        // The others stand as they were.
        expect(await oldStores(), contains('lunch'));
      });

      test('erasing the account takes its entries, records and mark, nobody '
          'else\'s', () async {
        await moneyEntriesMoved(db, [_b]);
        final theirs = (
          await records(_b),
          await shown(_b),
          await shown(_guest),
        ).toString();
        signIn(_a);
        await FinanceOwnerPurge(db).purge(_a);
        await OwnedRows.deleteOf(db, ScopeService.currentScope());
        expect(await records(_a), isEmpty);
        expect(await SingleStoreMarks.isOn(db, _a, _family), isFalse);
        expect(await listed(day), isEmpty);
        expect(await moving(_a, day), isEmpty);
        expect(await oldStores(), isNot(contains('bread')));
        expect(await oldStores(), contains('nobody'));
        expect(
          (await records(_b), await shown(_b), await shown(_guest)).toString(),
          theirs,
        );
      });
    });
  }

  test('a write from before the handover is undone after it, in the store '
      'that counts now', () async {
    final first = await shown(_a);
    final c = app();
    final gate = JournaledWriters.current!;
    final undo = <String>[];
    final id = await c
        .read(financeEntryServiceProvider)
        .record(type: 'expense', amount: 3, date: day, note: 'zither');
    undo.add(await lastJournal());
    final change = c.read(savedMoneyChangeProvider);
    final corrected = await change.correct(_uuid, 20);
    final deleted = await change.delete('e-pay');
    await moneyEntriesMoved(db, [_a]);
    signIn(_a);
    final old = await oldStores();
    expect(await deleted.undo!(), RecordChange.done);
    expect(await corrected.undo!(), RecordChange.done);
    expect(await listed(day), {_uuid, 'e-pay', 'e-inv', id});
    final u = await gate.undo(undo.single, ownerRef: _a);
    expect(u.ok, isTrue, reason: '$u');
    expect(await shown(_a), first);
    expect(await oldStores(), old);
  });

  test('a field of a newer version stays through a correction, a deletion '
      'and its undo', () async {
    await moneyEntriesMoved(db, [_a]);
    signIn(_a);
    await db.customStatement(
      "UPDATE records SET payload = json_set(payload, '\$.later', 'x')",
    );
    final change = app().read(savedMoneyChangeProvider);
    await change.correct(_uuid, 20);
    await app()
        .read(financeWriteRepositoryProvider)
        .softDeleteTransaction('e-inv');
    final u = await JournaledWriters.current!.undo(
      await lastJournal(),
      ownerRef: _a,
    );
    expect(u.ok, isTrue, reason: '$u');
    for (final r in await records(_a)) {
      expect(jsonDecode(r['payload']! as String), containsPair('later', 'x'));
    }
    final e = (await app().read(financeRepoProvider).entriesOn(day))
        .singleWhere((e) => e.id == 'e-inv');
    expect(e.targetAssetId, 'holding-1');
  });

  test('with 20,000 entries a day and the sum of a month are read by their '
      'days, not by reading all', () async {
    await db.batch((b) {
      for (var i = 0; i < 20000; i++) {
        b.insert(
          db.financeTransactions,
          FinanceTransactionsCompanion.insert(
            id: 'm-$i',
            ownerRef: const Value(_a),
            date: _iso(DateTime(2024, 1, 1 + i % 900)),
            type: i.isEven ? 'expense' : 'income',
            amount: i / 100,
            category: 'c${i % 5}',
            note: const Value('words'),
            createdAt: h.now,
            updatedAt: h.now,
          ),
        );
      }
    });
    final some = DateTime(2025, 3, 3);
    final before = await moving(_a, some);
    signIn(_a);
    final repo = app().read(financePlanningRepoProvider);
    final month = await repo.monthlyCategoryActuals('2025-03');
    expect(before, isNotEmpty);
    await moneyEntriesMoved(db, [_a]);
    final w = Stopwatch()..start();
    expect(await moving(_a, some), before);
    expect(await repo.monthlyCategoryActuals('2025-03'), month);
    w.stop();
    expect(w.elapsed, lessThan(const Duration(seconds: 1)));
    final plan = await all(
      "EXPLAIN QUERY PLAN SELECT * FROM records WHERE owner_ref = '$_a' "
      "AND form = 'finance_entry' AND local_day >= '2025-03-' "
      "AND local_day <= '2025-03-~'",
    );
    expect('$plan', contains('idx_records_owner_form_day'));
  }, timeout: const Timeout(Duration(minutes: 3)));
}
