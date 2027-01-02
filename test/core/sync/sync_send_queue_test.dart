// L2-131: what waits to be sent. Real SyncService and Hive with invented
// accounts; the server is a fake in memory that keeps the version rule of the
// table. It is no evidence about a real server.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lifeos/core/crypto/sync_envelope.dart';
import 'package:lifeos/core/crypto/sync_key_service.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/supabase_dtos.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/sync_error_code.dart';
import 'package:lifeos/core/sync/sync_offline_guard.dart';
import 'package:lifeos/core/sync/sync_send_queue.dart';
import 'package:lifeos/data/repositories/tracker_sync_gate_writer.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../support/encrypted_sync_server.dart';

const _a = 'synthetic-account-a';
const _b = 'synthetic-account-b';
const _device = 'synthetic-device';
const _tracker = '10000000-0000-4000-8000-000000000001';
const _oldId = 'tracker-without-uuid';
const _title = 'QUEUE-TITLE-IN-CLEAR';
const _note = 'QUEUE-NOTE-IN-CLEAR';

String _id(int n) => '20000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

typedef _Answer =
    Future<http.Response?> Function(
      http.Request request,
      Future<http.Response> Function() store,
    );

class _Server {
  final tables = <String, Map<String, Map<String, dynamic>>>{
    'trackers': {},
    'tracker_entries': {},
    'tracker_erasure_markers': {},
    kEncryptedSyncTable: {},
    'sync_root_claims': {},
    'sync_recovery_wrappers': {},
  };
  final requests = <http.Request>[];
  final _numbers = SyncServerNumbers();

  /// Runs in place of the server; null: the server answers as usual.
  _Answer? answer;

  Map<String, Map<String, dynamic>> get rows => tables[kEncryptedSyncTable]!;

  void put(String table, Map<String, dynamic> row) {
    final key = '${row['id'] ?? '${row['user_id']}:${row['key_version']}'}';
    tables[table]![key] = table == kEncryptedSyncTable
        ? _numbers.stored(row, before: rows[key])
        : row;
  }

  /// The records [r] names one by one.
  static Set<String> idsOf(http.Request r) {
    if (r.url.pathSegments.last != kEncryptedSyncTable) return const {};
    if (newRowsOf(r) case final rows?) {
      return {for (final row in rows) '${row['id']}'};
    }
    if (r.method == 'POST') return {'${(jsonDecode(r.body) as Map)['id']}'};
    final id = r.url.queryParameters['id'];
    return {if (id != null && id.startsWith('eq.')) id.substring(3)};
  }

  static bool names(http.Request r, String id) => idsOf(r).contains(id);

  /// Methods of the requests that name record [id].
  List<String> about(String id) => [
    for (final r in requests)
      if (names(r, id)) r.method,
  ];

  static http.Response reply(http.Request r, Object? body, [int status = 200]) {
    return http.Response(
      jsonEncode(body),
      status,
      headers: {'content-type': 'application/json'},
      request: r,
    );
  }

  static http.Response refuse(http.Request r, String code, int status) =>
      reply(r, {'code': code, 'message': 'synthetic refusal'}, status);

  Future<http.Response> send(http.Request r) async {
    requests.add(r);
    return await answer?.call(r, () => _serve(r)) ?? await _serve(r);
  }

