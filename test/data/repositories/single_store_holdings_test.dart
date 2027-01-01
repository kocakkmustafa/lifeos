// L2-229: what a person holds (a fund, a metal, an account) in one store. For
// an owner without a mark everything is as before; after the handover the same
// rows come from the records, new ones go only there, and the old table is
// not written any more. The two older boxes with holdings of their own stay
// what they are: no screen fills them, and nobody adds them to the table's.
// Real database, real gate, real boxes, invented values only.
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
import 'package:lifeos/app/di/search_index_provider.dart';
import 'package:lifeos/application/story/kinds/portfolio_kind.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/core/export/records_pdf_service.dart';
import 'package:lifeos/core/search/old_record_search.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/legacy_copy_sources.dart';
import 'package:lifeos/data/repositories/legacy_handover.dart';
import 'package:lifeos/data/repositories/read/finance_read_repository_impl.dart';
import 'package:lifeos/data/repositories/single_store_rows.dart';
import 'package:lifeos/data/repositories/write/finance_write_repository_impl.dart';
import 'package:lifeos/data/sources/old_tables_search_source.dart';
import 'package:lifeos/data/story/finance_portfolio_store.dart';
import 'package:lifeos/data/story/finance_story_rows.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/migration/legacy_copy_plan.dart';
import 'package:lifeos/domain/migration/legacy_kind_map.dart';
import 'package:lifeos/domain/models/finance/asset.dart';
import 'package:lifeos/domain/registry/record_forms.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/features/finance/data/finance_export_owner_scope.dart';
import 'package:lifeos/features/finance/data/finance_owner_purge.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository.dart';
import 'package:lifeos/features/finance/domain/finance_owner_guard.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';
import 'package:lifeos/features/finance/providers/finance_a_providers.dart';
import 'package:lifeos/features/finance/providers/finance_dashboard_provider.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';

const _a = 'acct:user-a', _b = 'acct:user-b', _guest = 'guest';
const _family = SingleStoreFamily.holdings;
const _uuid = '11111111-1111-4111-8111-111111111111';
const _told = 'finance_asset:story:1';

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

class _NoReminders extends Fake implements RoutineNotificationService {
  @override
  Future<bool> cancel(String routineId) async => true;
  @override
  Future<void> rehydrateAll() async {}
}

