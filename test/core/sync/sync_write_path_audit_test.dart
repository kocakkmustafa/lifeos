// LIFE-046 + LIFE-096 · senkron yazım yolu denetimi: bulut eşitleme bayrağı
// AÇIKKEN kayıtlar hangi tabloya, şifreli mi yazılıyor? Gerçek SyncService +
// Hive; ağ yalnız bellek içi bir MockClient'tır (canlı Supabase kanıtı DEĞİL,
// yalnız istemcinin hangi uç noktaya hangi yöntemle yazdığını ölçer). Sentetik
// hesap, geçici Hive.
//
// Üç durum ölçülür:
//   A) yayın derlemesi (ENABLE_CLOUD_SYNC tanımsız)  → `syncNow` ağa istek atmaz
//   B) bayrak açık, şifreli yol KAPALI → düz yol kodda KAPALI (LIFE-096):
//      düz `trackers` / `tracker_entries` tablolarına yazım 0, ağa istek yok,
//      eşitleme sessiz "başarı" yerine hata durumuna düşer
//      (LIFE-046 bulgusu: bu durum önceden düz tablolara şifresiz yazıyordu)
//   C) bayrak açık, şifreli yol AÇIK (yalnız testte açılabilir)     → düz
//      tablolara yazım 0; yazılan `encrypted_sync_records` gövdesinde düz metin yok
import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lifeos/core/crypto/sync_key_service.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/supabase_dtos.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/sync_error_code.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../support/encrypted_sync_server.dart';

const _host = 'lifeos-write-path-audit.invalid';
const _user = 'synthetic-audit-account';
const _device = 'synthetic-audit-device';
const _tracker = '30000000-0000-4000-8000-000000000001';
const _trackerTitle = 'AUDIT-GIZLI-TAKIPCI-BASLIGI';
const _entryNote = 'AUDIT-GIZLI-KAYIT-NOTU';

const _plainTables = {'trackers', 'tracker_entries'};

/// Bellek içi REST sahtesi: yalnız istekleri kaydeder, eklemeleri saklar.
class _RecordingRest {
  final requests = <http.Request>[];
  final foreign = <http.Request>[];
  final tables = <String, Map<String, Map<String, dynamic>>>{
    'trackers': {},
    'tracker_entries': {},
    'tracker_erasure_markers': {},
    kEncryptedSyncTable: {},
    // L2-123: the one root key claim of the account and the wrappers the root
    // gate reads before the first encrypted write.
    'sync_root_claims': {},
    'sync_recovery_wrappers': {},
  };

  Iterable<http.Request> writesTo(Set<String> tables) => requests.where(
    (r) => r.method != 'GET' && tables.contains(r.url.pathSegments.last),
  );

