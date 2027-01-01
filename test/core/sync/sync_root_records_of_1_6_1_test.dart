// L2-123: what happens to the records of the version on sale (1.6.1) and to
// records that are not encrypted yet. 1.6.1 keeps its records on the phone and,
// when its sync was switched on, also wrote them open into the plain tables
// `trackers` and `tracker_entries`. Here: nothing of them is lost and nothing
// is sent open, whatever the state of the root key. Real SyncService and Hive;
// the server is an in-memory REST fake with a synthetic account.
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
import 'package:lifeos/core/sync/sync_error_code.dart';
import 'package:lifeos/core/sync/sync_root_gate.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../support/encrypted_sync_server.dart';

const _user = 'user-161';
const _localTitle = 'kept-on-the-phone-by-1-6-1';
const _plainTitle = 'written-open-by-1-6-1';

void main() {
  setUpAll(() => SyncService.debugCloudSyncAvailableOverride = true);
  tearDownAll(() => SyncService.debugCloudSyncAvailableOverride = null);
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory fixture;
  late SupabaseClient client;
  late List<http.Request> requests;
  late List<Map<String, dynamic>> claims;
  late DateTime timestamp;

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

  Future<void> seedRecordsOf161() async {
    final local = TrackerDto.fromRow({
      'id': 'tracker-of-1-6-1',
      'user_id': _user,
      'title': _localTitle,
      'value_type': 'number',
      'device_id': 'phone-of-1-6-1',
      'created_at': timestamp.toIso8601String(),
      'updated_at': timestamp.toIso8601String(),
    }).toLocal();
    await HiveService.writeTracker(local.id, local.toMap());
  }

  /// What 1.6.1 wrote open into the plain table.
  Map<String, dynamic> plainRowOf161() => {
    'id': 'plain-tracker-of-1-6-1',
    'user_id': _user,
    'title': _plainTitle,
    'value_type': 'number',
    'device_id': 'other-phone-of-1-6-1',
    'created_at': timestamp.toIso8601String(),
    'updated_at': timestamp.toIso8601String(),
  };

  List<http.Request> writes() => [
    for (final r in requests)
      if (r.method != 'GET' && r.url.pathSegments.contains('rest')) r,
  ];

  Set<String> localTitles() =>
      HiveService.readTrackers().map((t) => t['title'] as String).toSet();

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_root_161_');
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
      'syncStatus': 'idle',
      'lastSyncAtEpochMs': 0,
    });
    timestamp = DateTime.now().subtract(const Duration(minutes: 1));
    requests = [];
    claims = [];
    client = SupabaseClient(
      'https://lifeos-sync-fixture.invalid',
      'fixture-publishable-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient((request) async {
        requests.add(request);
        final table = request.url.pathSegments.last;
        if (table == kSyncRootClaimsTable) {
          if (request.method == 'GET') return reply(request, claims);
          if (claims.isNotEmpty) {
            return reply(request, {'code': '23505', 'message': 'dup'}, 409);
          }
          claims.add(jsonDecode(request.body) as Map<String, dynamic>);
          return reply(request, null, 201);
        }
        if (request.method != 'GET') return reply(request, []);
        if (table == 'trackers') {
          final q = request.url.queryParameters;
          // One page, then the end of the keyset.
          return reply(request, q.containsKey('id') ? [] : [plainRowOf161()]);
        }
        if (table == kEncryptedSyncTable &&
            (request.url.queryParameters['id'] ?? '').startsWith('eq.')) {
          return reply(request, const <Object>[]);
        }
        return reply(request, []);
      }),
    );
    await authAs(_user);
    SyncService.clientForTesting = client;
    await seedRecordsOf161();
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

  test('as shipped (encrypted sync switched off): nothing goes out, nothing '
      'is lost', () async {
    await SyncService.syncNow();
    expect(writes(), isEmpty);
    expect(localTitles(), {_localTitle});
    expect(
      HiveService.readScopedMeta()['lastSyncError'],
      kSyncErrPlainPathClosed,
    );
    expect(await SyncKeyService.hasActiveKey(_user), isFalse);
  });

  test('switched on, another phone holds the root: the records stay, open '
      'rows of 1.6.1 come in, nothing goes out', () async {
    await HiveService.updateScopedMeta({'encryptedSyncEnabled': true});
    claims.add({
      'user_id': _user,
      'key_version': 1,
      'key_check_b64': 'c' * 43,
      'origin': 'new',
    });
    await SyncService.syncNow();
    expect(writes(), isEmpty, reason: 'no open and no encrypted write');
    expect(localTitles(), {_localTitle, _plainTitle});
    expect(HiveService.readScopedMeta()['lastSyncError'], kSyncErrNeedsPairing);
    expect(HiveService.readScopedMeta()['lastSyncAtEpochMs'], 0);
  });

  test('after pairing: the records of 1.6.1 go out encrypted only', () async {
    await HiveService.updateScopedMeta({'encryptedSyncEnabled': true});
    // The phone got the root of the account by pairing (SyncPairing.complete
    // stores it this way).
    final root = SecretKey(List<int>.generate(32, (i) => (i * 29 + 7) % 256));
    await SyncKeyService.activate(_user, 1, root);
    final check = await syncRootKeyCheck(root, userId: _user, keyVersion: 1);
    await SyncKeyService.writeConfirmedCheck(_user, 1, check);
    claims.add({
      'user_id': _user,
      'key_version': 1,
      'key_check_b64': check,
      'origin': 'new',
    });

    await SyncService.syncNow();

    expect(HiveService.readScopedMeta()['syncStatus'], 'success');
    expect(localTitles(), {_localTitle, _plainTitle});
    final sent = writes();
    expect(sent, isNotEmpty);
    for (final request in sent) {
      expect(request.url.pathSegments.last, kEncryptedSyncTable);
      expect(request.body, isNot(contains(_localTitle)));
      expect(request.body, isNot(contains(_plainTitle)));
    }
    final ids = {
      for (final r in sent)
        if (r.method == 'POST')
          for (final row in newRowsOf(r) ?? [jsonDecode(r.body) as Map])
            row['id'],
    };
    expect(ids, containsAll(['tracker-of-1-6-1', 'plain-tracker-of-1-6-1']));
  });
}
