// A/1 owner isolation acceptance (decision 2026-10-20, implementation
// 2026-10-21). Synthetic data only. Real file SQLite upgraded from the exact
// v21 schema, real AES Hive box files, and a full close/reopen ("restart")
// after every phase: legacy -> A -> B -> guest -> A, plus A -> B -> A lifetime.
import '../../helpers/ai_answer_confirmed.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:lifeos/domain/model_check/model_answer_sources.dart'
    show SourceField;
import 'package:lifeos/features/today/presentation/widgets/ai_confirmation_sheet.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/database/db_factory.dart' show appSchemaVersion;
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/finance_rules_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/read/finance_read_repository_impl.dart';
import 'package:lifeos/data/repositories/write/finance_write_repository_impl.dart';
import 'package:lifeos/domain/finance/finance_rule.dart'
    show FinanceRule, FinanceRuleField, FinanceRuleOp;
import 'package:lifeos/domain/models/finance/asset.dart';
import 'package:lifeos/domain/models/finance/finance_profile.dart';
import 'package:lifeos/domain/models/finance/finance_transaction.dart';
import 'package:lifeos/features/finance/data/finance_prefs_store.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository.dart';
import 'package:lifeos/features/finance/domain/finance_owner_guard.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/import/domain/import_providers.dart';
import 'package:lifeos/features/today/domain/ai_entry_apply_service.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
// ignore: depend_on_referenced_packages
import 'package:sqlite3/sqlite3.dart' as raw;

const _day = '2026-10-21';
final _dayDate = DateTime(2026, 10, 21);
const _legacyTx = 'legacy-tx-0001';
const _legacyBudget = 'legacy-budget-0001';
const _legacyGoal = 'legacy-goal-0001';
const _legacyAsset = 'legacy-asset-0001';
const _legacySub = 'legacy-sub-0001';
const _legacySnapshot = 'legacy-snap-0001';
const _legacyEntry = 'legacy-entry-0001';
const _legacyHiveAsset = 'legacy-hive-asset-0001';
const _legacyRule = 'legacy-rule-0001';
const _tables = [
  'finance_profiles',
  'assets',
  'finance_transactions',
  'portfolio_snapshots',
  'finance_budgets',
  'finance_goals',
  'subscriptions',
];

final _cipher = HiveAesCipher(List.generate(32, (i) => (i * 29 + 3) % 256));

/// One synthetic device: the DB file and Hive directory survive restarts.
class _Device {
  _Device(this.root);
  final Directory root;
  late AppDatabase db;

  File get dbFile => File('${root.path}/lifeos.sqlite');

  Future<void> open() async {
    db = AppDatabase.forTesting(NativeDatabase(dbFile));
    await db.customSelect('SELECT 1').getSingle(); // runs the migration
    Hive.init('${root.path}/hive');
    for (final name in [
      FinanceRepository.entriesBoxName,
      FinanceRepository.assetsBoxName,
      FinanceRepository.snapshotsBoxName,
      'finance_rules',
    ]) {
      await Hive.openBox<Map>(name, encryptionCipher: _cipher);
    }
    await Hive.openBox<dynamic>(financePrefsBoxName, encryptionCipher: _cipher);
  }

  Future<void> restart() async {
    await db.close();
    await Hive.close();
    await open();
  }

  Future<void> close() async {
    await db.close();
    await Hive.close();
  }

  FinancePlanningRepository get planning => FinancePlanningRepository(db);
  FinanceReadRepositoryImpl get reader => FinanceReadRepositoryImpl(db);
  FinanceWriteRepositoryImpl get writer => FinanceWriteRepositoryImpl(db);

  Future<FinanceRepository> hive() async {
    final repo = FinanceRepository();
    await repo.ensureBoxOpen();
    return repo;
  }

