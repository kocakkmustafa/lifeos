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
    failOnPage = null;
    failWithTimeout = false;
    client = SupabaseClient(
      'https://lifeos-sync-fixture.invalid',
      'fixture-publishable-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient((request) async {
        requests.add(request);
        final table = request.url.pathSegments.last;
        if (request.method != 'GET') {
          return reply(request, request.method == 'PATCH' ? [] : []);
        }
        if (table == kEncryptedSyncTable) {
          final q = request.url.queryParameters;
          final id = q['id'];
          if (id != null && id.startsWith('eq.')) return reply(request, null);
          final after = id != null && id.startsWith('gt.')
              ? id.substring(3)
              : null;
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
          final sorted = [
            for (final row in remoteRows)
              if (after == null || (row['id'] as String).compareTo(after) > 0)
                row,
          ]..sort((a, b) => (a['id'] as String).compareTo(b['id'] as String));
          return reply(request, sorted.take(limit).toList());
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
    String code = kSyncErrCrypto,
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
