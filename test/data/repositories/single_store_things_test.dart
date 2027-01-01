// L2-229: standing things with their services and reminders in one store.
// The two child tables have no owner of their own: a row is whose its thing
// is. A guest of a phone without an account writes rows without a named
// owner, and those move to the first account; so do the guest's records.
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
import 'package:lifeos/application/story/kinds/asset_kind.dart';
import 'package:lifeos/application/story/kinds/asset_story_port.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/core/export/records_pdf_service.dart';
import 'package:lifeos/core/search/old_record_search.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/services/moved_records.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/legacy_copy_sources.dart';
import 'package:lifeos/data/repositories/legacy_handover.dart';
import 'package:lifeos/data/repositories/single_store_rows.dart';
import 'package:lifeos/data/repositories/write/asset_story_writes.dart'
    show AssetRowGone;
import 'package:lifeos/data/repositories/write/asset_writes.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/sources/old_tables_search_source.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/compute/import_model.dart';
import 'package:lifeos/domain/migration/legacy_copy_plan.dart';
import 'package:lifeos/domain/migration/legacy_kind_map.dart';
import 'package:lifeos/domain/registry/record_forms.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/finance/data/finance_export_owner_scope.dart';
import 'package:lifeos/features/import/domain/import_apply_service.dart';
import 'package:lifeos/features/import/domain/import_providers.dart';

