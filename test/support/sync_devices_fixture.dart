// Devices of one invented account that sync over one server in memory, through
// the real SyncService and real Hive boxes. The server keeps the version rule
// of `encrypted_sync_records`; it is no evidence about a real server.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_ce/hive.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lifeos/core/crypto/sync_envelope.dart';
import 'package:lifeos/core/crypto/sync_key_service.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/sync_record_format.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'encrypted_sync_server.dart';

typedef Json = Map<String, dynamic>;

class SyncMemoryServer {
  final tables = <String, Map<String, Json>>{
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
  Future<http.Response?> Function(http.Request request)? answer;

  /// Told of every answer, for a test that counts what was read.
  void Function(http.Request request, http.Response response)? onAnswer;

  /// The most rows of one answer, whatever a request asks for.
  int? pageLimit;

  Map<String, Json> get rows => tables[kEncryptedSyncTable]!;

  /// Room of the account, in records that are not deleted and in characters of
  /// all; a record may be [maxLength] characters long. The rule of migration
  /// 20261224840000.
  int? maxRecords;
  int? maxTotal;
  int? maxLength;

  int get liveRecords =>
      rows.values.where((r) => r['deleted_at'] == null).length;

  http.Response? _noRoom(http.Request r, Json? before, Json next) {
    int length(Json row) => '${row['ciphertext_b64']}'.length;
    final longest = maxLength, most = maxRecords, room = maxTotal;
    final total =
        rows.values.fold(0, (sum, row) => sum + length(row)) +
        length(next) -
        (before == null ? 0 : length(before));
    final grows = before == null || length(next) > length(before);
    if (next['deleted_at'] != null || !grows) return null;
    String? details;
    if (longest != null && length(next) > longest) {
      details = 'record_bytes=${length(next)} limit=$longest';
    } else if ((most != null && before == null && liveRecords + 1 > most) ||
        (room != null && total > room)) {
      details = 'records=$liveRecords/$most deletions=0 bytes=$total/$room';
    }
    if (details == null) return null;
    return reply(r, {
      'code': 'PT413',
      'message': 'sync_quota_exceeded',
      'details': details,
    }, 413);
  }

  void put(Json row, {String table = kEncryptedSyncTable}) {
    final number = row['generation'] ?? row['key_version'];
    final key = '${row['id'] ?? '${row['user_id']}:$number'}';
    tables[table]![key] = table == kEncryptedSyncTable
        ? _numbers.stored(row, before: rows[key])
        : row;
  }

  static http.Response reply(
    http.Request r,
    Object? body, [
    int status = 200,
  ]) => http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json'},
    request: r,
  );

  static http.Response refuse(http.Request r, String code, int status) =>
      reply(r, {'code': code, 'message': 'synthetic refusal'}, status);

  Future<http.Response> send(http.Request r) async {
    requests.add(r);
    final response = await answer?.call(r) ?? _serve(r);
    onAnswer?.call(r, response);
    return response;
  }

  http.Response _serve(http.Request r) {
    final table = r.url.pathSegments.last;
    if (r.url.path.endsWith('/rpc/erase_sync_records')) {
      ((jsonDecode(r.body) as Map)['ids'] as List).forEach(rows.remove);
      return reply(r, true);
    }
    final stored = tables[table];
    if (stored == null) throw StateError('no such endpoint: ${r.url.path}');
    final query = r.url.queryParameters;
    bool matches(Json row) => query.entries.every((f) {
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
        'lt' when actual is num => actual < num.parse(text),
        'in' => RegExp('[^(),"]+').allMatches(text).any((m) => m[0] == actual),
        _ => throw StateError('unsupported filter: $f'),
      };
    });
    switch (r.method) {
      case 'GET':
        final order = (query['order'] ?? 'id').split('.');
        final column = order.first;
        final down = order.contains('desc');
        final found = stored.values.where(matches).toList()
          ..sort((x, y) {
            final a = (down ? y : x)[column], b = (down ? x : y)[column];
            return a is num && b is num ? a.compareTo(b) : '$a'.compareTo('$b');
          });
        final asked = int.tryParse(query['limit'] ?? '');
        final most = pageLimit;
        final limit = most != null && (asked ?? most) >= most ? most : asked;
        final page = limit == null ? found : found.take(limit).toList();
        final one = (r.headers['accept'] ?? '').contains('pgrst.object');
        return reply(r, one ? page.firstOrNull : page);
      case 'POST':
        if (newRowsOf(r) case final rows?) {
          final (:stored, :refusal) = storeNewRows(
            rows,
            into: tables[table]!,
            put: (row) => put(row, table: table),
            refuse: (row) => _noRoom(r, null, row),
          );
          return refusal ?? reply(r, stored, 201);
        }
        final row = Json.from(jsonDecode(r.body) as Map);
        if (stored.containsKey(row['id'])) return refuse(r, '23505', 409);
        if (table == kEncryptedSyncTable) {
          if (_noRoom(r, null, row) case final no?) return no;
        }
        put(row, table: table);
        return reply(r, [row], 201);
      case 'PATCH':
        final next = Json.from(jsonDecode(r.body) as Map);
        final found = stored.values.where(matches).toList();
        if (found.any((row) => !_numbers.accepts(row, next))) {
          return refuse(r, 'PT409', 409);
        }
        if (table == kEncryptedSyncTable) {
          for (final row in found) {
            if (_noRoom(r, row, {...row, ...next}) case final no?) return no;
          }
        }
        for (final row in found) {
          put({...row, ...next}, table: table);
        }
        return reply(r, [for (final row in found) stored[row['id']]]);
      case 'DELETE' when table == 'sync_recovery_wrappers':
        stored.removeWhere((_, row) => matches(row));
        return reply(r, const <Json>[]);
    }
    throw StateError('unsupported method: ${r.method}');
  }
}

