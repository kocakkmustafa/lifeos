// Records the server has never seen go up many at a time; what it has already
// is looked at one by one. Real SyncService and Hive with invented devices over
// a server in memory; it is no evidence about a real server.
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/sync_send_queue.dart';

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

  Json trackerOf(int n, {String title = 'mine', int ago = 60000}) =>
      syncTracker(_id(n), at: now - ago, device: 'phone-a', title: title);
  Future<void> trackers(int from, int to, {String title = 'mine'}) async {
    for (var n = from; n <= to; n++) {
      await HiveService.writeTracker(_id(n), trackerOf(n, title: title));
    }
  }

  Future<void> entry(int n, {String? note}) => HiveService.writeTrackerEntry(
    _id(n),
    syncEntry(
      _id(n),
      at: now - 60000,
      device: 'phone-a',
      tracker: _id(1),
      note: note,
    ),
    pendingSync: true,
    locallyCreated: true,
  );
  bool pending(int n) =>
      HiveService.readEntry(_id(n))!['localSyncPending'] == true;

  bool toRecords(http.Request r) => r.url.path.endsWith(kEncryptedSyncTable);

  /// How many rows each write of new rows had.
  List<int> bulks() => [
    for (final r in f.server.requests.where(toRecords)) ?newRowsOf(r)?.length,
  ];

  /// Methods of the requests about the one record [n].
  List<String> alone(int n) => [
    for (final r in f.server.requests.where(toRecords))
      if (newRowsOf(r) == null &&
          (r.method == 'POST'
              ? r.body.contains(_id(n))
              : r.url.queryParameters['id'] == 'eq.${_id(n)}'))
        r.method,
  ];

  /// [action] happens on the server just before its first write of new rows.
  void beforeFirstBulk(Future<void> Function() action) {
    var done = false;
    f.server.answer = (r) async {
      if (done || !toRecords(r) || newRowsOf(r) == null) return null;
      done = true;
      await action();
      return null;
    };
  }

  test('rows the server has none of go up 200 in one write, each kind after '
      'the one it belongs to', () async {
    await trackers(1, 450);
    for (var n = 501; n <= 503; n++) {
      await entry(n);
    }
    await SyncService.syncNow();
    expect(f.status, 'success', reason: '${f.meta['lastSyncError']}');
    expect(bulks(), [200, 200, 50, 3]);
    expect(f.server.rows, hasLength(453));
    expect(
      f.server.requests.where(
        (r) => toRecords(r) && r.url.queryParameters.containsKey('id'),
      ),
      isEmpty,
      reason: 'no record is asked for alone',
    );
    expect(pending(501), isFalse);
    expect((await f.payloadOf(_id(450)))['title'], 'mine');

    f.server.requests.clear();
    await SyncService.syncNow(manual: true);
    expect(f.server.requests.where((r) => r.method != 'GET'), isEmpty);
  });

  test('half of the rows are there: each of them is read, and the later '
      'version stays or goes up', () async {
    await trackers(1, 9);
    beforeFirstBulk(() async {
      // Stored by other devices since the pull of this run.
      f.server.put(
        await SyncDevicesFixture.seal(
          'tracker',
          trackerOf(2),
          author: 'phone-a',
        ),
      );
      for (final (n, ago) in [(4, 90000), (6, 30000), (8, 90000)]) {
        f.server.put(
          await SyncDevicesFixture.seal(
            'tracker',
            trackerOf(n, title: 'theirs', ago: ago),
            author: 'phone-b',
          ),
        );
      }
    });
    await SyncService.syncNow();
    expect(bulks().first, 9);
    expect(f.server.rows, hasLength(9));
    Future<String> title(int n) async =>
        (await f.payloadOf(_id(n)))['title'] as String;
    for (final n in [1, 3, 5, 7, 9]) {
      expect(alone(n), isEmpty);
      expect(f.server.rows[_id(n)]!['revision'], 1);
    }
    expect(alone(2), ['GET'], reason: 'the same version, looked at');
    for (final n in [4, 8]) {
      expect(alone(n), ['GET', 'PATCH']);
      expect(await title(n), 'mine');
    }
    expect(alone(6), ['GET']);
    expect(await title(6), 'theirs');
    await SyncService.syncNow(manual: true);
    expect(HiveService.readTracker(_id(6))!['title'], 'theirs');
    expect(f.status, 'success');
  });

  test('all rows are there: none counts as sent before it was read', () async {
    await trackers(1, 5);
    beforeFirstBulk(() async {
      for (var n = 1; n <= 5; n++) {
        f.server.put(
          await SyncDevicesFixture.seal(
            'tracker',
            trackerOf(n, title: 'theirs', ago: 30000),
            author: 'phone-b',
          ),
        );
      }
    });
    await SyncService.syncNow();
    for (var n = 1; n <= 5; n++) {
      expect(alone(n), ['GET']);
      expect(f.server.rows[_id(n)]!['revision'], 1);
    }
    await SyncService.syncNow(manual: true);
    for (var n = 1; n <= 5; n++) {
      expect(HiveService.readTracker(_id(n))!['title'], 'theirs');
    }
  });

  for (final (moment, stored, again) in [
    ('before the server has it', 0, 251),
    ('between two of them', 200, 51),
    ('after the server stored it', 200, 51),
  ]) {
    test('the connection breaks $moment: the next run sends what is missing '
        'and nothing twice', () async {
      await trackers(1, 1);
      await SyncService.syncNow();
      for (var n = 1001; n <= 1251; n++) {
        await entry(n);
      }
      f.server.requests.clear();
      var writes = 0;
      f.server.answer = (r) async {
        if (!toRecords(r) || r.method != 'POST') return null;
        writes++;
        if (moment.startsWith('between') && writes == 1) return null;
        if (moment.startsWith('after') && writes == 1) {
          storeNewRows(newRowsOf(r)!, into: f.server.rows, put: f.server.put);
        }
        throw http.ClientException('gone');
      };
      final run = SyncService.syncNow();
      // One try is enough; the run would try again by itself.
      while (writes < (moment.startsWith('between') ? 2 : 1)) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      expect(f.server.rows, hasLength(1 + stored));
      f.server.answer = null;
      f.server.requests.clear();
      await run;
      if (f.status != 'success') await SyncService.syncNow(manual: true);

      expect(f.status, 'success', reason: '${f.meta['lastSyncError']}');
      expect(f.server.rows, hasLength(252));
      expect(bulks().fold(0, (a, b) => a + b), again);
      expect(f.server.rows.values.map((r) => r['revision']), everyElement(1));
      for (var n = 1001; n <= 1251; n++) {
        expect(pending(n), isFalse);
      }
    });
  }

  test('one refused row waits alone and the others are stored; later it does '
      'not hold up others either', () async {
    await trackers(1, 60);
    f.server.answer = (r) async =>
        r.method == 'POST' && r.body.contains(_id(37))
        ? SyncMemoryServer.refuse(r, '23514', 400)
        : null;
    await SyncService.syncNow();
    expect(f.server.rows, hasLength(59));
    expect(f.server.rows, isNot(contains(_id(37))));
    expect(SyncSendQueue.read().ids, {_id(37)});
    expect(SyncSendQueue.read()[_id(37)]!.reason, SyncSendReason.refused);
    expect(f.status, 'error');
    expect(
      f.server.requests.where((r) => r.method == 'POST').length,
      lessThan(16),
    );

    f.server.requests.clear();
    await trackers(101, 103);
    await SyncService.syncNow(manual: true);
    expect(bulks(), [3]);
    expect(f.server.rows, hasLength(62));
  });

  test('a record erased while it waited for the others is not sent', () async {
    await trackers(1, 8);
    var refused = 0;
    f.server.answer = (r) async {
      if (newRowsOf(r)?.length != 8) return null;
      refused++;
      await HiveService.writePermanentErasures({_id(6): 'tracker'});
      return SyncMemoryServer.refuse(r, '23514', 400);
    };
    await SyncService.syncNow();
    expect(refused, 1);
    expect(f.server.rows, hasLength(7));
    expect(f.server.rows, isNot(contains(_id(6))));
    expect(alone(6), isEmpty);
  });

  group('a tracker erased for good while known rows are looked at', () {
    /// All five are on the server in an older version, stored there since the
    /// pull. [erase] says at which request number 5 is erased.
    Future<void> run(bool Function(http.Request r) erase) async {
      await trackers(1, 5);
      var arrived = false, erased = false;
      f.server.answer = (r) async {
        if (r.url.path.endsWith('erase_tracker_records')) {
          return SyncMemoryServer.reply(r, true);
        }
        if (!toRecords(r)) return null;
        if (!arrived && newRowsOf(r) != null) {
          arrived = true;
          for (var n = 1; n <= 5; n++) {
            f.server.put(
              await SyncDevicesFixture.seal(
                'tracker',
                trackerOf(n, title: 'theirs', ago: 90000),
                author: 'phone-b',
              ),
            );
          }
        }
        if (!erased && erase(r)) {
          erased = true;
          await HiveService.writePermanentErasures({_id(5): 'tracker'});
          await HiveService.deleteTracker(_id(5));
          f.server.rows.remove(_id(5));
          f.server.put({
            'user_id': SyncDevicesFixture.account,
            'id': _id(5),
            'entity_type': 'tracker',
            'deleted_at': DateTime.now().toUtc().toIso8601String(),
          }, table: 'tracker_erasure_markers');
        }
        // The server takes nothing back that was erased.
        return erased && r.method != 'GET' && r.body.contains(_id(5))
            ? SyncMemoryServer.refuse(r, '23514', 400)
            : null;
      };
      await SyncService.syncNow();
      expect(erased, isTrue);
    }

    bool isGetOf(http.Request r, int n) =>
        r.method == 'GET' && r.url.queryParameters['id'] == 'eq.${_id(n)}';

    Future<void> healthy() async {
      for (var again = 0; again < 3; again++) {
        expect(SyncSendQueue.read().ids, isEmpty);
        expect(f.status, 'success', reason: '${f.meta['lastSyncError']}');
        expect(f.server.rows.keys, {for (var n = 1; n <= 4; n++) _id(n)});
        await SyncService.syncNow(manual: true);
      }
    }

    test('before its turn: it is not asked for and not sent', () async {
      await run((r) => isGetOf(r, 1));
      expect(alone(5), isEmpty);
      await healthy();
    });

    test(
      'during its own request: the refusal leaves nothing waiting',
      () async {
        await run((r) => isGetOf(r, 5));
        expect(alone(5), contains('GET'));
        await healthy();
      },
    );
  });

  test(
    'a refused record that is erased for good later waits no more',
    () async {
      await trackers(1, 3);
      f.server.answer = (r) async {
        if (r.url.path.endsWith('erase_tracker_records')) {
          return SyncMemoryServer.reply(r, true);
        }
        return r.method == 'POST' && r.body.contains(_id(2))
            ? SyncMemoryServer.refuse(r, '23514', 400)
            : null;
      };
      await SyncService.syncNow();
      expect(SyncSendQueue.read().ids, {_id(2)});
      expect(f.status, 'error');

      await HiveService.writePermanentErasures({_id(2): 'tracker'});
      await HiveService.deleteTracker(_id(2));
      f.server.put({
        'user_id': SyncDevicesFixture.account,
        'id': _id(2),
        'entity_type': 'tracker',
        'deleted_at': DateTime.now().toUtc().toIso8601String(),
      }, table: 'tracker_erasure_markers');
      await SyncService.syncNow(manual: true);
      expect(SyncSendQueue.read().ids, isEmpty);
      expect(f.status, 'success', reason: '${f.meta['lastSyncError']}');
    },
  );

  test('a record that is too large waits alone', () async {
    f.server.maxLength = 3000;
    await trackers(1, 1);
    for (var n = 501; n <= 520; n++) {
      await entry(n, note: n == 507 ? 'x' * 4000 : 'short');
    }
    await SyncService.syncNow();
    expect(f.server.rows, hasLength(20));
    expect(SyncSendQueue.read().ids, {_id(507)});
    expect(SyncSendQueue.read()[_id(507)]!.reason, SyncSendReason.tooLarge);
    expect(HiveService.readEntry(_id(507))!['note'], 'x' * 4000);
  });

  test('one write stays near one megabyte', () async {
    await trackers(1, 1);
    for (var n = 501; n <= 530; n++) {
      await entry(n, note: 'x' * 100000);
    }
    await SyncService.syncNow();
    expect(f.server.rows, hasLength(31));
    expect(bulks(), [7, 7, 7, 7, 2]);
    for (final r in f.server.requests.where((r) => r.method == 'POST')) {
      expect(r.body.length, lessThan(1000 * 1000));
    }
  });

  test('changed records keep a write of their own', () async {
    await trackers(1, 3);
    await SyncService.syncNow();
    f.server.requests.clear();
    for (var n = 1; n <= 3; n++) {
      await HiveService.writeTracker(
        _id(n),
        trackerOf(n, title: 'edited', ago: 0),
      );
    }
    await SyncService.syncNow();
    expect(bulks(), isEmpty);
    for (var n = 1; n <= 3; n++) {
      expect(alone(n), ['GET', 'PATCH']);
      expect((await f.payloadOf(_id(n)))['title'], 'edited');
    }
  });

  test('deletions go up together too and stay deletions', () async {
    for (var n = 1; n <= 4; n++) {
      await HiveService.writeTombstoneRaw({
        'id': _id(n),
        'entityType': 'tracker',
        'deletedAtEpochMs': now - 5000,
        'deviceId': 'phone-a',
      });
    }
    await SyncService.syncNow();
    expect(bulks(), [4]);
    for (final row in f.server.rows.values) {
      expect(row['record_type'], 'tombstone');
      expect(row['deleted_at'], row['updated_at']);
    }
    await f.use('phone-b');
    await SyncService.syncNow();
    expect(HiveService.readTombstones(), hasLength(4));
    expect(f.status, 'success');
  });

  test('another account opens while a write runs: nothing more is sent and '
      'nothing is noted for it', () async {
    await trackers(1, 250);
    beforeFirstBulk(() async => ScopeService.setCurrentUserId('other-account'));
    await SyncService.syncNow();
    expect(bulks(), [200]);
    expect(f.server.rows.values.map((r) => r['user_id']).toSet(), {
      SyncDevicesFixture.account,
    });
    expect(SyncSendQueue.read().ids, isEmpty);
    expect(HiveService.readTrackers(), isEmpty);
    ScopeService.setCurrentUserId(SyncDevicesFixture.account);
    expect(f.meta['lastSyncAtEpochMs'], 0);
    f.server.answer = null;
    await SyncService.syncNow(manual: true);
    expect(f.server.rows, hasLength(250));
    expect(f.status, 'success');
  });
}