const _a = 'acct:user-a', _b = 'acct:user-b', _guest = 'guest';
const _family = SingleStoreFamily.things;
const _tables = [
  'physical_assets',
  'asset_maintenance_records',
  'asset_reminders',
];
const _uuid = '11111111-1111-4111-8111-111111111111';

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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  late AppDatabase db;
  late DriftJournaledWriter gate;

  String? user(String owner) =>
      owner == _guest ? null : owner.substring('acct:'.length);
  void signIn(String owner) => ScopeService.setCurrentUserId(user(owner));

  /// Another person takes the phone: the rows follow, as in the app.
  Future<void> use(String owner) async {
    signIn(owner);
    await AccountRowsFollow(db, _NoReminders()).run();
  }

  AssetsRepository repo() => AssetsRepository(db);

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

  Future<String> oldTables() async => jsonEncode([
    for (final t in _tables) await all('SELECT * FROM $t ORDER BY rowid'),
  ]);

  Future<List<Map<String, Object?>>> records([String? owner]) => all(
    'SELECT * FROM records '
    '${owner == null ? '' : "WHERE owner_ref = '$owner' "}ORDER BY rowid',
  );

  Future<String> everything() async => jsonEncode([
    await oldTables(),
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

  Future<void> thing(
    String owner,
    String id, {
    String name = 'bicycle',
    int? deleted,
  }) => db.customStatement(
    'INSERT INTO physical_assets (owner_ref, id, name, kind, purchase_date, '
    'purchase_cost, currency, warranty_until, serial_no, make, model_year, '
    'mileage_km, fuel_type, created_at, updated_at, deleted_at) VALUES '
    "(?, ?, ?, 'vehicle', '2026-02-03', 1250.5, 'TRY', '2027-02-03', 'S-1', "
    "'Maker', 2024, 1200.5, 'gasoline', 1700000000, 1700000005, ?)",
    [owner, id, name, deleted],
  );

  Future<void> service(
    String thing,
    String id, {
    String day = '2026-03-04',
    double? amount = 40.25,
    String note = 'chain',
    int? deleted,
  }) => db.customStatement(
    'INSERT INTO asset_maintenance_records (id, asset_id, type, amount, '
    'date, odometer_km, energy_kwh, note, finance_tx_id, created_at, '
    "updated_at, deleted_at) VALUES (?, ?, 'service', ?, ?, 1100, 2.5, ?, "
    "'tx-1', 1700000000, 1700000005, ?)",
    [id, thing, amount, day, note, deleted],
  );

  Future<void> reminder(
    String thing,
    String id, {
    String title = 'new tyres',
    int? deleted,
  }) => db.customStatement(
    'INSERT INTO asset_reminders (id, asset_id, kind, title, due_date, '
    "due_mileage_km, created_at, updated_at, deleted_at) VALUES (?, ?, "
    "'custom', ?, '2027-04-05', 1500, 1700000000, 1700000005, ?)",
    [id, thing, title, deleted],
  );

  /// Everything the screens show [owner], and its totals.
  Future<List<Object?>> shown(String owner) async {
    signIn(owner);
    final out = <Object?>[];
    var services = 0, due = 0;
    var money = 0.0;
    for (final t in await repo().getAssets()) {
      out.add(t.toJson()..remove('ownerRef'));
      money += t.purchaseCost ?? 0;
      for (final r in await repo().getRecords(t.id)) {
        services++;
        money += r.amount ?? 0;
        out.add(r.toJson());
      }
      for (final r in await repo().getReminders(t.id)) {
        due++;
        out.add(r.toJson());
      }
    }
    return out..add([services, due, money]);
  }

  Future<List<String>> names() async => [
    for (final t in await repo().getAssets()) t.name,
  ];

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    dir = await Directory.systemTemp.createTemp('single_store_things_');
    ScopeService.setCurrentUserId(null);
    await HiveService.initForTesting(
      dir.path,
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 7 + 5) % 256)),
    );
    db = AppDatabase.forTesting(NativeDatabase.memory());
    gate = DriftJournaledWriter(db, families: writeFamilies(db));
    JournaledWriters.current = gate;
  });

  tearDown(() async {
    JournaledWriters.current = null;
    ScopeService.setCurrentUserId(null);
    await db.close();
    HiveService.debugClearOnDataChangedForTesting();
    await Hive.close();
    await dir.delete(recursive: true);
  });

  /// The phone of two accounts and a later guest; the first one is [_a].
  Future<void> twoAccounts() async {
    await use(_a);
    await thing(_a, _uuid);
    await thing(_a, 'asset:story:1', name: 'fridge');
    await thing(_a, 't-gone', name: 'gone', deleted: 1700000100);
    await thing(_b, 't-b', name: 'theirs');
    await thing(_guest, 't-g', name: 'of a guest');
    await service(_uuid, 's-1');
    await service(_uuid, 's-2', day: '2026-05-06', amount: 1.5, note: 'oil');
    await service(_uuid, 's-gone', note: 'bolt', deleted: 1700000100);
    await service('asset:story:1', 's-3', amount: null, note: '');
    await service('t-gone', 's-4', note: 'of the gone', deleted: 1700000100);
    await service('t-b', 's-b', note: 'their chain');
    await reminder(_uuid, 'r-1');
    await reminder('asset:story:1', 'r-2', title: 'filter');
    await reminder('t-b', 'r-b', title: 'their tyres');
    signIn(_a);
  }

  group('handover', () {
    setUp(twoAccounts);

    test('each owner sees the same things, services and reminders before and '
        'after, totals equal; no old row is touched', () async {
      final owners = [_a, _b, _guest];
      final before = {for (final o in owners) o: await shown(o)};
      expect(before[_a]!.last, [3, 2, 2542.75]);
      final old = await oldTables();
      for (final o in owners) {
        await moved(o);
        for (final other in owners) {
          expect(await shown(other), before[other], reason: '$o: $other');
        }
      }
      expect(await oldTables(), old);
      // The children went to the owner of their thing, the deleted along.
      expect(
        {
          for (final o in owners)
            o: [for (final r in await records(o)) r['form']],
        },
        {
          _a: hasLength(3 + 5 + 2),
          _b: ['thing', 'thing_service', 'thing_reminder'],
          _guest: ['thing'],
        },
      );
    });

    test('switched off nothing moves', () async {
      expect((await move(_a, enabled: false)).step, LegacyHandoverStep.refused);
      expect(await records(), isEmpty);
    });

    test('one damaged row of a child keeps the whole family on the old '
        'store', () async {
      await db.customStatement(
        "UPDATE asset_reminders SET created_at = -5 WHERE id = 'r-1'",
      );
      final before = await shown(_a);
      final o = await move(_a);
      expect(o.step, LegacyHandoverStep.refused, reason: o.reason);
      expect(o.reason, isNot(contains('tyres')), reason: 'no word of a person');
      expect(await records(), isEmpty);
      expect(await SingleStoreMarks.isOn(db, _a, _family), isFalse);
      expect(await shown(_a), before);
      await moved(_b);
    });

    test('a cut at every table and at the mark leaves all as it was; the '
        'next try is whole', () async {
      final before = await shown(_a);
      for (final (table, cond) in [
        ('records', "NEW.form = 'thing'"),
        ('records', "NEW.source_ref LIKE '%s-3%'"),
        ('records', "NEW.source_ref LIKE '%r-2%'"),
        ('legacy_copy_runs', "NEW.name = 'on'"),
      ]) {
        await db.customStatement(
          'CREATE TRIGGER cut BEFORE INSERT ON $table WHEN $cond '
          "BEGIN SELECT RAISE(ABORT, 'cut'); END",
        );
        await expectLater(move(_a), throwsA(anything), reason: cond);
        await db.customStatement('DROP TRIGGER cut');
        expect(await records(), isEmpty, reason: cond);
        expect(await SingleStoreMarks.isOn(db, _a, _family), isFalse);
        expect(await shown(_a), before, reason: cond);
      }
      await moved(_a);
      expect(await shown(_a), before);
    });

    test('a thing without a named owner holds the family back, until the '
        'first account has it', () async {
      await thing('', 't-old', name: 'attic lamp');
      await reminder('t-old', 'r-old', title: 'bulb');
      final o = await move(_a);
      expect(o.step, LegacyHandoverStep.refused, reason: o.reason);
      expect(await records(), isEmpty);
      await use(_a);
      final before = await shown(_a);
      expect(await names(), contains('attic lamp'));
      await moved(_a);
      expect(await shown(_a), before);
    });

    test('a row whose thing is not there at all: shown to nobody before and '
        'after, it stays and holds nobody up', () async {
      await db.customStatement('PRAGMA foreign_keys = OFF');
      await service('t-never', 's-lost');
      final before = await shown(_a);
      await moved(_a);
      expect(await shown(_a), before);
      expect(
        (await records()).where((r) => '${r['source_ref']}'.contains('lost')),
        isEmpty,
      );
      expect(await oldTables(), contains('s-lost'));
    });

    test('way back before the first write: the old store as it was, and a '
        'second handover is equal', () async {
      final before = await shown(_a);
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
      expect(await shown(_a), before);
      await repo().updateMileage(_uuid, 1300);
      final changed = await shown(_a);
      await moved(_a);
      expect(await shown(_a), changed);
    });

    for (final (what, write) in <(String, Future<void> Function())>[
      (
        'a new service',
        () => repo().insertRecord(
          assetId: _uuid,
          type: 'fuel',
          date: DateTime(2026, 6, 7),
        ),
      ),
      ('a changed thing', () => repo().updateMileage(_uuid, 1300)),
      ('a deleted reminder', () => repo().softDeleteReminder('r-1')),
    ]) {
      test('way back after $what: refused, nothing is lost', () async {
        await moved(_a);
        signIn(_a);
        await write();
        final was = (await records(_a), await shown(_a));
        final back = await LegacyHandover(
          db,
          enabled: true,
        ).rollback(_a, 'test', family: _family);
        expect(back.step, LegacyHandoverStep.refused);
        expect((await records(_a), await shown(_a)).toString(), '$was');
      });
    }
  });

  for (final (name, on) in [('old tables', false), ('record store', true)]) {
    group('in the $name', () {
      late String old;
      setUp(() async {
        await twoAccounts();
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

      test('the screen adds, changes and deletes a thing with its services '
          'and reminders; order and values are the same', () async {
        final r = repo();
        expect(await names(), ['bicycle', 'fridge']);
        final id = await r.upsertAsset(
          name: 'car',
          kind: 'vehicle',
          purchaseCost: 12.5,
          currency: 'EUR',
          fuelType: 'ev',
        );
        final car = (await r.getAsset(id))!;
        expect(
          (car.name, car.purchaseCost, car.currency, car.ownerRef),
          ('car', 12.5, 'EUR', _a),
        );
        expect(await names(), ['bicycle', 'car', 'fridge']);
        await r.upsertAsset(id: id, name: 'van', kind: 'vehicle');
        final van = (await r.getAsset(id))!;
        expect((van.name, van.createdAt), ('van', car.createdAt));
        expect(van.purchaseCost, isNull);
        expect(van.currency, 'USD', reason: 'the default of the table');
        await r.updateMileage(id, 77.5);
        expect((await r.getAsset(id))!.mileageKm, 77.5);

        final first = await r.insertRecord(
          assetId: id,
          type: 'charge',
          amount: 3.25,
          date: DateTime(2026, 7, 8),
          energyKwh: 40,
          note: 'at home',
        );
        final second = await r.insertRecord(
          assetId: id,
          type: 'tax',
          date: DateTime(2026, 9, 1),
        );
        expect(
          [for (final x in await r.getRecords(id)) x.id],
          [second, first],
          reason: 'newest day first',
        );
        await r.setRecordFinanceTx(first, 'tx-9');
        final got = (await r.getRecords(id)).last;
        expect(
          (got.type, got.amount, got.date, got.energyKwh, got.note),
          ('charge', 3.25, '2026-07-08', 40.0, 'at home'),
        );
        expect(await r.softDeleteRecord(first), 'tx-9');
        expect([for (final x in await r.getRecords(id)) x.id], [second]);

        final due = await r.upsertReminder(
          assetId: id,
          title: 'wash',
          dueMileageKm: 90,
        );
        await r.upsertReminder(id: due, assetId: id, dueDate: '2027-01-02');
        final kept = (await r.getReminders(id)).single;
        expect((kept.id, kept.title), (due, ''));
        expect((kept.dueDate, kept.dueMileageKm), ('2027-01-02', null));
        // The proposals: those of a kind that is there already are left out.
        await r.applyMaintenanceTemplates(id, now: DateTime(2026, 10, 1));
        final proposed = await r.getReminders(id);
        expect(proposed.length, greaterThan(1));
        await r.applyMaintenanceTemplates(id, now: DateTime(2026, 10, 1));
        expect(await r.getReminders(id), hasLength(proposed.length));

        await r.softDeleteAsset(id);
        expect(await r.getAsset(id), isNull);
        expect(await names(), ['bicycle', 'fridge']);
        expect(await r.getRecords(id), isEmpty);
        expect(await r.getReminders(id), isEmpty);
        await untouched();
      });

      test('what is somebody else\'s, or not there, is refused and changes '
          'nothing', () async {
        await moved(_b);
        final r = repo();
        signIn(_b);
        await r.upsertAsset(id: 't-new', name: 'their new', kind: 'other');
        await r.upsertReminder(id: 'r-new', assetId: 't-new', title: 'new');
        signIn(_a);
        // Of the guest only the old row stands, of these two only records.
        final before = await everything();
        Matcher refused() => throwsA(isA<NotOwnedRecord>());
        for (final id in ['t-b', 't-g', 't-new']) {
          await expectLater(
            r.upsertAsset(id: id, name: 'x', kind: 'other'),
            refused(),
          );
          await r.updateMileage(id, 1);
          await r.softDeleteAsset(id);
          expect(await r.getAsset(id), isNull);
        }
        for (final id in ['t-b', 't-g', 'none']) {
          await expectLater(
            r.insertRecord(assetId: id, type: 'x', date: DateTime(2026)),
            refused(),
            reason: 'a child of another owner\'s thing: $id',
          );
          await expectLater(
            r.upsertReminder(assetId: id, title: 'x'),
            refused(),
            reason: id,
          );
        }
        // An id that the other owner's child has.
        for (final id in ['r-b', 'r-new']) {
          await expectLater(
            r.upsertReminder(id: id, assetId: _uuid, title: 'x'),
            refused(),
            reason: id,
          );
        }
        await r.softDeleteReminder('r-b');
        expect(await r.softDeleteRecord('s-b'), isNull);
        await r.setRecordFinanceTx('s-b', 'x');
        expect(await r.getRecords('t-b'), isEmpty);
        expect(await r.getReminders('t-b'), isEmpty);
        expect(await everything(), before);
      });

      test('undo of every step, newest first, and of a deleted thing with '
          'all its rows', () async {
        final r = repo();
        final states = <List<Object?>>[];
        final steps = <String>[];
        Future<void> step(Future<void> Function() write) async {
          states.add(await shown(_a));
          await write();
          steps.add(await lastJournal());
        }

        const added = '22222222-2222-4222-8222-222222222222';
        await step(() => r.upsertAsset(id: added, name: 'boat', kind: 'other'));
        await step(() => r.updateMileage(_uuid, 5));
        await step(
          () => r.insertRecord(
            assetId: _uuid,
            type: 'fuel',
            date: DateTime(2026, 8, 9),
          ),
        );
        await step(() => r.setRecordFinanceTx('s-1', null));
        await step(() => r.softDeleteRecord('s-2'));
        await step(() => r.upsertReminder(assetId: added, title: 'paint'));
        await step(() => r.softDeleteReminder('r-1'));
        await step(() => r.softDeleteAsset(_uuid));
        expect(steps.toSet(), hasLength(steps.length));
        expect(await names(), ['boat', 'fridge']);
        expect((await gate.undo(steps.last, ownerRef: _b)).ok, isFalse);
        for (var i = steps.length - 1; i >= 0; i--) {
          final u = await gate.undo(steps[i], ownerRef: _a);
          expect(u.ok, isTrue, reason: '$i: $u');
          expect(await shown(_a), states[i], reason: '$i');
        }
        await untouched();
      });

      test('a cut inside the deletion of a thing leaves the thing, its '
          'services and its reminders', () async {
        final table = on ? 'records' : 'asset_reminders';
        final before = (await shown(_a), await everything()).toString();
        await db.customStatement(
          'CREATE TRIGGER cut BEFORE UPDATE ON $table '
          'WHEN ${on ? "NEW.form = 'thing_reminder'" : '1'} '
          "BEGIN SELECT RAISE(ABORT, 'cut'); END",
        );
        Object? error;
        try {
          await repo().softDeleteAsset(_uuid);
        } catch (e) {
          error = e;
        }
        expect(error, isNotNull);
        await db.customStatement('DROP TRIGGER cut');
        final now = (await shown(_a), await everything()).toString();
        expect(now.replaceAll(RegExp(r'\{[^{}]*failed[^{}]*\},?'), ''), before);
        await repo().softDeleteAsset(_uuid);
        expect(await names(), ['fridge']);
      });

      test('the chat reads, adds, changes and removes the same rows', () async {
        final port = GateAssetStoryPort(db);
        expect(
          {for (final t in await port.things(_a)) t.id},
          {_uuid, 'asset:story:1'},
        );
        expect(
          {for (final d in await port.reminders(_a)) d.id},
          {'r-1', 'r-2'},
        );
        const told = 'asset:story:2';
        await port.createThing(
          _a,
          told,
          name: 'oven',
          kind: 'appliance',
          purchaseDate: '2026-11-12',
        );
        expect(await port.thingInUse(_a, told), isFalse);
        await port.setWarranty(_a, told, '2028-11-12');
        await port.putReminder(
          _a,
          const AssetDue(
            id: 'reminder:story:1',
            assetId: told,
            kind: 'service',
            dueDate: '2027-11-12',
          ),
          create: true,
        );
        await port.putReminder(
          _a,
          const AssetDue(
            id: 'reminder:story:1',
            assetId: told,
            kind: 'service',
            dueKm: 5,
          ),
          create: false,
        );
        // Another thing's reminder, another owner's thing.
        for (final (id, of) in [('r-1', told), ('r-b', told), ('r-1', 't-b')]) {
          await expectLater(
            port.putReminder(
              _a,
              AssetDue(id: id, assetId: of, kind: 'service', dueKm: 1),
              create: false,
            ),
            throwsA(isA<AssetRowGone>()),
            reason: '$id of $of',
          );
        }
        await expectLater(
          port.setWarranty(_a, 't-b', '2028-01-01'),
          throwsA(isA<AssetRowGone>()),
        );
        final oven = (await repo().getAsset(told))!;
        expect((oven.name, oven.warrantyUntil), ('oven', '2028-11-12'));
        final due = (await repo().getReminders(told)).single;
        expect((due.dueDate, due.dueMileageKm), (null, 5.0));
        expect(await port.thingInUse(_a, told), isTrue);
        await expectLater(
          port.removeThing(_a, told),
          throwsA(isA<AssetInUse>()),
        );
        await port.amendThing(
          _a,
          const AssetThing(id: told, name: 'stove', kind: 'appliance'),
        );
        expect((await repo().getAsset(told))!.name, 'stove');
        await port.removeReminder(_a, 'reminder:story:1');
        await port.removeThing(_a, told);
        expect(await names(), ['bicycle', 'fridge']);
        await untouched();
      });

      test('the import knows a service that is there already', () async {
        final known = DriftImportDedupSource(db);
        Future<bool> has(String id, int day, double? amount) =>
            known.assetRecordExists(id, DateTime(2026, 3, day), amount);
        expect(await has(_uuid, 4, 40.25), isTrue);
        expect(await has(_uuid, 4, null), isTrue);
        expect(await has(_uuid, 4, 41), isFalse);
        expect(await has(_uuid, 5, null), isFalse);
        expect(await has('asset:story:1', 4, 40.25), isFalse);
        expect(await has('t-b', 4, 40.25), isFalse);
        await repo().softDeleteRecord('s-1');
        expect(await has(_uuid, 4, 40.25), isFalse);
      });

      test('the search has each standing row once, none of a thing that is '
          'gone', () async {
        // The thing is gone, its service is not.
        await db.customStatement(
          on
              ? 'UPDATE records SET deleted = 0, deleted_at = NULL WHERE '
                    "source_ref LIKE '%s-4%'"
              : "UPDATE asset_maintenance_records SET deleted_at = NULL "
                    "WHERE id = 's-4'",
        );
        final source = WithOldRecords(
          DatabaseSearchRecordSource(db),
          old: () => OldTablesSearchSource(db),
        );
        Future<int> having(String word) async => [
          for (final r in await source.recordsOf(_a))
            if (r.payload.contains(word)) r,
        ].length;
        for (final (word, n) in [
          ('fridge', 1),
          ('chain', 1),
          ('filter', 1),
          ('of the gone', 0),
          ('their', 0),
        ]) {
          expect(await having(word), n, reason: word);
        }
        await repo().upsertReminder(assetId: _uuid, title: 'zither');
        expect(await having('zither'), 1);
        await repo().softDeleteAsset(_uuid);
        for (final word in ['bicycle', 'chain', 'zither']) {
          expect(await having(word), 0, reason: word);
        }
      });

      test('a file of all records holds every row once; so does the PDF, '
          'also when nobody has money records', () async {
        Future<Uint8List> zip({required bool owner}) => FullExportService(
          databases: {'app_database': db},
          appVersion: 'test',
          financeScope: owner ? FinanceExportOwnerScope.capture : null,
        ).buildZip();
        await repo().upsertReminder(assetId: _uuid, title: 'zither');
        for (final owner in [true, false]) {
          final z = await zip(owner: owner);
          final files = ZipDecoder().decodeBytes(z);
          List<Object?> rows(String t) {
            final j = jsonDecode(
              utf8.decode(files.findFile('db/$t.json')!.content as List<int>),
            );
            return j is List ? j : (j as Map).values.whereType<List>().first;
          }

          expect(rows('physical_assets'), hasLength(3), reason: '$owner');
          expect(rows('asset_maintenance_records'), hasLength(5));
          expect(rows('asset_reminders'), hasLength(3));
          for (final t in _tables) {
            expect(jsonEncode(rows(t)), isNot(contains('their')));
          }
          final text = const RecordsPdfService().read(z).allText.join('\n');
          for (final word in ['fridge', 'chain', 'filter', 'zither']) {
            expect(
              word.allMatches(text),
              hasLength(1),
              reason: '$word, money owner: $owner',
            );
          }
        }
      });

      test('erasing the account takes its rows, records and mark, nobody '
          'else\'s', () async {
        await moved(_b);
        final theirs = (
          await records(_b),
          await shown(_b),
          await shown(_guest),
        ).toString();
        signIn(_a);
        await OwnedRows.deleteOf(db, ScopeService.currentScope());
        expect(await records(_a), isEmpty);
        expect(await SingleStoreMarks.isOn(db, _a, _family), isFalse);
        expect(await repo().getAssets(), isEmpty);
        expect(await oldTables(), isNot(contains(_uuid)));
        expect(
          (await records(_b), await shown(_b), await shown(_guest)).toString(),
          theirs,
        );
      });
    });
  }

  test('a write from before the handover is undone after it, in the store '
      'that counts now', () async {
    await twoAccounts();
    final start = await shown(_a);
    final undo = <String>[];
    await repo().updateMileage(_uuid, 5);
    undo.add(await lastJournal());
    await repo().insertRecord(
      assetId: _uuid,
      type: 'fuel',
      date: DateTime(2026, 8, 9),
    );
    undo.add(await lastJournal());
    await repo().upsertReminder(id: 'r-1', assetId: _uuid, title: 'other');
    undo.add(await lastJournal());
    await repo().softDeleteAsset(_uuid);
    undo.add(await lastJournal());
    await moved(_a);
    signIn(_a);
    final old = await oldTables();
    for (final id in undo.reversed) {
      final u = await gate.undo(id, ownerRef: _a);
      expect(u.ok, isTrue, reason: '$u');
    }
    expect(await shown(_a), start);
    expect(await oldTables(), old);
  });

  test('a field of a newer version stays with the record through a change, a '
      'deletion and its undo', () async {
    await twoAccounts();
    await moved(_a);
    signIn(_a);
    await db.customStatement(
      "UPDATE records SET payload = json_set(payload, '\$.later', 'x')",
    );
    await repo().updateMileage(_uuid, 9);
    await repo().upsertReminder(id: 'r-1', assetId: _uuid, title: 'other');
    await repo().softDeleteAsset(_uuid);
    expect((await gate.undo(await lastJournal(), ownerRef: _a)).ok, isTrue);
    for (final r in await records(_a)) {
      expect(jsonDecode(r['payload']! as String), containsPair('later', 'x'));
    }
    expect((await repo().getAsset(_uuid))!.mileageKm, 9);
  });

  test('a child is only written beside a record of its thing', () async {
    await twoAccounts();
    await moved(_a);
    await moved(_b);
    final rows = SingleStoreRows(db, db.assetReminders);
    AssetRemindersCompanion due(String of) => AssetRemindersCompanion.insert(
      id: 'r-new',
      assetId: of,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    );
    final before = await records();
    for (final of in ['t-b', 't-g', 'none']) {
      await expectLater(
        rows.insert(_a, due(of)),
        throwsA(isA<SingleStoreRefused>()),
        reason: of,
      );
      await expectLater(
        rows.update(_a, 'r-1', AssetRemindersCompanion(assetId: Value(of))),
        throwsA(isA<SingleStoreRefused>()),
        reason: of,
      );
    }
    expect(await records(), before);
    await rows.insert(_a, due('asset:story:1'));
    expect(await records(_a), hasLength(11));
  });

  group('a service no record can hold, from a file', () {
    late ProviderContainer app;
    setUp(() {
      app = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
      );
      addTearDown(app.dispose);
    });

    ImportRow row(int year, double amount, String note) => ImportRow(
      kind: ImportRowKind.costRecord,
      date: DateTime(year, 7, 8),
      sourceLine: 1,
      amount: amount,
      note: note,
    );
    final file = [row(1969, 7.5, 'first owner'), row(2026, 8.5, 'brakes')];

    Future<(List<ImportRowDecision>, ImportApplyResult)> import(
      String thing, {
      bool anyway = false,
    }) async {
      final way = app.read(importApplyServiceProvider);
      final plan = await way.planImport(file, targetAssetId: thing);
      return (
        [for (final i in plan.items) i.decision],
        await way.apply(plan, includeDuplicates: anyway),
      );
    }

    Future<String> pdf() async => const RecordsPdfService()
        .read(
          await FullExportService(
            databases: {'app_database': db},
            appVersion: 'test',
            financeScope: FinanceExportOwnerScope.capture,
          ).buildZip(),
        )
        .allText
        .join('\n');

    Future<int> found(String word) async => [
      for (final r in await WithOldRecords(
        DatabaseSearchRecordSource(db),
        old: () => OldTablesSearchSource(db),
      ).recordsOf(OwnerAtWrite.now().ownerRef))
        if (r.payload.contains(word)) r,
    ].length;

    test('in the old tables it is written as ever', () async {
      await twoAccounts();
      final (plan, r) = await import(_uuid);
      expect(plan, [ImportRowDecision.apply, ImportRowDecision.apply]);
      expect((r.written, r.notTaken.length), (2, 0));
      expect(await repo().getRecords(_uuid), hasLength(4));
      expect((await import(_uuid)).$2.skippedDuplicates, 2);
    });

    for (final (what, old) in [
      ('a thing of the old store', true),
      ('a thing made since', false),
    ]) {
      test('after the handover, $what: kept and listed, the others are '
          'records; the same file again adds nothing', () async {
        await twoAccounts();
        await moved(_a);
        signIn(_a);
        final thing = old
            ? _uuid
            : await repo().upsertAsset(name: 'moped', kind: 'vehicle');
        final before = (await repo().getRecords(thing)).length;
        final recordsBefore = (await records(_a)).length;
        final (plan, r) = await import(thing);
        expect(plan, [ImportRowDecision.notTaken, ImportRowDecision.apply]);
        expect((r.written, r.skippedDuplicates), (1, 0));
        expect(r.byKind, {ImportRowKind.costRecord: 1});
        expect(r.notTaken.single.row, same(file.first));
        expect(r.notTaken.single.reason, 'before1970');
        expect(await records(_a), hasLength(recordsBefore + 1));
        expect([
          for (final x in await repo().getRecords(thing)) x.note,
        ], allOf(contains('brakes'), hasLength(before + 1)));
        final kept = [
          ...await all(
            'SELECT date, amount, note FROM asset_maintenance_records '
            "WHERE date < '1970'",
          ),
          for (final h in await all(
            "SELECT payload FROM legacy_holds WHERE owner_ref = '$_a' "
            "AND source_ref LIKE 'import/%'",
          ))
            {
              for (final k in ['date', 'amount', 'note'])
                k: (jsonDecode(h['payload']! as String) as Map)[k],
            },
        ];
        expect(kept, [
          {'date': '1969-07-08', 'amount': 7.5, 'note': 'first owner'},
        ]);

        final (again, second) = await import(thing);
        expect(again, everyElement(ImportRowDecision.duplicate));
        expect((second.written, second.skippedDuplicates), (0, 2));
        expect(await records(_a), hasLength(recordsBefore + 1));
        expect('first owner'.allMatches(await pdf()), hasLength(1));
        expect('brakes'.allMatches(await pdf()), hasLength(1));
        // No screen shows it, so the search does not offer it either.
        expect((await found('first owner'), await found('brakes')), (0, 1));

        // Another account knows nothing of it.
        signIn(_b);
        expect(await pdf(), isNot(contains('first owner')));
        signIn(_a);
        // Deleted with its thing, gone with the account.
        final writes = AssetWrites(db);
        final me = OwnerAtWrite.now();
        expect((await writes.keptRecords(me)).single.deletedAt, isNull);
        await repo().softDeleteAsset(thing);
        expect((await writes.keptRecords(me)).single.deletedAt, isNotNull);
        await OwnedRows.deleteOf(db, ScopeService.currentScope());
        expect(
          jsonEncode([
            await oldTables(),
            await all('SELECT payload FROM legacy_holds'),
          ]),
          isNot(contains('first owner')),
        );
      });
    }

    test('chosen although it is there: kept once more, never lost', () async {
      await twoAccounts();
      await moved(_a);
      signIn(_a);
      await import(_uuid);
      final (_, r) = await import(_uuid, anyway: true);
      expect((r.written, r.notTaken.length), (1, 1));
      expect(
        await all(
          "SELECT 1 FROM asset_maintenance_records WHERE date < '1970'",
        ),
        hasLength(2),
      );
    });

    test('a thing of somebody else gets nothing', () async {
      await twoAccounts();
      await moved(_a);
      signIn(_a);
      final was = (await everything(), await all('SELECT 1 FROM legacy_holds'));
      await expectLater(import('t-b'), throwsA(isA<NotOwnedRecord>()));
      expect(
        (
          await everything(),
          await all('SELECT 1 FROM legacy_holds'),
        ).toString(),
        '$was',
      );
    });

    test('what a guest imported goes to the first account with the '
        'records', () async {
      await use(_guest);
      await moved(_guest);
      final id = await repo().upsertAsset(name: 'moped', kind: 'vehicle');
      await import(id);
      await use(_a);
      expect(await pdf(), contains('first owner'));
      expect((await import(id)).$2.skippedDuplicates, 2);
      await use(_guest);
      expect(await pdf(), isNot(contains('first owner')));
    });
  });

  group('a guest before the first account', () {
    /// Handed over empty, then the guest saves: only records.
    Future<String> asGuest() async {
      await use(_guest);
      await moved(_guest);
      final id = await repo().upsertAsset(name: 'kettle', kind: 'appliance');
      await repo().insertRecord(
        assetId: id,
        type: 'repair',
        amount: 2.5,
        date: DateTime(2026, 6, 7),
        note: 'plug',
      );
      await repo().upsertReminder(assetId: id, title: 'descale');
      expect(jsonDecode(await oldTables()), [isEmpty, isEmpty, isEmpty]);
      return id;
    }

    test('with things in the old tables is not handed over; they become the '
        'account\'s and then move', () async {
      await use(_guest);
      final id = await repo().upsertAsset(name: 'kettle', kind: 'appliance');
      await repo().upsertReminder(assetId: id, title: 'descale');
      final o = await move(_guest);
      expect(o.step, LegacyHandoverStep.refused, reason: o.reason);
      final before = await shown(_guest);
      await use(_a);
      expect(await shown(_a), before);
      await moved(_a);
      expect(await shown(_a), before);
      expect(await shown(_guest), [
        [0, 0, 0.0],
      ]);
    });

    test('the records become the first account\'s, every value kept; a later '
        'guest and a second account have none of them', () async {
      await asGuest();
      final before = await shown(_guest);
      final was = await records(_guest);
      await use(_a);
      expect(await shown(_a), before);
      expect(await records(_guest), isEmpty);
      expect(await records(_a), [
        for (final r in was) {...r, 'owner_ref': _a},
      ]);
      expect(await SingleStoreMarks.isOn(db, _guest, _family), isFalse);
      // The account goes on in the record store.
      await repo().upsertAsset(name: 'toaster', kind: 'appliance');
      expect(jsonDecode(await oldTables()), everyElement(isEmpty));
      await use(_b);
      expect(await repo().getAssets(), isEmpty);
      await use(_guest);
      expect(await repo().getAssets(), isEmpty);
      await repo().upsertAsset(name: 'later', kind: 'other');
      await moved(_guest);
      await repo().upsertAsset(name: 'latest', kind: 'other');
      // What the later guest saved stays theirs.
      await use(_a);
      expect(await names(), ['kettle', 'toaster']);
      await use(_guest);
      expect(await names(), ['later', 'latest']);
    });

    test('things the account has in the old tables come along', () async {
      final id = await asGuest();
      await thing(_a, 't-1', name: 'ladder');
      await service('t-1', 's-1');
      await use(_a);
      expect(await names(), ['kettle', 'ladder']);
      expect(await repo().getRecords('t-1'), hasLength(1));
      expect(await repo().getRecords(id), hasLength(1));
      expect(await records(_a), hasLength(5));
    });

    test('a cut at every step leaves the records as they are and the '
        'account its own, no later guest sees them; the next start goes on, '
        'once', () async {
      await asGuest();
      await thing(_a, 't-1', name: 'ladder');
      final was = await records(_guest);
      for (final (table, event, cond) in [
        ('legacy_copy_runs', 'INSERT', "NEW.name = 'off'"),
        ('records', 'INSERT', '1'),
        ('legacy_copy_runs', 'INSERT', "NEW.name = 'on'"),
        ('records', 'UPDATE', "OLD.form = 'thing'"),
        ('records', 'UPDATE', "OLD.form = 'thing_reminder'"),
      ]) {
        await db.customStatement(
          'CREATE TRIGGER cut BEFORE $event ON $table WHEN $cond '
          "BEGIN SELECT RAISE(ABORT, 'cut'); END",
        );
        await use(_a);
        await db.customStatement('DROP TRIGGER cut');
        expect(await records(), was, reason: '$event $table $cond');
        expect(await names(), ['ladder'], reason: '$event $table $cond');
        // The phone has an account now: this is the next guest.
        expect(await shown(_guest), [
          [0, 0, 0.0],
        ], reason: '$event $table $cond');
      }
      await use(_a);
      expect(await names(), ['kettle', 'ladder']);
      final after = await everything();
      await use(_a);
      expect(await everything(), after);
    });

    test('the move fails at every start: the next guest sees nothing of the '
        'earlier one and what they save never reaches the account; the '
        'records stand, and go once the cause is gone', () async {
      final id = await asGuest();
      await repo().updateMileage(id, 3);
      final ofKettle = await lastJournal();
      // A row of the account that cannot become a record.
      await thing(_a, 't-1', name: 'ladder');
      await db.customStatement('UPDATE physical_assets SET created_at = -5');
      final was = await records(_guest);
      Future<int> found(String owner, String word) async {
        signIn(owner);
        final source = WithOldRecords(
          DatabaseSearchRecordSource(db),
          old: () => OldTablesSearchSource(db),
        );
        return [
          for (final r in await source.recordsOf(owner))
            if (r.payload.contains(word)) r,
        ].length;
      }

      Future<String> file(String owner) async {
        signIn(owner);
        final files = ZipDecoder().decodeBytes(
          await FullExportService(
            databases: {'app_database': db},
            appVersion: 'test',
            financeScope: FinanceExportOwnerScope.capture,
          ).buildZip(),
        );
        return [
          for (final f in files.files)
            if (f.name.startsWith('db/')) utf8.decode(f.content as List<int>),
        ].join();
      }

      for (var start = 0; start < 3; start++) {
        await use(_a);
        expect(await names(), ['ladder']);
        expect(await records(_guest), was, reason: 'nothing deleted');
        await use(_guest);
        if (start == 0) {
          expect(await repo().getAssets(), isEmpty);
          expect(await repo().getAsset(id), isNull);
          expect(await repo().getRecords(id), isEmpty);
          expect(await repo().getReminders(id), isEmpty);
          expect((await move(_guest)).step, LegacyHandoverStep.refused);
          expect((await gate.undo(ofKettle, ownerRef: _guest)).ok, isFalse);
          await repo().upsertAsset(name: 'umbrella', kind: 'other');
        }
        expect(await names(), ['umbrella']);
        expect(await found(_guest, 'kettle'), 0);
        expect(await found(_guest, 'umbrella'), 1);
        expect(await found(_a, 'umbrella'), 0);
        final theirs = await file(_guest);
        expect(theirs, contains('umbrella'));
        for (final word in ['kettle', 'plug', 'descale', 'ladder']) {
          expect(theirs, isNot(contains(word)));
        }
        final accounts = await file(_a);
        expect(accounts, contains('kettle'), reason: 'theirs already');
        expect(accounts, isNot(contains('umbrella')));
        expect(await records(_guest), was);
      }
      // The next guest erases what is theirs: the earlier records wait on.
      await use(_guest);
      await OwnedRows.deleteOf(db, ScopeService.currentScope());
      expect(await records(_guest), was);
      await repo().upsertAsset(name: 'scarf', kind: 'other');

      await db.customStatement(
        "UPDATE physical_assets SET created_at = 1700000000 WHERE id = 't-1'",
      );
      await use(_a);
      expect(await names(), ['kettle', 'ladder']);
      expect(await repo().getRecords(id), hasLength(1));
      await use(_b);
      expect(await names(), isEmpty);
      await use(_guest);
      expect(await names(), ['scarf']);
      await moved(_guest);
      expect(await names(), ['scarf']);
      await use(_a);
      expect(await names(), ['kettle', 'ladder']);
    });

    test('the account is erased while the earlier guest\'s records wait: '
        'they go with it, the next guest keeps theirs', () async {
      await asGuest();
      await thing(_a, 't-1', name: 'ladder');
      await db.customStatement('UPDATE physical_assets SET created_at = -5');
      await use(_a);
      await use(_guest);
      await repo().upsertAsset(name: 'umbrella', kind: 'other');
      signIn(_a);
      await OwnedRows.deleteOf(db, ScopeService.currentScope());
      expect(await records(), isEmpty);
      await use(_guest);
      expect(await names(), ['umbrella']);
      await use(_a);
      expect(await repo().getAssets(), isEmpty);
    });

    test('the undo data of the records goes with them', () async {
      final id = await asGuest();
      // One whose record has an id of its own.
      await repo().upsertAsset(id: 'asset:story:9', name: 'pan', kind: 'other');
      await use(_a);
      final emptied = await DriftWriteJournalStore(db).eraseTracesOf(
        {_guest},
        (rows) => MovedRecords(
          db,
          (_, _) async => const {},
          () => const [],
        ).rowsOf('user-a', rows),
      );
      expect(emptied, 4);
      expect((await repo().getAsset(id))!.name, 'kettle');
    });

    test('erasing the guest takes records and mark', () async {
      await asGuest();
      await OwnedRows.deleteOf(db, ScopeService.currentScope());
      expect(await records(), isEmpty);
      expect(await SingleStoreMarks.isOn(db, _guest, _family), isFalse);
    });
  });
}
