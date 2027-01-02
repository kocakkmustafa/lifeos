// L2-132: the records inside a run of the real SyncService, beside the
// trackers, and a build without them. Invented data.
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/config/runtime_flags.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/backup_models.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/record_sync_hook.dart';
import 'package:lifeos/core/sync/record_sync_switch.dart';
import 'package:lifeos/core/sync/service_pause.dart';
import 'package:lifeos/data/database/app_database.dart';

import '../../support/sync_devices_fixture.dart';

const _tracker = '20000000-0000-4000-8000-000000000001';
const _task = '20000000-0000-4000-8000-000000000002';
const _owner = 'acct:${SyncDevicesFixture.account}';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  TestWidgetsFlutterBinding.ensureInitialized();
  late SyncDevicesFixture f;
  late Directory dir;
  final dbs = <String, AppDatabase>{};
  late int now;

  AppDatabase db() => dbs[f.device] ??= AppDatabase.forTesting(
    NativeDatabase(File('${dir.path}/${f.device}.sqlite')),
  );

  setUp(() async {
    now = DateTime.now().millisecondsSinceEpoch;
    dir = await Directory.systemTemp.createTemp('lifeos_record_service_');
    f = SyncDevicesFixture();
    await f.start('phone-a');
    RecordSyncHook.database = db;
    RecordSyncSwitch.debugOverride = true;
  });
  tearDown(() async {
    RecordSyncHook.database = null;
    RecordSyncSwitch.debugOverride = null;
    for (final d in dbs.values) {
      await d.close();
    }
    dbs.clear();
    await f.stop();
    await dir.delete(recursive: true);
  });

  Future<void> tracker(String title) => HiveService.writeTracker(
    _tracker,
    syncTracker(_tracker, at: now - 60000, device: f.device, title: title),
  );
  Future<void> task(String title) => db().customStatement(
    'INSERT INTO records (id, owner_ref, source_ref, kind, kind_version, '
    'occurred_at, recorded_at, local_day, utc_offset_minutes, source, payload, '
    "form) VALUES ('$_task', '$_owner', 'new/$_task', 'task', 1, ?, ?, "
    "'2026-12-21', 180, 'userStated', '{\"title\":\"$title\"}', 'task') "
    'ON CONFLICT (owner_ref, id) DO UPDATE SET payload = excluded.payload, '
    'revision = revision + 1',
    [now, now],
  );
  Future<List<String>> tasks() async => [
    for (final r in await db().select(db().records).get()) r.payload,
  ];

  test('off in every build; then nothing is opened, written down or sent', () {
    expect(kRecordSyncAvailable, isFalse);
    RecordSyncSwitch.debugOverride = null;
    expect(RecordSyncSwitch.isOn, isFalse);
  });

  test(
    'without it a run asks the same as before and touches no record',
    () async {
      RecordSyncSwitch.debugOverride = null;
      var opened = false;
      RecordSyncHook.database = () {
        opened = true;
        return db();
      };
      await tracker('Water');
      await task('mine');
      await SyncService.syncNow();
      expect(f.status, 'success');
      expect(opened, isFalse);
      expect(f.server.rows.keys, [_tracker]);
      expect(
        f.server.requests.where((r) => '${r.url}'.contains('schema_version')),
        isEmpty,
      );
      expect(await db().select(db().recordSync).get(), isEmpty);
      expect(await db().select(db().recordSyncPlaces).get(), isEmpty);
    },
  );

  test(
    'trackers and records travel in one run, each with its own reader',
    () async {
      await tracker('Water');
      await task('buy soil');
      await SyncService.syncNow();
      expect(f.status, 'success');
      expect(f.server.rows, hasLength(2));
      await f.use('phone-b');
      await SyncService.syncNow();
      expect(f.status, 'success', reason: 'no record counts as a newer format');
      expect(HiveService.readTracker(_tracker)!['title'], 'Water');
      expect(await tasks(), ['{"title":"buy soil"}']);
      await task('buy more soil');
      await SyncService.syncNow();
      await f.use('phone-a');
      await SyncService.syncNow();
      expect(await tasks(), ['{"title":"buy more soil"}']);
    },
  );

  test('a fault of the records leaves the trackers done and is said', () async {
    await tracker('Water');
    await task('one');
    f.server.answer = (r) async =>
        r.method == 'POST' && r.body.contains('"schema_version":2')
        ? SyncMemoryServer.refuse(r, '500', 500)
        : null;
    await SyncService.syncNow();
    expect(f.status, 'error');
    expect(f.server.rows.keys, [_tracker]);
    f.server.answer = null;
    await SyncService.syncNow(manual: true);
    expect(f.status, 'success');
    expect(f.server.rows, hasLength(2));
  });

  test(
    'a stop of the sync on the server is a pause, also in the records',
    () async {
      await task('one');
      f.server.answer = (r) async =>
          r.url.queryParameters['schema_version'] == 'gt.1'
          ? SyncMemoryServer.reply(r, {
              'code': kServicePausedCode,
              'message': kServicePausedMessage,
            }, 423)
          : null;
      await SyncService.syncNow();
      expect(f.status, kSyncStatusServicePaused);
    },
  );

  for (final (step, method) in [('reading', 'GET'), ('sending', 'POST')]) {
    test('a backup file restored while the records are $step ends the run; '
        'nothing is counted as sent, the next run goes on', () async {
      await tracker('Water');
      final file = await HiveService.exportBackupJson();
      await task('one');
      var done = false;
      f.server.answer = (r) async {
        final ofRecords = method == 'GET'
            ? r.url.queryParameters['schema_version'] == 'gt.1'
            : r.body.contains('"schema_version":2');
        if (!done && r.method == method && ofRecords) {
          done = true;
          await HiveService.restoreBackupFromJson(
            file,
            mode: RestoreMode.replace,
          );
        }
        return null;
      };
      await SyncService.syncNow();
      expect(done, isTrue);
      expect([
        for (final l in await db().select(db().recordSync).get())
          if (!l.unsent && l.state.isNotEmpty) l.id,
      ], isEmpty);
      await SyncService.syncNow();
      expect(f.status, 'success');
      expect(f.server.rows, hasLength(2));
      expect(f.server.tables[kEncryptedSyncTable]!.keys, contains(_task));
      await f.use('phone-b');
      await SyncService.syncNow();
      expect(await tasks(), ['{"title":"one"}']);
    });
  }

  test('a guest and another account of the phone are never sent', () async {
    await task('mine');
    for (final owner in ['', 'guest', 'acct:somebody-else']) {
      await db().customStatement(
        "INSERT INTO records SELECT '${owner.length}' || substr(id, 2), "
        "'$owner', source_ref, kind, kind_version, occurred_at, recorded_at, "
        'local_day, utc_offset_minutes, source, revision, deleted, payload, '
        'form, natural_key, updated_at, deleted_at FROM records '
        "WHERE owner_ref = '$_owner'",
      );
    }
    await SyncService.syncNow();
    expect(f.status, 'success');
    expect(f.server.rows.keys, [_task]);
    expect(
      [for (final l in await db().select(db().recordSync).get()) l.ownerRef],
      [_owner],
    );
  });
}
