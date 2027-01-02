// L2-124: a run of the sync on a device that holds only the newest root (it
// was paired after a new root was made elsewhere). Real SyncService and Hive;
// the server is an in-memory REST fake with a synthetic account that has two
// roots: version 1 and version 2, the second carrying the first closed under it.
//  * The older key is fetched BEFORE the pull, so a record written under
//    version 1 is read at the first sync, not skipped.
//  * Every record goes out under the version of the newest root.
import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lifeos/core/crypto/sync_key_service.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/supabase_dtos.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/crypto/sync_envelope.dart';
import 'package:lifeos/core/sync/sync_recovery_code.dart';
import 'package:lifeos/core/sync/sync_root_gate.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../support/encrypted_sync_server.dart';

const _user = 'user-root-2';
const _oldTitle = 'written-under-the-first-root';
const _localTitle = 'kept-on-this-phone';

void main() {
  setUpAll(() => SyncService.debugCloudSyncAvailableOverride = true);
  tearDownAll(() => SyncService.debugCloudSyncAvailableOverride = null);
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory fixture;
  late SupabaseClient client;
  late List<http.Request> requests;
  late List<Map<String, dynamic>> claims;
  late List<Map<String, dynamic>> records;
  late SecretKey first;
  late SecretKey second;
  late List<int> wrapperGenerations;

  http.Response reply(http.Request request, Object? body, [int status = 200]) =>
      http.Response(
        jsonEncode(body),
        status,
        headers: {'content-type': 'application/json'},
        request: request,
      );

  Future<void> authAs(String id) async {
    String encode(Object value) =>
        base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
    final token =
        '${encode({'alg': 'HS256'})}.'
        '${encode({'sub': id, 'exp': DateTime.now().add(const Duration(hours: 2)).millisecondsSinceEpoch ~/ 1000})}.'
        'fixture-signature';
    await client.auth.recoverSession(
      jsonEncode(
        Session(
          accessToken: token,
          refreshToken: 'fixture-refresh-$id',
          tokenType: 'bearer',
          user: User(
            id: id,
            appMetadata: const {},
            userMetadata: const {},
            aud: 'authenticated',
            createdAt: '2026-09-13T00:00:00Z',
          ),
        ).toJson(),
      ),
    );
  }

  /// The claims as PostgREST answers them: `key_version=eq.n`, the order by
  /// version and the limit are kept.
  List<Map<String, dynamic>> claimsFor(Map<String, String> q) {
    var rows = [...claims];
    final version = q['key_version'];
    if (version != null) {
      final wanted = int.parse(version.substring('eq.'.length));
      rows = rows.where((c) => c['key_version'] == wanted).toList();
    }
    if ((q['order'] ?? '').startsWith('key_version.desc')) {
      rows.sort(
        (a, b) => (b['key_version'] as int).compareTo(a['key_version'] as int),
      );
    }
    final limit = int.tryParse(q['limit'] ?? '');
    if (limit != null && rows.length > limit) rows = rows.sublist(0, limit);
    return rows;
  }

  List<Map<String, dynamic>> sentRecords() => [
    for (final r in requests)
      if (r.method == 'POST' && r.url.pathSegments.last == kEncryptedSyncTable)
        ...newRowsOf(r) ?? [jsonDecode(r.body) as Map<String, dynamic>],
  ];

  Set<String> localTitles() =>
      HiveService.readTrackers().map((t) => t['title'] as String).toSet();

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_root_version_');
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': 'fixture-device',
    });
    SyncKeyService.setStorage(const FlutterSecureStorage());
    DeviceIdService.debugResetCacheForTesting();
    await HiveService.initForTesting(
      fixture.path,
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 17 + 3) % 256)),
    );
    ScopeService.setCurrentUserId(_user);
    await HiveService.updateScopedMeta({
      'syncEnabled': true,
      'encryptedSyncEnabled': true,
      'syncStatus': 'idle',
      'lastSyncAtEpochMs': 0,
    });
    first = SecretKey(List<int>.generate(32, (i) => (i * 29 + 7) % 256));
    second = SecretKey(List<int>.generate(32, (i) => (i * 31 + 11) % 256));
    final stamp = DateTime.now().subtract(const Duration(minutes: 5));
    claims = [
      {
        'user_id': _user,
        'key_version': 1,
        'key_check_b64': await syncRootKeyCheck(
          first,
          userId: _user,
          keyVersion: 1,
        ),
        'origin': 'new',
        'after_restart': false,
        'prev_root_sealed_b64': null,
        'prev_key_version': null,
      },
      {
        'user_id': _user,
        'key_version': 2,
        'key_check_b64': await syncRootKeyCheck(
          second,
          userId: _user,
          keyVersion: 2,
        ),
        'origin': 'next',
        'after_restart': false,
        'prev_key_version': 1,
        'prev_root_sealed_b64': await syncRootSealPrevious(
          second,
          first,
          userId: _user,
          keyVersion: 2,
        ),
      },
    ];
    // Another phone wrote this record before the new root.
    final old = TrackerDto.fromRow({
      'id': 'tracker-under-root-1',
      'user_id': _user,
      'title': _oldTitle,
      'value_type': 'number',
      'device_id': 'other-phone',
      'created_at': stamp.toIso8601String(),
      'updated_at': stamp.toIso8601String(),
    }).toLocal();
    records = [
      {
        ...await EncryptedSyncRowCodec.toRow(
          payload: old.toMap(),
          key: first,
          context: SyncRecordContext(
            userId: _user,
            recordType: 'tracker',
            id: old.id,
            schemaVersion: 1,
            keyVersion: 1,
            updatedAt: stamp,
          ),
          deviceId: 'other-phone',
        ),
        'change_seq': 1,
        'deleted_at': null,
      },
    ];
    // This phone was paired after the new root: it holds version 2 only.
    await const SecureSyncRootKeyStore().activate(_user, 2, second);
    await SyncKeyService.writeConfirmedCheck(
      _user,
      2,
      claims[1]['key_check_b64'] as String,
    );
    final local = TrackerDto.fromRow({
      'id': 'tracker-of-this-phone',
      'user_id': _user,
      'title': _localTitle,
      'value_type': 'number',
      'device_id': 'fixture-device',
      'created_at': stamp.toIso8601String(),
      'updated_at': stamp.toIso8601String(),
    }).toLocal();
    await HiveService.writeTracker(local.id, local.toMap());

    requests = [];
    wrapperGenerations = [];
    client = SupabaseClient(
      'https://lifeos-sync-fixture.invalid',
      'fixture-publishable-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient((request) async {
        requests.add(request);
        final table = request.url.pathSegments.last;
        final q = request.url.queryParameters;
        if (table == kSyncRootClaimsTable) {
          if (request.method == 'GET') return reply(request, claimsFor(q));
          return reply(request, {'code': '23505', 'message': 'dup'}, 409);
        }
        if (table == kSyncRecoveryWrappersTable) {
          if (request.method == 'GET') {
            return reply(request, [
              if (wrapperGenerations.isNotEmpty)
                {
                  'generation': wrapperGenerations.reduce(
                    (a, b) => a > b ? a : b,
                  ),
                  'locator_b64': 'l' * 43,
                  'key_version': 2,
                },
            ]);
          }
          return reply(request, []);
        }
        if (request.method != 'GET') return reply(request, []);
        if (table == kEncryptedSyncTable) {
          if ((q['id'] ?? '').startsWith('eq.'))
            return reply(request, const <Object>[]);
          final after = q['change_seq'];
          if (after != null) {
            final from = int.parse(after.substring('gt.'.length));
            return reply(request, [
              for (final r in records)
                if ((r['change_seq'] as int) > from) r,
            ]);
          }
          if (q.containsKey('id')) return reply(request, []);
          return reply(request, [
            for (final r in records) {'id': r['id']},
          ]);
        }
        return reply(request, []);
      }),
    );
    await authAs(_user);
    SyncService.clientForTesting = client;
  });

  tearDown(() async {
    SyncService.stopBackground();
    SyncService.clientForTesting = null;
    await client.dispose();
    ScopeService.setCurrentUserId(null);
    DeviceIdService.debugResetCacheForTesting();
    await Hive.close();
    await fixture.delete(recursive: true);
  });

  test('the first sync of a device holding only the newest root reads the '
      'records of the root before it', () async {
    await SyncService.syncNow();

    expect(HiveService.readScopedMeta()['syncStatus'], 'success');
    expect(localTitles(), containsAll([_oldTitle, _localTitle]));
    // Read at the first pull: no row was skipped, so no second run was needed.
    final pulls = requests.where(
      (r) =>
          r.method == 'GET' &&
          r.url.pathSegments.last == kEncryptedSyncTable &&
          r.url.queryParameters['change_seq'] == 'gt.0',
    );
    expect(pulls, hasLength(1));
    final kept = await SyncKeyService.readHeldKey(_user, 1);
    expect(kept, isNotNull);
    expect(await kept!.extractBytes(), await first.extractBytes());
  });

  test('records go out under the version of the newest root', () async {
    await SyncService.syncNow();

    final sent = sentRecords();
    expect(
      sent.map((r) => r['id']),
      contains('tracker-of-this-phone'),
      reason: 'the record of this phone went out',
    );
    for (final row in sent) {
      expect(row['key_version'], 2, reason: 'row ${row['id']}');
      // It opens with the newest root and with no other key.
      await EncryptedSyncRowCodec.fromRow(
        row: row,
        keyResolver: (_, version) async =>
            version == 2 ? second : throw StateError('key $version'),
      );
    }
  });

  test('each sync asks the server to retire the wrappers of older codes, '
      'never the newest one, and only when this device wrote it', () async {
    List<http.Request> deletes() => [
      for (final r in requests)
        if (r.method == 'DELETE' &&
            r.url.pathSegments.last == kSyncRecoveryWrappersTable)
          r,
    ];

    wrapperGenerations = [1];
    await SyncService.syncNow();
    expect(deletes(), isEmpty, reason: 'one code: nothing to retire');

    wrapperGenerations = [1, 2, 3];
    await SyncService.syncNow();
    expect(deletes(), isEmpty, reason: 'the newest one is not of this device');

    await SyncKeyService.writeRecoveryMark('written', _user, '3:${'l' * 43}:2');
    await SyncService.syncNow();
    expect(deletes(), hasLength(1));
    expect(deletes().single.url.queryParameters['generation'], 'lt.3');
    expect(deletes().single.url.queryParameters['user_id'], 'eq.$_user');
    expect(HiveService.readScopedMeta()['syncStatus'], 'success');
  });
}