  http.Response _reply(
    http.Request request,
    Object? body, {
    int status = 200,
  }) => http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json'},
    request: request,
  );

  /// Doluysa her istek bu iletiyle `SocketException` fırlatır (hata yolu).
  String? failWith;

  Future<http.Response> send(http.Request request) async {
    if (failWith != null) throw SocketException(failWith!);
    // SyncService'in genel catch'i istisnaları yuttuğu için burada expect atmak
    // sızıntıyı gizler: yabancı ana makine istekleri toplanır, tearDown'da denetlenir.
    if (request.url.host != _host) foreign.add(request);
    requests.add(request);
    final table = request.url.pathSegments.last;
    if (!tables.containsKey(table)) {
      throw StateError('Beklenmeyen uç nokta: ${request.url.path}');
    }
    final query = request.url.queryParameters;
    if (request.method == 'GET') {
      var rows = tables[table]!.values.map((r) => Map<String, dynamic>.from(r));
      final id = query['id'];
      if (id != null && id.startsWith('eq.')) {
        rows = rows.where((r) => r['id'] == id.substring(3));
      } else if (id != null && id.startsWith('gt.')) {
        rows = rows.where(
          (r) => (r['id'] as String).compareTo(id.substring(3)) > 0,
        );
      }
      if (table == kEncryptedSyncTable) {
        rows = afterChange(numbered(rows.toList()), query);
      }
      final list = rows.toList()
        ..sort(
          (a, b) => '${a['id'] ?? ''}'.compareTo('${b['id'] ?? ''}'),
        );
      if ((request.headers['accept'] ?? '').contains('vnd.pgrst.object+json')) {
        return _reply(request, list.isEmpty ? null : list.single);
      }
      return _reply(request, list);
    }
    if (request.method == 'POST') {
      final decoded = jsonDecode(request.body);
      final rows = (decoded is List ? decoded : [decoded])
          .map((raw) => Map<String, dynamic>.from(raw as Map))
          .toList();
      for (final row in rows) {
        final key = row['id'] ?? '${row['user_id']}:${row['key_version']}';
        tables[table]![key as String] = row;
      }
      return http.Response('', 201, request: request);
    }
    // PATCH / DELETE: kaydedildi, eşleşen satır yok.
    return _reply(request, <Object>[]);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  late SupabaseClient client;
  late _RecordingRest rest;
  final cipher = HiveAesCipher(List.generate(32, (i) => (i * 17 + 3) % 256));
  final keyBytes = List<int>.generate(32, (i) => (i * 5 + 9) % 256);

  Future<void> authAs(String id) async {
    String encode(Object value) =>
        base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
    final token =
        '${encode({'alg': 'HS256'})}.'
        '${encode({'sub': id, 'exp': DateTime.now().add(const Duration(hours: 2)).millisecondsSinceEpoch ~/ 1000})}.'
        'synthetic-signature';
    await client.auth.recoverSession(
      jsonEncode(
        Session(
          accessToken: token,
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

  /// Yerelde bir takipçi ve bir kayıt yazar; eşitleme AÇILMADAN (zamanlayıcı
  /// kendiliğinden vurmasın diye), sonra tercihi açar.
  Future<void> seedLocalAndEnable({required bool encryptedPath}) async {
    final now = DateTime.now();
    final tracker = TrackerDto.fromRow({
      'id': _tracker,
      'user_id': _user,
      'title': _trackerTitle,
      'value_type': 'number',
      'device_id': _device,
      'created_at': now.subtract(const Duration(minutes: 5)).toIso8601String(),
      'updated_at': now.subtract(const Duration(minutes: 5)).toIso8601String(),
    }).toLocal();
    await HiveService.writeTracker(_tracker, tracker.toMap());
    await TrackerEntryWriter.addEntryWithId(
      trackerId: _tracker,
      occurredAt: now,
      valueNum: 42,
      note: _entryNote,
    );
    SyncService.stopBackground();
    await HiveService.updateScopedMeta({
      'syncEnabled': true,
      'encryptedSyncEnabled': encryptedPath,
    });
  }

  setUp(() async {
    directory = await Directory.systemTemp.createTemp(
      'lifeos_write_path_audit_',
    );
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': _device,
      'lifeos_sync_key_active_version_$_user': '1',
      'lifeos_sync_key_v1_$_user': base64Encode(keyBytes),
    });
    SyncKeyService.setStorage(const FlutterSecureStorage());
    DeviceIdService.debugResetCacheForTesting();
    await HiveService.initForTesting(directory.path, cipher: cipher);
    ScopeService.setCurrentUserId(_user);
    await HiveService.updateScopedMeta({
      'syncEnabled': false,
      'syncStatus': 'idle',
      'lastSyncAtEpochMs': 0,
      'encryptedSyncEnabled': false,
    });
    rest = _RecordingRest();
    client = SupabaseClient(
      'https://$_host',
      'synthetic-publishable-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient(rest.send),
    );
    await authAs(_user);
    SyncService.clientForTesting = client;
  });

  tearDown(() async {
    expect(rest.foreign, isEmpty, reason: 'istek enjekte istemciden çıkmamalı');
    SyncService.stopBackground();
    SyncService.clientForTesting = null;
    SyncService.debugCloudSyncAvailableOverride = null;
    await client.dispose();
    ScopeService.setCurrentUserId(null);
    DeviceIdService.debugResetCacheForTesting();
    await Hive.close();
    if (await directory.exists()) await directory.delete(recursive: true);
  });

  // Kapsam: yalnız `SyncService.syncNow` yolu. `TrackerErasureService` (silme
  // eşitlemesi) bayrağa bağlı değildir ve oturum açıksa kendi okuma/RPC isteğini
  // atabilir; bu test onu ÖLÇMEZ (rapor: LIFE-046, "Doğrulamadığım").
  // Varsayılan derleme sabitine dayanır: `--dart-define=ENABLE_CLOUD_SYNC=true`
  // ile koşulursa kırılır (cloud_sync_release_off_test aynı varsayımı yapar).
  test(
    'A · yayın derlemesi (bayrak kapalı): syncNow ağa istek atmaz',
    () async {
      SyncService.debugCloudSyncAvailableOverride =
          null; // = kCloudSyncAvailable
      await seedLocalAndEnable(encryptedPath: false);
      await SyncService.syncNow();
      expect(rest.requests, isEmpty);
    },
  );

  test(
    'B · bayrak açık + şifreli yol kapalı → düz yol kapalı: yazım 0, istek 0, '
    'durum hata',
    () async {
      SyncService.debugCloudSyncAvailableOverride = true;
      await seedLocalAndEnable(encryptedPath: false);
      await SyncService.syncNow();

      expect(
        rest.writesTo(_plainTables),
        isEmpty,
        reason: 'düz tablolara yazım kodda kapalı olmalı',
      );
      expect(rest.writesTo({kEncryptedSyncTable}), isEmpty);
      expect(
        rest.requests,
        isEmpty,
        reason: 'şifreli yol açık değilken ağa hiç gidilmez (okuma dahil)',
      );
      // Sessiz başarı yok: durum hata, ileti sabit ve içerik taşımaz.
      final meta = HiveService.readScopedMeta();
      expect(meta['syncStatus'], 'error');
      expect(meta['lastSyncError'], kSyncErrPlainPathClosed);
      expect(meta['lastSyncError'], isNot(contains(_trackerTitle)));
    },
  );

  // YENİ-10 dilim 5 (a): hata iletisi düz `app_meta`ya ham yazılmaz; yalnız kod.
  test('D · eşitleme hatası: syncLogs ve lastSyncError yalnız kod taşır, ham '
      'ileti app_meta baytlarında yok', () async {
    const probe = 'SYNC_ERR_PROBE_YENI10E';
    SyncService.debugCloudSyncAvailableOverride = true;
    await seedLocalAndEnable(encryptedPath: true);
    rest.failWith = probe;
    await SyncService.syncNow();

    final meta = HiveService.readScopedMeta();
    expect(meta['syncStatus'], 'error');
    // Tür sahte istemciden geçerken değişebilir; sözleşme: sabit kümeden kod.
    final code = meta['lastSyncError'] as String;
    expect(kSyncErrorCodes, contains(code));
    final errors = HiveService.readSyncLogs().where(
      (l) => l['status'] == 'error',
    );
    expect(errors, isNotEmpty);
    for (final log in errors) {
      expect(log['code'], code);
      expect(log.containsKey('message'), isFalse);
    }
    await Hive.close();
    final raw = File('${directory.path}/app_meta.hive').readAsBytesSync();
    expect(utf8.decode(raw, allowMalformed: true), isNot(contains(probe)));
    // Okuma yanlış pozitif vermesin: kod gerçekten diskte.
    expect(utf8.decode(raw, allowMalformed: true), contains(code));
  });

  test('C · bayrak açık + şifreli yol açık → düz tablolara yazım 0; şifreli '
      'gövdede düz metin yok', () async {
    SyncService.debugCloudSyncAvailableOverride = true;
    await seedLocalAndEnable(encryptedPath: true);
    await SyncService.syncNow();

    expect(
      rest.writesTo(_plainTables),
      isEmpty,
      reason: 'şifreli yol açıkken düz tablolara yazım olmamalı',
    );
    final encrypted = rest.writesTo({kEncryptedSyncTable}).toList();
    expect(encrypted, isNotEmpty, reason: 'kayıtlar şifreli tabloya gitmeli');
    // Hem takipçi hem kayıt gitti ve satırlar gerçekten zarf taşıyor (düz metin
    // aramasının boş geçmesini engeller).
    final rows = [
      for (final r in encrypted)
        ...(jsonDecode(r.body) is List
            ? (jsonDecode(r.body) as List)
            : [jsonDecode(r.body)]),
    ].cast<Map<String, dynamic>>();
    expect(rows.map((r) => r['record_type']).toSet(), {'tracker', 'entry'});
    for (final row in rows) {
      expect(row['ciphertext_b64'], isA<String>());
      expect(row['nonce_b64'], isA<String>());
    }
    final bodies = encrypted.map((r) => r.body).join('\n');
    expect(bodies, isNot(contains(_trackerTitle)));
    expect(bodies, isNot(contains(_entryNote)));
  });
}
