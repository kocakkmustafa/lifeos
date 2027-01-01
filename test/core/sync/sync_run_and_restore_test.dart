// A backup file that is restored while a sync run is going on ends that run:
// what the run knew about the rows no longer holds, so it may not write its
// result over the mark the restore leaves. The next run starts anew.
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/backup_models.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/sync_conflicts.dart';
import 'package:lifeos/core/sync/sync_offline_guard.dart';

import '../../support/sync_devices_fixture.dart';

const _t = '20000000-0000-4000-8000-000000000001';
const _e = '20000000-0000-4000-8000-000000000003';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SyncDevicesFixture f;
  late int now;

  setUp(() async {
    now = DateTime.now().millisecondsSinceEpoch;
    f = SyncDevicesFixture();
    await f.start('phone-a');
  });
  tearDown(() async {
    HiveService.debugRestoreFault = null;
    await f.stop();
  });

  int ago(int minutes) => now - Duration(minutes: minutes).inMilliseconds;
  Future<void> write(int at, String title) async {
    await HiveService.writeTracker(
      _t,
      syncTracker(_t, at: at, device: 'phone-a', title: title),
    );
    await HiveService.writeTrackerEntry(
      _e,
      syncEntry(_e, at: at, device: 'phone-a', tracker: _t, note: title),
      pendingSync: true,
      locallyCreated: true,
    );
  }

  Future<void> restore(String file) =>
      HiveService.restoreBackupFromJson(file, mode: RestoreMode.replace);

  /// Runs [step] once, when a run asks the server for a page of records.
  void whileReading(Future<void> Function() step) {
    var done = false;
    f.server.answer = (http.Request r) async {
      if (!done &&
          r.method == 'GET' &&
          r.url.path.endsWith(kEncryptedSyncTable) &&
          r.url.queryParameters.containsKey('change_seq')) {
        done = true;
        await step();
      }
      return null;
    };
  }

  test('a run that was going on when the file was restored does not clear the '
      'mark of the restore', () async {
    await write(ago(9), 'Old');
    final file = await HiveService.exportBackupJson();
    await SyncService.syncNow();
    final before = f.meta[kSyncRunAtMetaKey];
    whileReading(() => restore(file));
    await SyncService.syncNow();
    expect(f.meta['syncSentVersions'], {SyncConflicts.restoredMark: 0});
    expect(f.meta[kSyncRunAtMetaKey], before);
    expect(f.status, isNot(anyOf('syncing', 'error')));

    await SyncService.syncNow();
    expect(f.status, 'success');
    expect(
      f.meta['syncSentVersions'],
      isNot(contains(SyncConflicts.restoredMark)),
    );
  });

  test('the same for the send at the end of the run', () async {
    await write(ago(9), 'Old');
    final file = await HiveService.exportBackupJson();
    await SyncService.syncNow();
    await write(ago(5), 'New');
    var done = false;
    f.server.answer = (r) async {
      if (!done && r.method == 'PATCH') {
        done = true;
        await restore(file);
      }
      return null;
    };
    await SyncService.syncNow();
    expect(done, isTrue);
    expect(f.meta['syncSentVersions'], {SyncConflicts.restoredMark: 0});
    expect(HiveService.readTracker(_t)!['title'], 'Old');
  });

  test('a restore during the first run of an account: its rows are still sent '
      'by the next run', () async {
    await write(ago(9), 'Only in the file');
    final file = await HiveService.exportBackupJson();
    await HiveService.deleteTracker(_t);
    await HiveService.deleteTrackerEntry(_e);
    whileReading(() => restore(file));
    await SyncService.syncNow();
    expect(f.meta[kSyncRunAtMetaKey], isNull);
    expect(f.server.rows, isEmpty);
    await SyncService.syncNow();
    expect(f.server.rows.keys, containsAll([_t, _e]));
  });

  for (final again in [false, true]) {
    test('while a file is being restored no run starts'
        '${again ? ' and "sync again" does nothing' : ''}', () async {
      await write(ago(9), 'Old');
      final file = await HiveService.exportBackupJson();
      await SyncService.syncNow();
      final asked = f.server.requests.length;
      Object? result = 'not asked';
      HiveService.debugRestoreFault = (step) async {
        if (step != 'entries') return;
        if (again) {
          result = await SyncService.resync();
        } else {
          await SyncService.syncNow(manual: true);
        }
      };
      await restore(file);
      expect(f.server.requests, hasLength(asked));
      if (again) expect(result, isNull);
      await SyncService.syncNow();
      expect(f.status, 'success');
    });
  }

  test('a file that is refused before anything is touched leaves the next run '
      'as it was', () async {
    await write(ago(9), 'Old');
    await SyncService.syncNow();
    expect(f.meta['syncSentVersions'], contains(_t));
    await expectLater(restore('[]'), throwsFormatException);
    await SyncService.syncNow();
    expect(f.status, 'success');
    expect(f.meta['syncSentVersions'], contains(_t));
  });
}
