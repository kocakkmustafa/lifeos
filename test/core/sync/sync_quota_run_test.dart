// L2-130: an account that is full in the cloud. Only what makes it larger
// waits; deletions, smaller versions and changes from elsewhere go through,
// nothing on the device is lost and nothing is asked without end.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/sync_error_code.dart';
import 'package:lifeos/core/sync/sync_quota.dart';
import 'package:lifeos/core/sync/sync_send_queue.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../support/sync_devices_fixture.dart';

String _id(int n) => '10000000-0000-4000-8000-${'$n'.padLeft(12, '0')}';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SyncDevicesFixture f;
  late int now;
  setUp(() async {
    now = DateTime.now().millisecondsSinceEpoch;
    f = SyncDevicesFixture();
    await f.start('phone-a');
  });
  tearDown(() => f.stop());

  Future<void> tracker(int n, {String title = 'T', int ago = 60000}) =>
      HiveService.writeTracker(
        _id(n),
        syncTracker(_id(n), at: now - ago, device: f.device, title: title),
      );
  Future<void> delete(int n) async {
    await HiveService.deleteTracker(_id(n));
    await HiveService.writeTombstoneRaw({
      'id': _id(n),
      'entityType': 'tracker',
      'deletedAtEpochMs': now + 1000,
      'deviceId': f.device,
    });
  }

  int writes() => f.server.requests
      .where(
        (r) =>
            r.url.path.endsWith(kEncryptedSyncTable) &&
            (r.method == 'POST' || r.method == 'PATCH'),
      )
      .length;
  List<String> waiting() => [
    for (final id in SyncSendQueue.read().ids)
      if (SyncSendQueue.read()[id]!.reason == SyncSendReason.quota) id,
  ];

  test('what does not fit waits after one question, whole on the device; the '
      'run ends and says that the cloud is full', () async {
    f.server.maxRecords = 2;
    for (var n = 1; n <= 9; n++) {
      await tracker(n);
    }
    await SyncService.syncNow();
    expect(f.server.liveRecords, 2);
    expect(writes(), 3, reason: 'two stored, one refused, the rest not asked');
    expect(waiting(), hasLength(7));
    expect(HiveService.readTrackers(), hasLength(9));
    expect(f.status, kSyncStatusQuotaExceeded);
    expect(f.meta['lastSyncError'], kSyncQuotaMessage);
    expect(SyncService.isQuotaBlocked, isTrue);

    await SyncService.syncNow();
    await SyncService.syncNow();
    expect(writes(), 3, reason: 'no endless repeat');
    expect(f.status, kSyncStatusQuotaExceeded);
  });

  test('while it is full, changes of another device arrive, and deletions and '
      'smaller versions are sent', () async {
    await tracker(1, title: 'a long title for a tracker');
    await tracker(2);
    f.server.maxRecords = 2;
    await SyncService.syncNow();
    await tracker(3);
    await SyncService.syncNow();
    expect(waiting(), [_id(3)]);

    f.server.put(
      await SyncDevicesFixture.seal(
        'tracker',
        syncTracker(_id(8), at: now, device: 'phone-b', title: 'From b'),
        author: 'phone-b',
      ),
    );
    await tracker(1, title: 'x', ago: 0);
    await SyncService.syncNow();
    expect(HiveService.readTracker(_id(8))!['title'], 'From b');
    expect((await f.payloadOf(_id(1)))['title'], 'x');
    expect(f.server.rows, isNot(contains(_id(3))));

    await delete(1);
    await delete(2);
    await SyncService.syncNow();
    expect(f.server.rows[_id(1)]!['record_type'], 'tombstone');
    // There is room again: asked in the next run, not hours later.
    await SyncService.syncNow();
    expect(f.server.rows, contains(_id(3)));
    expect(waiting(), isEmpty);
    expect(f.status, 'success', reason: '${f.meta['lastSyncError']} ${SyncSendQueue.read().toMeta()}');
    expect(SyncService.isQuotaBlocked, isFalse);
  });

  test('a longer version of a record waits, a limit that is raised lets it '
      'through with "sync now"', () async {
    for (var n = 1; n <= 3; n++) {
      await tracker(n);
    }
    await SyncService.syncNow();
    f.server.maxRecords = 1; // lowered below what is there
    await tracker(1, title: 'a much longer title than before', ago: 0);
    await SyncService.syncNow();
    expect((await f.payloadOf(_id(1)))['title'], 'T');
    expect(
      HiveService.readTracker(_id(1))!['title'],
      'a much longer title than before',
    );
    expect(waiting(), [_id(1)]);
    f.server.maxRecords = null;
    await SyncService.syncNow(manual: true);
    expect(
      (await f.payloadOf(_id(1)))['title'],
      'a much longer title than before',
    );
    expect(f.status, 'success');
  });

  test('two devices at the edge: one record is stored, the other one stays '
      'whole on its device', () async {
    f.server.maxRecords = 1;
    await tracker(1, title: 'of a');
    await f.use('phone-b');
    await tracker(2, title: 'of b');
    await SyncService.syncNow();
    await f.use('phone-a');
    await SyncService.syncNow();
    expect(f.server.rows.keys, [_id(2)]);
    expect(HiveService.readTracker(_id(1))!['title'], 'of a');
    expect(HiveService.readTracker(_id(2))!['title'], 'of b');
    expect(waiting(), [_id(1)]);
  });

  test('one record that is too large says nothing about the account', () async {
    f.server.maxLength = 2000;
    await tracker(1, title: 'x' * 3000);
    await tracker(2);
    await SyncService.syncNow();
    expect(f.server.rows.keys, [_id(2)]);
    expect(waiting(), isEmpty);
    expect(SyncSendQueue.read()[_id(1)]!.reason, SyncSendReason.refused);
    expect(f.status, 'error');
    expect(f.meta['lastSyncError'], kSyncErrConflict);
  });

  test('a record away for long that waits for room is not taken for one that '
      'was deleted elsewhere', () async {
    f.server.maxRecords = 0;
    await tracker(1, ago: const Duration(days: 60).inMilliseconds);
    await SyncService.syncNow();
    expect(waiting(), [_id(1)]);
    await HiveService.updateScopedMeta({
      'lastSyncAtEpochMs': now - const Duration(days: 45).inMilliseconds,
      'syncRunAtEpochMs': now - const Duration(days: 45).inMilliseconds,
    });
    f.server.maxRecords = null;
    await SyncService.syncNow(manual: true);
    expect(SyncService.heldResurrectionCount, 0);
    expect(f.server.rows, contains(_id(1)));
  });

  test('which refusals are about room', () {
    SyncSendReason? of(String details, {String code = 'PT413'}) => sendReasonOf(
      PostgrestException(
        message: 'sync_quota_exceeded',
        code: code,
        details: details,
      ),
    );
    expect(of('records=5/4 bytes=250/1000'), SyncSendReason.quota);
    expect(of('records=5/4 bytes=2/1', code: '53400'), SyncSendReason.quota);
    expect(of('record_bytes=9 limit=5'), SyncSendReason.refused);
  });
}