  Future<List<Map<String, Object?>>> rows(String table, String id) async {
    // Profiles are keyed by (owner_ref, user_id): select the archive's row.
    final key = table == 'finance_profiles'
        ? "owner_ref = '' AND user_id"
        : 'id';
    final result = await db
        .customSelect(
          'SELECT * FROM $table WHERE $key = ?',
          variables: [Variable.withString(id)],
        )
        .get();
    return result.map((r) => r.data).toList();
  }
}

/// Builds the exact v21 schema (captured from ac0c7a7e/46aa32eb) and seeds one
/// synthetic legacy row per finance table, then legacy Hive rows/keys.
Future<void> _seedLegacyV21(_Device device) async {
  final sql = File('test/fixtures/app_schema_v21.sql').readAsStringSync();
  final db = raw.sqlite3.open(device.dbFile.path);
  try {
    for (final statement in sql.split(';\n')) {
      if (statement.trim().isNotEmpty) db.execute(statement);
    }
    db.execute('PRAGMA user_version = 21');
    const t = 1760000000; // seconds, as Drift stores DateTime by default
    db.execute(
      "INSERT INTO user_profiles (id, created_at, updated_at, name, age, "
      "gender, height_cm, weight_kg) VALUES ('local_user', $t, $t, "
      "'Synthetic', 30, 'other', 170, 70)",
    );
    db.execute(
      "INSERT INTO finance_profiles (user_id, monthly_income, "
      "monthly_fixed_expense, risk_profile, currency, created_at, updated_at) "
      "VALUES ('local_user', 4100.5, 1200, 'balanced', 'TRY', $t, $t)",
    );
    db.execute(
      "INSERT INTO finance_transactions (id, date, type, amount, category, "
      "note, created_at, updated_at) VALUES ('$_legacyTx', '$_day', "
      "'expense', 77.25, 'food', 'legacy note', $t, $t)",
    );
    db.execute(
      "INSERT INTO assets (id, asset_name, asset_type, quantity, avg_price, "
      "created_at, updated_at) VALUES ('$_legacyAsset', 'Legacy fund', 'fund', "
      "3, 1000, $t, $t)",
    );
    db.execute(
      "INSERT INTO portfolio_snapshots (id, date, total_value, daily_change, "
      "created_at, updated_at) VALUES ('$_legacySnapshot', '$_day', 3000, 12, "
      "$t, $t)",
    );
    db.execute(
      "INSERT INTO finance_budgets (id, category, monthly_limit, currency, "
      "created_at, updated_at) VALUES ('$_legacyBudget', 'food', 500, 'TRY', "
      "$t, $t)",
    );
    db.execute(
      "INSERT INTO finance_goals (id, name, target_amount, current_amount, "
      "created_at, updated_at) VALUES ('$_legacyGoal', 'Legacy goal', 9000, "
      "100, $t, $t)",
    );
    db.execute(
      "INSERT INTO subscriptions (id, title, amount, next_charge_date, "
      "created_at, updated_at, deleted_at) VALUES ('$_legacySub', "
      "'Legacy rent', 900, '2026-10-01', $t, $t, NULL)",
    );
  } finally {
    db.close();
  }
  Hive.init('${device.root.path}/hive');
  final entries = await Hive.openBox<Map>(
    FinanceRepository.entriesBoxName,
    encryptionCipher: _cipher,
  );
  await entries.put(
    _legacyEntry,
    DailyFinanceEntry(
      id: _legacyEntry,
      date: _dayDate,
      type: FinanceEntryType.expense,
      amount: 77.25,
      category: 'food',
      createdAt: DateTime.utc(2026, 10, 21, 8),
    ).toJson(),
  );
  final assets = await Hive.openBox<Map>(
    FinanceRepository.assetsBoxName,
    encryptionCipher: _cipher,
  );
  await assets.put(
    _legacyHiveAsset,
    PortfolioAsset(
      id: _legacyHiveAsset,
      name: 'Legacy hive asset',
      type: AssetType.other,
      currentValue: 5000,
      lastUpdated: DateTime.utc(2026, 10, 1),
    ).toJson(),
  );
  final snapshots = await Hive.openBox<Map>(
    FinanceRepository.snapshotsBoxName,
    encryptionCipher: _cipher,
  );
  await snapshots.put(
    DateTime(2026, 10, 20).toIso8601String(),
    PortfolioSnapshot(date: DateTime(2026, 10, 20), totalValue: 4999).toJson(),
  );
  final rules = await Hive.openBox<Map>(
    'finance_rules',
    encryptionCipher: _cipher,
  );
  await rules.put(
    _legacyRule,
    const FinanceRule(
      id: _legacyRule,
      name: 'Legacy rule',
      field: FinanceRuleField.amount,
      op: FinanceRuleOp.greaterThan,
      value: '0',
      targetCategory: 'legacy-category',
      priority: 1,
      createdAt: '2026-10-01T00:00:00.000',
    ).toMap(),
  );
  final prefs = await Hive.openBox<dynamic>(
    financePrefsBoxName,
    encryptionCipher: _cipher,
  );
  await prefs.put('budget_methodology', budgetMethodZeroBased);
  await prefs.put('reflect_done:2026-W43', true);
  await Hive.close();
}

