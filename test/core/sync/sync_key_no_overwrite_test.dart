// LIFE-217: uzakta şifreli veri varken (yeni/geri yüklenmiş cihaz) yeni anahtar
// üretilmez. Gerçek SyncService/Hive; sahte bellek içi REST aktarımı, sentetik
// hesap. Canlı Supabase kanıtı değildir.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lifeos/core/crypto/sync_envelope.dart';
import 'package:lifeos/core/crypto/sync_key_service.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/supabase_dtos.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/sync_error_code.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../support/encrypted_sync_server.dart';

const _user = 'user-a';

void main() {
  setUpAll(() => SyncService.debugCloudSyncAvailableOverride = true);
  tearDownAll(() => SyncService.debugCloudSyncAvailableOverride = null);
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory fixture;
  late SupabaseClient client;
  late List<http.Request> requests;
  late List<Map<String, dynamic>> remoteRows;
  // Şifreli tabloya giden koleksiyon (sayfa) okumalarının sayacı; `failOnPage`
  // (1 tabanlı) sayfasında 503 ya da zaman aşımı döner.
  late int pageReads;
  int? failOnPage;
  late bool failWithTimeout;
  late DateTime timestamp;
  late List<Map<String, dynamic>> claims;
  late List<Map<String, dynamic>> wrappers;
  var loseClaimAnswer = false;
  var offline = false;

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

  http.Response reply(http.Request request, Object? body) => http.Response(
    jsonEncode(body),
    200,
    headers: {'content-type': 'application/json'},
    request: request,
  );

  /// Yabancı anahtarla (bu cihazda yok) şifrelenmiş uzak satır.
  Future<Map<String, dynamic>> foreignRow(
    String type,
    String id,
    Map<String, dynamic> payload, {
    bool tombstone = false,
  }) async {
    final row = await EncryptedSyncRowCodec.toRow(
      payload: payload,
      key: SecretKey(List<int>.generate(32, (i) => (i * 11 + 3) % 256)),
      context: SyncRecordContext(
        userId: _user,
        recordType: type,
        id: id,
        schemaVersion: 1,
        keyVersion: 1,
        updatedAt: timestamp,
      ),
      deviceId: 'remote-device',
    );
    if (tombstone) row['deleted_at'] = timestamp.toIso8601String();
    return row;
  }

  Future<Map<String, dynamic>> remoteTrackerRow() =>
      foreignRow('tracker', 'remote-tracker', {
        'id': 'remote-tracker',
        'title': 'seeded-private-A-tracker',
        'valueType': 'number',
        'deviceId': 'remote-device',
        'createdAtEpochMs': timestamp.millisecondsSinceEpoch,
        'updatedAtEpochMs': timestamp.millisecondsSinceEpoch,
      });

  Future<void> seedLocalTracker() async {
    final local = TrackerDto.fromRow({
      'id': 'local-tracker',
      'user_id': _user,
      'title': 'local-new-device-tracker',
      'value_type': 'number',
      'device_id': 'fixture-device',
      'created_at': timestamp.toIso8601String(),
      'updated_at': timestamp.toIso8601String(),
    }).toLocal();
    await HiveService.writeTracker(local.id, local.toMap());
  }

  Future<Map<String, String>> storeSnapshot() =>
      const FlutterSecureStorage().readAll();

  List<http.Request> remoteWrites() => [
    for (final r in requests)
      if (r.method != 'GET') r,
  ];

  void useKeyStore(Map<String, String> initial) {
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': 'fixture-device',
      ...initial,
    });
    SyncKeyService.setStorage(const FlutterSecureStorage());
  }

  bool keyMarkersPresent(Map<String, String> store) => store.keys.any(
    (k) =>
        k.startsWith('lifeos_sync_key_active_version_') ||
        k.startsWith('lifeos_sync_key_v'),
  );

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_key_no_overwrite_');
    useKeyStore(const {});
    DeviceIdService.debugResetCacheForTesting();
    await HiveService.initForTesting(
      fixture.path,
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 19 + 5) % 256)),
    );
    ScopeService.setCurrentUserId(_user);
    await HiveService.updateScopedMeta({
      'syncEnabled': true,
      'syncStatus': 'idle',
      'lastSyncAtEpochMs': 0,
      'encryptedSyncEnabled': true,
    });
    timestamp = DateTime.now().subtract(const Duration(minutes: 1));
    requests = [];
    remoteRows = [];
    pageReads = 0;
    claims = [];
    wrappers = [];
    loseClaimAnswer = false;
    offline = false;
    failOnPage = null;
    failWithTimeout = false;
    client = SupabaseClient(
      'https://lifeos-sync-fixture.invalid',
      'fixture-publishable-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient((request) async {
        requests.add(request);
        if (offline) throw const SocketException('fixture offline');
        final table = request.url.pathSegments.last;
        // L2-123: the one root claim of the account and the recovery
        // wrappers, as migration 20261223234500 keeps them.
        if (table == 'sync_root_claims') {
          if (request.method == 'GET') return reply(request, claims);
          final row = jsonDecode(request.body) as Map<String, dynamic>;
          if (claims.isNotEmpty) {
            return http.Response(
              '{"code":"23505","message":"duplicate"}',
              409,
              headers: {'content-type': 'application/json'},
              request: request,
            );
          }
          if (row['origin'] == 'new' &&
              (remoteRows.isNotEmpty || wrappers.isNotEmpty)) {
            return http.Response(
              '{"code":"LR001","message":"refused"}',
              400,
              headers: {'content-type': 'application/json'},
              request: request,
            );
          }
          claims.add(row);
          if (loseClaimAnswer) {
            // The claim is stored, its answer is lost and the app ends
            // before it hears more (no network for the retry either).
            loseClaimAnswer = false;
            offline = true;
            throw TimeoutException('fixture lost answer');
          }
          return reply(request, null);
        }
        if (table == 'sync_recovery_wrappers') {
          return reply(request, wrappers);
        }
        if (request.method != 'GET') {
          return reply(request, request.method == 'PATCH' ? [] : []);
        }
        if (table == kEncryptedSyncTable) {
          final q = request.url.queryParameters;
          final id = q['id'];
          if (id != null && id.startsWith('eq.')) {
            return reply(request, const <Object>[]); // a list, as the server
          }
          pageReads++;
          // Hata kalıcıdır (yeniden deneme de aynı sayfada düşer).
          if (failOnPage != null && pageReads >= failOnPage!) {
            if (failWithTimeout) throw TimeoutException('fixture timeout');
            return http.Response(
              '{"message":"fixture server error"}',
              503,
              headers: {'content-type': 'application/json'},
              request: request,
            );
          }
          final limit = int.tryParse(q['limit'] ?? '') ?? remoteRows.length;
          final rows = afterChange(numbered(remoteRows), q);
          return reply(request, rows.take(limit).toList());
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

  void expectProtected(
    Map<String, String> before,
    Map<String, String> after, {
    String code = kSyncErrNeedsPairing,
  }) {
    expect(after, before, reason: 'anahtar deposu değişmemeli');
    expect(keyMarkersPresent(after), isFalse);
    expect(remoteWrites(), isEmpty, reason: 'uzağa yazım olmamalı');
    final meta = HiveService.readScopedMeta();
    expect(meta['syncStatus'], 'error');
    expect(meta['lastSyncError'], code);
    expect(meta['lastSyncAtEpochMs'], 0, reason: 'imleç ilerlememeli');
  }

  test(
    'T1 anahtar yok + uzak dolu: anahtar yazılmaz, uzağa yazım yok',
    () async {
      await seedLocalTracker();
      remoteRows = [await remoteTrackerRow()];
      final before = await storeSnapshot();
      await SyncService.syncNow();
      expectProtected(before, await storeSnapshot());
      // Açık soru: anahtarsız pull istisna sızdırmaz; satır failedRowIds'e düşer
      // ve eşitleme "çözülemeyen satır" olarak işaretlenir (günlük kaydı).
      expect(
        HiveService.readTrackers().map((t) => t['id']),
        ['local-tracker'],
        reason:
            'uzak satır çözülemediği için yerele girmez, yerel veri bozulmaz',
      );
    },
  );

  test('T2 anahtar yok + uzak boş: anahtar üretilir, kayıt yazılır', () async {
    await seedLocalTracker();
    final before = await storeSnapshot();
    expect(keyMarkersPresent(before), isFalse);
    await SyncService.syncNow();
    final after = await storeSnapshot();
    expect(after['lifeos_sync_key_active_version_$_user'], '1');
    expect(after.containsKey('lifeos_sync_key_v1_$_user'), isTrue);
    expect(remoteWrites(), isNotEmpty);
    expect(HiveService.readScopedMeta()['syncStatus'], 'success');
  });

  test(
    'T3 anahtar var + uzak dolu: anahtar değişmez, normal eşitleme',
    () async {
      final bytes = List<int>.generate(32, (i) => (i * 7 + 1) % 256);
      useKeyStore({
        'lifeos_sync_key_active_version_$_user': '1',
        'lifeos_sync_key_v1_$_user': base64Encode(bytes),
      });
      await seedLocalTracker();
      remoteRows = [
        await EncryptedSyncRowCodec.toRow(
          payload: {
            'id': 'remote-tracker',
            'title': 'seeded-private-A-tracker',
            'valueType': 'number',
            'deviceId': 'remote-device',
            'createdAtEpochMs': timestamp.millisecondsSinceEpoch,
            'updatedAtEpochMs': timestamp.millisecondsSinceEpoch,
          },
          key: SecretKey(bytes),
          context: SyncRecordContext(
            userId: _user,
            recordType: 'tracker',
            id: 'remote-tracker',
            schemaVersion: 1,
            keyVersion: 1,
            updatedAt: timestamp,
          ),
          deviceId: 'remote-device',
        ),
      ];
      final before = await storeSnapshot();
      await SyncService.syncNow();
      expect(await storeSnapshot(), before);
      expect(HiveService.readScopedMeta()['syncStatus'], 'success');
      expect(HiveService.readTrackers().map((t) => t['id']).toSet(), {
        'local-tracker',
        'remote-tracker',
      });
      expect(remoteWrites(), isNotEmpty);
    },
  );

  test('T4 anahtar yok + yalnız çözülemeyen (bozuk) satır: korunur', () async {
    await seedLocalTracker();
    remoteRows = [
      {'id': 'broken-row', 'user_id': _user, 'record_type': 'tracker'},
    ];
    final before = await storeSnapshot();
    await SyncService.syncNow();
    expectProtected(before, await storeSnapshot());
  });

  test('T5 anahtar yok + yalnız tombstone: anahtar üretilmez', () async {
    // Karar: mezar taşı da "uzakta şifreli veri var" sayılır (en güvenli yol).
    await seedLocalTracker();
    remoteRows = [
      await foreignRow('tombstone', 'remote-tombstone', {
        'id': 'remote-tombstone',
        'entityType': 'tracker_entry',
        'deletedAtEpochMs': timestamp.millisecondsSinceEpoch,
        'deviceId': 'remote-device',
      }, tombstone: true),
    ];
    final before = await storeSnapshot();
    await SyncService.syncNow();
    expectProtected(before, await storeSnapshot());
  });

  // Pull hata yolu: sayfalama sırasında hata olursa pull fırlar, push'a hiç
  // gelinmez; anahtar üretimi zaten oraya ulaşmaz. Bu testler "pull hatası
  // sessizce boş liste sayılmaz" sözleşmesini sabitler. Pull hatasını yutan
  // bir mutasyon (boş liste döndürme) bilerek denenmedi; o durumda
  // remoteIds boş kalır ve T7 düşerdi (yorum, ölçülmedi).
  Map<String, dynamic> brokenRow(int n) => {
    'id': '30000000-0000-4000-8000-${n.toString().padLeft(12, '0')}',
    'user_id': _user,
    'record_type': 'tracker',
  };

  test(
    'T7 uzakta sayfa boyundan fazla satır, 2. sayfa 503: anahtar yok',
    () async {
      await seedLocalTracker();
      remoteRows = [for (var n = 1; n <= 201; n++) brokenRow(n)];
      failOnPage = 2;
      final before = await storeSnapshot();
      await SyncService.syncNow();
      expectProtected(before, await storeSnapshot(), code: kSyncErrServer);
      expect(pageReads, greaterThanOrEqualTo(2), reason: 'sayfalama koştu');
    },
  );

  test('T8 ilk sayfa isteği zaman aşımı: anahtar üretilmez', () async {
    await seedLocalTracker();
    remoteRows = [await remoteTrackerRow()];
    failOnPage = 1;
    failWithTimeout = true;
    final before = await storeSnapshot();
    await SyncService.syncNow();
    expectProtected(before, await storeSnapshot(), code: kSyncErrTimeout);
  });

  // L2-123: the server's own word on the root key of the account.
  String heldKeyName() => 'lifeos_sync_key_v1_$_user';
  String markerName() => 'lifeos_sync_key_active_version_$_user';

  test(
    'L2-123 R1 key kept without its marker, server empty: never replaced',
    () async {
      final bytes = List<int>.generate(32, (i) => (i * 5 + 9) % 256);
      useKeyStore({heldKeyName(): base64Encode(bytes)});
      await seedLocalTracker();
      await SyncService.syncNow();
      final after = await storeSnapshot();
      expect(after[heldKeyName()], base64Encode(bytes), reason: 'same key');
      expect(after[markerName()], '1', reason: 'its marker comes back');
      expect(claims, hasLength(1));
      expect(claims.single['origin'], 'kept');
      expect(HiveService.readScopedMeta()['syncStatus'], 'success');
    },
  );

  test(
    'L2-123 R2 only a recovery wrapper on the server: no new root',
    () async {
      await seedLocalTracker();
      wrappers = [
        {'id': 'w1'},
      ];
      final before = await storeSnapshot();
      await SyncService.syncNow();
      expectProtected(before, await storeSnapshot());
      expect(claims, isEmpty);
    },
  );

  test(
    'L2-123 R3 another device claimed the root, server otherwise empty',
    () async {
      await seedLocalTracker();
      claims = [
        {
          'user_id': _user,
          'key_version': 1,
          'key_check_b64': 'other-device-check-other-device-check-0000',
          'origin': 'new',
        },
      ];
      final before = await storeSnapshot();
      await SyncService.syncNow();
      expectProtected(before, await storeSnapshot());
      expect(claims, hasLength(1));
    },
  );

  test(
    'L2-123 R4 the answer to the claim is lost: the next start keeps that key',
    () async {
      await seedLocalTracker();
      loseClaimAnswer = true;
      await SyncService.syncNow();
      var store = await storeSnapshot();
      expect(store.containsKey(markerName()), isFalse, reason: 'not active');
      expect(store.containsKey(heldKeyName()), isFalse);
      final pending = store['lifeos_sync_key_pending_v1_$_user'];
      expect(pending, isNotNull, reason: 'kept for the next start');
      expect(
        requests.where(
          (r) =>
              r.method != 'GET' &&
              r.url.pathSegments.last != 'sync_root_claims',
        ),
        isEmpty,
        reason: 'nothing encrypted with a key the server has not accepted',
      );
      expect(HiveService.readScopedMeta()['syncStatus'], 'error');

      offline = false;
      await SyncService.syncNow();
      store = await storeSnapshot();
      expect(
        store[heldKeyName()],
        pending,
        reason: 'the claimed key, no other',
      );
      expect(store[markerName()], '1');
      expect(store.containsKey('lifeos_sync_key_pending_v1_$_user'), isFalse);
      expect(claims, hasLength(1));
      expect(HiveService.readScopedMeta()['syncStatus'], 'success');
    },
  );

  test(
    'L2-123 R5 signed out and in again: the same key, no second claim',
    () async {
      await seedLocalTracker();
      await SyncService.syncNow();
      final first = await storeSnapshot();
      expect(first[markerName()], '1');
      expect(claims, hasLength(1));

      await client.auth.signOut();
      ScopeService.setCurrentUserId(null);
      await authAs(_user);
      ScopeService.setCurrentUserId(_user);
      requests.clear();
      await SyncService.syncNow();
      final second = await storeSnapshot();
      expect(second[heldKeyName()], first[heldKeyName()]);
      expect(claims, hasLength(1));
      // L2-124: one look at the newest root, so that a root made on another
      // device is never written past; no claim is sent again.
      expect(
        requests
            .where((r) => r.url.pathSegments.last == 'sync_root_claims')
            .map((r) => r.method),
        ['GET'],
        reason: 'a confirmed key needs no new answer of the server',
      );
      expect(HiveService.readScopedMeta()['syncStatus'], 'success');
    },
  );

  test(
    'L2-123 R6 signed in again on a device whose keys were removed: pairing',
    () async {
      await seedLocalTracker();
      await SyncService.syncNow();
      expect(claims, hasLength(1));
      // The keys are gone (account data erased on this device); the server
      // still holds the claim and the records.
      useKeyStore(const {});
      final before = await storeSnapshot();
      requests.clear();
      await SyncService.syncNow();
      expect(await storeSnapshot(), before, reason: 'no key made');
      expect(remoteWrites(), isEmpty);
      expect(claims, hasLength(1));
      expect(
        HiveService.readScopedMeta()['lastSyncError'],
        kSyncErrNeedsPairing,
      );
    },
  );

  test('T6 idempotent: ardışık iki deneme aynı sonuç, depo değişmez', () async {
    await seedLocalTracker();
    remoteRows = [await remoteTrackerRow()];
    final before = await storeSnapshot();
    await SyncService.syncNow();
    final firstMeta = Map.of(HiveService.readScopedMeta());
    expectProtected(before, await storeSnapshot());
    await SyncService.syncNow();
    expectProtected(before, await storeSnapshot());
    expect(HiveService.readScopedMeta()['syncStatus'], firstMeta['syncStatus']);
    expect(
      HiveService.readScopedMeta()['lastSyncError'],
      firstMeta['lastSyncError'],
    );
  });
}
