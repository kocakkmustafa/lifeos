// L2-130: the deletion of an entry that is larger than one record may be. The
// other devices lose the entry, this device keeps what an undo reads.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/sync_error_code.dart';
import 'package:lifeos/core/sync/sync_quota.dart';
import 'package:lifeos/core/sync/sync_record_format.dart';
import 'package:lifeos/core/sync/sync_send_queue.dart';

import '../../support/sync_devices_fixture.dart';

const _t = '10000000-0000-4000-8000-000000000001';
const _e = '10000000-0000-4000-8000-000000000011';
const _limit = 2000;
final _long = 'x' * 3000;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SyncDevicesFixture f;
  late int now;
  setUp(() async {
    now = DateTime.now().millisecondsSinceEpoch;
    f = SyncDevicesFixture();
    await f.start('phone-a');
    await HiveService.writeTracker(
      _t,
      syncTracker(_t, at: now - 90000, device: 'phone-a'),
    );
  });
  tearDown(() => f.stop());

  Future<void> entry({
    String? note,
    int ago = 60000,
    Map<String, dynamic>? meta,
    Map<String, dynamic>? unknown,
  }) => HiveService.writeTrackerEntry(_e, {
    ...syncEntry(
      _e,
      at: now - ago,
      device: f.device,
      tracker: _t,
      note: note ?? _long,
      value: 7,
    ),
    'meta': meta ?? {'source': 'manual'},
    SyncRecordFormat.unknownKey: ?unknown,
  }, pendingSync: true);

  Json here([String id = _e]) => HiveService.readEntry(id)!;
  Future<void> sync() => SyncService.syncNow();
  int longWrites() => f.server.requests
      .where(
        (r) =>
            r.url.path.endsWith(kEncryptedSyncTable) &&
            const {'POST', 'PATCH'}.contains(r.method) &&
            r.body.length > _limit,
      )
      .length;
  List<TrackerEntry> listed() {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    return container.read(deletedTrackerEntriesProvider(_t)).requireValue;
  }

  /// Phone a deleted the entry and keeps it whole; nothing waits, nothing is
  /// shown as a fault or as a conflict, and later runs send nothing long.
  Future<void> settledOnA({String? note}) async {
    expect(f.status, 'success', reason: '${f.meta['lastSyncError']}');
    expect(SyncSendQueue.read().ids, isEmpty);
    final long = longWrites();
    final kept = HiveService.readConflictAudits().length;
    final change = f.server.rows[_e]!['change_seq'];
    for (var run = 0; run < 3; run++) {
      await SyncService.syncNow(manual: true);
    }
    expect(longWrites(), long, reason: 'the long form is not sent again');
    expect(f.server.rows[_e]!['change_seq'], change);
    expect(f.status, 'success');
    expect(here()['isDeleted'], isTrue);
    expect(here()['note'], note ?? _long);
    expect(here()['valueNum'], 7);
    expect(here()['meta'], {'source': 'manual'});
    expect(here()['localSyncPending'], isNot(true));
    final audits = HiveService.readConflictAudits();
    expect(audits, hasLength(kept));
    for (final audit in audits) {
      expect(audit['needsReview'], isFalse);
      expect((audit['remoteSnapshot'] as Map)['isDeleted'], isFalse);
    }
  }

  Future<void> goneOnB() async {
    await f.use('phone-b');
    await sync();
    expect(here()['isDeleted'], isTrue);
    expect(f.status, 'success', reason: '${f.meta['lastSyncError']}');
  }

  test('an entry that both devices have goes on both, also when it is larger '
      'than the limit of today', () async {
    await entry();
    await sync();
    await f.use('phone-b');
    await sync();
    expect(here()['isDeleted'], isFalse);

    f.server.maxLength = _limit;
    await f.use('phone-a');
    await TrackerEntryWriter.deleteEntry(_e);
    // As long as before the deletion it may pass as "not larger"; made longer
    // first, it does not.
    await HiveService.writeTrackerEntry(_e, {
      ...here(),
      'note': '$_long, and more',
    }, pendingSync: true);
    await sync();
    expect((await f.payloadOf(_e))['isDeleted'], isTrue);
    await settledOnA(note: '$_long, and more');

    await goneOnB();
    // What b had read stays readable there, for an undo on b.
    expect(here()['note'], _long);
    expect(here()['valueNum'], 7);
    expect(listed().single.note, _long);
    expect(
      HiveService.readConflictAudits().where((a) => a['needsReview'] == true),
      isEmpty,
    );
    final change = f.server.rows[_e]!['change_seq'];
    await SyncService.syncNow(manual: true);
    await SyncService.syncNow(manual: true);
    expect(f.server.rows[_e]!['change_seq'], change);
    expect(here()['note'], _long);
  });

  test('an entry that reached the server small, grew, was refused and is then '
      'deleted goes on the other device', () async {
    await entry(note: 'short');
    await sync();
    await f.use('phone-b');
    await sync();
    await f.use('phone-a');
    f.server.maxLength = _limit;
    await entry(ago: 30000);
    await sync();
    expect(f.meta['lastSyncError'], kSyncErrRecordTooLarge);
    expect((await f.payloadOf(_e))['note'], 'short');

    await TrackerEntryWriter.deleteEntry(_e);
    await sync();
    await settledOnA();
    await goneOnB();
    expect(here()['note'], 'short');
  });

  test('an entry that never reached the server: its deletion ends the fault '
      'and no other device shows an empty row', () async {
    f.server.maxLength = _limit;
    await entry();
    await sync();
    expect(f.meta['lastSyncError'], kSyncErrRecordTooLarge);
    expect(f.server.rows, isNot(contains(_e)));

    await TrackerEntryWriter.deleteEntry(_e);
    await sync();
    await settledOnA();
    expect(listed().single.note, _long);
    await goneOnB();
    expect(listed(), isEmpty, reason: 'there is nothing to bring back');
  });

  test('undo right after deleting brings everything back, and the entry that '
      'came back reaches the other device', () async {
    await entry(note: 'short');
    await sync();
    await f.use('phone-b');
    await sync();
    await f.use('phone-a');
    f.server.maxLength = _limit;
    await entry(ago: 30000);
    await TrackerEntryWriter.deleteEntry(_e);
    await sync();
    final back = await TrackerEntryWriter.restoreEntry(id: _e, trackerId: _t);
    expect(here(back)['note'], _long);
    expect(here(back)['valueNum'], 7);
    expect(here(back)['meta'], {
      'source': 'manual',
      trackerEntryRestoreSourceKey: _e,
    });
    await sync();
    expect(f.meta['lastSyncError'], kSyncErrRecordTooLarge);
    expect(here(back)['note'], _long);

    f.server.maxLength = null;
    await SyncService.syncNow(manual: true);
    expect(f.status, 'success');
    await f.use('phone-b');
    await sync();
    expect(here()['isDeleted'], isTrue);
    expect(here(back)['note'], _long);
    expect(here(back)['valueNum'], 7);
  });

  test(
    'without room in the account the deletion of a grown entry goes too',
    () async {
      await entry(note: 'short');
      await sync();
      f.server.maxTotal = 1;
      await entry(ago: 30000);
      await sync();
      expect(f.meta['lastSyncError'], kSyncQuotaMessage);
      await TrackerEntryWriter.deleteEntry(_e);
      await sync();
      await settledOnA();
    },
  );

  test('what is only on this device stays within reach: a copy of the other '
      'device does not hide it, and a later version is kept beside', () async {
    await entry(note: 'short');
    await sync();
    await f.use('phone-b');
    await sync();
    await f.use('phone-a');
    f.server.maxLength = _limit;
    await entry(ago: 30000);
    await TrackerEntryWriter.deleteEntry(_e);
    await sync();
    await goneOnB();
    final copy = await TrackerEntryWriter.restoreEntry(id: _e, trackerId: _t);
    expect(listed(), isEmpty, reason: 'nothing more on b than in the copy');
    await sync();

    await f.use('phone-a');
    await sync();
    expect(here(copy)['note'], 'short');
    expect(listed().single.note, _long);
    final back = await TrackerEntryWriter.restoreEntry(id: _e, trackerId: _t);
    expect(back, isNot(copy));
    expect(here(back)['note'], _long);
    expect(
      await TrackerEntryWriter.restoreEntry(id: _e, trackerId: _t),
      back,
      reason: 'asked twice, one copy',
    );
    expect(listed(), isEmpty);

    await f.use('phone-b');
    await entry(note: 'later on b', ago: -60000);
    await sync();
    await f.use('phone-a');
    await sync();
    expect(here()['note'], 'later on b');
    final asks = HiveService.readConflictAudits().where(
      (a) => a['needsReview'] == true,
    );
    expect((asks.single['localSnapshot'] as Map)['note'], _long);
  });

  test('a record that found no room does not hold back a deletion that needs '
      'less', () async {
    await sync();
    f.server.maxTotal =
        1000 +
        f.server.rows.values.fold(
          0,
          (sum, r) => sum + '${r['ciphertext_b64']}'.length,
        );
    const other = '10000000-0000-4000-8000-000000000002';
    await HiveService.writeTracker(
      other,
      syncTracker(other, at: now, device: 'phone-a', title: 'x' * 1500),
    );
    await entry();
    await TrackerEntryWriter.deleteEntry(_e);
    await sync();
    expect(SyncSendQueue.read().ids, {other});
    expect((await f.payloadOf(_e))['isDeleted'], isTrue);
  });

  test('without a limit the deletion is sent whole, as before', () async {
    await entry(unknown: {'later': 'kept'});
    await sync();
    await TrackerEntryWriter.deleteEntry(_e);
    await sync();
    final sent = await f.payloadOf(_e);
    expect(sent, SyncRecordFormat.wireOf('entry', here()));
    expect(sent['note'], _long);
    expect(sent['later'], 'kept');
    expect(sent['isDeleted'], isTrue);
  });

  test('fields of a newer app stay on this device too', () async {
    f.server.maxLength = _limit;
    await entry(unknown: {'later': 'kept'});
    await TrackerEntryWriter.deleteEntry(_e);
    await sync();
    await settledOnA();
    expect(await f.payloadOf(_e), isNot(contains('later')));
    expect(here()[SyncRecordFormat.unknownKey], {'later': 'kept'});
  });

  test('a later edit of the other device still counts, and an edit there that '
      'was not sent yet is kept beside the deletion', () async {
    await entry(note: 'short');
    await sync();
    await f.use('phone-b');
    await sync();
    await entry(note: 'edited on b', ago: 20000);
    await f.use('phone-a');
    f.server.maxLength = _limit;
    await entry(ago: 30000);
    await TrackerEntryWriter.deleteEntry(_e);
    await sync();
    await goneOnB();
    expect(here()['note'], 'edited on b');
    expect(HiveService.readConflictAudits().single['needsReview'], isTrue);

    await entry(note: 'later on b', ago: -60000);
    await sync();
    await f.use('phone-a');
    await sync();
    expect(here()['isDeleted'], isFalse);
    expect(here()['note'], 'later on b');
  });

  test('"sync again" keeps the content of the deleted entry', () async {
    f.server.maxLength = _limit;
    await entry();
    await TrackerEntryWriter.deleteEntry(_e);
    await sync();
    await SyncService.resync();
    await settledOnA();
  });
}