/// Everything legacy, captured once, compared after every phase.
Future<Map<String, Object?>> _archiveState(_Device device) async => {
  'finance_profiles': await device.rows('finance_profiles', 'local_user'),
  'finance_transactions': await device.rows('finance_transactions', _legacyTx),
  'assets': await device.rows('assets', _legacyAsset),
  'portfolio_snapshots': await device.rows(
    'portfolio_snapshots',
    _legacySnapshot,
  ),
  'finance_budgets': await device.rows('finance_budgets', _legacyBudget),
  'finance_goals': await device.rows('finance_goals', _legacyGoal),
  'subscriptions': await device.rows('subscriptions', _legacySub),
  'hive_entry': Map.of(
    Hive.box<Map>(FinanceRepository.entriesBoxName).get(_legacyEntry)!,
  ),
  'hive_asset': Map.of(
    Hive.box<Map>(FinanceRepository.assetsBoxName).get(_legacyHiveAsset)!,
  ),
  'hive_snapshot': Map.of(
    Hive.box<Map>(
      FinanceRepository.snapshotsBoxName,
    ).get(DateTime(2026, 10, 20).toIso8601String())!,
  ),
  'hive_rule': Map.of(Hive.box<Map>('finance_rules').get(_legacyRule)!),
  'pref_method': Hive.box<dynamic>(
    financePrefsBoxName,
  ).get('budget_methodology'),
  'pref_reflect': Hive.box<dynamic>(
    financePrefsBoxName,
  ).get('reflect_done:2026-W43'),
};

FinanceTransaction _tx(String id, double amount, {String category = 'food'}) {
  final now = DateTime.utc(2026, 10, 21, 9);
  return FinanceTransaction(
    id: id,
    date: _day,
    type: 'expense',
    amount: amount,
    category: category,
    note: 'synthetic',
    createdAt: now,
    updatedAt: now,
  );
}

Asset _asset(String id, double value) => Asset(
  id: id,
  assetName: 'Synthetic $id',
  assetType: 'fund',
  quantity: 1,
  avgPrice: value,
  createdAt: DateTime.utc(2026, 10, 21),
  updatedAt: DateTime.utc(2026, 10, 21),
);

FinanceProfile _profile(String currency) => FinanceProfile(
  userId: 'local_user',
  monthlyIncome: 1000,
  monthlyFixedExpense: 100,
  riskProfile: 'balanced',
  incomeType: 'salary',
  payFrequency: 'monthly',
  currency: currency,
  investmentHorizon: 'medium',
  targetSavingsRatePercent: 20,
  emergencyFundMonths: 3,
  createdAt: DateTime.utc(2026, 10, 21),
  updatedAt: DateTime.utc(2026, 10, 21),
);

