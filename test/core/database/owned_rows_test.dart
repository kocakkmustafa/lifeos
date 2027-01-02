// L2-018: rows of the main database keep their owner: two accounts and the
// guest on one device, the upgrade, the export and the account deletion.
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/account_rows_follow.dart';
import 'package:lifeos/app/di/home_widget_providers.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/core/services/programs_repository.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/summary_repository.dart';
import 'package:lifeos/data/repositories/write/cross_module_write_repository_impl.dart';
import 'package:lifeos/domain/models/cross_module/daily_entry.dart';
import 'package:lifeos/domain/models/cross_module/routine.dart';
import 'package:lifeos/domain/summary/entities/monthly_summary.dart' as domain;
import 'package:lifeos/domain/summary/entities/weekly_summary.dart' as domain;
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:sqlite3/sqlite3.dart' as raw;

class _Reminders extends NoOpRoutineNotificationService {
  _Reminders(super.db);
  final cancelled = <String>[];
  final armed = <String>[];

  @override
  Future<bool> cancel(String routineId) async {
    cancelled.add(routineId);
    return true;
  }

  @override
  Future<bool> schedule(Routine routine) async {
    armed.add(routine.id);
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  late AppDatabase db;
  final key = List<int>.generate(32, (i) => (i * 5 + 3) % 256);
  const tables = [
    'routines',
    'program_enrollments',
    'courses',
    'long_term_goals',
    'physical_assets',
    'health_daily_logs',
    'daily_entries',
    'daily_alignment_logs',
    'alignment_days',
    'weekly_summaries',
    'monthly_summaries',
    'records',
    // A root of its own since schema 30 (L2-229): a record id is unique per
    // owner only, so the queue names its owner itself.
    'record_outbox',
    'legacy_holds',
  ];

  /// Added by schema 27 (L2-038): empty after the upgrade.
  const newIn27 = ['records', 'record_outbox', 'legacy_holds'];

  /// Where `''` means unclaimed: never adopted, shown or deleted with an
  /// account.
  const unclaimed = ['records', 'record_outbox', 'legacy_holds'];
  const childTables = [
    'routine_logs',
    'study_daily_logs',
    'study_programs',
    'goal_progress_logs',
    'asset_maintenance_records',
    'asset_reminders',
  ];

  /// What the app does on an account change.
  Future<void> use(String? user) async {
    ScopeService.setCurrentUserId(user);
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    await OwnedRows.adopt(db);
  }

  /// One row in every table with an owner, the same day for everybody.
  Future<void> fill(GeneratedDatabase db, String who, {String? ref}) async {
    for (final table in [...tables, ...childTables]) {
      final parent = OwnedRows.children[table];
      final columns = await db
          .customSelect('PRAGMA table_info("$table")')
          .get();
      final values = <String, Object>{};
      for (final c in columns) {
        final name = c.read<String>('name');
        final type = c.read<String>('type').toUpperCase();
        if (name == 'owner_ref') {
          if (ref != null) values[name] = ref;
        } else if (name == 'id') {
          values[name] = '$who-$table';
        } else if (name == parent?.key) {
          values[name] = '$who-${parent!.parent}';
        } else if (c.read<int>('notnull') == 0 ||
            c.readNullable<String>('dflt_value') != null) {
          continue;
        } else if (type.contains('INT') || type.contains('REAL')) {
          values[name] = 1;
        } else {
          values[name] = name == 'month'
              ? '2026-12'
              : name.contains('date')
              ? '2026-12-21'
              : '$who-text';
        }
      }
      await db.customStatement(
        'INSERT INTO "$table" (${values.keys.map((k) => '"$k"').join(', ')}) '
        'VALUES (${values.values.map((v) => v is String ? "'$v'" : v).join(', ')})',
      );
    }
  }

  Future<List<String>> shown(String table) async => [
    for (final row
        in await db
            .customSelect(
              'SELECT id FROM "$table" WHERE '
              '${OwnedRows.condition(table, ScopeService.currentScope(), shown: true)}',
            )
            .get())
      row.read<String>('id'),
  ];

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('lifeos_l2_018_rows_');
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(key);
    ScopeService.setCurrentUserId(null);
    await HiveService.initForTesting(dir.path, cipher: HiveAesCipher(key));
    await HiveService.writeAppMeta({'schemaVersion': 1});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.customStatement('PRAGMA foreign_keys = OFF');
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    await db.close();
    await Hive.close();
    await dir.delete(recursive: true);
  });

  test('every table is one of a person, or named here with its reason', () {
    const otherwise = {
      // Owned since schema 22 to 25, with their own rules.
      'assets', 'finance_transactions', 'finance_budgets', 'finance_goals',
      'finance_profiles', 'portfolio_snapshots', 'subscriptions',
      'capture_candidates', 'pending_capture_drafts',
      'write_journals', 'write_journal_steps',
      // The catalogue of the app and the first-start state of the device.
      'programs', 'program_days', 'onboarding_states',
    };
    expect([
      for (final t in db.allTables)
        if (!OwnedRows.covers(t.actualTableName) &&
            !otherwise.contains(t.actualTableName))
          t.actualTableName,
    ], isEmpty);
    // Schema 28 (L2-045): progress of the copy per owner, counts only.
    expect(
      OwnedRows.roots.keys,
      unorderedEquals([
        ...tables,
        'legacy_copy_runs',
        // Schema 31 (L2-132): the sync state of the records, per owner.
        'record_sync',
        'record_sync_names',
        'record_sync_places',
      ]),
    );
    expect(OwnedRows.children.keys, unorderedEquals(childTables));
  });

  test('two accounts share a day and see only their own rows', () async {
    await fill(db, 'a', ref: 'acct:acct-a');
    await fill(db, 'b', ref: 'acct:acct-b');
    for (final (user, who) in [('acct-a', 'a'), ('acct-b', 'b')]) {
      await use(user);
      for (final table in [...tables, ...childTables]) {
        expect(await shown(table), ['$who-$table'], reason: table);
      }
    }
    await use(null);
    for (final table in [...tables, ...childTables]) {
      expect(await shown(table), isEmpty, reason: table);
    }
  });

  test('guest rows go to the first account, never to a later one', () async {
    await fill(db, 'old', ref: '');
    for (final table in [...tables, ...childTables]) {
      expect(
        await shown(table),
        unclaimed.contains(table) ? isEmpty : ['old-$table'],
        reason: table,
      );
    }
    await use('acct-a');
    for (final user in ['acct-b', null, 'acct-a']) {
      await use(user);
      for (final table in [...tables, ...childTables]) {
        expect(
          await shown(table),
          user == 'acct-a' && !unclaimed.contains(table)
              ? ['old-$table']
              : isEmpty,
          reason: '$user $table',
        );
      }
    }
    // Unclaimed rows of the new store stay unclaimed.
    for (final table in ['records', 'legacy_holds']) {
      final rows = await db
          .customSelect('SELECT owner_ref FROM "$table"')
          .get();
      expect(rows.single.read<String>('owner_ref'), '', reason: table);
    }
  });

  test('a day the account already has keeps both rows', () async {
    await fill(db, 'old', ref: '');
    await fill(db, 'a', ref: 'acct:acct-a');
    await use('acct-a');
    expect(await shown('health_daily_logs'), ['a-health_daily_logs']);
    final all = await db.customSelect('SELECT id FROM health_daily_logs').get();
    expect(all, hasLength(2));
    expect(
      await shown('routines'),
      unorderedEquals(['a-routines', 'old-routines']),
    );
  });

  test('a write gets the owner of the moment', () async {
    final routines = RoutineRepository(db);
    final programs = ProgramsRepository(db);
    final study = StudyLogService(db);
    Future<String> add(String name) => routines.createCustom(
      name: name,
      moduleType: 'life',
      frequency: 'daily',
    );

    await use('acct-a');
    final mine = await add('mine');
    final run = await programs.enroll('p1');
    await study.logStudy(
      minutes: 25,
      courseName: 'course-a',
      createCourseIfMissing: true,
    );
    await routines.markCompleted(mine, DateTime(2026, 12, 21));

    await use('acct-b');
    expect(await routines.listActive(), isEmpty);
    expect(await routines.byId(mine), isNull);
    expect(await routines.countCompletedOn(DateTime(2026, 12, 21)), 0);
    expect(await programs.activeEnrollments(), isEmpty);
    expect(await study.resolveCourseId('course-a'), isNull);
    final now = DateTime.now();
    expect(await study.logsBetween(now, now), isEmpty);
    await routines.softDelete(mine);
    await programs.abandonEnrollment(run);
    final other = await add('other');

    await use('acct-a');
    expect([for (final r in await routines.listActive()) r.id], [mine]);
    expect([for (final e in await programs.activeEnrollments()) e.id], [run]);
    expect(await study.logsBetween(now, now), hasLength(1));
    expect(await routines.byId(other), isNull);
  });

  test('a week and a month keep one summary per account', () async {
    final repo = SummaryRepository(db);
    final at = DateTime(2026, 12, 21);
    Future<void> save(int minutes) async {
      await repo.upsertWeeklySummary(
        domain.WeeklySummary(
          id: '2026-12-21',
          weekStartDate: '2026-12-21',
          weekEndDate: '2026-12-27',
          sourceVersionHash: 'h$minutes',
          metrics: {'minutes': minutes},
          createdAt: at,
          updatedAt: at,
        ),
      );
      await repo.upsertMonthlySummary(
        domain.MonthlySummary(
          id: '2026-12',
          month: '2026-12',
          sourceWeekHash: 'h$minutes',
          metrics: {'minutes': minutes},
          createdAt: at,
          updatedAt: at,
        ),
      );
    }

    await use('acct-a');
    await save(10);
    await use('acct-b');
    await save(20);
    await save(30);
    for (final (user, minutes) in [('acct-a', 10), ('acct-b', 30)]) {
      await use(user);
      final week = await repo.getWeeklySummary('2026-12-21');
      final month = await repo.getMonthlySummary('2026-12');
      expect(week?.metrics, {'minutes': minutes}, reason: user);
      expect(week?.sourceVersionHash, 'h$minutes');
      expect(month?.metrics, {'minutes': minutes}, reason: user);
      expect(month?.sourceWeekHash, 'h$minutes');
    }
    for (final table in ['weekly_summaries', 'monthly_summaries']) {
      final all = await db.customSelect('SELECT id FROM "$table"').get();
      expect(all, hasLength(2), reason: table);
    }
  });

  test('a routine log is written by the owner of the routine only', () async {
    final routines = RoutineRepository(db);
    await use('acct-a');
    final mine = await routines.createCustom(
      name: 'mine',
      moduleType: 'life',
      frequency: 'daily',
    );
    await use('acct-b');
    await routines.markCompleted(mine, DateTime(2026, 12, 21));
    await routines.markSkipped(mine, DateTime(2026, 12, 21));
    Future<int> logs() async =>
        (await db.customSelect('SELECT id FROM routine_logs').get()).length;
    expect(await logs(), 0);
    await use('acct-a');
    await routines.markCompleted(mine, DateTime(2026, 12, 21));
    expect(await logs(), 1);
  });

  test('the routines of the running app follow the account', () async {
    await use('acct-a');
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        ...homeWidgetWiringOverrides,
      ],
    );
    addTearDown(container.dispose);
    final seen = <RoutineRepository>[];
    container.listen(
      routineRepositoryProvider,
      (_, next) => seen.add(next),
      fireImmediately: true,
    );
    await use('acct-b');
    await container.pump();
    container.read(routineRepositoryProvider);
    expect(seen.toSet().length, greaterThan(1));
  });

  test('a day saved during an account change stays with its account', () async {
    await use('acct-a');
    await fill(db, 'a', ref: 'acct:acct-a');
    final saving = CrossModuleWriteRepositoryImpl(db).insertDailyEntry(
      DailyEntry(
        id: 'a-daily_entries',
        createdAt: DateTime(2026, 12, 21),
        updatedAt: DateTime(2026, 12, 21),
        date: '2026-12-21',
        hasHealthEntry: true,
        hasFinanceEntry: true,
        hasEducationEntry: true,
        hasLifeEntry: true,
      ),
    );
    ScopeService.setCurrentUserId('acct-b');
    await saving;
    expect(await shown('daily_entries'), isEmpty);
    ScopeService.setCurrentUserId('acct-a');
    expect(await shown('daily_entries'), ['a-daily_entries']);
  });

  test('the deletion of the first account takes its unnamed rows', () async {
    await use('acct-a');
    await fill(db, 'old', ref: '');
    await fill(db, 'b', ref: 'acct:acct-b');
    for (final id in ['u', 'v']) {
      await db.customStatement(
        'INSERT INTO user_profiles (id, created_at, updated_at, name, age, '
        "gender, height_cm, weight_kg) VALUES ('$id', 1, 1, 'old-name', 30, "
        "'other', 170, 70)",
      );
      await db.customStatement(
        'INSERT INTO life_profiles (user_id, life_score, '
        "created_at, updated_at) VALUES ('$id', 1, 1, 1)",
      );
    }
    await db.customStatement(
      'INSERT INTO finance_profiles (user_id, monthly_income, '
      'monthly_fixed_expense, risk_profile, created_at, updated_at) '
      "VALUES ('v', 1, 1, 'low', 1, 1)",
    );
    Future<List<String>> profiles() async => [
      for (final r
          in await db.customSelect('SELECT id FROM user_profiles').get())
        r.read<String>('id'),
    ];
    await db.customStatement('PRAGMA foreign_keys = ON');
    await OwnedRows.deleteOf(db, 'acct-c');
    expect(await profiles(), ['u', 'v']);
    await OwnedRows.deleteOf(db, 'acct-a');
    // The finance profile keeps its parent.
    expect(await profiles(), ['v']);
    expect(await db.customSelect('SELECT 1 FROM life_profiles').get(), isEmpty);
    for (final table in [...tables, ...childTables]) {
      final left = await db.customSelect('SELECT id FROM "$table"').get();
      expect(
        [for (final r in left) r.read<String>('id')],
        unclaimed.contains(table)
            ? unorderedEquals(['old-$table', 'b-$table'])
            : ['b-$table'],
        reason: table,
      );
    }
    await Hive.close();
    await expectLater(OwnedRows.deleteOf(db, 'acct-b'), throwsA(anything));
    expect(await db.customSelect('SELECT id FROM routines').get(), isNotEmpty);
  });

  test('the deletion takes every table before the ones it refers to', () async {
    final order = [
      ...OwnedRows.children.keys,
      ...OwnedRows.roots.keys,
      ...OwnedRows.archive,
    ];
    final wrong = <String>[];
    var seen = 0;
    for (final t in db.allTables) {
      final name = t.actualTableName;
      final keys = await db
          .customSelect('PRAGMA foreign_key_list("$name")')
          .get();
      for (final k in keys) {
        final parent = k.read<String>('table');
        if (!order.contains(parent)) continue;
        seen++;
        // Kept by its own condition, see the test above.
        if (name == 'finance_profiles' && parent == 'user_profiles') continue;
        if (!order.contains(name) ||
            order.indexOf(name) > order.indexOf(parent)) {
          wrong.add('$name -> $parent');
        }
      }
    }
    expect(seen, greaterThan(9));
    expect(wrong, isEmpty);
  });

  test('reminders follow the account', () async {
    final routines = RoutineRepository(db);
    final reminders = _Reminders(db);
    final follow = AccountRowsFollow(db, reminders);
    Future<String> add() => routines.createCustom(
      name: 'r',
      moduleType: 'life',
      frequency: 'daily',
      metadata: {'reminderTime': '08:00'},
    );
    await use('acct-a');
    final a = await add();
    await use('acct-b');
    final b = await add();
    await follow.run();
    expect(reminders.cancelled, [a]);
    expect(reminders.armed, [b]);
  });

  test('the export and the deletion of one account leave the other', () async {
    await fill(db, 'a', ref: 'acct:acct-a');
    await fill(db, 'b', ref: 'acct:acct-b');
    await use('acct-a');
    Future<Map<String, String>> exported() async {
      final bytes = await FullExportService(
        databases: {'app_database': db},
        appVersion: 'test',
      ).buildZip();
      return {
        for (final f in ZipDecoder().decodeBytes(bytes).files)
          if (f.isFile) f.name: utf8.decode(f.content as List<int>),
      };
    }

    for (final (user, own, other) in [
      ('acct-a', 'a', 'b'),
      ('acct-b', 'b', 'a'),
    ]) {
      await use(user);
      final zip = await exported();
      // The outbox is a local queue; its records are exported from records.
      expect(zip.containsKey('db/record_outbox.json'), isFalse);
      for (final table in [...tables, ...childTables]) {
        if (table == 'record_outbox') continue;
        expect(zip['db/$table.json'], contains('$own-$table'), reason: table);
        expect(
          zip['db/$table.json'],
          isNot(contains('$other-$table')),
          reason: table,
        );
      }
    }

    await use('acct-a');
    expect(
      await OwnedRows.deleteOf(db, 'acct-b'),
      tables.length + childTables.length,
    );
    for (final table in [...tables, ...childTables]) {
      final left = await db.customSelect('SELECT id FROM "$table"').get();
      expect([for (final r in left) r.read<String>('id')], ['a-$table']);
    }
  });

  test(
    'a table that only holds old rows belongs to the first account',
    () async {
      await db.customStatement(
        'INSERT INTO user_profiles (id, created_at, updated_at, name, age, '
        "gender, height_cm, weight_kg) VALUES ('u', 1, 1, 'old-name', 30, "
        "'other', 170, 70)",
      );
      for (final (user, sees) in [('acct-a', true), ('acct-b', false)]) {
        await use(user);
        final bytes = await FullExportService(
          databases: {'app_database': db},
          appVersion: 'test',
        ).buildZip();
        final file = ZipDecoder()
            .decodeBytes(bytes)
            .files
            .firstWhere((f) => f.name == 'db/user_profiles.json');
        expect(
          utf8.decode(file.content as List<int>).contains('old-name'),
          sees,
        );
      }
    },
  );

  test('the upgrade keeps every row and names no owner', () async {
    final file = File('${dir.path}/old.db');
    final old = raw.sqlite3.open(file.path);
    final sql = File('test/fixtures/app_schema_v21.sql').readAsStringSync();
    for (final statement in sql.split(';\n')) {
      if (statement.trim().isNotEmpty) old.execute(statement);
    }
    old.execute('PRAGMA user_version = 21');
    old.close();
    // Fill through a second connection that does not migrate.
    final plain = raw.sqlite3.open(file.path);
    for (final table in [...tables, ...childTables]) {
      if (newIn27.contains(table)) continue;
      final parent = OwnedRows.children[table];
      final names = <String>[], values = <Object>[];
      for (final c in plain.select('PRAGMA table_info("$table")')) {
        final name = c['name'] as String;
        final type = (c['type'] as String).toUpperCase();
        if (c['notnull'] == 0 && name != 'id' || c['dflt_value'] != null) {
          continue;
        }
        names.add(name);
        values.add(
          name == 'id'
              ? 'old-$table'
              : name == parent?.key
              ? 'old-${parent!.parent}'
              : type.contains('INT') || type.contains('REAL')
              ? 1
              : 'text',
        );
      }
      plain.execute(
        'INSERT INTO "$table" (${names.join(', ')}) '
        'VALUES (${names.map((_) => '?').join(', ')})',
        values,
      );
    }
    plain.close();

    await db.close();
    db = AppDatabase.forTesting(NativeDatabase(file));
    for (final table in tables) {
      final rows = await db.customSelect('SELECT * FROM "$table"').get();
      if (newIn27.contains(table)) {
        expect(rows, isEmpty, reason: table);
        continue;
      }
      expect(rows.single.data['id'], 'old-$table');
      expect(rows.single.data['owner_ref'], '');
    }
    for (final table in childTables) {
      final rows = await db.customSelect('SELECT * FROM "$table"').get();
      if (newIn27.contains(table)) {
        expect(rows, isEmpty, reason: table);
        continue;
      }
      expect(rows.single.data['id'], 'old-$table');
    }
    // The day is unique per owner from now on.
    await db.customStatement('PRAGMA foreign_keys = OFF');
    await fill(db, 'a', ref: 'acct:acct-a');
    await fill(db, 'b', ref: 'acct:acct-b');
  });

  test('no code reads or changes these tables without the owner', () {
    final names = [
      for (final t in [...tables, ...childTables])
        t.replaceAllMapped(RegExp('_(.)'), (m) => m[1]!.toUpperCase()),
    ].join('|');
    final direct = RegExp(
      '\\b(select|selectOnly|update|delete)\\(\\s*_?db\\.($names)\\b',
    );
    expect([
      for (final f in Directory('lib').listSync(recursive: true))
        if (f is File &&
            f.path.endsWith('.dart') &&
            !f.path.endsWith('.g.dart') &&
            direct.hasMatch(f.readAsStringSync()) &&
            !_explicitOwner.contains(f.path.replaceAll(r'\', '/')))
          f.path,
    ], isEmpty);
  });
}

/// Files that read a table by an owner key they are given, never by the
/// active account, with the reason.
const _explicitOwner = {
  // L2-045: the protected area is read by the owner key the caller names
  // (forOwner refuses ''), the unclaimed list only on the device.
  'lib/data/repositories/legacy_copy_store.dart',
  // L2-092: the search index reads the owner it is asked for; in the app
  // it answers only for the active owner (activeOwner of the provider).
  'lib/core/search/search_index.dart',
  // L2-229: the key of a record is (owner_ref, id): the gate asks for the
  // owner of the write it runs or undoes, never for the active account.
  'lib/data/repositories/write/task_story_writes.dart',
  'lib/data/repositories/single_store_rows.dart',
  // L2-132: the sync of records is made for one owner key, and every
  // statement of it names that owner.
  'lib/data/repositories/record_sync_store.dart',
  // L2-229: the owner of the hit, checked against the active owner first.
  'lib/app/di/found_record_delete.dart',
};
