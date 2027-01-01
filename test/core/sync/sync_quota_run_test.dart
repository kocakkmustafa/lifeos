// L2-130: an account that is full in the cloud. Only what makes it larger
// waits; deletions, smaller versions and changes from elsewhere go through,
// nothing on the device is lost and nothing is asked without end.
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/sync_error_code.dart';
import 'package:lifeos/core/sync/sync_quota.dart';
import 'package:lifeos/core/sync/sync_send_queue.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../support/encrypted_sync_server.dart';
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
  Future<void> mark(int n, String kind) => HiveService.writeTombstoneRaw({
    'id': _id(n),
    'entityType': kind,
    'deletedAtEpochMs': now + 1000,
    'deviceId': f.device,
  });
  Future<void> delete(int n) async {
    await HiveService.deleteTracker(_id(n));
    await mark(n, 'tracker');
  }

  Iterable<http.Request> asked() => f.server.requests.where(
    (r) =>
        r.url.path.endsWith(kEncryptedSyncTable) &&
        (r.method == 'POST' || r.method == 'PATCH'),
  );
  int writes() => asked().length;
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
    expect(
      [for (final r in asked()) newRowsOf(r)?.length ?? 1],
      [9, 4, 2, 2, 1],
      reason:
          'halves find the two that fit, then one is refused alone and the '
          'rest is not asked',
    );
    expect(waiting(), hasLength(7));
    expect(HiveService.readTrackers(), hasLength(9));
    expect(f.status, kSyncStatusQuotaExceeded);
    expect(f.meta['lastSyncError'], kSyncQuotaMessage);
    expect(SyncService.isQuotaBlocked, isTrue);

    await SyncService.syncNow();
    await SyncService.syncNow();
    expect(writes(), 5, reason: 'no endless repeat');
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
    expect(f.status, 'success', reason: '${f.meta['lastSyncError']}');
    expect(SyncService.isQuotaBlocked, isFalse);
  });

  test('a longer version of a record waits, a limit that is raised lets it '
      'through with "sync now"', () async {
    for (var n = 1; n <= 3; n++) {
      await tracker(n);
    }
    await SyncService.syncNow();
    f.server.maxTotal = 1; // lowered below what is there
    await tracker(1, title: 'a much longer title than before', ago: 0);
    await SyncService.syncNow();
    expect((await f.payloadOf(_id(1)))['title'], 'T');
    expect(
      HiveService.readTracker(_id(1))!['title'],
      'a much longer title than before',
    );
    expect(waiting(), [_id(1)]);
    f.server.maxTotal = null;
    await SyncService.syncNow(manual: true);
    expect(
      (await f.payloadOf(_id(1)))['title'],
      'a much longer title than before',
    );
    expect(f.status, 'success');
  });

  int stored() => f.server.rows.values.fold(
    0,
    (sum, r) => sum + '${r['ciphertext_b64']}'.length,
  );

  test('a large record that does not fit does not hold back the small ones '
      'behind it', () async {
    await tracker(1);
    await SyncService.syncNow();
    f.server.maxTotal = stored() * 4;
    await tracker(2, title: 'x' * 9000);
    await tracker(3);
    await tracker(4);
    await SyncService.syncNow();
    expect(f.server.rows.keys, unorderedEquals([_id(1), _id(3), _id(4)]));
    expect(waiting(), [_id(2)]);
    expect(f.status, kSyncStatusQuotaExceeded);
  });

  test('a deleted entry stays a record and makes no room; a deletion that '
      'leaves only a small mark does', () async {
    await tracker(1);
    await HiveService.writeTrackerEntry(
      _id(11),
      syncEntry(_id(11), tracker: _id(1), at: now - 60000, device: f.device),
    );
    await SyncService.syncNow();
    f.server.maxTotal = stored();
    await tracker(2);
    await SyncService.syncNow();
    expect(waiting(), [_id(2)]);

    await TrackerEntryWriter.deleteEntry(_id(11));
    await SyncService.syncNow(manual: true);
    await SyncService.syncNow(manual: true);
    expect(f.server.rows[_id(11)]!['record_type'], isNot('tombstone'));
    expect(waiting(), contains(_id(2)));

    await HiveService.deleteTrackerEntry(_id(11));
    await mark(11, 'entry');
    await delete(1);
    await SyncService.syncNow();
    await SyncService.syncNow();
    expect(f.server.rows, contains(_id(2)));
  });

  test('a record that came back after its deletion keeps waiting when the old '
      'deletion is cleared away', () async {
    await tracker(1);
    await SyncService.syncNow();
    await delete(1);
    await SyncService.syncNow();
    expect(f.server.rows[_id(1)]!['record_type'], 'tombstone');
    f.server.maxTotal = stored();
    // Restored from a backup: the record again, and its older deletion too.
    await tracker(1, title: 'back again, with a long title', ago: -60000);
    await mark(1, 'tracker');
    await SyncService.syncNow();
    expect(HiveService.readTombstone(_id(1)), isNull);
    expect(waiting(), [_id(1)]);
    expect(f.status, kSyncStatusQuotaExceeded);
  });

  test(
    'a record that does not fit is measured in bytes, not in letters',
    () async {
      await tracker(1);
      await SyncService.syncNow();
      await tracker(2, title: '\u8a18' * 700); // 2100 bytes
      await tracker(3, title: 'x' * 1200);
      f.server.maxTotal = stored() + 2400;
      await SyncService.syncNow();
      expect(f.server.rows, contains(_id(3)));
      expect(waiting(), [_id(2)]);
    },
  );

  test('room that another device made is found after half an hour', () {
    final queue = SyncSendQueue.read();
    for (var n = 0; n < 20; n++) {
      queue.wait(
        _id(1),
        kind: 'tracker',
        at: 1,
        reason: SyncSendReason.quota,
        now: now,
      );
    }
    const half = Duration(minutes: 30);
    expect(
      queue.isDue(_id(1), 1, now: now + half.inMilliseconds - 1, manual: false),
      isFalse,
    );
    expect(
      queue.isDue(_id(1), 1, now: now + half.inMilliseconds, manual: false),
      isTrue,
    );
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
    expect(SyncSendQueue.read()[_id(1)]!.reason, SyncSendReason.tooLarge);
    expect(f.status, 'error');
    expect(f.meta['lastSyncError'], kSyncErrRecordTooLarge);
    // What the sentence says: it stays here, whole; the others go on; made
    // shorter, it goes too.
    expect(HiveService.readTracker(_id(1))!['title'], 'x' * 3000);
    await tracker(3);
    await SyncService.syncNow();
    expect(f.server.rows.keys, unorderedEquals([_id(2), _id(3)]));
    expect(f.meta['lastSyncError'], kSyncErrRecordTooLarge);
    await tracker(1, title: 'short', ago: -1000);
    await SyncService.syncNow();
    expect(f.server.rows.keys, contains(_id(1)));
    expect(f.status, 'success');
  });

  test('another fault is told before a record that is too large', () {
    final queue = SyncSendQueue({})
      ..wait(
        _id(1),
        kind: 'tracker',
        at: 1,
        reason: SyncSendReason.tooLarge,
        now: now,
      );
    expect(queue.errorCode, kSyncErrRecordTooLarge);
    queue.wait(
      _id(2),
      kind: 'tracker',
      at: 1,
      reason: SyncSendReason.damaged,
      now: now,
    );
    expect(queue.errorCode, kSyncErrStorage);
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

  test(
    'an old entry that waits for room is not removed by "sync again"',
    () async {
      await tracker(1);
      await SyncService.syncNow();
      f.server.maxRecords = 1;
      // Restored from a backup: old times and no mark of an unsent change.
      await HiveService.writeTrackerEntry(
        _id(11),
        syncEntry(
          _id(11),
          tracker: _id(1),
          at: now - const Duration(days: 60).inMilliseconds,
          device: f.device,
        ),
      );
      await SyncService.syncNow();
      expect(waiting(), [_id(11)]);
      await SyncService.resync();
      expect(HiveService.readEntry(_id(11)), isNotNull);
    },
  );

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
    expect(of('record_bytes=9 limit=5'), SyncSendReason.tooLarge);
  });
}