/// What one owner writes in its phase; IDs are returned for later checks.
Future<Map<String, String>> _writeOwnerData(
  _Device device,
  String tag,
  double amount,
) async {
  final ids = <String, String>{};
  await device.writer.insertTransaction(_tx('tx-$tag', amount));
  ids['tx'] = 'tx-$tag';
  await device.writer.insertAsset(_asset('asset-$tag', amount * 10));
  await device.writer.insertFinanceProfile(_profile('CUR$tag'));
  await device.planning.upsertBudget(category: 'food', monthlyLimit: amount);
  await device.planning.upsertGoal(name: 'goal $tag', targetAmount: amount);
  await device.planning.upsertSubscription(
    title: 'sub $tag',
    amount: amount,
    nextChargeDate: '2026-10-0${tag.length}',
  );
  // Same calendar day as the legacy snapshot: UNIQUE(owner_ref, date).
  await device.db
      .into(device.db.portfolioSnapshots)
      .insert(
        PortfolioSnapshotsCompanion.insert(
          id: 'snap-$tag',
          ownerRef: Value(FinanceOwner.capture().ref),
          date: _day,
          totalValue: amount,
          dailyChange: 0,
          createdAt: DateTime.utc(2026, 10, 21),
          updatedAt: DateTime.utc(2026, 10, 21),
        ),
      );
  final hive = await device.hive();
  final entry = DailyFinanceEntry(
    date: _dayDate,
    type: FinanceEntryType.expense,
    amount: amount,
    category: 'food',
    createdAt: DateTime.utc(2026, 10, 21, 10),
  );
  await hive.addEntry(entry);
  ids['entry'] = entry.id;
  final asset = PortfolioAsset(
    name: 'hive $tag',
    type: AssetType.other,
    currentValue: amount,
  );
  await hive.saveAsset(asset);
  ids['hiveAsset'] = asset.id;
  await hive.saveSnapshot(
    PortfolioSnapshot(date: DateTime(2026, 10, 20), totalValue: amount),
  );
  final rule = await FinanceRulesService().add(
    name: 'rule $tag',
    field: FinanceRuleField.amount,
    op: FinanceRuleOp.greaterThan,
    value: '0',
    targetCategory: 'cat-$tag',
  );
  ids['rule'] = rule.id;
  await persistBudgetMethodology('method-$tag');
  return ids;
}

/// Exactly this owner's data is visible: nothing legacy or foreign.
Future<void> _expectOnlyOwner(_Device device, String tag, double amount) async {
  final planning = device.planning;
  final tx = await planning.getTransactionsForDate(_day);
  expect(tx.map((t) => t.id), ['tx-$tag'], reason: '$tag transactions');
  expect(tx.single.amount, amount);
  expect(await planning.monthlyCategoryActuals('2026-10'), {'food': amount});
  expect(await planning.expenseTotalsBetween('2026-10-01', '2026-10-31'), {
    'food': amount,
  });
  expect(await planning.monthlyIncomeTotal('2026-10'), 0);
  expect((await planning.getBudgets()).map((b) => b.monthlyLimit), [amount]);
  expect((await planning.getGoals()).map((g) => g.name), ['goal $tag']);
  expect((await planning.getAssets()).map((a) => a.id), ['asset-$tag']);
  expect((await planning.getSubscriptions()).map((s) => s.title), ['sub $tag']);
  expect(
    (await planning.getDueSubscriptions('2026-12-31')).map((s) => s.title),
    ['sub $tag'],
  );
  expect(await planning.profileCurrency(), 'CUR$tag');
  final reader = device.reader;
  expect((await reader.getAssets()).map((a) => a.id), ['asset-$tag']);
  expect((await reader.getFinanceProfile('local_user'))!.currency, 'CUR$tag');
  expect((await reader.getTransactionsForDate(_day)).map((t) => t.id), [
    'tx-$tag',
  ]);
  expect(
    (await reader.getFinanceDailyLogsPaginated(limit: 1)).map((s) => s.id),
    ['snap-$tag'],
  );
  final hive = await device.hive();
  final entries = hive.listEntriesByDate(_dayDate);
  expect(entries.map((e) => e.amount), [amount]);
  expect(hive.listAssets().map((a) => a.name), ['hive $tag']);
  expect(hive.totalPortfolioValue(), amount);
  expect(hive.getSnapshot(DateTime(2026, 10, 20))!.totalValue, amount);
  final rules = FinanceRulesService().all();
  expect(rules.map((r) => r.targetCategory), ['cat-$tag']);
  expect(await readBudgetMethodology(), 'method-$tag');
  expect(await isReflectionDone('2026-W43'), isFalse);
  // Duplicate detection never consults another owner's or legacy rows.
  final dedup = DriftImportDedupSource(device.db);
  expect(await dedup.financeExists(_dayDate, amount, isExpense: true), isTrue);
  expect(await dedup.financeExists(_dayDate, 77.25, isExpense: true), isFalse);
}