  Future<http.Response> _serve(http.Request r) async {
    final table = r.url.pathSegments.last;
    final stored = tables[table];
    if (stored == null) throw StateError('no such endpoint: ${r.url.path}');
    final query = r.url.queryParameters;
    bool matches(Map<String, dynamic> row) => query.entries.every((f) {
      if (const {'select', 'order', 'limit', 'offset'}.contains(f.key)) {
        return true;
      }
      final op = f.value.substring(0, f.value.indexOf('.'));
      final text = f.value.substring(op.length + 1);
      final actual = row[f.key];
      return switch (op) {
        'is' => actual == null,
        'eq' => '$actual' == text,
        'gt' when actual is num => actual > num.parse(text),
        'gt' => '$actual'.compareTo(text) > 0,
        _ => throw StateError('unsupported filter: $f'),
      };
    });
    switch (r.method) {
      case 'GET':
        final column = (query['order'] ?? 'id').split('.').first;
        final found = stored.values.where(matches).toList()
          ..sort((x, y) {
            final a = x[column], b = y[column];
            return a is num && b is num ? a.compareTo(b) : '$a'.compareTo('$b');
          });
        final one = (r.headers['accept'] ?? '').contains('pgrst.object');
        return reply(r, one ? found.firstOrNull : found);
      case 'POST':
        if (newRowsOf(r) case final rows?) {
          final result = storeNewRows(
            rows,
            into: stored,
            put: (row) => put(table, row),
          );
          return reply(r, result.stored, 201);
        }
        final row = Map<String, dynamic>.from(jsonDecode(r.body) as Map);
        if (stored.containsKey(row['id'])) return refuse(r, '23505', 409);
        put(table, row);
        return reply(r, [row], 201);
      case 'PATCH':
        final next = Map<String, dynamic>.from(jsonDecode(r.body) as Map);
        final found = stored.values.where(matches).toList();
        if (found.any((row) => !_numbers.accepts(row, next))) {
          return refuse(r, 'PT409', 409);
        }
        for (final row in found) {
          put(table, {...row, ...next});
        }
        return reply(r, found);
    }
    throw StateError('unsupported method: ${r.method}');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => SyncService.debugCloudSyncAvailableOverride = true);
  tearDownAll(() => SyncService.debugCloudSyncAvailableOverride = null);

  late Directory directory;
  late SupabaseClient client;
  late _Server server;
  late DateTime now;
  final cipher = HiveAesCipher(List.generate(32, (i) => (i * 19 + 5) % 256));

  Future<void> authAs(String id) async {
    String encode(Object value) =>
        base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
    final exp =
        DateTime.now().add(const Duration(hours: 2)).millisecondsSinceEpoch ~/
        1000;
    await client.auth.recoverSession(
      jsonEncode(
        Session(
          accessToken:
              '${encode({'alg': 'HS256'})}.'
              '${encode({'sub': id, 'exp': exp})}.synthetic',
          refreshToken: 'synthetic-refresh-$id',
          tokenType: 'bearer',
          user: User(
            id: id,
            appMetadata: const {},
            userMetadata: const {},
            aud: 'authenticated',
            createdAt: '2026-01-01T00:00:00Z',
          ),
        ).toJson(),
      ),
    );
    ScopeService.setCurrentUserId(id);
  }

  Map<String, dynamic> meta() => HiveService.readScopedMeta();
  Map<Object?, Object?> queue() =>
      meta()[kSyncSendQueueMetaKey] as Map? ?? const {};
  Map<Object?, Object?>? waiting(String id) => queue()[id] as Map?;
  int ms(Duration ago) => now.subtract(ago).millisecondsSinceEpoch;

  Future<void> writeTracker(String id, {Duration? ago}) {
    final at = now.subtract(ago ?? const Duration(minutes: 5));
    final tracker = TrackerDto.fromRow({
      'id': id,
      'user_id': _a,
      'title': _title,
      'value_type': 'number',
      'device_id': _device,
      'created_at': at.toIso8601String(),
      'updated_at': at.toIso8601String(),
    }).toLocal();
    return HiveService.writeTracker(id, tracker.toMap());
  }

  Map<String, dynamic> entry(int n, {String note = _note, Duration? ago}) {
    final at = now.subtract(ago ?? const Duration(minutes: 4));
    return TrackerEntryDto.fromRow({
      'id': _id(n),
      'user_id': _a,
      'tracker_id': _tracker,
      'occurred_at': at.toIso8601String(),
      'entry_date': DateTime(at.year, at.month, at.day).toIso8601String(),
      'value_num': n,
      'note': note,
      'device_id': _device,
      'created_at': at.toIso8601String(),
      'updated_at': at.toIso8601String(),
    }).toLocal().toMap();
  }

  Future<void> writeEntry(
    int n, {
    String note = _note,
    Duration? ago,
    bool created = true,
  }) => HiveService.writeTrackerEntry(
    _id(n),
    entry(n, note: note, ago: ago),
    pendingSync: true,
    locallyCreated: created,
  );