/// Dart files of the app without generated ones, by path.
Map<String, String> _sources() => {
  for (final f in Directory('lib').listSync(recursive: true))
    if (f is File &&
        f.path.endsWith('.dart') &&
        !f.path.endsWith('.g.dart') &&
        !f.path.contains('l10n'))
      f.path.replaceAll(r'\', '/'): f.readAsStringSync(),
};

Map<String, int> _count(RegExp word) => {
  for (final MapEntry(key: path, value: text) in _sources().entries)
    if (word.allMatches(text).length case final n when n > 0) path: n,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('the older boxes', () {
    const repository =
        'lib/features/finance/data/repositories/finance_repository.dart';
    const notifier =
        'lib/features/finance/domain/providers/finance_today_providers.dart';

    test('no file calls the writers of their holdings and day sums', () {
      // Once each: the writer itself.
      expect(_count(RegExp(r'\bsaveAsset\b')), {repository: 1});
      // In the notifier its own method of that name and the call inside it;
      // nobody calls that method.
      expect(_count(RegExp(r'\bincreaseAssetValue\b')), {
        repository: 1,
        notifier: 2,
      });
      // The life centre has day scores of its own under the same word.
      expect(_count(RegExp(r'\bsaveSnapshot\b')), {
        repository: 1,
        'lib/features/lifecenter/data/repositories/lifecenter_repository.dart':
            1,
        'lib/features/lifecenter/domain/providers/lifecenter_providers.dart': 1,
      });
      expect(
        _sources()['lib/features/lifecenter/domain/providers/'
            'lifecenter_providers.dart'],
        contains('repo.saveSnapshot(DailyAlignmentSnapshot('),
      );
    });

    test('who names the box of holdings: only the files listed here', () {
      expect(
        _count(
          RegExp(r'finance_portfolio_assets|\bassetsBoxName\b'),
        ).keys.toSet(),
        {
          // Reads it; its writers have no caller (above).
          repository,
          // Opens it, erases it, exports it, prints it, copies it.
          'lib/core/storage/hive_service.dart',
          'lib/features/finance/data/finance_owner_purge.dart',
          'lib/core/export/full_export_service.dart',
          'lib/core/export/records_pdf_kinds.dart',
          'lib/domain/migration/legacy_kind_map.dart',
        },
      );
    });
  });

  test('who touches the table of holdings: only the files named here', () {
    expect(
      _count(
        RegExp(
          // `assets` alone is also an area of the app and many a local list.
          r'\b_?db\s*\.\s*assets\b|\bAssetsCompanion\b|\$AssetsTable\b|'
          r'\bclass Assets\b|^\s*Assets,|'
          r"'assets'|(from|into|update|join)\s+"
          r'["`]?assets\b(?! )',
          multiLine: true,
        ),
      ).keys.toSet(),
      {
        // Ask the mark first (this file's tests).
        'lib/features/finance/providers/finance_planning_providers.dart',
        'lib/data/story/finance_portfolio_store.dart',
        'lib/data/repositories/write/finance_write_repository_impl.dart',
        'lib/data/repositories/read/finance_read_repository_impl.dart',
        'lib/data/write_families/families_043.dart',
        // Turns a holding into a row and back; opens nothing.
        'lib/data/mappers/finance/finance_mappers.dart',
        // By the name of the table only: delete goes through the repository.
        'lib/app/di/found_record_delete.dart',
        // Search: a row that has a record is left out (WithOldRecords).
        'lib/data/sources/old_entries_search_source.dart',
        // The schema, the forms, the map, the PDF's words, the rows kept
        // before the step to schema 22.
        'lib/data/database/app_database.dart',
        'lib/data/database/tables/finance_tables.dart',
        'lib/domain/registry/record_forms.dart',
        'lib/core/export/records_pdf_kinds.dart',
        'lib/core/database/finance_rollback_point.dart',
        // The same word for something else: the area of owned things.
        'lib/features/nehir/nehir_alanlar.dart',
      },
    );
  });

  late Directory dir;
  late AppDatabase db;
  late DriftJournaledWriter gate;

  void signIn(String owner) => ScopeService.setCurrentUserId(
    owner == _guest ? null : owner.substring('acct:'.length),
  );

  /// Another person takes the phone: the rows follow, as in the app.
  Future<void> use(String owner) async {
    signIn(owner);
    await AccountRowsFollow(db, _NoReminders()).run();
  }

  FinancePlanningRepository repo() => FinancePlanningRepository(db);

  Future<LegacyHandoverOutcome> move(String owner, {bool enabled = true}) =>
      LegacyHandover(db, enabled: enabled).switchFamily(owner, _family, [
        for (final t in db.allTables)
          if (legacyDriftEntry(t.actualTableName) case final e?
              when e.outcome != LegacyOutcome.exempt)
            DriftTableCopySource(db, t.actualTableName, e),
        const _EmptyBrain('cells'),
        const _EmptyBrain('edges'),
      ]);

  Future<void> moved(String owner) async {
    final o = await move(owner);
    expect(o.step, LegacyHandoverStep.switched, reason: o.reason);
  }

  Future<List<Map<String, Object?>>> all(String sql) async => [
    for (final r in await db.customSelect(sql).get()) r.data,
  ];

  Future<String> oldTable() async =>
      jsonEncode(await all('SELECT * FROM assets ORDER BY rowid'));

  Future<List<Map<String, Object?>>> records([String? owner]) => all(
    'SELECT * FROM records '
    '${owner == null ? '' : "WHERE owner_ref = '$owner' "}ORDER BY rowid',
  );

  Future<String> everything() async => jsonEncode([
    await oldTable(),
    await records(),
    await all('SELECT * FROM legacy_copy_runs ORDER BY rowid'),
    await all('SELECT journal_id, status FROM write_journals ORDER BY rowid'),
  ]);

  Future<String> lastJournal() async =>
      (await all(
            'SELECT journal_id FROM write_journals ORDER BY ts DESC, rowid '
            'DESC LIMIT 1',
          )).single['journal_id']!
          as String;

  Future<void> holding(
    String owner,
    String id, {
    String name = 'silver',
    String type = 'metal',
    double quantity = 3.5,
    double price = 10.1,
    double? value,
    int created = 1700000000,
    int? deleted,
  }) => db.customStatement(
    'INSERT INTO assets (owner_ref, id, asset_name, asset_type, quantity, '
    'avg_price, current_value_override, created_at, updated_at, deleted_at) '
    'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
    [
      owner,
      id,
      name,
      type,
      quantity,
      price,
      value,
      created,
      created + 5,
      deleted,
    ],
  );

  ProviderContainer app() {
    final index = SearchIndex(
      WithOldRecords(
        DatabaseSearchRecordSource(db),
        old: () => OldTablesSearchSource(db),
      ),
    );
    final c = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        searchIndexProvider.overrideWithValue(index),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  /// What every page with holdings shows [owner], to the last digit.
  Future<List<Object?>> shown(String owner) async {
    signIn(owner);
    final c = app();
    final rows = await repo().getAssets();
    final dashboard = await c.read(financeDashboardVMProvider.future);
    return [
      for (final r in rows) r.toJson(),
      // Read without an order: an undone deletion comes last there.
      for (final r in (await FinanceReadRepositoryImpl(
        db,
      ).getAssets())..sort((x, y) => x.id.compareTo(y.id)))
        (r.id, r.assetName, r.quantity, r.avgPrice, r.currentValueOverride),
      for (final v in await c.read(assetsProvider.future))
        (v.id, v.assetName, v.assetType, v.value),
      for (final r in rows)
        if (await c.read(assetDetailProvider(r.id).future) case final d?)
          (d.id, d.quantity, d.avgPrice, d.hasOverride, d.value, d.cost),
      await c.read(netWorthProvider.future),
      dashboard.netWorth,
      dashboard.formattedNetWorth,
      dashboard.allocation.toString(),
      rows.length,
    ];
  }

  Future<List<String>> names() async => [
    for (final r in await repo().getAssets()) r.assetName,
  ];

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    dir = await Directory.systemTemp.createTemp('single_store_holdings_');
    ScopeService.setCurrentUserId(null);
    await HiveService.initForTesting(
      dir.path,
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 7 + 5) % 256)),
    );
    db = AppDatabase.forTesting(NativeDatabase.memory());
    gate = DriftJournaledWriter(db, families: writeFamilies(db));
    JournaledWriters.current = gate;
    await use(_a);
    await holding(_a, _uuid);
    await holding(_a, _told, name: 'fund', type: 'fund', value: 1234.56);
    await holding(_a, 'h-0', name: 'empty', quantity: 0, price: 0);
    await holding(_a, 'h-gone', name: 'gone', deleted: 1700000100);
    await holding(_b, 'h-b', name: 'theirs', value: 0.1);
    await holding(_guest, 'h-g', name: 'of a guest', value: 0.2);
    await holding('', 'h-old', name: 'nobody', value: 99);
  });

  tearDown(() async {
    JournaledWriters.current = null;
    ScopeService.setCurrentUserId(null);
    await db.close();
    HiveService.debugClearOnDataChangedForTesting();
    await Hive.close();
    await dir.delete(recursive: true);
  });

  group('handover', () {
    test('each owner sees the same holdings, number and sum before and after; '
        'no old row is touched; what had no owner goes to nobody', () async {
      final owners = [_a, _b, _guest];
      final before = {for (final o in owners) o: await shown(o)};
      expect(before[_a]!.last, 3);
      expect(before[_a], contains(3.5 * 10.1 + 1234.56));
      expect(
        await (() async {
          signIn(_a);
          return names();
        })(),
        ['empty', 'fund', 'silver'],
      );
      final old = await oldTable();
      for (final o in owners) {
        await moved(o);
        for (final other in owners) {
          expect(
            (await shown(other)).toString(),
            before[other].toString(),
            reason: '$o: $other',
          );
        }
      }
      expect(await oldTable(), old);
      final mine = await records(_a);
      expect({for (final r in mine) r['form']}, {'finance_holding'});
      expect(mine, hasLength(4));
      expect(mine.where((r) => r['deleted'] == 1), hasLength(1));
      expect(
        (await records()).where((r) => '${r['payload']}'.contains('nobody')),
        isEmpty,
      );
    });

    test('switched off nothing moves', () async {
      expect((await move(_a, enabled: false)).step, LegacyHandoverStep.refused);
      expect(await records(), isEmpty);
    });

    test('one damaged row keeps the family on the old store, for its owner '
        'alone', () async {
      await db.customStatement(
        "UPDATE assets SET created_at = -5 WHERE id = '$_told'",
      );
      final before = (await shown(_a)).toString();
      final o = await move(_a);
      expect(o.step, LegacyHandoverStep.refused, reason: o.reason);
      expect(o.reason, isNot(contains('fund')), reason: 'no word of a person');
      expect(await records(), isEmpty);
      expect(await SingleStoreMarks.isOn(db, _a, _family), isFalse);
      expect((await shown(_a)).toString(), before);
      await moved(_b);
    });

    test('a cut at each step leaves all as it was; the next try is '
        'whole', () async {
      final before = (await shown(_a)).toString();
      for (final (table, cond) in [
        ('records', "NEW.source_ref LIKE '%$_uuid%'"),
        ('records', "NEW.source_ref LIKE '%h-gone%'"),
        ('legacy_copy_runs', "NEW.name = 'on'"),
      ]) {
        await db.customStatement(
          'CREATE TRIGGER cut BEFORE INSERT ON $table WHEN $cond '
          "BEGIN SELECT RAISE(ABORT, 'cut'); END",
        );
        await expectLater(move(_a), throwsA(anything), reason: cond);
        await db.customStatement('DROP TRIGGER cut');
        expect(await records(), isEmpty, reason: cond);
        expect((await shown(_a)).toString(), before, reason: cond);
      }
      await moved(_a);
      expect((await shown(_a)).toString(), before);
    });

    test('way back before the first write: the old store as it was, and a '
        'second handover is equal', () async {
      final before = (await shown(_a)).toString();
      await moved(_b);
      final theirs = await records(_b);
      await moved(_a);
      final back = await LegacyHandover(
        db,
        enabled: true,
      ).rollback(_a, 'test', family: _family);
      expect(back.step, LegacyHandoverStep.rolledBack);
      expect(await records(_a), isEmpty);
      expect(await records(_b), theirs);
      expect((await shown(_a)).toString(), before);
      await repo().upsertAsset(
        id: _uuid,
        assetName: 'silver',
        assetType: 'metal',
        quantity: 4,
      );
      final changed = (await shown(_a)).toString();
      await moved(_a);
      expect((await shown(_a)).toString(), changed);
    });

    for (final (what, write) in <(String, Future<void> Function())>[
      ('an add', () => repo().upsertAsset(assetName: 'n', assetType: 'fund')),
      (
        'a change',
        () => repo().upsertAsset(
          id: _uuid,
          assetName: 'silver',
          assetType: 'metal',
        ),
      ),
      ('a deletion', () => repo().deleteAsset(_uuid)),
    ]) {
      test('way back after $what: refused, nothing is lost', () async {
        await moved(_a);
        signIn(_a);
        await write();
        final was = (await records(_a), await shown(_a)).toString();
        final back = await LegacyHandover(
          db,
          enabled: true,
        ).rollback(_a, 'test', family: _family);
        expect(back.step, LegacyHandoverStep.refused);
        expect((await records(_a), await shown(_a)).toString(), was);
      });
    }

    test('the holdings of a guest stay the guest\'s: rows, records and '
        'mark', () async {
      for (final first in [false, true]) {
        await use(_guest);
        if (first) {
          await moved(_guest);
          await repo().upsertAsset(
            assetName: 'coin',
            assetType: 'cash',
            currentValueOverride: 2,
          );
        }
        final guests = (await shown(_guest)).toString();
        final mine = (await shown(_a)).toString();
        await use(_a);
        expect((await shown(_a)).toString(), mine);
        await use(_guest);
        expect((await shown(_guest)).toString(), guests);
      }
      expect(await names(), ['coin', 'of a guest']);
    });
  });

  for (final (name, on) in [('old table', false), ('record store', true)]) {
    group('in the $name', () {
      late String old;
      setUp(() async {
        if (on) await moved(_a);
        signIn(_a);
        old = await oldTable();
      });

      Future<void> untouched() async {
        if (on) {
          expect(await oldTable(), old, reason: 'the old writer is stopped');
        } else {
          expect(await records(_a), isEmpty);
        }
      }

      test('the screen adds, changes and deletes; a typed value and an empty '
          'one; order and values are the same', () async {
        final r = repo();
        final id = await r.upsertAsset(
          assetName: 'gold',
          assetType: 'metal',
          quantity: 0.125,
          avgPrice: 80.3,
          currentValueOverride: 11.07,
        );
        expect(await names(), ['empty', 'fund', 'gold', 'silver']);
        Future<AssetData> row() async =>
            (await r.getAssets()).singleWhere((x) => x.id == id);
        final made = await row();
        expect(
          (made.ownerRef, made.assetType, made.quantity, made.avgPrice),
          (_a, 'metal', 0.125, 80.3),
        );
        expect(made.currentValueOverride, 11.07);
        final c = app();
        final sum = 3.5 * 10.1 + 1234.56 + 11.07;
        expect(await c.read(netWorthProvider.future), closeTo(sum, 1e-9));
        expect(
          (await c.read(financeDashboardVMProvider.future)).netWorth,
          closeTo(sum, 1e-9),
        );
        expect(assetValueOf(made), 11.07);
        await r.upsertAsset(
          id: id,
          assetName: 'aurum',
          assetType: 'metal',
          quantity: 0.25,
          avgPrice: 80.3,
        );
        final changed = await row();
        expect(changed.currentValueOverride, isNull);
        expect(assetValueOf(changed), 0.25 * 80.3);
        expect(changed.createdAt, made.createdAt);
        expect(await names(), ['aurum', 'empty', 'fund', 'silver']);
        // A typed zero is a value, not an empty one.
        await r.upsertAsset(
          id: id,
          assetName: 'aurum',
          assetType: 'metal',
          quantity: 1,
          avgPrice: 5,
          currentValueOverride: 0,
        );
        expect(assetValueOf(await row()), 0);
        await r.deleteAsset(id);
        expect(await names(), ['empty', 'fund', 'silver']);
        await untouched();
      });

      test('what is deleted, missing or somebody else\'s is refused and '
          'changes nothing', () async {
        await moved(_b);
        signIn(_a);
        final before = await everything();
        for (final id in ['h-gone', 'none', 'h-b', 'h-g', 'h-old']) {
          await expectLater(
            repo().upsertAsset(id: id, assetName: 'x', assetType: 'x'),
            throwsA(isA<FinanceOwnerMutationDenied>()),
            reason: id,
          );
          if (id != 'h-gone') await repo().deleteAsset(id);
        }
        expect(await everything(), before);
      });

      test('undo of every step, newest first; another owner undoes '
          'nothing', () async {
        final states = <String>[], steps = <String>[];
        // The list of the screen; a row an undo put back stands last where a
        // page reads without an order.
        Future<String> listed() async =>
            [for (final x in await repo().getAssets()) x.toJson()].toString();
        Future<void> step(Future<void> Function() write) async {
          states.add(await listed());
          await write();
          steps.add(await lastJournal());
        }

        final port = DriftFinancePortfolioPort(db);
        await step(
          () => repo().upsertAsset(assetName: 'gold', assetType: 'metal'),
        );
        await step(
          () => repo().upsertAsset(
            id: _told,
            assetName: 'fund',
            assetType: 'fund',
            quantity: 2,
          ),
        );
        await step(() => repo().deleteAsset(_uuid));
        expect(steps.toSet(), hasLength(3));
        expect((await gate.undo(steps.last, ownerRef: _b)).ok, isFalse);
        for (var i = steps.length - 1; i >= 0; i--) {
          final u = await gate.undo(steps[i], ownerRef: _a);
          expect(u.ok, isTrue, reason: '$i: $u');
          expect(await listed(), states[i], reason: '$i');
        }
        expect(await port.holdings(_a), hasLength(3));
        await untouched();
      });

      test('a cut at each step of a write leaves the holding as it was; the '
          'same write then goes on', () async {
        final table = on ? 'records' : 'assets';
        for (final (what, cut, write) in [
          (
            'add',
            'INSERT ON $table',
            () => repo().upsertAsset(assetName: 'gold', assetType: 'metal'),
          ),
          (
            'change',
            'UPDATE ON $table',
            () => repo().upsertAsset(
              id: _uuid,
              assetName: 'zinc',
              assetType: 'metal',
            ),
          ),
          (
            'journal',
            'INSERT ON write_journals',
            () => repo().deleteAsset(_told),
          ),
        ]) {
          final before = (await shown(_a)).toString();
          final stores = (await oldTable(), await records()).toString();
          await db.customStatement(
            'CREATE TRIGGER cut BEFORE $cut '
            "BEGIN SELECT RAISE(ABORT, 'cut'); END",
          );
          await expectLater(write(), throwsA(anything), reason: what);
          await db.customStatement('DROP TRIGGER cut');
          expect((await shown(_a)).toString(), before, reason: what);
          expect((await oldTable(), await records()).toString(), stores);
          await write();
          expect((await shown(_a)).toString(), isNot(before), reason: what);
        }
        expect(await names(), ['empty', 'gold', 'zinc']);
      });

      test('the chat reads, adds, changes, corrects and removes the same '
          'rows', () async {
        final port = DriftFinancePortfolioPort(db);
        expect(
          {for (final h in await port.holdings(_a)) h.id: h.shown},
          {_uuid: 3.5 * 10.1, _told: 1234.56, 'h-0': 0.0},
        );
        expect(await port.currency(_a), 'USD');
        PortfolioRecord row(String id, {String name = 'x', double? value}) =>
            PortfolioRecord(
              id: id,
              name: name,
              type: 'crypto',
              quantity: 0.5,
              unitPrice: 7,
              value: value,
            );
        const id = 'finance_asset:story:2';
        await port.put(_a, id, row(id, name: 'token', value: 20), create: true);
        // A change keeps name and type; a correction writes the name too.
        await port.put(_a, _uuid, row(_uuid, name: 'other'), create: false);
        await port.amend(_a, _told, row(_told, name: 'bond', value: 3));
        final seen = {for (final x in await repo().getAssets()) x.id: x};
        expect((seen[id]!.assetName, assetValueOf(seen[id]!)), ('token', 20.0));
        expect(
          (seen[_uuid]!.assetName, seen[_uuid]!.assetType),
          ('silver', 'metal'),
        );
        expect(assetValueOf(seen[_uuid]!), 3.5);
        expect(
          (seen[_told]!.assetName, seen[_told]!.assetType),
          ('bond', 'fund'),
        );
        final before = (await oldTable(), await records()).toString();
        for (final gone in ['h-b', 'h-gone', 'none', 'h-old']) {
          for (final write in <Future<void> Function()>[
            () => port.put(_a, gone, row(gone), create: false),
            () => port.amend(_a, gone, row(gone)),
            () => port.remove(_a, gone),
          ]) {
            await expectLater(
              write(),
              throwsA(isA<FinanceStoryRowGone>()),
              reason: gone,
            );
          }
        }
        await expectLater(
          port.holdings(_b),
          throwsA(isA<FinanceStoryForeignOwner>()),
        );
        // An id that is taken is never written over by an add.
        await expectLater(
          port.put(_a, _told, row(_told), create: true),
          throwsA(anything),
        );
        expect((await oldTable(), await records()).toString(), before);
        await port.remove(_a, id);
        expect(await names(), ['bond', 'empty', 'silver']);
        await untouched();
      });

      test('the first holding of the setup: added, written again under its '
          'id, undone; an id of somebody else is refused', () async {
        final writer = FinanceWriteRepositoryImpl(db);
        final at = DateTime.utc(2026, 5, 6);
        Asset first(String id, {double? value}) => Asset(
          id: id,
          assetName: 'account',
          assetType: 'cash',
          quantity: 1,
          avgPrice: 250,
          currentValueOverride: value,
          createdAt: at,
          updatedAt: at,
        );
        final start = (await shown(_a)).toString();
        await writer.insertAsset(first('setup-1'));
        final add = await lastJournal();
        final once = (await shown(_a)).toString();
        expect(await names(), ['account', 'empty', 'fund', 'silver']);
        await writer.insertAsset(first('setup-1', value: 300));
        final again = await lastJournal();
        final r = (await repo().getAssets()).first;
        expect((r.id, assetValueOf(r)), ('setup-1', 300.0));
        expect(r.createdAt.isAtSameMomentAs(at), isTrue);
        expect((await gate.undo(again, ownerRef: _a)).ok, isTrue);
        expect((await shown(_a)).toString(), once);
        expect((await gate.undo(add, ownerRef: _a)).ok, isTrue);
        expect((await shown(_a)).toString(), start);
        // A deleted one comes back when it is given again, as before.
        await writer.insertAsset(first('h-gone'));
        expect(await names(), ['account', 'empty', 'fund', 'silver']);

        // Theirs, also when it stands only among the records.
        await moved(_b);
        signIn(_b);
        await writer.insertAsset(first('setup-b'));
        signIn(_a);
        final before = await everything();
        for (final id in ['h-b', 'h-g', 'h-old', 'setup-b']) {
          await expectLater(
            writer.insertAsset(first(id)),
            throwsA(isA<FinanceOwnerMutationDenied>()),
            reason: id,
          );
        }
        expect(await everything(), before);
        await untouched();
      });

      test('the search has each holding once, and the delete of a found one '
          'takes it', () async {
        await repo().upsertAsset(assetName: 'zither', assetType: 'other');
        final c = app();
        final index = c.read(searchIndexProvider);
        final source = WithOldRecords(
          DatabaseSearchRecordSource(db),
          old: () => OldTablesSearchSource(db),
        );
        Future<List<String>> having(String word) async => [
          for (final r in await source.recordsOf(_a))
            if (r.payload.contains(word)) r.id,
        ];
        for (final (word, n) in [
          ('fund', 1),
          ('zither', 1),
          ('gone', 0),
          ('theirs', 0),
          ('nobody', 0),
        ]) {
          expect(await having(word), hasLength(n), reason: word);
        }
        final deletes = c.read(foundRecordDeleteProvider);
        for (final word in ['fund', 'zither']) {
          final ref = (await having(word)).single;
          final hit = (await index.open(
            ref,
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
        expect(await names(), ['empty', 'silver']);
        await untouched();
      });

      test('a file of all records holds every holding once; so does the '
          'PDF', () async {
        await repo().upsertAsset(assetName: 'zither', assetType: 'other');
        final z = await FullExportService(
          databases: {'app_database': db},
          appVersion: 'test',
          financeScope: FinanceExportOwnerScope.capture,
        ).buildZip();
        final j = jsonDecode(
          utf8.decode(
            ZipDecoder().decodeBytes(z).findFile('db/assets.json')!.content
                as List<int>,
          ),
        );
        final rows = j is List ? j : (j as Map).values.whereType<List>().first;
        expect(
          {for (final r in rows) (r as Map)['asset_name']},
          {'silver', 'fund', 'empty', 'gone', 'zither'},
        );
        expect(rows, hasLength(5));
        final text = const RecordsPdfService().read(z).allText.join('\n');
        for (final word in ['silver', 'zither']) {
          expect(word.allMatches(text), hasLength(1), reason: word);
        }
        expect(text, isNot(contains('theirs')));
      });

      test('erasing the account takes its holdings, records and mark, nobody '
          'else\'s', () async {
        await moved(_b);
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
        expect(await repo().getAssets(), isEmpty);
        expect(await oldTable(), isNot(contains(_uuid)));
        expect(await oldTable(), contains('nobody'));
        expect(
          (await records(_b), await shown(_b), await shown(_guest)).toString(),
          theirs,
        );
      });

      test('a holding of the older box is no holding of the table: the day\'s '
          'sum reads the box, the portfolio the table', () async {
        final box = FinanceRepository();
        await box.ensureBoxOpen();
        // A row an older build left.
        await box.saveAsset(
          PortfolioAsset(
            id: 'box-1',
            name: 'older',
            type: 'x',
            currentValue: 7,
          ),
        );
        final was = Hive.box<Map>(FinanceRepository.assetsBoxName).toMap();
        final before = (await shown(_a)).toString();
        await repo().upsertAsset(
          assetName: 'gold',
          assetType: 'metal',
          currentValueOverride: 5,
        );
        final c = app();
        await c.read(financeRepoProvider).ensureBoxOpen();
        expect([for (final a in c.read(portfolioProvider)) a.id], ['box-1']);
        final today = c.read(financeSummaryProvider(DateTime.now()));
        expect(today.totalPortfolio, 7);
        expect(
          await c.read(netWorthProvider.future),
          closeTo(3.5 * 10.1 + 1234.56 + 5, 1e-9),
        );
        expect(before, isNot(contains('older')));
        expect(await names(), ['empty', 'fund', 'gold', 'silver']);
        expect(
          '${Hive.box<Map>(FinanceRepository.assetsBoxName).toMap()}',
          '$was',
        );
        expect(
          (await records()).where((r) => '${r['payload']}'.contains('older')),
          isEmpty,
        );
      });
    });
  }

  test('a write from before the handover is undone after it, in the store '
      'that counts now', () async {
    final start = (await shown(_a)).toString();
    final undo = <String>[];
    await repo().upsertAsset(assetName: 'gold', assetType: 'metal');
    undo.add(await lastJournal());
    await repo().upsertAsset(id: _uuid, assetName: 'tin', assetType: 'metal');
    undo.add(await lastJournal());
    await repo().deleteAsset(_told);
    undo.add(await lastJournal());
    await moved(_a);
    signIn(_a);
    final old = await oldTable();
    for (final id in undo.reversed) {
      final u = await gate.undo(id, ownerRef: _a);
      expect(u.ok, isTrue, reason: '$u');
    }
    expect((await shown(_a)).toString(), start);
    expect(await oldTable(), old);
  });

  test('a field of a newer version stays through a change, a deletion and its '
      'undo', () async {
    await moved(_a);
    signIn(_a);
    await db.customStatement(
      "UPDATE records SET payload = json_set(payload, '\$.later', 'x')",
    );
    await repo().upsertAsset(id: _uuid, assetName: 'tin', assetType: 'metal');
    await DriftFinancePortfolioPort(db).remove(_a, _told);
    await repo().deleteAsset(_uuid);
    expect((await gate.undo(await lastJournal(), ownerRef: _a)).ok, isTrue);
    for (final r in await records(_a)) {
      expect(jsonDecode(r['payload']! as String), containsPair('later', 'x'));
    }
    expect(await names(), ['empty', 'tin']);
  });
}