Future<void> _expectEmptyOwner(_Device device) async {
  final planning = device.planning;
  expect(await planning.getTransactionsForDate(_day), isEmpty);
  expect(await planning.monthlyCategoryActuals('2026-10'), isEmpty);
  expect(await planning.getBudgets(), isEmpty);
  expect(await planning.getGoals(), isEmpty);
  expect(await planning.getAssets(), isEmpty);
  expect(await planning.getSubscriptions(), isEmpty);
  expect(await planning.getDueSubscriptions('2026-12-31'), isEmpty);
  expect(await planning.profileCurrency(), isNull);
  expect(await device.reader.getAssets(), isEmpty);
  expect(await device.reader.getFinanceProfile('local_user'), isNull);
  expect(await device.reader.getFinanceDailyLogsPaginated(limit: 5), isEmpty);
  final hive = await device.hive();
  expect(hive.listEntriesByDate(_dayDate), isEmpty);
  expect(hive.listAssets(), isEmpty);
  expect(hive.getSnapshot(DateTime(2026, 10, 20)), isNull);
  expect(FinanceRulesService().all(), isEmpty);
  expect(await readBudgetMethodology(), budgetMethodFlat);
  expect(await isReflectionDone('2026-W43'), isFalse);
  expect(
    await DriftImportDedupSource(
      device.db,
    ).financeExists(_dayDate, 77.25, isExpense: true),
    isFalse,
  );
}

