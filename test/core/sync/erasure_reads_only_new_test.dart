// After a tracker was erased for good a run looks only through the encrypted
// rows that are new, and still finds and verifies everything that belongs to an
// erased record: what comes late, what a cut left, what a missing key hid, what
// lies below the place when another tracker is erased. One server in memory;
// no evidence about a real one.
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lifeos/core/crypto/sync_envelope.dart';
import 'package:lifeos/core/crypto/sync_key_service.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/services/tracker_erasure_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/encrypted_read_place.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/erasure_read_place.dart';

import '../../support/sync_devices_fixture.dart';

String _id(int n) => '30000000-0000-4000-8000-${'$n'.padLeft(12, '0')}';
const _markers = 'tracker_erasure_markers';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SyncDevicesFixture f;
  late int at;

  /// Rows of the encrypted table that were sent out, by the id order of a full
  /// look and by the order of their change.
  var byId = 0, byChange = 0;

  /// The request that is cut, counted from 1; null: none.
  int? cutAt;
  var asked = 0;

  /// Runs before a request is answered.
  Future<void> Function(http.Request r)? before;

  /// `erase_tracker_records`: a marker for each id, and its row goes.
  http.Response erase(http.Request r) {
    final ids = jsonDecode(r.body) as Map;
    for (final type in const ['tracker', 'entry', 'plan']) {
      for (final id in ids['${type}_ids'] as List) {
        f.server.rows.remove(id);
        f.server.put({
          'id': id,
          'user_id': SyncDevicesFixture.account,
          'entity_type': type,
          'deleted_at': '2026-12-01T00:00:00Z',
        }, table: _markers);
      }
    }
    return SyncMemoryServer.reply(r, true);
  }

  Future<void> put(String kind, Json row) async =>
      f.server.put(await SyncDevicesFixture.seal(kind, row, author: 'phone-b'));
  Json tracker(int n) => {
    ...syncTracker(_id(n), at: at, device: 'phone-b'),
    'isArchived': true,
  };
  Json entry(int n, {required int of}) => syncEntry(
    _id(n),
    at: at + n,
    device: 'phone-b',
    tracker: _id(of),
    note: 'Note $n',
  );

  Future<void> run({bool manual = false}) async {
    byId = byChange = 0;
    await SyncService.syncNow(manual: manual);
  }

  Future<bool> eraseHere(int n) async =>
      !(await TrackerErasureService.deleteArchived([_id(n)])).remotePending;

  void expectErased(Iterable<int> ids) {
    for (final n in ids) {
      expect(f.server.rows, isNot(contains(_id(n))), reason: 'row $n');
      expect(f.server.tables[_markers], contains(_id(n)), reason: 'mark $n');
      expect(HiveService.readEntry(_id(n)), isNull, reason: 'entry $n');
      expect(HiveService.isPermanentlyErased(_id(n)), isTrue, reason: '$n');
    }
    expect(TrackerErasureService.isPending, isFalse);
    expect(f.status, 'success');
  }

  setUp(() async {
    at = DateTime.now().millisecondsSinceEpoch - 90 * 60 * 1000;
    f = SyncDevicesFixture();
    await f.start('phone-a');
    TrackerErasureService.clientForTesting = SyncService.clientForTesting;
    cutAt = null;
    asked = 0;
    before = null;
    f.server.answer = (r) async {
      await before?.call(r);
      if (++asked == cutAt) throw http.ClientException('synthetic drop');
      return r.url.path.endsWith('erase_tracker_records') ? erase(r) : null;
    };
    f.server.onAnswer = (r, response) {
      if (response.statusCode != 200 ||
          r.method != 'GET' ||
          r.url.pathSegments.last != kEncryptedSyncTable) {
        return;
      }
      final query = r.url.queryParameters;
      if (query['select'] == 'change_seq') return;
      final rows = (jsonDecode(response.body) as List).length;
      query.containsKey('change_seq') ? byChange += rows : byId += rows;
    };
    // Trackers 1 to 3 with the entries 10 to 19, 20 to 29 and 30 to 39.
    for (var t = 1; t <= 3; t++) {
      await put('tracker', tracker(t));
      for (var n = t * 10; n < t * 10 + 10; n++) {
        await put('entry', entry(n, of: t));
      }
    }
    await run();
    expect(f.status, 'success');
    expect(await eraseHere(1), isTrue);
    await run();
    expectErased([for (var n = 10; n < 20; n++) n]);
  });
  tearDown(() async {
    TrackerErasureService.clientForTesting = null;
    await f.stop();
  });

  test('a quiet run reads no row, also after a restart, and one new row is all '
      'the next one reads', () async {
    for (final restart in [false, false, true, false]) {
      if (restart) await f.use('phone-a');
      await run();
      expect(f.status, 'success');
      expect((byId, byChange), (0, 0));
    }
    await put('entry', entry(50, of: 2));
    await run();
    // By the look for erased records and by the pull.
    expect((byId, byChange), (0, 2));
    expect(HiveService.readEntry(_id(50))!['note'], 'Note 50');
    await run();
    expect((byId, byChange), (0, 0));
  });

  test('an entry of the erased tracker that another phone sends late goes, and '
      'then all rows are verified again', () async {
    await run();
    await put('entry', entry(51, of: 1));
    // One that was looked at before, and belongs to the erased one now.
    await put('entry', {
      ...entry(20, of: 1),
      'updatedAtEpochMs': at + 60 * 60 * 1000,
    });
    await run();
    expectErased([51, 20]);
    expect(byId, f.server.rows.length);
    await run();
    expect((byId, byChange), (0, 0));
  });

  test('a row that comes while all rows are read is seen by the next '
      'run', () async {
    f.server.pageLimit = 5;
    var late = false;
    before = (r) async {
      final query = r.url.queryParameters;
      // Behind the reader of the last look: its first page has gone out.
      if (!late &&
          f.server.tables[_markers]!.containsKey(_id(2)) &&
          f.server.requests.any(
            (q) => q.url.queryParameters['select'] == 'change_seq',
          ) &&
          (query['id'] ?? '').startsWith('gt.') &&
          r.url.pathSegments.last == kEncryptedSyncTable) {
        late = true;
        await put('entry', entry(4, of: 2));
      }
    };
    f.server.requests.clear();
    expect(await eraseHere(2), isTrue);
    expect(late, isTrue);
    expect(f.server.rows, contains(_id(4)));
    await run();
    expectErased([4]);
  });

  test('when another tracker is erased, here or on another phone, its entries '
      'below the place are found', () async {
    await run();
    expect((byId, byChange), (0, 0));
    // Not here any more, so only the server's rows can tell.
    for (var n = 20; n < 25; n++) {
      await HiveService.deleteTrackerEntry(_id(n));
    }
    expect(await eraseHere(2), isTrue);
    await run();
    expectErased([for (var n = 20; n < 30; n++) n]);

    f.server.rows.remove(_id(3));
    f.server.put({
      'id': _id(3),
      'user_id': SyncDevicesFixture.account,
      'entity_type': 'tracker',
      'deleted_at': '2026-12-01T00:00:00Z',
    }, table: _markers);
    for (var n = 30; n < 35; n++) {
      await HiveService.deleteTrackerEntry(_id(n));
    }
    await run();
    expectErased([for (var n = 30; n < 40; n++) n]);
    await run();
    expect((byId, byChange), (0, 0));
  });

  test(
    'what comes between the look and the pull of one run stays away here and '
    'goes with the next run',
    () async {
      await run();
      var reads = 0;
      before = (r) async {
        // The look reads twice, then the pull.
        if (r.method == 'GET' &&
            r.url.pathSegments.last == kEncryptedSyncTable &&
            r.url.queryParameters.containsKey('change_seq') &&
            ++reads == 3) {
          await put('entry', entry(10, of: 1));
          await put('entry', entry(54, of: 1));
        }
      };
      await run();
      expect(reads, greaterThan(3));
      expect(HiveService.readEntry(_id(10)), isNull);
      expect(HiveService.readEntry(_id(54)), isNull);
      await run();
      expectErased([10, 54]);
    },
  );

  test('an erased row that is there again is not called gone while the server '
      'keeps it', () async {
    await run();
    final place = f.meta[kErasureReadPlaceMetaKey];
    var keeps = true;
    await put('entry', entry(10, of: 1));
    // It says yes to the erasure, and the row stays.
    final answer = f.server.answer!;
    f.server.answer = (r) async =>
        keeps && r.url.path.endsWith('erase_tracker_records')
        ? SyncMemoryServer.reply(r, true)
        : answer(r);
    expect(await TrackerErasureService.synchronize(readAll: false), isFalse);
    expect(TrackerErasureService.isPending, isTrue);
    expect(f.meta[kErasureReadPlaceMetaKey], place);
    keeps = false;
    await run();
    expectErased([10]);
  });

  /// Cuts [step] at each of its requests, restarts the app and lets a run
  /// finish the work.
  Future<void> cutEverywhere(
    Future<void> Function(int round) prepare,
    Future<void> Function(int round) step,
    List<int> Function(int round) gone,
  ) async {
    var round = 0, cuts = 0;
    while (true) {
      await prepare(round);
      asked = 0;
      cutAt = round + 1;
      await step(round);
      final wasCut = asked >= cutAt!;
      cutAt = null;
      await f.use('phone-a');
      await run();
      expectErased(gone(round));
      await run();
      expect((byId, byChange), (0, 0), reason: 'cut at ${round + 1}');
      if (!wasCut) break;
      cuts++;
      round++;
    }
    expect(cuts, greaterThan(8));
  }

  test('an erasure that is cut at any request is finished after a '
      'restart', () async {
    int of(int round) => 100 + round * 10;
    await cutEverywhere(
      (round) async {
        await put('tracker', tracker(of(round)));
        await put('entry', entry(of(round) + 1, of: of(round)));
        await run();
        // The run has looked at it: it lies below the place.
        await HiveService.deleteTrackerEntry(_id(of(round) + 1));
      },
      (round) => eraseHere(of(round)),
      (round) => [of(round) + 1],
    );
  });

  test('a late entry is taken away also when the run is cut at any '
      'request', () async {
    await cutEverywhere(
      (round) => put('entry', entry(100 + round, of: 1)),
      (round) => TrackerErasureService.synchronize(readAll: false),
      (round) => [100 + round],
    );
  });

  test('a row whose key is not here holds the place back until the key '
      'comes', () async {
    await run();
    final place = f.meta[kErasureReadPlaceMetaKey];
    await put('entry', entry(52, of: 1));
    final good = f.server.rows[_id(52)]!;
    final key = await SyncKeyService.getKeyForVersion(
      SyncDevicesFixture.account,
      1,
    );
    f.server.put({
      ...await EncryptedSyncRowCodec.toRow(
        payload: entry(52, of: 1),
        key: key,
        context: SyncRecordContext(
          userId: SyncDevicesFixture.account,
          recordType: 'entry',
          id: _id(52),
          schemaVersion: good['schema_version'] as int,
          keyVersion: 2,
          updatedAt: DateTime.parse(good['updated_at'] as String),
        ),
        deviceId: 'phone-b',
      ),
    });
    await put('entry', entry(53, of: 2));
    for (var i = 0; i < 2; i++) {
      expect(await TrackerErasureService.synchronize(readAll: false), isFalse);
      expect(TrackerErasureService.isPending, isTrue);
      expect(f.meta[kErasureReadPlaceMetaKey], place);
    }
    // The key version arrives.
    await const FlutterSecureStorage().write(
      key: 'lifeos_sync_key_v2_${SyncDevicesFixture.account}',
      value: base64Encode(await key.extractBytes()),
    );
    expect(await TrackerErasureService.synchronize(readAll: false), isTrue);
    await run();
    expectErased([52]);
    expect(HiveService.readEntry(_id(53)), isNotNull);
  });

  group('what the server can confirm decides', () {
    /// A server without the change numbers refuses whatever names them.
    var numbers = true;
    setUp(() {
      numbers = true;
      final answer = f.server.answer!;
      f.server.answer = (r) async {
        final query = r.url.queryParameters;
        final named =
            query.containsKey('change_seq') ||
            '${query['select']} ${query['order']}'.contains('change_seq');
        return !numbers && named
            ? SyncMemoryServer.refuse(r, '42703', 400)
            : answer(r);
      };
    });
    Object? place() => f.meta[kErasureReadPlaceMetaKey];
    Future<void> encrypted(bool on) =>
        HiveService.updateScopedMeta({'encryptedSyncEnabled': on});
    Future<bool> again() => TrackerErasureService.synchronize();
    void expectGone() {
      expect(TrackerErasureService.isPending, isFalse);
      for (var n = 20; n < 30; n++) {
        expect(f.server.rows, isNot(contains(_id(n))));
        expect(f.server.tables[_markers], contains(_id(n)));
      }
    }

    for (final withNumbers in [true, false]) {
      for (final on in [true, false]) {
        test('numbers of changes: $withNumbers, encrypted sync: $on: an '
            'erasure is finished at once, and stays so', () async {
          numbers = withNumbers;
          await encrypted(on);
          final old = place();
          expect(await eraseHere(2), isTrue);
          expectGone();
          withNumbers
              ? expect(place(), isNot(old))
              : expect(place(), old, reason: 'no new place without a number');
          expect(await again(), isTrue);
          expectGone();

          // The numbers are there: one full look more, then only what is new.
          numbers = true;
          await encrypted(true);
          await run();
          expect(f.status, 'success');
          expect(byId, withNumbers ? 0 : 2 * f.server.rows.length);
          await run();
          expect((byId, byChange), (0, 0));
          await put('entry', entry(56, of: 2));
          await run();
          expectErased([56]);
        });
      }
    }

    test('an erasure that waits is finished by the next run, before and after '
        'the numbers are there', () async {
      for (final (n, withNumbers) in [(2, false), (3, true)]) {
        numbers = false;
        // The server is out of reach while the person erases.
        final answer = f.server.answer!;
        f.server.answer = (_) async =>
            throw http.ClientException('synthetic drop');
        expect(await eraseHere(n), isFalse);
        expect(TrackerErasureService.isPending, isTrue);
        f.server.answer = answer;
        numbers = withNumbers;
        await run();
        expect(TrackerErasureService.isPending, isFalse);
        expect(f.server.rows, isNot(contains(_id(n * 10))));
      }
      expect(f.status, 'success');
    });

    test('a place from before is no hindrance when the numbers are gone '
        'again', () async {
      await run();
      expect(place(), isNotNull);
      numbers = false;
      await put('entry', entry(57, of: 1));
      expect(await TrackerErasureService.synchronize(readAll: false), isTrue);
      expect(TrackerErasureService.isPending, isFalse);
      expect(f.server.rows, isNot(contains(_id(57))));
    });

    test('another refusal is no confirmation', () async {
      final answer = f.server.answer!;
      var refused = 0;
      f.server.answer = (r) async {
        if (r.url.queryParameters['select'] != 'change_seq') return answer(r);
        refused++;
        return SyncMemoryServer.refuse(r, '42501', 403);
      };
      expect(await eraseHere(2), isFalse);
      expect(refused, 1);
      expect(TrackerErasureService.isPending, isTrue);
      f.server.answer = answer;
      expect(await again(), isTrue);
      expectGone();
    });
  });

  group('all rows are looked through again', () {
    Future<void> expectAll({bool manual = false}) async {
      await run(manual: manual);
      expect(f.status, 'success');
      expect(byId, 2 * f.server.rows.length);
      await run();
      expect(byId, 0);
    }

    Future<void> lastAt(int time) => HiveService.updateScopedMeta({
      kErasureReadPlaceMetaKey: {
        ...f.meta[kErasureReadPlaceMetaKey] as Map,
        'allReadAt': time,
      },
    });

    test('when the person asks for a sync', () => expectAll(manual: true));

    test('once in a week, and after the clock went back', () async {
      final now = DateTime.now().millisecondsSinceEpoch;
      const minute = 60 * 1000;
      await lastAt(now - kReadAllEvery.inMilliseconds + minute);
      await run();
      expect(byId, 0);
      // It has kept the time of the last full look, not its own.
      expect(
        (f.meta[kErasureReadPlaceMetaKey] as Map)['allReadAt'],
        now - kReadAllEvery.inMilliseconds + minute,
      );
      await lastAt(now - kReadAllEvery.inMilliseconds - minute);
      await expectAll();
      await lastAt(now + 60 * minute);
      await expectAll();
    });

    test('on another phone', () async {
      await f.use('phone-c');
      await run();
      expect(f.status, 'success');
      expect(byId, 2 * f.server.rows.length);
      expect(HiveService.readEntry(_id(10)), isNull);
      await run();
      expect((byId, byChange), (0, 0));
    });
  });
}
