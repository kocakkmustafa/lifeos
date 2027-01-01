// How much one run reads from the server, and that a run which starts at the
// place of the last complete run misses nothing: a deleted record stays
// deleted, a refused row is asked again, a restored file and a new device read
// everything. One server in memory; no evidence about a real one.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/backup_models.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/encrypted_read_place.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/sync_offline_guard.dart';
import 'package:lifeos/core/sync/sync_pull_refusals.dart';
import 'package:lifeos/core/sync/sync_send_queue.dart';

import '../../support/sync_devices_fixture.dart';

String _id(int n) => '30000000-0000-4000-8000-${'$n'.padLeft(12, '0')}';
final _t = _id(1), _p = _id(2), _e = _id(3);

/// What the server answered during one run.
class _Read {
  int rows = 0, bytes = 0, plainRows = 0, plainBytes = 0, single = 0;

  @override
  String toString() =>
      'encrypted $rows rows, $bytes bytes; plain $plainRows rows, '
      '$plainBytes bytes; $single read one by one';
}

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

  int ago(Duration d) => now - d.inMilliseconds;
  int justNow() => DateTime.now().millisecondsSinceEpoch + 1;
  const minute = Duration(minutes: 1);

  /// Runs [step] and counts what was read meanwhile.
  Future<_Read> reading(Future<void> Function() step) async {
    final read = _Read();
    final requests = <(http.Request, http.Response)>[];
    f.server.onAnswer = (request, response) =>
        requests.add((request, response));
    await step();
    f.server.onAnswer = null;
    for (final (request, response) in requests) {
      if (request.method != 'GET') continue;
      final table = request.url.pathSegments.last;
      final body = jsonDecode(response.body);
      final rows = body is List ? body.length : 0;
      if (table == kEncryptedSyncTable) {
        read.bytes += response.bodyBytes.length;
        final id = request.url.queryParameters['id'] ?? '';
        if (id.startsWith('eq.')) {
          read.single++;
        } else if (request.url.queryParameters.containsKey('change_seq')) {
          read.rows += rows;
        }
      } else if (table == 'trackers' || table == 'tracker_entries') {
        read.plainBytes += response.bodyBytes.length;
        read.plainRows += rows;
      }
    }
    return read;
  }

  Future<_Read> run() => reading(SyncService.syncNow);

  Future<void> writeTracker(int at, String title, {String? id}) =>
      HiveService.writeTracker(
        id ?? _t,
        syncTracker(id ?? _t, at: at, device: 'phone-a', title: title),
      );
  Future<void> writePlan(int at, String title) => HiveService.writeTrackerPlan(
    _p,
    syncPlan(_p, at: at, device: 'phone-a', tracker: _t, title: title),
  );
  Future<void> writeEntry(int at, String note, {String? id}) =>
      HiveService.writeTrackerEntry(
        id ?? _e,
        syncEntry(id ?? _e, at: at, device: 'phone-a', tracker: _t, note: note),
        pendingSync: true,
        locallyCreated: true,
      );
  Future<void> writeAll(int at, String text) async {
    await writeTracker(at, text);
    await writePlan(at, text);
    await writeEntry(at, text);
  }

  Future<void> theirs(String kind, Json row, {int format = 1}) async =>
      f.server.put(
        await SyncDevicesFixture.seal(
          kind,
          row,
          author: 'phone-b',
          format: format,
        ),
      );
  Json theirEntry(int at, String note, {String? id}) =>
      syncEntry(id ?? _e, at: at, device: 'phone-b', tracker: _t, note: note);
  Future<void> theirDeletion(String id, String type, int at) async =>
      f.server.put(
        await SyncDevicesFixture.seal(
          'tombstone',
          {'id': id, 'entityType': type, 'deletedAtEpochMs': at},
          author: 'phone-b',
          deletedAt: DateTime.fromMillisecondsSinceEpoch(at, isUtc: true),
        ),
      );

  /// Two runs: the second one reads back what the first one has sent.
  Future<void> settle() async {
    await SyncService.syncNow();
    expect(f.status, 'success');
    await SyncService.syncNow();
    expect(f.status, 'success');
  }

  test('what one run reads: everything the first time, then only what is '
      'new', () async {
    await writeTracker(ago(minute * 90), 'Water');
    for (var i = 0; i < 450; i++) {
      await writeEntry(ago(minute * 60) + i, 'Note $i', id: _id(100 + i));
    }
    final plain = [
      for (var i = 0; i < 50; i++)
        {
          'id': _id(100 + i),
          'user_id': SyncDevicesFixture.account,
          'tracker_id': _t,
          'updated_at': DateTime.fromMillisecondsSinceEpoch(
            ago(minute * 80),
            isUtc: true,
          ).toIso8601String(),
        },
    ];
    await settle();
    for (final row in plain) {
      f.server.put({
        ...row,
        'occurred_at': row['updated_at'],
        'entry_date': '2026-12-01',
        'value_num': 1,
        'is_deleted': false,
        'created_at': row['updated_at'],
      }, table: 'tracker_entries');
    }
    final whole = f.server.rows.values
        .map((row) => jsonEncode(row).length)
        .fold(0, (a, b) => a + b);
    final quiet = await run();
    await theirs('entry', theirEntry(justNow(), 'Theirs', id: _id(101)));
    final one = await run();
    printOnFailure('all $whole bytes; quiet: $quiet; one change: $one');
    expect(HiveService.readEntry(_id(101))!['note'], 'Theirs');
    expect(quiet.rows, 0);
    expect(quiet.single, 0);
    expect(quiet.bytes, lessThan(100));
    expect(one.rows, 1);
    expect(one.single, 0);
  });

  test('a record deleted elsewhere goes, is not sent again and does not come '
      'back, also from a phone that was away', () async {
    await writeAll(ago(minute * 9), 'First');
    await settle();
    await f.use('phone-c');
    await settle();
    await f.use('phone-a');
    await settle();
    await theirDeletion(_p, 'tracker_plan', justNow());
    await theirs('entry', {...theirEntry(justNow(), 'x'), 'isDeleted': true});
    expect((await run()).rows, 2);
    for (var i = 0; i < 3; i++) {
      expect((await run()).rows, 0);
    }
    for (final phone in ['phone-a', 'phone-c']) {
      await f.use(phone);
      await settle();
      expect(HiveService.readTrackerPlan(_p), isNull, reason: phone);
      expect(HiveService.readEntry(_e)!['isDeleted'], isTrue, reason: phone);
      expect(f.server.rows[_p]!['record_type'], 'tombstone', reason: phone);
      expect((await f.payloadOf(_e))['isDeleted'], isTrue, reason: phone);
    }
  });

  test('a deletion made here is sent once, and one made while a run was ending '
      'goes with the next', () async {
    await writeAll(ago(minute * 9), 'First');
    await settle();
    Future<void> deletePlan() async {
      await HiveService.deleteTrackerPlan(_p);
      await HiveService.writeTombstoneRaw({
        'id': _p,
        'entityType': 'tracker_plan',
        'deletedAtEpochMs': justNow(),
        'deviceId': 'phone-a',
      });
    }

    // The last thing a run asks is whether old recovery codes can go.
    var done = false;
    f.server.answer = (r) async {
      if (!done && r.url.path.endsWith('sync_recovery_wrappers')) {
        done = true;
        await deletePlan();
      }
      return null;
    };
    await SyncService.syncNow();
    f.server.answer = null;
    expect(done, isTrue);
    expect(f.status, 'success');
    expect(f.server.rows[_p]!['record_type'], 'plan');
    await settle();
    expect(f.server.rows[_p]!['record_type'], 'tombstone');
    expect(HiveService.readTrackerPlan(_p), isNull);
    final quiet = await run();
    expect((quiet.rows, quiet.single), (0, 0));
  });

  test('what is changed here is sent without reading the rest', () async {
    await writeAll(ago(minute * 9), 'First');
    await settle();
    await writeAll(justNow(), 'Second');
    final read = await run();
    expect(f.status, 'success');
    expect((read.rows, read.single), (0, 3));
    expect((await f.payloadOf(_t))['title'], 'Second');
    expect((await f.payloadOf(_p))['title'], 'Second');
    expect((await f.payloadOf(_e))['note'], 'Second');
  });

  test('a run that broke off is read again from the place of the last complete '
      'one', () async {
    await writeAll(ago(minute * 9), 'First');
    await settle();
    await theirs('entry', theirEntry(justNow(), 'Theirs', id: _id(9)));
    await writeTracker(justNow(), 'Mine');
    f.server.answer = (r) async => r.method == 'PATCH'
        ? throw http.ClientException('synthetic drop')
        : null;
    final broken = await run();
    expect(f.status, 'error');
    expect(broken.rows, 2, reason: 'one row, by the run and by its retry');
    f.server.answer = null;
    expect((await run()).rows, 1);
    expect(f.status, 'success');
    expect((await f.payloadOf(_t))['title'], 'Mine');
    expect(HiveService.readEntry(_id(9))!['note'], 'Theirs');
  });

  test('a row of a newer app is asked again in every run, and a row that could '
      'not be read holds the place back', () async {
    await writeAll(ago(minute * 9), 'First');
    await settle();
    await theirs('entry', theirEntry(justNow(), 'New', id: _id(8)), format: 99);
    await theirs('entry', theirEntry(justNow(), 'After it', id: _id(9)));
    for (var i = 0; i < 3; i++) {
      expect((await run()).rows, 2);
      expect(f.status, kSyncStatusUpdateApp);
      expect(SyncPullRefusals.read().newerFormatCount, 1);
    }
    // The app is updated: here the row comes in a form it knows.
    final change = f.server.rows[_id(8)]!['change_seq'];
    await theirs('entry', theirEntry(justNow(), 'New', id: _id(8)));
    f.server.rows[_id(8)]!['change_seq'] = change;
    await settle();
    expect(HiveService.readEntry(_id(8))!['note'], 'New');

    await theirs('entry', theirEntry(justNow(), 'Damaged', id: _id(7)));
    final good = f.server.rows[_id(7)]!;
    f.server.rows[_id(7)] = {...good, 'nonce_b64': 'AAAAAAAAAAAAAAAA'};
    await SyncService.syncNow();
    expect(f.status, 'error');
    f.server.rows[_id(7)] = good;
    await settle();
    expect(HiveService.readEntry(_id(7))!['note'], 'Damaged');
    expect((await run()).rows, 0);
  });

  group('everything is read again', () {
    Future<void> expectAll({int rows = 3}) async {
      final read = await run();
      expect(f.status, 'success');
      expect(read.rows, rows);
      expect((await run()).rows, lessThan(rows));
    }

    setUp(() async {
      await writeAll(ago(minute * 9), 'First');
      await settle();
      expect((await run()).rows, 0);
    });

    test('after a backup file was restored, and what only the file has is '
        'sent', () async {
      await writeEntry(ago(minute * 8), 'Only in the file', id: _id(9));
      final file = await HiveService.exportBackupJson();
      await HiveService.deleteTrackerEntry(_id(9));
      await HiveService.restoreBackupFromJson(file, mode: RestoreMode.replace);
      await expectAll();
      expect(f.server.rows, contains(_id(9)));
    });

    test('on a new device', () async {
      await f.use('phone-b');
      await expectAll();
      expect(HiveService.readEntry(_e)!['note'], 'First');
    });

    test('when the knowledge of another device was carried over', () async {
      final meta = f.meta;
      final rows = (
        HiveService.readTracker(_t)!,
        HiveService.readTrackerPlan(_p)!,
        HiveService.readEntry(_e)!,
      );
      await f.use('phone-b');
      await HiveService.writeTracker(_t, rows.$1);
      await HiveService.writeTrackerPlan(_p, rows.$2);
      await HiveService.writeTrackerEntry(_e, rows.$3);
      await HiveService.updateScopedMeta(meta);
      await expectAll();
    });

    test('when stored rows are gone', () async {
      await HiveService.deleteTrackerEntry(_e);
      await expectAll();
      expect(HiveService.readEntry(_e)!['note'], 'First');
      await HiveService.deleteTracker(_t);
      await expectAll();
      expect(HiveService.readTracker(_t)!['title'], 'First');
    });

    test('when the person asks for it', () async {
      expect((await reading(() => SyncService.syncNow(manual: true))).rows, 3);
    });

    test('once in a week, and a row the server lost is there again', () async {
      Future<void> lastReadAt(int at) => HiveService.updateScopedMeta({
        'syncSentVersions': {
          ...f.meta['syncSentVersions'] as Map,
          'allReadAt': at,
        },
      });
      await lastReadAt(ago(kReadAllEvery - minute));
      expect((await run()).rows, 0);
      f.server.rows.remove(_e);
      await lastReadAt(ago(kReadAllEvery + minute));
      await expectAll(rows: 2);
      expect(f.server.rows, contains(_e));
      // A clock that was ahead before.
      await lastReadAt(now + const Duration(days: 1).inMilliseconds);
      await expectAll();
    });

    test('after a long absence: what the server has forgotten is held, not '
        'sent', () async {
      final long = ago(const Duration(days: 40));
      await writeEntry(ago(const Duration(days: 60)), 'Old', id: _id(9));
      await settle();
      f.server.rows.remove(_id(9));
      final sent = f.meta['syncSentVersions'] as Map;
      await HiveService.updateScopedMeta({
        'lastSyncAtEpochMs': long,
        kSyncRunAtMetaKey: long,
        // Only the absence speaks.
        'syncSentVersions': {...sent, 'runAt': long},
      });
      await expectAll();
      expect(f.server.rows, isNot(contains(_id(9))));
      expect(SyncService.heldResurrectionCount, 1);
      // Held and free again: it goes with the edit.
      await writeEntry(justNow(), 'Edited', id: _id(9));
      await settle();
      expect(f.server.rows, contains(_id(9)));
    });
  });

  test('a full reading that is interrupted goes on where it was, and ends with '
      'a place', () async {
    f.server.pageLimit = 1;
    for (var i = 0; i < 4; i++) {
      await theirs('entry', theirEntry(ago(minute), 'N$i', id: _id(20 + i)));
    }
    var pages = 0;
    f.server.answer = (r) async =>
        r.url.queryParameters.containsKey('change_seq') && ++pages > 2
        ? throw http.ClientException('synthetic drop')
        : null;
    await SyncService.syncNow();
    expect(f.status, 'error');
    f.server.answer = null;
    expect((await run()).rows, 2);
    expect(f.status, 'success');
    expect(HiveService.readTrackerEntries(), hasLength(4));
    expect((await run()).rows, 0);
  });

  test('a version of an older app in the plain table is stored encrypted, also '
      'when the run that took it broke off', () async {
    await writeAll(ago(minute * 9), 'First');
    await settle();
    // Counted from the first moment that clock was seen anywhere (UTC+14).
    final at = DateTime.fromMillisecondsSinceEpoch(
      now + const Duration(hours: 14).inMilliseconds,
      isUtc: true,
    ).toIso8601String();
    f.server.put({
      'id': _e,
      'user_id': SyncDevicesFixture.account,
      'tracker_id': _t,
      'occurred_at': at,
      'entry_date': '2026-12-01',
      'value_num': 1,
      'note': 'From the older app',
      'is_deleted': false,
      'created_at': at,
      'updated_at': at,
    }, table: 'tracker_entries');
    f.server.answer = (r) async => r.method == 'PATCH'
        ? throw http.ClientException('synthetic drop')
        : null;
    await SyncService.syncNow();
    expect(f.status, 'error');
    expect(HiveService.readEntry(_e)!['note'], 'From the older app');
    f.server.answer = null;
    await settle();
    expect((await f.payloadOf(_e))['note'], 'From the older app');
    expect((await run()).rows, 0);
  });
}
