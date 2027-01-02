// What a run reads when the account holds as many records as it may. A first
// run of that size takes minutes, so the device is grown to it: the rows are
// stored at once, and beside them what a complete run leaves. The first test
// shows on a small account that a real run leaves the same. One server in
// memory; no evidence about a real one.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:http/http.dart' as http;
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/sync_conflicts.dart';
import 'package:lifeos/core/sync/sync_offline_guard.dart';

import '../../support/sync_devices_fixture.dart';

/// The most records of one account.
const _most = 500000;

String _id(int n) => '30000000-0000-4000-8000-${'$n'.padLeft(12, '0')}';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SyncDevicesFixture f;
  late int start;

  /// The numbers of the rows that were read in order of their change, and
  /// every other read of the encrypted records.
  late List<int> changes;
  late List<String> otherReads;

  Json entry(int n, {int? at, String note = 'Theirs'}) => syncEntry(
    _id(n),
    at: at ?? start + n,
    device: 'phone-b',
    tracker: _id(1),
    note: note,
  );

  /// The server of the full account. It has the rows 1 to [_most] without
  /// their contents: a run that asks for one of them is noted and refused, so
  /// it ends there and not after half a million rows.
  Future<http.Response?> answer(http.Request r) async {
    if (r.method != 'GET' || r.url.pathSegments.last != kEncryptedSyncTable) {
      return null;
    }
    final query = r.url.queryParameters;
    final after = query['change_seq'];
    if (after == null) {
      otherReads.add(query['id'] ?? 'all ids');
      return SyncMemoryServer.refuse(r, 'P0001', 400);
    }
    final from = int.parse(after.substring('gt.'.length));
    if (from < _most) {
      changes.add(from + 1);
      return SyncMemoryServer.refuse(r, 'P0001', 400);
    }
    final page = [
      for (final row in f.server.rows.values)
        if (row['change_seq'] as int > from) row,
    ]..sort((a, b) => (a['change_seq'] as int) - (b['change_seq'] as int));
    changes.addAll(page.map((row) => row['change_seq'] as int));
    return SyncMemoryServer.reply(r, page);
  }

  setUp(() async {
    start = DateTime.now().millisecondsSinceEpoch - 90 * 60 * 1000;
    changes = [];
    otherReads = [];
    f = SyncDevicesFixture();
    await f.start('phone-a');
  });
  tearDown(() => f.stop());

  /// A real first run over a tracker and the entries 2 to [count].
  Future<void> firstRun(int count) async {
    f.server.put(
      await SyncDevicesFixture.seal(
        'tracker',
        syncTracker(_id(1), at: start, device: 'phone-b'),
        author: 'phone-b',
      ),
    );
    for (var n = 2; n <= count; n++) {
      f.server.put(
        await SyncDevicesFixture.seal('entry', entry(n), author: 'phone-b'),
      );
    }
    await SyncService.syncNow();
    expect(f.status, 'success');
    expect(HiveService.readTrackerEntries(), hasLength(count - 1));
  }

  /// The device after a run that has read [count] records instead of [from].
  Future<void> grow({required int from, required int count}) async {
    // As the first run has stored them.
    final like = HiveService.readEntry(_id(from))!;
    final box = Hive.box<Map>('lifeos_category_entries');
    final scope = HiveService.currentScope();
    for (var first = from + 1; first <= count; first += 20000) {
      await box.putAll({
        for (var n = first; n < first + 20000 && n <= count; n++)
          '$scope::${_id(n)}': {...like, ...entry(n)},
      });
    }
    await HiveService.updateScopedMeta({
      kSyncSeenChangeMetaKey: count,
      kSyncSentVersionsMetaKey: {
        ...f.meta[kSyncSentVersionsMetaKey] as Map,
        'readUpTo': count,
        'entries': count - 1,
        'sentEntries': count - 1,
      },
    });
  }

  /// What the device holds, without the moment of its last run.
  (Json, List<Json>) held() {
    final meta = jsonDecode(jsonEncode(f.meta)) as Json;
    const moments = {'lastSyncAtEpochMs', kSyncRunAtMetaKey, 'syncLogs'};
    meta.removeWhere((key, _) => moments.contains(key));
    (meta[kSyncSentVersionsMetaKey] as Map)
      ..remove('runAt')
      ..remove('allReadAt');
    final rows = HiveService.readTrackerEntries()
      ..sort((a, b) => '${a['id']}'.compareTo('${b['id']}'));
    return (meta, rows);
  }

  test('a grown device is as a run of that size leaves it', () async {
    await firstRun(300);
    final real = held();
    await f.stop();
    f = SyncDevicesFixture();
    await f.start('phone-a');
    await firstRun(20);
    await grow(from: 20, count: 300);
    final grown = held();
    expect(grown.$1, real.$1);
    expect(grown.$2, real.$2);
  });

  test('with 500,000 records a run reads the three that are new and leaves the '
      'others as they are', () async {
    await firstRun(20);
    await grow(from: 20, count: _most);
    // The server goes on counting where the big account ends.
    Future<void> theirs(int change, Json row) async {
      f.server.put(
        await SyncDevicesFixture.seal('entry', row, author: 'phone-b'),
      );
      f.server.rows[row['id']]!['change_seq'] = change;
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    await theirs(_most + 1, entry(250000, at: now, note: 'Changed'));
    await theirs(_most + 2, entry(_most + 1, at: now, note: 'New'));
    await theirs(_most + 3, {...entry(_most, at: now), 'isDeleted': true});
    final untouched = [2, 249999, 250001, _most - 1];
    final before = [for (final n in untouched) HiveService.readEntry(_id(n))!];

    f.server.requests.clear();
    f.server.answer = answer;
    await SyncService.syncNow();

    expect(changes, [_most + 1, _most + 2, _most + 3]);
    expect(otherReads, isEmpty);
    expect(f.status, 'success');
    expect(
      f.server.requests.where((r) => r.method != 'GET'),
      isEmpty,
      reason: 'nothing was changed here, so nothing is sent',
    );
    expect(HiveService.readEntry(_id(250000))!['note'], 'Changed');
    expect(HiveService.readEntry(_id(_most + 1))!['note'], 'New');
    expect(HiveService.readEntry(_id(_most))!['isDeleted'], isTrue);
    expect([for (final n in untouched) HiveService.readEntry(_id(n))], before);
    expect(HiveService.readTrackerEntries(), hasLength(_most));
    // The next one begins behind them.
    expect((f.meta[kSyncSentVersionsMetaKey] as Map)['readUpTo'], _most + 3);
  }, timeout: const Timeout(Duration(minutes: 5)));
}