/// Every known foreign/legacy ID is denied for edits and a no-op for deletes.
Future<void> _expectCrossOwnerDenied(
  _Device device,
  Map<String, String> foreign,
) async {
  final planning = device.planning;
  final hive = await device.hive();
  for (final txId in [_legacyTx, foreign['tx']!]) {
    await expectLater(
      device.writer.insertTransaction(_tx(txId, 1)),
      throwsA(isA<FinanceOwnerMutationDenied>()),
    );
    await device.writer.softDeleteTransaction(txId); // silent no-op
  }
  for (final assetId in [_legacyAsset, 'asset-${foreign['tag']}']) {
    await expectLater(
      device.writer.insertAsset(_asset(assetId, 1)),
      throwsA(isA<FinanceOwnerMutationDenied>()),
    );
    await expectLater(
      planning.upsertAsset(id: assetId, assetName: 'x', assetType: 'x'),
      throwsA(isA<FinanceOwnerMutationDenied>()),
    );
    await planning.deleteAsset(assetId);
  }
  await expectLater(
    planning.upsertBudget(id: _legacyBudget, category: 'x', monthlyLimit: 1),
    throwsA(isA<FinanceOwnerMutationDenied>()),
  );
  await planning.deleteBudget(_legacyBudget);
  await expectLater(
    planning.upsertGoal(id: _legacyGoal, name: 'x', targetAmount: 1),
    throwsA(isA<FinanceOwnerMutationDenied>()),
  );
  await planning.deleteGoal(_legacyGoal);
  await expectLater(
    planning.upsertSubscription(id: _legacySub, title: 'x', amount: 1),
    throwsA(isA<FinanceOwnerMutationDenied>()),
  );
  await expectLater(
    planning.advanceSubscription(_legacySub, '2027-01-01'),
    throwsA(isA<FinanceOwnerMutationDenied>()),
  );
  await planning.deleteSubscription(_legacySub);
  for (final entryId in [_legacyEntry, foreign['entry']!]) {
    await expectLater(
      hive.addEntry(
        DailyFinanceEntry(
          id: entryId,
          date: _dayDate,
          type: FinanceEntryType.expense,
          amount: 1,
        ),
      ),
      throwsA(isA<FinanceOwnerMutationDenied>()),
    );
    await hive.deleteEntry(entryId); // silent no-op
  }
  for (final assetId in [_legacyHiveAsset, foreign['hiveAsset']!]) {
    await expectLater(
      hive.saveAsset(PortfolioAsset(id: assetId, name: 'x', type: 'x')),
      throwsA(isA<FinanceOwnerMutationDenied>()),
    );
    await hive.increaseAssetValue(assetId, 1000); // silent no-op
  }
  final rules = FinanceRulesService();
  for (final ruleId in [_legacyRule, foreign['rule']!]) {
    expect(await rules.setEnabled(ruleId, false), isFalse);
    expect(await rules.delete(ruleId), isFalse);
    expect(
      await rules.update(
        FinanceRule(
          id: ruleId,
          name: 'x',
          field: FinanceRuleField.amount,
          op: FinanceRuleOp.greaterThan,
          value: '0',
          createdAt: '2026-10-21T00:00:00.000',
        ),
      ),
      isFalse,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late _Device device;

  setUp(() async {
    ScopeService.setCurrentUserId(null);
    root = await Directory.systemTemp.createTemp('lifeos_owner_a1_');
    device = _Device(root);
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    try {
      await device.close();
    } catch (_) {}
    await root.delete(recursive: true);
  });

  test(
    'v21 legacy finance migrates to v22 unclaimed and stays unchanged',
    () async {
      await _seedLegacyV21(device);
      final before = raw.sqlite3.open(device.dbFile.path);
      final legacyRowsBefore = {
        for (final table in _tables)
          table: before.select('SELECT * FROM $table').map(Map.of).toList(),
      };
      before.close();
      await device.open();

      expect(
        await device.db
            .customSelect('PRAGMA user_version')
            .getSingle()
            .then((r) => r.data.values.single),
        appSchemaVersion,
      );
      for (final table in _tables) {
        final columns = await device.db
            .customSelect('PRAGMA table_info($table)')
            .get();
        final owner = columns.singleWhere((c) => c.data['name'] == 'owner_ref');
        expect(owner.data['notnull'], 1, reason: table);
        expect(owner.data['dflt_value'], "''", reason: table);
        final after =
            (await device.db.customSelect('SELECT * FROM $table').get())
                .map((r) => Map.of(r.data)..remove('owner_ref'))
                .toList();
        expect(after, legacyRowsBefore[table], reason: '$table rows preserved');
        final owners = await device.db
            .customSelect('SELECT DISTINCT owner_ref FROM $table')
            .get();
        expect(owners.map((r) => r.data['owner_ref']).toList(), [
          '',
        ], reason: table);
      }
      final profilePk =
          (await device.db
                  .customSelect('PRAGMA table_info(finance_profiles)')
                  .get())
              .where((c) => (c.data['pk'] as int) > 0)
              .map((c) => c.data['name'])
              .toList();
      expect(profilePk, ['owner_ref', 'user_id']);
      final snapshotDdl = await device.db
          .customSelect(
            "SELECT sql FROM sqlite_master WHERE name = 'portfolio_snapshots'",
          )
          .getSingle();
      expect(snapshotDdl.data['sql'], contains('UNIQUE ("owner_ref", "date")'));
      expect(
        snapshotDdl.data['sql'],
        isNot(contains('"date" TEXT NOT NULL UNIQUE')),
      );
      expect(
        (await device.db.customSelect('PRAGMA integrity_check').getSingle())
            .data
            .values
            .single,
        'ok',
      );
      // Legacy is visible to nobody, including guest (no auto-assignment).
      await _expectEmptyOwner(device);
      ScopeService.setCurrentUserId('synthetic-a');
      await _expectEmptyOwner(device);
    },
  );

  test(
    'A -> B -> guest -> A with a restart after every phase keeps owners apart',
    () async {
      await _seedLegacyV21(device);
      await device.open();
      final legacy = await _archiveState(device);

      // Phase A
      ScopeService.setCurrentUserId('synthetic-a');
      await _expectEmptyOwner(device);
      final a = await _writeOwnerData(device, 'A', 11.5)
        ..['tag'] = 'A';
      await _expectOnlyOwner(device, 'A', 11.5);
      await device.restart();
      await _expectOnlyOwner(device, 'A', 11.5);

      // Phase B
      ScopeService.setCurrentUserId('synthetic-b');
      await _expectEmptyOwner(device);
      await _expectCrossOwnerDenied(device, a);
      final b = await _writeOwnerData(device, 'BB', 22.25)
        ..['tag'] = 'BB';
      await _expectOnlyOwner(device, 'BB', 22.25);
      await device.restart();
      await _expectOnlyOwner(device, 'BB', 22.25);

      // Phase guest: neither account nor legacy is auto-assigned here.
      ScopeService.setCurrentUserId(null);
      await _expectEmptyOwner(device);
      await _expectCrossOwnerDenied(device, b);
      await _writeOwnerData(device, 'GGG', 33.75);
      await _expectOnlyOwner(device, 'GGG', 33.75);
      await device.restart();
      await _expectOnlyOwner(device, 'GGG', 33.75);

      // Back to A after restart: exactly A's data, unchanged by B/guest.
      ScopeService.setCurrentUserId('synthetic-a');
      await device.restart();
      await _expectOnlyOwner(device, 'A', 11.5);
      await _expectCrossOwnerDenied(device, b);
      await _expectOnlyOwner(device, 'A', 11.5);

      // The unclaimed archive survived every phase byte-for-byte.
      expect(await _archiveState(device), legacy);
      final owners = await device.db
          .customSelect(
            'SELECT owner_ref, COUNT(*) AS n FROM finance_transactions '
            'GROUP BY owner_ref ORDER BY owner_ref',
          )
          .get();
      expect(owners.map((r) => (r.data['owner_ref'], r.data['n'])).toList(), [
        ('', 1),
        ('acct:synthetic-a', 1),
        ('acct:synthetic-b', 1),
        ('guest', 1),
      ]);
    },
  );

  test('owner filter applies before LIMIT and ordering', () async {
    await device.open();
    Future<void> snap(String owner, String id, String date) => device.db
        .into(device.db.portfolioSnapshots)
        .insert(
          PortfolioSnapshotsCompanion.insert(
            id: id,
            ownerRef: Value(owner),
            date: date,
            totalValue: 1,
            dailyChange: 0,
            createdAt: DateTime.utc(2026),
            updatedAt: DateTime.utc(2026),
          ),
        );
    // Other owners and the archive hold the most recent days.
    for (var d = 10; d <= 20; d++) {
      await snap('acct:synthetic-b', 'b-$d', '2026-10-$d');
      await snap('', 'legacy-$d', '2026-10-$d');
    }
    await snap('acct:synthetic-a', 'a-1', '2026-09-01');
    await snap('acct:synthetic-a', 'a-2', '2026-09-02');
    ScopeService.setCurrentUserId('synthetic-a');
    final page = await device.reader.getFinanceDailyLogsPaginated(limit: 2);
    expect(page.map((s) => s.id), ['a-2', 'a-1']);
    final next = await device.reader.getFinanceDailyLogsPaginated(
      limit: 2,
      lastDate: '2026-09-02',
    );
    expect(next.map((s) => s.id), ['a-1']);
  });

  // L2-061: an amount that is missing, not a number, zero or less is no
  // amount: the source check blocks the row before the store. The person
  // sees the refusal (a line under the row, nothing to confirm), the result
  // counts 0 (chat and journal say nothing was saved), nothing is written.
  for (final bad in <Object?>[null, 0.0, -5.0, double.nan, double.infinity]) {
    test('AI finance_tx tutarı $bad geçersiz: yazılmaz', () async {
      await device.open();
      ScopeService.setCurrentUserId('synthetic-a');
      final result = AiParseResult(
        confidence: 1,
        actions: [
          AiAction(
            type: 'finance_tx',
            date: _day,
            data: {'amount': ?bad, 'tx_type': 'expense', 'category': 'food'},
          ),
        ],
      );
      final verdict = confirmedByPerson(result).check(result);
      expect(verdict.canSave(0), isFalse);
      expect(aiSourceAsks(verdict, 0), isEmpty, reason: 'nothing to confirm');
      final en = lookupAppLocalizations(const Locale('en'));
      expect(aiSourceNotes(en, verdict, 0), [
        en.aiSourceNotInText(aiSourceFieldLabel(en, SourceField.amount)),
      ]);
      expect(await AiEntryApplyService(device.db).applyConfirmed(result), 0);
      expect(
        await device.db.select(device.db.financeTransactions).get(),
        isEmpty,
      );
    });
  }

  test(
    'AI-applied finance is minted, owner-stamped and owner-visible only',
    () async {
      await device.open();
      ScopeService.setCurrentUserId('synthetic-a');
      final applied = await AiEntryApplyService(device.db).applyConfirmed(
        const AiParseResult(
          confidence: 1,
          actions: [
            AiAction(
              type: 'finance_tx',
              date: _day,
              data: {'amount': 19.0, 'tx_type': 'expense', 'category': 'food'},
            ),
          ],
        ),
      );
      expect(applied, 1);
      final rows = await device.db.select(device.db.financeTransactions).get();
      expect(rows.single.ownerRef, 'acct:synthetic-a');
      expect(rows.single.id, matches(RegExp(r'^[0-9a-f-]{36}$')));
      expect(await device.planning.monthlyCategoryActuals('2026-10'), {
        'food': 19.0,
      });
      ScopeService.setCurrentUserId('synthetic-b');
      expect(await device.planning.monthlyCategoryActuals('2026-10'), isEmpty);
    },
  );

  test(
    'a write captured under A never lands for B, even A -> B -> A',
    () async {
      await device.open();
      ScopeService.setCurrentUserId('synthetic-a');
      final stale = FinanceOwner.capture();
      ScopeService.setCurrentUserId('synthetic-b');
      ScopeService.setCurrentUserId('synthetic-a');
      expect(stale.check, throwsA(isA<BackupOperationCancelled>()));
      expect(() => stale.ref, throwsA(isA<BackupOperationCancelled>()));

      // Started under A; the account changes before its queued work runs.
      final pending = device.writer.insertTransaction(_tx('tx-race', 5));
      final hiveRepo = await device.hive();
      final pendingHive = hiveRepo.addEntry(
        DailyFinanceEntry(
          id: 'entry-race',
          date: _dayDate,
          type: FinanceEntryType.expense,
          amount: 5,
        ),
      );
      ScopeService.setCurrentUserId('synthetic-b');
      await expectLater(pending, throwsA(isA<BackupOperationCancelled>()));
      await expectLater(pendingHive, throwsA(isA<BackupOperationCancelled>()));
      expect(
        await device.db.select(device.db.financeTransactions).get(),
        isEmpty,
      );
      expect(
        Hive.box<Map>(FinanceRepository.entriesBoxName).get('entry-race'),
        isNull,
      );
      ScopeService.setCurrentUserId('synthetic-a');
      expect(await device.planning.getTransactionsForDate(_day), isEmpty);
    },
  );
}