class SyncDevicesFixture {
  static const account = 'synthetic-account-a';

  final server = SyncMemoryServer();
  late final Directory _root;
  late final SupabaseClient _client;
  final _known = <String>{};
  late String device;

  static final _cipher = HiveAesCipher(
    List.generate(32, (i) => (i * 19 + 5) % 256),
  );
  static final _key = List<int>.generate(32, (i) => (i * 7 + 1) % 256);

  Future<void> start(String firstDevice, {bool anonymous = false}) async {
    SyncService.debugCloudSyncAvailableOverride = true;
    _root = await Directory.systemTemp.createTemp('lifeos_sync_devices_');
    EncryptedBoxOpener.debugCipherProvider = () async => _cipher;
    _client = SupabaseClient(
      'https://lifeos-sync-devices.invalid',
      'synthetic-publishable-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient(server.send),
    );
    String encode(Object value) =>
        base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
    final exp =
        DateTime.now().add(const Duration(hours: 2)).millisecondsSinceEpoch ~/
        1000;
    await _client.auth.recoverSession(
      jsonEncode(
        Session(
          accessToken:
              '${encode({'alg': 'HS256'})}.'
              '${encode({'sub': account, 'exp': exp})}.synthetic',
          refreshToken: 'synthetic-refresh',
          tokenType: 'bearer',
          user: User(
            id: account,
            appMetadata: const {},
            userMetadata: const {},
            isAnonymous: anonymous,
            aud: 'authenticated',
            createdAt: '2026-01-01T00:00:00Z',
          ),
        ).toJson(),
      ),
    );
    SyncService.clientForTesting = _client;
    await use(firstDevice);
  }

  /// Closes the open device and opens [name] with its own boxes. [withKey]: it
  /// holds the root of the account.
  Future<void> use(String name, {bool withKey = true}) async {
    SyncService.stopBackground();
    await Hive.close();
    device = name;
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': name,
      if (withKey) ...{
        'lifeos_sync_key_active_version_$account': '1',
        'lifeos_sync_key_v1_$account': base64Encode(_key),
      },
    });
    SyncKeyService.setStorage(const FlutterSecureStorage());
    DeviceIdService.debugResetCacheForTesting();
    final folder = await Directory('${_root.path}/$name').create();
    await HiveService.initForTesting(folder.path, cipher: _cipher);
    ScopeService.setCurrentUserId(account);
    if (_known.add(name)) {
      await HiveService.updateScopedMeta({
        'syncEnabled': true,
        'syncStatus': 'idle',
        'lastSyncAtEpochMs': 0,
        'encryptedSyncEnabled': true,
      });
    }
  }

  Future<void> stop() async {
    SyncService.stopBackground();
    SyncService.clientForTesting = null;
    SyncService.debugCloudSyncAvailableOverride = null;
    await _client.dispose();
    ScopeService.setCurrentUserId(null);
    DeviceIdService.debugResetCacheForTesting();
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    if (await _root.exists()) await _root.delete(recursive: true);
  }

  Json get meta => HiveService.readScopedMeta();
  Object? get status => meta['syncStatus'];

  /// The row another device would store for [payload].
  static Future<Json> seal(
    String kind,
    Json payload, {
    int format = 1,
    String author = 'other-device',
    DateTime? deletedAt,
  }) async {
    final at = payload['updatedAtEpochMs'] ?? payload['deletedAtEpochMs'];
    final row = await EncryptedSyncRowCodec.toRow(
      // As an app writes it: every field of the model, the empty ones too.
      payload: {
        ...const {'tracker', 'entry', 'plan'}.contains(kind)
            ? SyncRecordFormat.wireOf(kind, payload)
            : payload,
        'deviceId': author,
      },
      key: await SyncKeyService.getKeyForVersion(account, 1),
      context: SyncRecordContext(
        userId: account,
        recordType: kind,
        id: payload['id'] as String,
        schemaVersion: format,
        keyVersion: 1,
        updatedAt: DateTime.fromMillisecondsSinceEpoch(at as int, isUtc: true),
      ),
      deviceId: author,
    );
    return {
      ...row,
      if (deletedAt != null) 'deleted_at': deletedAt.toUtc().toIso8601String(),
    };
  }

  Future<Json> payloadOf(String id) async =>
      (await EncryptedSyncRowCodec.fromRow(
        row: server.rows[id]!,
        keyResolver: SyncKeyService.getKeyForVersion,
      )).payload;
}

Json syncTracker(
  String id, {
  required int at,
  required String device,
  String title = 'Water',
}) => {
  'id': id,
  'title': title,
  'valueType': 'number',
  'isArchived': false,
  'deviceId': device,
  'createdAtEpochMs': at - 1000,
  'updatedAtEpochMs': at,
};

Json syncEntry(
  String id, {
  required int at,
  required String device,
  required String tracker,
  String? note,
  num? value = 1,
}) => {
  'id': id,
  'trackerId': tracker,
  'occurredAtEpochMs': at,
  'entryDateEpochMs': at,
  'valueNum': value,
  'note': note,
  'deviceId': device,
  'createdAtEpochMs': at - 1000,
  'updatedAtEpochMs': at,
  'isDeleted': false,
};

Json syncPlan(
  String id, {
  required int at,
  required String device,
  required String tracker,
  String title = 'Morning',
}) => {
  'id': id,
  'trackerId': tracker,
  'cadence': 'daily',
  'title': title,
  'body': null,
  'deviceId': device,
  'createdAtEpochMs': at - 1000,
  'updatedAtEpochMs': at,
};