  bool pending(int n) =>
      HiveService.readEntry(_id(n))!['localSyncPending'] == true;

  Future<Map<String, dynamic>> payloadOf(String id) async =>
      (await EncryptedSyncRowCodec.fromRow(
        row: server.rows[id]!,
        keyResolver: SyncKeyService.getKeyForVersion,
      )).payload;

  Future<Map<String, dynamic>> row(
    Map<String, dynamic> payload, {
    int format = 1,
    String author = 'other-device',
  }) async => EncryptedSyncRowCodec.toRow(
    payload: {...payload, 'deviceId': author},
    key: await SyncKeyService.getKeyForVersion(_a, 1),
    context: SyncRecordContext(
      userId: _a,
      recordType: 'entry',
      id: payload['id'] as String,
      schemaVersion: format,
      keyVersion: 1,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        payload['updatedAtEpochMs'] as int,
        isUtc: true,
      ),
    ),
    deviceId: author,
  );

  /// The server cannot store the id [_oldId]: it is no uuid.
  Future<http.Response?> refuseOldId(
    http.Request r,
    Future<http.Response> Function() store,
  ) async => _Server.names(r, _oldId) ? _Server.refuse(r, '22P02', 400) : null;

  setUp(() async {
    now = DateTime.now();
    directory = await Directory.systemTemp.createTemp('lifeos_send_queue_');
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': _device,
      'lifeos_sync_key_active_version_$_a': '1',
      'lifeos_sync_key_v1_$_a': base64Encode(
        List<int>.generate(32, (i) => (i * 7 + 1) % 256),
      ),
    });
    SyncKeyService.setStorage(const FlutterSecureStorage());
    DeviceIdService.debugResetCacheForTesting();
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting(directory.path, cipher: cipher);
    for (final id in [_b, _a]) {
      ScopeService.setCurrentUserId(id);
      await HiveService.updateScopedMeta({
        'syncEnabled': true,
        'syncStatus': 'idle',
        'lastSyncAtEpochMs': 0,
        'encryptedSyncEnabled': true,
      });
    }
    server = _Server();
    client = SupabaseClient(
      'https://lifeos-send-queue.invalid',
      'synthetic-publishable-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient(server.send),
    );
    await authAs(_a);
    SyncService.clientForTesting = client;
    await writeTracker(_tracker);
  });

  tearDown(() async {
    SyncService.stopBackground();
    SyncService.clientForTesting = null;
    await client.dispose();
    ScopeService.setCurrentUserId(null);
    DeviceIdService.debugResetCacheForTesting();
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    if (await directory.exists()) await directory.delete(recursive: true);
  });

  group('one change is one version on the server', () {
    test('an answer lost after the row was stored', () async {
      await writeEntry(1);
      var lost = 0;
      server.answer = (r, store) async {
        if (r.method == 'GET' || !_Server.names(r, _id(1)) || lost > 0) {
          return null;
        }
        lost++;
        await store();
        throw http.ClientException('synthetic lost answer');
      };
      await SyncService.syncNow();
      expect(lost, 1);
      expect(meta()['syncStatus'], 'success');
      expect(server.rows[_id(1)]!['revision'], 1);
      expect(pending(1), isFalse);

      // The same for a replacement.
      lost = 0;
      await writeEntry(1, note: 'second', ago: Duration.zero, created: false);
      await SyncService.syncNow();
      expect(lost, 1);
      expect(server.rows[_id(1)]!['revision'], 2);
      expect((await payloadOf(_id(1)))['note'], 'second');
      expect(pending(1), isFalse);
    });

    test(
      'many edits without a network are one write of the last one',
      () async {
        for (var i = 9; i >= 5; i--) {
          await writeEntry(
            2,
            note: 'edit $i',
            ago: Duration(minutes: i),
          );
        }
        await SyncService.syncNow();
        expect(server.about(_id(2)).where((m) => m != 'GET'), ['POST']);
        expect((await payloadOf(_id(2)))['note'], 'edit 5');

        server.requests.clear();
        for (var i = 4; i >= 1; i--) {
          await writeEntry(
            2,
            note: 'edit $i',
            ago: Duration(minutes: i),
            created: false,
          );
        }
        await SyncService.syncNow();
        expect(server.about(_id(2)).where((m) => m != 'GET'), ['PATCH']);
        expect(server.rows[_id(2)]!['revision'], 2);
        expect((await payloadOf(_id(2)))['note'], 'edit 1');
      },
    );

    test('the app was closed between the answer and the local mark', () async {
      await writeEntry(3);
      server.put(kEncryptedSyncTable, await row(entry(3), author: _device));
      expect(pending(3), isTrue);
      await SyncService.syncNow();
      expect(meta()['syncStatus'], 'success');
      expect(pending(3), isFalse);
      expect(server.about(_id(3)), isEmpty);
      expect(server.rows[_id(3)]!['revision'], 1);
    });

    test('an edit made while the request runs is sent as well', () async {
      await writeEntry(4);
      var edited = false;
      server.answer = (r, store) async {
        if (edited || r.method != 'POST' || !_Server.names(r, _id(4))) {
          return null;
        }
        edited = true;
        final answer = await store();
        // The same time as the version on its way: only the content tells.
        await writeEntry(4, note: 'meanwhile');
        return answer;
      };
      await SyncService.syncNow();
      expect(edited, isTrue);
      final sent = await payloadOf(_id(4));
      final local = HiveService.readEntry(_id(4))!;
      expect(sent['note'], local['note'], reason: 'both sides hold one text');
      expect(pending(4), isFalse);
    });
  });

  test('versions read by the pull are not asked for one by one', () async {
    await writeEntry(5);
    await SyncService.syncNow();
    server.requests.clear();
    await SyncService.syncNow();
    expect(meta()['syncStatus'], 'success');
    expect(server.requests.expand(_Server.idsOf), isEmpty);
  });

  group('a refused record', () {
    setUp(() async {
      await writeTracker(_oldId);
      await writeEntry(10);
      server.answer = refuseOldId;
      await SyncService.syncNow();
    });

    test('does not stop the records behind it, and is shown', () {
      expect(server.rows.keys, containsAll([_tracker, _id(10)]));
      expect(pending(10), isFalse);
      expect(meta()['syncStatus'], 'error');
      expect(meta()['lastSyncError'], kSyncErrConflict);
      expect(waiting(_oldId)!['reason'], 'refused');
      expect(server.about(_oldId), hasLength(1), reason: 'no repeat at once');
      expect(
        meta()['lastSyncAtEpochMs'],
        greaterThanOrEqualTo(now.millisecondsSinceEpoch),
      );
    });

    test(
      'waits longer each time; the person and an edit do not wait',
      () async {
        final first = waiting(_oldId)!['next'] as int;
        server.requests.clear();
        await SyncService.syncNow();
        expect(server.about(_oldId), isEmpty);
        expect(meta()['syncStatus'], 'error', reason: 'still not sent');

        await SyncService.syncNow(manual: true);
        expect(server.about(_oldId), hasLength(1));
        expect(waiting(_oldId)!['tries'], 2);
        expect(waiting(_oldId)!['next'], greaterThan(first));

        server.requests.clear();
        await writeTracker(_oldId, ago: Duration.zero);
        await SyncService.syncNow();
        expect(server.about(_oldId), hasLength(1));
        expect(waiting(_oldId)!['tries'], 1);
      },
    );

    test('is sent when the server takes it, then nothing waits', () async {
      server.answer = null;
      await SyncService.syncNow(manual: true);
      expect(server.rows, contains(_oldId));
      expect(queue(), isEmpty);
      expect(meta()['syncStatus'], 'success');
      expect(meta()['lastSyncError'], isNull);
    });

    test('leaves the list with the record', () async {
      await HiveService.deleteTracker(_oldId);
      await SyncService.syncNow();
      expect(waiting(_oldId)?['kind'], isNot('tracker'));
    });

    test('is not taken for one that another device deleted', () async {
      final queued = waiting(_oldId)!;
      await writeTracker(_oldId, ago: const Duration(days: 41));
      await writeTracker(_id(11), ago: const Duration(days: 41));
      await HiveService.updateScopedMeta({
        'lastSyncAtEpochMs': ms(const Duration(days: 40)),
        kSyncRunAtMetaKey: ms(const Duration(days: 40)),
        kSyncSendQueueMetaKey: {
          _oldId: {...queued, 'at': ms(const Duration(days: 41))},
        },
      });
      server.answer = null;
      await SyncService.syncNow(manual: true);
      expect(server.rows, contains(_oldId));
      expect(server.rows, isNot(contains(_id(11))), reason: 'the guard is on');
      expect(SyncService.heldResurrectionCount, 1);
    });

    test('survives "sync again from the server"', () async {
      final result = await SyncService.resync();
      expect(result, isNotNull);
      expect(result!.removedAbsent, 0);
      expect(HiveService.readTracker(_oldId), isNotNull);
      expect(waiting(_oldId), isNotNull);
    });
  });

  test('the list holds no content, and only the envelope leaves', () async {
    await writeTracker(_oldId);
    await writeEntry(20);
    server.answer = refuseOldId;
    await SyncService.syncNow();
    expect(waiting(_oldId)!.keys, {'kind', 'at', 'reason', 'tries', 'next'});
    final local = jsonEncode({
      'queue': queue(),
      'logs': HiveService.getRecentLogs(1000),
      'sync': HiveService.readSyncLogs(),
    });
    final sent = [
      for (final r in server.requests) '${r.url} ${r.body}',
    ].join('\n');
    for (final text in [_title, _note]) {
      expect(local, isNot(contains(text)));
      expect(sent, isNot(contains(text)));
    }
    final known = (await row(entry(20))).keys.toSet()..add('revision');
    for (final r in server.requests.where((r) => r.method == 'POST')) {
      if (_Server.idsOf(r).isEmpty) continue;
      expect(known, containsAll((jsonDecode(r.body) as Map).keys));
    }
  });

  test('a newer format that arrives after the pull: asked once, not '
      'overwritten, still unsent, no fault', () async {
    await writeEntry(30);
    var arrived = false;
    server.answer = (r, store) async {
      if (!arrived && _Server.names(r, _id(30))) {
        arrived = true;
        server.put(
          kEncryptedSyncTable,
          await row(entry(30, ago: const Duration(days: 1)), format: 2),
        );
      }
      return null;
    };
    await SyncService.syncNow();
    expect(server.about(_id(30)), ['GET']);
    expect(server.rows[_id(30)]!['schema_version'], 2);
    expect(waiting(_id(30))!['reason'], 'newerFormat');
    expect(pending(30), isTrue);
    expect(meta()['syncStatus'], kSyncStatusUpdateApp);
    expect(meta()['lastSyncError'], isNull);
  });

  group('a record the server had in a form this app cannot read, gone there '
      'since', () {
    /// The server holds [_id] 31 in a form the app cannot read; it waits.
    Future<void> waits(String reason) async {
      final there = await row(
        entry(31),
        format: reason == 'newerFormat' ? 2 : 1,
      );
      if (reason == 'unreadable') there['nonce_b64'] = 'AAAAAAAAAAAAAAAA';
      var arrived = false;
      server.answer = (r, store) async {
        if (!arrived && _Server.names(r, _id(31))) {
          arrived = true;
          server.rows.remove(_id(31));
          server.put(kEncryptedSyncTable, there);
        }
        return null;
      };
      server.rows.remove(_id(31));
      await SyncService.syncNow(manual: true);
      server.answer = null;
      expect(waiting(_id(31))!['reason'], reason);
      server.rows.remove(_id(31));
    }

    for (final (reason, status) in [
      ('newerFormat', kSyncStatusUpdateApp),
      ('unreadable', 'error'),
    ]) {
      test('$reason: unchanged here, it does not come back', () async {
        await writeTracker(_id(31), ago: Duration.zero);
        await SyncService.syncNow();
        expect(server.rows, contains(_id(31)));
        await waits(reason);
        expect(meta()['syncStatus'], status);

        for (var n = 0; n < 3; n++) {
          await SyncService.syncNow(manual: true);
          expect(server.rows, isNot(contains(_id(31))), reason: 'run $n');
        }
        expect(HiveService.readTracker(_id(31)), isNotNull);
        expect(SyncService.heldResurrectionCount, 1);
        expect(
          meta()['syncStatus'],
          'success',
          reason: 'nothing waits any more',
        );
        // The person changes it: that is new and is sent.
        await writeTracker(_id(31), ago: const Duration(seconds: -5));
        await SyncService.syncNow(manual: true);
        expect(server.rows, contains(_id(31)));
      });

      test('$reason: a version that was never sent goes', () async {
        await writeTracker(_id(31), ago: Duration.zero);
        await waits(reason);
        await SyncService.syncNow(manual: true);
        expect(server.rows, contains(_id(31)));
        expect(SyncService.heldResurrectionCount, 0);
        expect(meta()['syncStatus'], 'success');
      });
    }

    test('an edited entry that was never sent goes', () async {
      await writeEntry(31, ago: Duration.zero);
      await waits('unreadable');
      await SyncService.syncNow(manual: true);
      expect(server.rows, contains(_id(31)));
      expect(SyncService.heldResurrectionCount, 0);
    });

    for (final deleted in [false, true]) {
      test(
        'a tracker with ${deleted ? 'a deleted entry stays held' : 'an entry '
                  'that was never sent goes with it'}',
        () async {
          await writeTracker(_id(31), ago: Duration.zero);
          await SyncService.syncNow();
          await waits('unreadable');
          await HiveService.writeTrackerEntry(
            _id(33),
            {
              ...entry(33, ago: Duration.zero),
              'trackerId': _id(31),
              'isDeleted': deleted,
            },
            pendingSync: true,
            locallyCreated: true,
          );
          await SyncService.syncNow(manual: true);
          for (final n in [31, 33]) {
            expect(server.rows.containsKey(_id(n)), !deleted, reason: '$n');
          }
          expect(SyncService.heldResurrectionCount, deleted ? 2 : 0);
          expect(HiveService.readTracker(_id(31)), isNotNull);
          expect(meta()['syncStatus'], 'success');
        },
      );
    }

    test('a held tracker that is edited takes its entry along, also when the '
        'run breaks off between them', () async {
      final long = ms(const Duration(days: 60));
      await writeTracker(_id(31), ago: const Duration(days: 60));
      await HiveService.writeTrackerEntry(_id(33), {
        ...entry(33, ago: const Duration(days: 60)),
        'trackerId': _id(31),
      });
      await HiveService.updateScopedMeta({
        'lastSyncAtEpochMs': ms(const Duration(days: 40)),
        kSyncRunAtMetaKey: ms(const Duration(days: 40)),
        kResurrectionHeldMetaKey: {_id(31): long, _id(33): -long},
      });
      await writeTracker(_id(31), ago: Duration.zero);
      server.answer = (r, store) async => _Server.names(r, _id(33))
          ? throw http.ClientException('synthetic network fault')
          : null;
      await SyncService.syncNow(manual: true);
      expect(meta()['syncStatus'], 'error');
      expect(server.rows, contains(_id(31)));
      server.answer = null;
      await SyncService.syncNow(manual: true);
      expect(server.rows, contains(_id(33)));
      expect(SyncService.heldResurrectionCount, 0);
    });

    test('it stays held when the run breaks off behind it', () async {
      await writeTracker(_id(31), ago: Duration.zero);
      await SyncService.syncNow();
      await waits('unreadable');
      await writeTracker(_id(32), ago: Duration.zero);
      server.answer = (r, store) async => _Server.names(r, _id(32))
          ? throw http.ClientException('synthetic network fault')
          : null;
      await SyncService.syncNow(manual: true);
      expect(meta()['syncStatus'], 'error');
      expect(SyncService.heldResurrectionCount, 1);

      server.answer = null;
      await SyncService.syncNow(manual: true);
      expect(server.rows, contains(_id(32)));
      expect(server.rows, isNot(contains(_id(31))));
    });
  });

  test('a tracker made while a run was sending is remembered as unsent and '
      'goes with the next run', () async {
    var made = false;
    server.answer = (r, store) async {
      if (!made && r.method == 'POST' && _Server.names(r, _tracker)) {
        made = true;
        await writeTracker(_id(40), ago: Duration.zero);
      }
      return null;
    };
    await SyncService.syncNow();
    expect(meta()['syncStatus'], 'success');
    expect(waiting(_id(40))!['reason'], 'later');
    expect(server.rows, isNot(contains(_id(40))));
    await SyncService.syncNow();
    expect(server.rows, contains(_id(40)));
    expect(queue(), isEmpty);
  });

  test('another account signs in during the send: nothing is noted for '
      'it', () async {
    await writeEntry(50);
    server.answer = (r, store) async {
      if (r.method == 'POST' && _Server.names(r, _tracker)) await authAs(_b);
      return null;
    };
    await SyncService.syncNow();
    expect(server.rows, isNot(contains(_id(50))));
    expect(queue(), isEmpty);
    expect(meta()['lastSyncAtEpochMs'], 0);
    ScopeService.setCurrentUserId(_a);
    expect(pending(50), isTrue);
    expect(meta()['lastSyncAtEpochMs'], 0);
  });

  test('a connection that hangs ends; the next try goes through', () async {
    await writeEntry(60);
    var hung = false;
    server.answer = (r, store) async {
      if (hung || r.method != 'POST' || !_Server.names(r, _id(60))) return null;
      hung = true;
      return Completer<http.Response>().future;
    };
    await SyncService.syncNow().timeout(const Duration(seconds: 90));
    expect(hung, isTrue);
    expect(meta()['syncStatus'], 'success');
    expect(server.rows[_id(60)]!['revision'], 1);
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('an unsent edit that the last sync has passed is still a change of this '
      'device when another one wins', () async {
    await writeEntry(70, note: 'mine', ago: const Duration(days: 2));
    await HiveService.updateScopedMeta({
      'lastSyncAtEpochMs': ms(const Duration(days: 1)),
      kSyncRunAtMetaKey: ms(const Duration(days: 1)),
    });
    server.put(
      kEncryptedSyncTable,
      await row(entry(70, note: 'theirs', ago: const Duration(hours: 1))),
    );
    await SyncService.syncNow();
    expect(HiveService.readEntry(_id(70))!['note'], 'theirs');
    expect(
      [
        for (final a in HiveService.readConflictAudits())
          if (a['needsReview'] == true) a['entityId'],
      ],
      [_id(70)],
    );
  });

  test('a damaged record on this device does not stop the others', () async {
    await HiveService.writeTracker(_id(90), {
      ...HiveService.readTracker(_tracker)!,
      'id': _id(90),
      'updatedAtEpochMs': 'damaged',
    });
    await writeEntry(91);
    await SyncService.syncNow();
    expect(server.rows.keys, containsAll([_tracker, _id(91)]));
    expect(waiting(_id(90))!['reason'], 'damaged');
    expect(meta()['lastSyncError'], kSyncErrStorage);
    expect(HiveService.readTracker(_id(90)), isNotNull);
  });

  test('another device with its clock days ahead: a tracker made here later '
      'is sent, also after a long time without a network', () async {
    await SyncService.syncNow();
    expect(meta()[kSyncRunAtMetaKey], isA<int>());
    // The last sync was 40 days ago; its cursor stood five days ahead.
    await HiveService.updateScopedMeta({
      kSyncRunAtMetaKey: ms(const Duration(days: 40)),
      'lastSyncAtEpochMs': ms(const Duration(days: 35)),
    });
    await writeTracker(_id(92), ago: const Duration(days: 39));
    await writeTracker(_id(93), ago: const Duration(days: 41));
    await SyncService.syncNow();
    expect(server.rows, contains(_id(92)));
    expect(server.rows, isNot(contains(_id(93))));
  });

  test('a held tracker that is edited takes its entries along; an entry held '
      'for itself stays held', () async {
    await writeTracker(_tracker, ago: const Duration(days: 41));
    await HiveService.writeTrackerEntry(
      _id(94),
      entry(94, ago: const Duration(days: 41)),
      pendingSync: false,
      locallyCreated: false,
    );
    await HiveService.updateScopedMeta({
      'lastSyncAtEpochMs': ms(const Duration(days: 40)),
      kSyncRunAtMetaKey: ms(const Duration(days: 40)),
    });
    await SyncService.syncNow();
    expect(server.rows, isEmpty);
    expect(SyncService.heldResurrectionCount, 2);

    await writeTracker(_tracker, ago: Duration.zero);
    await SyncService.syncNow();
    expect(server.rows.keys, containsAll([_tracker, _id(94)]));
    expect(SyncService.heldResurrectionCount, 0);

    await writeEntry(95);
    await HiveService.updateScopedMeta({
      kResurrectionHeldMetaKey: {
        _id(95): HiveService.readEntry(_id(95))!['updatedAtEpochMs'],
      },
    });
    await SyncService.syncNow();
    expect(server.rows, isNot(contains(_id(95))));
  });

  group('acknowledgeEntry', () {
    Future<void> acknowledge({required bool sent, bool created = false}) =>
        BackupLifecycle.run(
          (lease) => TrackerSyncGateWriter.acknowledgeEntry(
            _id(80),
            verify: lease.checkCurrent,
            createdRemotely: created,
            isSentVersion: (_) => sent,
          ),
        );

    test('clears the marks of the sent version, changes no content', () async {
      await writeEntry(80);
      final before = HiveService.readEntry(_id(80))!;
      await acknowledge(sent: true, created: true);
      final after = HiveService.readEntry(_id(80))!;
      expect(after['localSyncPending'], isNot(true));
      expect(after['localSyncCreated'], isNot(true));
      for (final key in ['note', 'valueNum', 'updatedAtEpochMs']) {
        expect(after[key], before[key], reason: key);
      }
    });

    test('a version edited since stays unsent', () async {
      await writeEntry(80);
      await acknowledge(sent: false, created: true);
      final after = HiveService.readEntry(_id(80))!;
      expect(after['localSyncPending'], isTrue);
      expect(after['localSyncCreated'], isNot(true));
    });

    test('a deleted record does not come back', () async {
      await acknowledge(sent: true, created: true);
      expect(HiveService.readEntry(_id(80)), isNull);
    });
  });

  group('SyncSendQueue', () {
    test('which answers concern one record', () {
      SyncSendReason? of(String? code) =>
          sendReasonOf(PostgrestException(message: 'synthetic', code: code));
      for (final code in ['22P02', '22001', '23514', '23505']) {
        expect(of(code), SyncSendReason.refused, reason: code);
      }
      expect(of('413'), SyncSendReason.tooLarge);
      for (final code in ['23503', '53400', '42501', 'PT423', '500', null]) {
        expect(of(code), isNull, reason: '$code');
      }
      expect(sendReasonOf(TimeoutException('synthetic')), isNull);
      expect(sendReasonOf(http.ClientException('synthetic')), isNull);
    });

    test('the wait doubles up to six hours; a clock set back does not '
        'stretch it', () {
      final queue = SyncSendQueue({});
      final waits = <int>[];
      for (var i = 0; i < 12; i++) {
        queue.wait(
          'x',
          kind: 'tracker',
          at: 1,
          reason: SyncSendReason.refused,
          now: 0,
        );
        waits.add(queue['x']!.nextTryAt ~/ 60000);
      }
      expect(waits, [2, 4, 8, 16, 32, 64, 128, 256, 360, 360, 360, 360]);
      bool due(int at, int now, {bool manual = false}) =>
          queue.isDue('x', at, now: now, manual: manual);
      expect(due(1, 60000), isFalse);
      expect(due(1, 360 * 60000), isTrue);
      expect(due(1, -60000), isTrue, reason: 'clock set back');
      expect(due(2, 60000), isTrue, reason: 'edited');
      expect(due(1, 60000, manual: true), isTrue);
    });

    test('damaged and unknown stored values', () async {
      await HiveService.updateScopedMeta({
        kSyncSendQueueMetaKey: {
          'a': 'broken',
          'b': {'kind': 'entry'},
          'c': {'kind': 'entry', 'at': 5, 'reason': 'of-a-later-app'},
        },
      });
      final queue = SyncSendQueue.read();
      expect(queue.ids, {'c'});
      expect(queue['c']!.reason, SyncSendReason.refused);
      await HiveService.updateScopedMeta({kSyncSendQueueMetaKey: 'broken'});
      expect(SyncSendQueue.read().ids, isEmpty);
    });
  });
}
