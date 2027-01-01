// Correctness regressions for history continuity. No baseline/expect-fix mode.
// Real SyncService/Hive/TrackerEntryWriter; synthetic accounts and temporary
// encrypted Hive only. The REST transport below is an in-memory contract fake,
// not evidence of live Supabase, RLS, device, or provider behavior.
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
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/supabase_dtos.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/backup_models.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/resync_backup_store.dart';
import 'package:lifeos/core/sync/encrypted_pull_place.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/service_pause.dart';
import 'package:lifeos/core/sync/sync_offline_guard.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../support/encrypted_sync_server.dart';

const _host = 'lifeos-history-continuity.invalid';
const _a = 'synthetic-account-a';
const _b = 'synthetic-account-b';
const _tracker = '10000000-0000-4000-8000-000000000001';
const _device = 'synthetic-device';
const _internalFields = {
  'localSyncPending',
  'localSyncCreated',
  'localSyncCreateAttempted',
};

String _id(int n) => '20000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';
DateTime _day(DateTime value) => DateTime(value.year, value.month, value.day);

Map<String, dynamic> _copy(Map<String, dynamic> row) =>
    Map<String, dynamic>.from(jsonDecode(jsonEncode(row)) as Map);

Object? _canonical(Object? value) {
  if (value is Map) {
    final keys = value.keys.map((key) => key.toString()).toList()..sort();
    return {for (final key in keys) key: _canonical(value[key])};
  }
  if (value is List) return value.map(_canonical).toList();
  return value;
}

bool _same(Object? a, Object? b) {
  if (a is num && b is num) return a == b;
  return jsonEncode(_canonical(a)) == jsonEncode(_canonical(b));
}

/// Applies the actual client's filters to independent remote state. Full-row
/// PATCH/DELETE CAS is conditional: a concurrent update makes select('id') empty.
/// POST insert has a genuine 23505 path; only explicit merge-duplicates upserts
/// may replace an existing row. Hooks run at the HTTP await before evaluation.
class _MemoryRest {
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
  final requests = <http.Request>[];
  final reads = <({String table, Map<String, String> query, int count})>[];
  final writes = <({String method, String table, int matched})>[];
  int? rowCap;
  String? failMethod;
  String? failTable;
  // Sunucu kotası (PT413 sync_quota_exceeded): şifreli tabloya yazan POST/PATCH
  // reddedilir, okumalar geçer. Sözleşme: docs/CLOUD_SYNC_QUOTA_POLICY.md §3.
  bool quotaExceeded = false;
  // L2-223: the server stop switch for sync; every request of the account
  // is refused the way PostgREST answers the policy sync_stop.
  bool servicePaused = false;

  /// The server itself refuses the next replacement (PT409).
  bool refuseNextVersion = false;
  String? commitThenDeleteAndLoseResponseFor;
  Future<void> Function(http.Request request)? beforeRequest;

  Map<String, Map<String, dynamic>> get entries => tables['tracker_entries']!;

  /// LIFE-096: yazım yalnız şifreli tabloya gider; kimlik varlığı buradan okunur.
  Set<String> get encryptedIds => tables[kEncryptedSyncTable]!.keys.toSet();

  final _numbers = SyncServerNumbers();

  void put(String table, Map<String, dynamic> row) {
    final key =
        (row['id'] ?? '${row['user_id']}:${row['key_version']}') as String;
    final before = tables[table]![key];
    tables[table]![key] = table == kEncryptedSyncTable
        ? _numbers.stored(_copy(row), before: before)
        : _copy(row);
  }

  bool isCollection(http.Request request, String table) =>
      request.method == 'GET' &&
      request.url.pathSegments.last == table &&
      !(request.url.queryParameters['id'] ?? '').startsWith('eq.');

  /// LIFE-096: şifreli tabloya giden, [recordType] türünde satır taşıyan POST.
  bool isEncryptedPostOf(http.Request request, String recordType) {
    if (request.method != 'POST' ||
        request.url.pathSegments.last != kEncryptedSyncTable) {
      return false;
    }
    final decoded = jsonDecode(request.body);
    return (decoded is List ? decoded : [decoded]).any(
      (row) => (row as Map)['record_type'] == recordType,
    );
  }

  bool isEntryLookup(http.Request request, String id) =>
      request.method == 'GET' &&
      request.url.pathSegments.last == 'tracker_entries' &&
      request.url.queryParameters['id'] == 'eq.$id';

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

  bool _matches(Map<String, dynamic> row, Map<String, String> query) {
    const controls = {'select', 'order', 'limit', 'offset', 'on_conflict'};
    for (final filter in query.entries) {
      if (controls.contains(filter.key)) continue;
      final separator = filter.value.indexOf('.');
      if (separator < 0) throw StateError('Malformed fake filter: $filter');
      final op = filter.value.substring(0, separator);
      final text = filter.value.substring(separator + 1);
      final actual = row[filter.key];
      if (op == 'is') {
        if (text != 'null') throw StateError('Unsupported is filter: $filter');
        if (actual != null) return false;
        continue;
      }
      if (actual == null) return false;
      Object? expected = text;
      if (actual is num || actual is bool || actual is Map || actual is List) {
        expected = jsonDecode(text);
      }
      int comparison;
      if (filter.key.endsWith('_at')) {
        comparison = DateTime.parse(
          actual.toString(),
        ).compareTo(DateTime.parse(text));
      } else if (actual is num && expected is num) {
        comparison = actual.compareTo(expected);
      } else if (actual is Map || actual is List || actual is bool) {
        comparison = _same(actual, expected) ? 0 : 1;
      } else {
        comparison = actual.toString().compareTo(expected.toString());
      }
      final accepted = switch (op) {
        'eq' => comparison == 0,
        'gt' => comparison > 0,
        'gte' => comparison >= 0,
        'lt' => comparison < 0,
        'lte' => comparison <= 0,
        _ => throw StateError('Unsupported fake operator: $op'),
      };
      if (!accepted) return false;
    }
    return true;
  }

  List<Map<String, dynamic>> _project(
    List<Map<String, dynamic>> rows,
    String? select,
  ) {
    if (select == null || select == '*') return rows.map(_copy).toList();
    final columns = select.split(',');
    return rows
        .map((row) => {for (final column in columns) column: row[column]})
        .toList();
  }

  Future<http.Response> send(http.Request request) async {
    expect(request.url.scheme, 'https');
    expect(
      request.url.host,
      _host,
      reason: 'Every request must stay inside the injected MockClient',
    );
    requests.add(request);
    await beforeRequest?.call(request);
    final table = request.url.pathSegments.last;
    if (!tables.containsKey(table)) {
      throw StateError('Unsupported fake endpoint: ${request.url.path}');
    }
    // Like the policy sync_stop: a read that meets no row of the account
    // answers nothing; one that meets a row, and every write, is refused.
    if (servicePaused &&
        (request.method != 'GET' ||
            tables[table]!.values.any(
              (row) => _matches(row, request.url.queryParameters),
            ))) {
      return _reply(request, {
        'code': 'PT423',
        'message': 'service_paused',
        'details': null,
        'hint': 'sync',
      }, status: 423);
    }
    if (request.method == failMethod && table == failTable) {
      return _reply(request, {
        'message': 'synthetic transport failure',
      }, status: 500);
    }
    if (refuseNextVersion && request.method == 'PATCH') {
      refuseNextVersion = false;
      return _reply(request, {
        'code': 'PT409',
        'message': 'encrypted sync version conflict',
      }, status: 409);
    }
    if (quotaExceeded &&
        table == kEncryptedSyncTable &&
        (request.method == 'POST' || request.method == 'PATCH')) {
      return _reply(request, {
        'code': 'PT413',
        'message': 'sync_quota_exceeded',
        'details': 'records=5/4 bytes=250/1000',
      }, status: 413);
    }
    final query = request.url.queryParameters;
    if (request.method == 'GET') {
      var rows = tables[table]!.values
          .where((row) => _matches(row, query))
          .map(_copy)
          .toList();
      final ordering = query['order'];
      if (ordering != null) {
        rows.sort((a, b) {
          for (final term in ordering.split(',')) {
            final parts = term.split('.');
            final column = parts.first;
            final left = a[column];
            final right = b[column];
            var comparison = left is num && right is num
                ? left.compareTo(right)
                : (left?.toString() ?? '').compareTo(right?.toString() ?? '');
            if (parts.contains('desc')) comparison = -comparison;
            if (comparison != 0) return comparison;
          }
          return 0;
        });
      }
      rows = rows.skip(int.tryParse(query['offset'] ?? '') ?? 0).toList();
      final limit = int.tryParse(query['limit'] ?? '');
      if (limit != null) rows = rows.take(limit).toList();
      if (rowCap != null) rows = rows.take(rowCap!).toList();
      reads.add((table: table, query: Map.of(query), count: rows.length));
      final projected = _project(rows, query['select']);
      if ((request.headers['accept'] ?? '').contains('vnd.pgrst.object+json')) {
        if (projected.length > 1) {
          return _reply(request, {
            'code': 'PGRST116',
            'message': 'multiple rows',
          }, status: 406);
        }
        return _reply(request, projected.isEmpty ? null : projected.single);
      }
      return _reply(request, projected);
    }
    if (request.method == 'POST') {
      final decoded = jsonDecode(request.body);
      final rows = (decoded is List ? decoded : [decoded])
          .map((raw) => Map<String, dynamic>.from(raw as Map))
          .toList();
      final mayReplace = (request.headers['prefer'] ?? '').contains(
        'resolution=merge-duplicates',
      );
      if (!mayReplace &&
          rows.any((row) => tables[table]!.containsKey(row['id']))) {
        return _reply(request, {
          'code': '23505',
          'message': 'synthetic duplicate',
        }, status: 409);
      }
      for (final row in rows) {
        put(table, row);
      }
      writes.add((method: request.method, table: table, matched: rows.length));
      if (table == 'tracker_entries' &&
          rows.any((row) => row['id'] == commitThenDeleteAndLoseResponseFor)) {
        // Simulate an INSERT that committed, another device physically deleting
        // it, and the original writer receiving no successful acknowledgment.
        // A later absent GET cannot authorize recreating the same record ID.
        entries.remove(commitThenDeleteAndLoseResponseFor);
        return _reply(request, {
          'message': 'synthetic lost insert response',
        }, status: 500);
      }
      return _reply(request, _project(rows, query['select']));
    }
    if (request.method == 'PATCH' || request.method == 'DELETE') {
      if (!(query['id'] ?? '').startsWith('eq.') ||
          !(query['user_id'] ?? '').startsWith('eq.')) {
        throw StateError('Unbounded or ownerless fake mutation refused');
      }
      final matched = tables[table]!.values
          .where((row) => _matches(row, query))
          .map(_copy)
          .toList();
      if (request.method == 'PATCH') {
        final replacement = Map<String, dynamic>.from(
          jsonDecode(request.body) as Map,
        );
        if (table == kEncryptedSyncTable &&
            matched.any((row) => !_numbers.accepts(row, replacement))) {
          return _reply(request, {
            'code': 'PT409',
            'message': 'encrypted sync version conflict',
          }, status: 409);
        }
        for (final row in matched) {
          put(table, {...row, ...replacement});
        }
      } else {
        for (final row in matched) {
          tables[table]!.remove(row['id']);
        }
      }
      writes.add((
        method: request.method,
        table: table,
        matched: matched.length,
      ));
      return _reply(request, _project(matched, query['select']));
    }
    throw StateError('Unsupported fake method: ${request.method}');
  }
}

void main() {
  // Senkron motoru testleri: yayında kapalı olan bulut senkronu burada açık.
  setUpAll(() => SyncService.debugCloudSyncAvailableOverride = true);
  tearDownAll(() => SyncService.debugCloudSyncAvailableOverride = null);
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  late SupabaseClient client;
  late _MemoryRest rest;
  late DateTime now;
  late DateTime startedDay;
  var callbacks = 0;
  final cipher = HiveAesCipher(List.generate(32, (i) => (i * 19 + 5) % 256));
  final keyBytes = List<int>.generate(32, (i) => (i * 7 + 1) % 256);
  void onChanged() => callbacks++;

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

  Map<String, dynamic> remoteEntry(
    int n, {
    DateTime? occurred,
    DateTime? updated,
    String user = _a,
    double? value,
    String? note,
  }) {
    final occurrence = occurred ?? _day(now);
    final version = updated ?? now.subtract(const Duration(minutes: 1));
    return {
      'id': _id(n),
      'user_id': user,
      'tracker_id': _tracker,
      'occurred_at': occurrence.toIso8601String(),
      'entry_date': _day(occurrence).toIso8601String(),
      'value_num': value ?? n.toDouble(),
      'value_bool': null,
      'value_text': null,
      'note': note ?? 'synthetic record $n',
      'meta': null,
      'device_id': _device,
      'created_at': version.toIso8601String(),
      'updated_at': version.toIso8601String(),
    };
  }

  Future<void> seedLocal(
    int n, {
    DateTime? occurred,
    DateTime? updated,
    bool pending = true,
    bool created = true,
    double? value,
    String? note,
  }) async {
    final entry = TrackerEntryDto.fromRow(
      remoteEntry(
        n,
        occurred: occurred,
        updated: updated,
        value: value,
        note: note,
      ),
    ).toLocal();
    await HiveService.writeTrackerEntry(
      entry.id,
      entry.toMap(),
      pendingSync: pending,
      locallyCreated: created,
    );
  }

  Future<void> updateWithWriter(String id, {double value = 77}) async {
    final existing = TrackerEntry.fromMap(HiveService.readEntry(id)!);
    await TrackerEntryWriter.updateEntry(
      id: id,
      trackerId: existing.trackerId,
      occurredAt: existing.occurredAt,
      valueNum: value,
      note: existing.note,
      meta: existing.meta,
      createdAtEpochMs: existing.createdAtEpochMs,
    );
    SyncService.stopBackground();
  }

  Future<Map<String, dynamic>> encryptedRow(
    String type,
    Map<String, dynamic> payload, {
    String author = 'author-device',
  }) async {
    return EncryptedSyncRowCodec.toRow(
      payload: payload,
      key: await SyncKeyService.getKeyForVersion(_a, 1),
      context: SyncRecordContext(
        userId: _a,
        recordType: type,
        id: payload['id'] as String,
        schemaVersion: 1,
        keyVersion: 1,
        updatedAt: DateTime.fromMillisecondsSinceEpoch(
          payload['updatedAtEpochMs'] as int,
          isUtc: true,
        ),
      ),
      deviceId: author,
    );
  }

  /// LIFE-096: şifreli tablodaki satırın çözülmüş yükü (sunucuya giden gerçek
  /// içerik); yalnız satırın varlığını değil, DEĞERİNİ ölçmek için.
  Future<Map<String, dynamic>> remotePayload(String id) async {
    final row = rest.tables[kEncryptedSyncTable]![id];
    expect(row, isNotNull, reason: 'encrypted row missing for $id');
    final decoded = await EncryptedSyncRowCodec.fromRow(
      row: row!,
      keyResolver: SyncKeyService.getKeyForVersion,
    );
    return decoded.payload;
  }

  Future<void> reopen() async {
    SyncService.stopBackground();
    await Hive.close();
    DeviceIdService.debugResetCacheForTesting();
    await HiveService.initForTesting(directory.path, cipher: cipher);
  }

  Set<String> localIds() => HiveService.readTrackerEntries()
      .map((row) => row['id'] as String)
      .toSet();
  String syncContext() => jsonEncode({
    'meta': HiveService.readScopedMeta(),
    'localEntryCount': localIds().length,
    'recentRequests': rest.requests.reversed
        .take(6)
        .map(
          (request) => {
            'method': request.method,
            'path': request.url.path,
            'query': request.url.queryParameters,
          },
        )
        .toList(),
  });
  int cursor() => HiveService.readScopedMeta()['lastSyncAtEpochMs'] as int;
  Future<void> setCursor(int value) =>
      HiveService.updateScopedMeta({'lastSyncAtEpochMs': value});

  Future<void> expectExport(Set<String> ids) async {
    final exported = await HiveService.exportBackupMap();
    final entries = (exported['data'] as Map)['entries'] as List;
    expect(entries.map((row) => (row as Map)['id']).toSet(), ids);
    for (final row in entries.cast<Map>()) {
      expect(
        row.keys.toSet().intersection(_internalFields),
        isEmpty,
        reason: 'Outbox metadata is local, not portable user content',
      );
    }
  }

  setUp(() async {
    now = DateTime.now();
    startedDay = _day(now);
    directory = await Directory.systemTemp.createTemp(
      'lifeos_history_continuity_',
    );
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': _device,
      'lifeos_sync_key_active_version_$_a': '1',
      'lifeos_sync_key_v1_$_a': base64Encode(keyBytes),
    });
    SyncKeyService.setStorage(const FlutterSecureStorage());
    DeviceIdService.debugResetCacheForTesting();
    DeviceIdService.debugBeforeHivePersist = null;
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting(directory.path, cipher: cipher);
    for (final id in [_a, _b, null]) {
      ScopeService.setCurrentUserId(id);
      await HiveService.updateScopedMeta({
        'syncEnabled': true,
        'syncStatus': 'idle',
        'lastSyncAtEpochMs': 0,
        // LIFE-096: düz yazım yolu kapalı; eşitleme yalnız şifreli yolla koşar.
        'encryptedSyncEnabled': true,
      });
    }
    rest = _MemoryRest();
    client = SupabaseClient(
      'https://$_host',
      'synthetic-publishable-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient(rest.send),
    );
    await authAs(_a);
    SyncService.clientForTesting = client;
    callbacks = 0;
    SyncService.setOnDataChanged(onChanged);
    final tracker = TrackerDto.fromRow({
      'id': _tracker,
      'user_id': _a,
      'title': 'Synthetic tracker',
      'value_type': 'number',
      'device_id': _device,
      'created_at': now.subtract(const Duration(minutes: 5)).toIso8601String(),
      'updated_at': now.subtract(const Duration(minutes: 5)).toIso8601String(),
    }).toLocal();
    await HiveService.writeTracker(_tracker, tracker.toMap());
    rest.put(
      'trackers',
      TrackerDto.toRow(userId: _a, deviceId: _device, local: tracker),
    );
  });

  tearDown(() async {
    SyncService.stopBackground();
    SyncService.removeOnDataChanged(onChanged);
    SyncService.clientForTesting = null;
    await client.dispose();
    ScopeService.setCurrentUserId(null);
    DeviceIdService.debugResetCacheForTesting();
    DeviceIdService.debugBeforeHivePersist = null;
    HiveService.debugBackupExportDirectory = null;
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    if (await directory.exists()) await directory.delete(recursive: true);
  });

  test(
    'P01 keeps 7/30/31/60/90 day history after sync, offline, reopen and export',
    () async {
      final ids = {
        for (final age in [7, 30, 31, 60, 90]) _id(age),
      };
      for (final age in [7, 30, 31, 60, 90]) {
        await seedLocal(age, occurred: _day(now.subtract(Duration(days: age))));
      }
      await SyncService.syncNow();
      expect(
        HiveService.readScopedMeta()['syncStatus'],
        'success',
        reason: syncContext(),
      );
      expect(localIds(), ids);
      // Tam küme: beş girdi + takipçi; ne eksik ne fazla yazım.
      expect(rest.encryptedIds, {...ids, _tracker});
      for (final age in [7, 30, 31, 60, 90]) {
        expect((await remotePayload(_id(age)))['valueNum'], age);
      }
      expect(rest.requests.where((r) => r.method == 'DELETE'), isEmpty);
      await expectExport(ids);
      await SyncService.setEnabled(false);
      final requests = rest.requests.length;
      await SyncService.syncNow();
      expect(rest.requests.length, requests);
      await reopen();
      expect(localIds(), ids);
      await expectExport(ids);

      // LO-K01 restore leg: export -> clean scope -> restore -> same IDs and
      // count, still offline, and again after a reopen.
      HiveService.debugBackupExportDirectory = directory.path;
      final backup = await HiveService.exportBackupJson();
      await HiveService.clearScopeData(_a);
      expect(localIds(), isEmpty, reason: 'clean scope before restore');
      await HiveService.restoreBackupFromJson(
        backup,
        mode: RestoreMode.replace,
      );
      expect(localIds(), ids);
      expect(HiveService.readTrackerEntries(), hasLength(ids.length));
      await expectExport(ids);
      expect(rest.requests.length, requests, reason: 'restore stays offline');
      await reopen();
      expect(localIds(), ids);
      expect(
        _day(DateTime.now()),
        startedDay,
        reason: 'This real-clock regression must not cross local midnight',
      );
    },
  );

  test(
    'P03 editing a 90 day event preserves its original occurrence and export',
    () async {
      final occurrence = _day(now.subtract(const Duration(days: 90)));
      await seedLocal(90, occurred: occurrence);
      await updateWithWriter(_id(90), value: 199);
      await SyncService.syncNow();
      expect(
        TrackerEntry.fromMap(HiveService.readEntry(_id(90))!).entryDate,
        occurrence,
      );
      // Sunucuya giden değer düzenlenmiş değerdir ve özgün oluş günü korunur.
      final remote = await remotePayload(_id(90));
      expect(remote['valueNum'], 199);
      expect(
        TrackerEntry.fromMap(remote).entryDate,
        occurrence,
        reason: 'uploaded payload keeps the original occurrence day',
      );
      await reopen();
      expect(HiveService.readEntry(_id(90))!['valueNum'], 199);
      await expectExport({_id(90)});
    },
  );

  test(
    'P04 disabled sync persists a pending actual-writer create across reopen',
    () async {
      await SyncService.setEnabled(false);
      final id = await TrackerEntryWriter.addEntryWithId(
        trackerId: _tracker,
        occurredAt: _day(now.subtract(const Duration(days: 60))),
        valueNum: 77,
      );
      SyncService.stopBackground();
      expect(HiveService.readEntry(id)!['localSyncPending'], isTrue);
      expect(HiveService.readEntry(id)!['localSyncCreated'], isTrue);
      await SyncService.syncNow();
      expect(rest.requests, isEmpty);
      await reopen();
      expect(HiveService.readEntry(id)!['localSyncPending'], isTrue);
      await expectExport({id});
      await SyncService.setEnabled(true);
      await SyncService.syncNow();
      expect(rest.encryptedIds, contains(id));
      expect(HiveService.readEntry(id)!['localSyncPending'], isNot(true));
    },
  );

  for (final (count, cap) in [(5, 3), (1001, 1000)]) {
    test(
      'C02 retrieves all $count equal-time records with synthetic cap $cap',
      () async {
        rest.rowCap = cap;
        final authored = now.subtract(const Duration(days: 90));
        await setCursor(now.millisecondsSinceEpoch);
        for (var n = 1; n <= count; n++) {
          rest.put('tracker_entries', remoteEntry(n, updated: authored));
        }
        rest.put(
          'tracker_entries',
          remoteEntry(count + 1, user: _b, updated: authored),
        );
        await SyncService.syncNow();
        expect(
          HiveService.readScopedMeta()['syncStatus'],
          'success',
          reason: syncContext(),
        );
        expect(localIds(), {for (var n = 1; n <= count; n++) _id(n)});
        final pages = rest.reads
            .where(
              (read) =>
                  read.table == 'tracker_entries' &&
                  !(read.query['id'] ?? '').startsWith('eq.'),
            )
            .toList();
        expect(
          pages.last.count,
          0,
          reason: 'Only an empty page ends a full pass',
        );
        expect(pages.length, greaterThan(2));
        for (final page in pages) {
          expect(page.query['user_id'], 'eq.$_a');
          expect(page.query['order'], 'id.asc.nullslast');
          expect(page.query['limit'], '200');
          expect(page.query.containsKey('updated_at'), isFalse);
        }
        if (cap == 3) expect(pages.first.count, 3);
        // cap=1000 exceeds the client's requested 200. This is a mock contract,
        // not a measurement of the production provider's configured row cap.
        await SyncService.syncNow();
        expect(localIds().length, count);
        expect(rest.entries[_id(count + 1)]!['user_id'], _b);
      },
      timeout: const Timeout(Duration(minutes: 2)),
    );
  }

  test(
    'C06 old remote arrival after a completed collection appears next full run',
    () async {
      await seedLocal(100);
      var inserted = false;
      rest.beforeRequest = (request) async {
        if (!inserted &&
            request.method == 'POST' &&
            request.url.pathSegments.last == kEncryptedSyncTable) {
          inserted = true;
          rest.put(
            'tracker_entries',
            remoteEntry(101, updated: now.subtract(const Duration(days: 60))),
          );
        }
      };
      await SyncService.syncNow();
      expect(inserted, isTrue);
      expect(HiveService.readEntry(_id(101)), isNull);
      await SyncService.syncNow();
      expect(HiveService.readEntry(_id(101)), isNotNull);
      expect(
        HiveService.readScopedMeta()['syncStatus'],
        'success',
        reason: syncContext(),
      );
    },
  );

  test(
    'C09 completed wall-clock cursor never hides older or equal arrivals',
    () async {
      await SyncService.syncNow();
      final completed = cursor();
      for (final (n, delta) in [(120, -60000), (121, 0), (122, 1)]) {
        rest.put(
          'tracker_entries',
          remoteEntry(
            n,
            updated: DateTime.fromMillisecondsSinceEpoch(completed + delta),
          ),
        );
      }
      await SyncService.syncNow();
      expect(localIds(), {_id(120), _id(121), _id(122)}, reason: syncContext());
      expect(
        HiveService.readScopedMeta()['syncStatus'],
        'success',
        reason: syncContext(),
      );
    },
  );

  test(
    'failed pull preserves pending outbound content through reopen and retry',
    () async {
      await seedLocal(
        180,
        occurred: _day(now.subtract(const Duration(days: 90))),
      );
      rest.failMethod = 'GET';
      rest.failTable = 'trackers';
      await SyncService.syncNow();
      expect(HiveService.readScopedMeta()['syncStatus'], 'error');
      expect(rest.encryptedIds.contains(_id(180)), isFalse);
      expect(HiveService.readEntry(_id(180))!['localSyncPending'], isTrue);
      await reopen();
      expect(HiveService.readEntry(_id(180))!['localSyncCreated'], isTrue);
      await expectExport({_id(180)});
      rest.failMethod = null;
      rest.failTable = null;
      await SyncService.syncNow();
      expect(rest.encryptedIds.contains(_id(180)), isTrue);
      expect(HiveService.readEntry(_id(180))!['localSyncPending'], isNot(true));
    },
  );

  test(
    'local-only intent is absent from plain DTO and backup before upload',
    () async {
      await seedLocal(200);
      final raw = HiveService.readEntry(_id(200))!;
      expect(raw['localSyncPending'], isTrue);
      final dto = TrackerEntryDto.toRow(
        userId: _a,
        deviceId: _device,
        local: TrackerEntry.fromMap(raw),
      );
      expect(dto.keys.toSet().intersection(_internalFields), isEmpty);
      expect(jsonEncode(dto), isNot(contains('localSync')));
      await expectExport({_id(200)});
      // An ordinary maintenance rewrite must preserve an existing outbox intent.
      await HiveService.writeTrackerEntry(_id(200), {
        ...raw,
        'note': 'maintenance',
      });
      expect(HiveService.readEntry(_id(200))!['localSyncPending'], isTrue);
      expect(HiveService.readEntry(_id(200))!['localSyncCreated'], isTrue);
    },
  );

  int encryptedWriteRequests() => rest.requests
      .where(
        (r) =>
            r.url.pathSegments.last == kEncryptedSyncTable &&
            (r.method == 'POST' || r.method == 'PATCH'),
      )
      .length;

  test('Q01 server quota (PT413) gives a distinct status, no retry, '
      'local data intact', () async {
    await HiveService.updateScopedMeta({'encryptedSyncEnabled': true});
    await seedLocal(300);
    rest.quotaExceeded = true;
    await SyncService.syncNow();
    final meta = HiveService.readScopedMeta();
    expect(meta['syncStatus'], 'quota_exceeded', reason: syncContext());
    expect(meta['lastSyncError'], 'sync_quota_exceeded');
    expect(
      encryptedWriteRequests(),
      1,
      reason: 'A quota refusal is not transient: no automatic retry',
    );
    expect(rest.tables[kEncryptedSyncTable]!.containsKey(_id(300)), isFalse);
    expect(localIds(), contains(_id(300)), reason: 'No local data loss');
    expect(
      HiveService.readEntry(_id(300))!['localSyncPending'],
      isTrue,
      reason: 'The unsynced record stays queued for a later upload',
    );
    expect(SyncService.isQuotaBlocked, isTrue);
  });

  test('Q02 a full account is not asked again at once; "sync now" asks and '
      'recovers once there is room', () async {
    await HiveService.updateScopedMeta({'encryptedSyncEnabled': true});
    await seedLocal(301);
    rest.quotaExceeded = true;
    await SyncService.syncNow();
    expect(encryptedWriteRequests(), 1);

    await SyncService.syncNow();
    expect(encryptedWriteRequests(), 1, reason: 'the record waits');
    expect(HiveService.readScopedMeta()['syncStatus'], 'quota_exceeded');

    rest.quotaExceeded = false;
    await SyncService.syncNow(manual: true);
    expect(
      HiveService.readScopedMeta()['syncStatus'],
      'success',
      reason: syncContext(),
    );
    expect(rest.tables[kEncryptedSyncTable]!.containsKey(_id(301)), isTrue);
    expect(SyncService.isQuotaBlocked, isFalse);
  });

  test('Q05 a run that fails for another reason does not hide that the account '
      'is full', () async {
    await HiveService.updateScopedMeta({'encryptedSyncEnabled': true});
    await seedLocal(304);
    rest.quotaExceeded = true;
    await SyncService.syncNow();
    expect(SyncService.isQuotaBlocked, isTrue);

    rest.quotaExceeded = false;
    rest.failMethod = 'POST';
    rest.failTable = kEncryptedSyncTable;
    await SyncService.syncNow(manual: true);
    expect(HiveService.readScopedMeta()['syncStatus'], 'error');
    expect(SyncService.isQuotaBlocked, isTrue);

    rest.failMethod = null;
    rest.failTable = null;
    await SyncService.syncNow(manual: true);
    expect(HiveService.readScopedMeta()['syncStatus'], 'success');
    expect(SyncService.isQuotaBlocked, isFalse);
  });

  test('P01 stopped on the server (L2-223): its own status, no retry, local '
      'data and queued writes intact', () async {
    await HiveService.updateScopedMeta({'encryptedSyncEnabled': true});
    await seedLocal(310);
    final before = rest.requests.length;
    rest.servicePaused = true;
    await SyncService.syncNow();
    final meta = HiveService.readScopedMeta();
    expect(meta['syncStatus'], 'service_paused', reason: syncContext());
    expect(meta['lastSyncError'], 'server');
    final asked = rest.requests.length - before;
    expect(
      asked,
      inInclusiveRange(1, 6),
      reason: 'A stopped server is asked one run long, not retried at once',
    );
    expect(
      rest.requests.skip(before).where((r) => r.method != 'GET'),
      isEmpty,
      reason: 'Nothing is written while stopped',
    );
    expect(localIds(), contains(_id(310)), reason: 'No local data loss');
    expect(
      HiveService.readEntry(_id(310))!['localSyncPending'],
      isTrue,
      reason: 'The unsynced record stays queued for a later upload',
    );
    expect(servicePauseActive(), isTrue);
    expect(SyncService.isQuotaBlocked, isFalse);
  });

  test('P02 automatic sync waits while stopped; manual sync asks again and '
      'goes on once the switch is back', () async {
    await HiveService.updateScopedMeta({'encryptedSyncEnabled': true});
    await seedLocal(311);
    rest.servicePaused = true;
    await SyncService.syncNow();
    final pausedRequests = rest.requests.length;

    await SyncService.syncNow();
    await SyncService.scheduleSync(delay: Duration.zero);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(
      rest.requests.length,
      pausedRequests,
      reason: 'No endless repeat against a stopped server',
    );

    await SyncService.syncNow(manual: true);
    expect(rest.requests.length, greaterThan(pausedRequests));
    expect(HiveService.readScopedMeta()['syncStatus'], 'service_paused');

    rest.servicePaused = false;
    await SyncService.syncNow(manual: true);
    expect(
      HiveService.readScopedMeta()['syncStatus'],
      'success',
      reason: syncContext(),
    );
    expect(rest.tables[kEncryptedSyncTable]!.containsKey(_id(311)), isTrue);
    expect(servicePauseActive(), isFalse);
  });

  test('P03 automatic sync asks again after the pause window', () async {
    await HiveService.updateScopedMeta({'encryptedSyncEnabled': true});
    await seedLocal(312);
    rest.servicePaused = true;
    await SyncService.syncNow();
    expect(servicePauseActive(), isTrue);
    await HiveService.updateScopedMeta({
      'syncServicePausedAtEpochMs': DateTime.now()
          .subtract(kServicePauseWindow + const Duration(minutes: 1))
          .millisecondsSinceEpoch,
    });
    expect(servicePauseActive(), isFalse);
    rest.servicePaused = false;
    await SyncService.syncNow();
    expect(
      HiveService.readScopedMeta()['syncStatus'],
      'success',
      reason: syncContext(),
    );
  });

  test('P11 resync while stopped keeps the device and waits quietly', () async {
    await HiveService.updateScopedMeta({'encryptedSyncEnabled': true});
    await seedLocal(313);
    await SyncService.syncNow();
    expect(HiveService.readScopedMeta()['syncStatus'], 'success');
    rest.servicePaused = true;
    final before = localIds();
    final result = await SyncService.resync();
    expect(result, isNull);
    expect(
      HiveService.readScopedMeta()['syncStatus'],
      kSyncStatusServicePaused,
      reason: syncContext(),
    );
    expect(servicePauseActive(), isTrue);
    expect(localIds(), containsAll(before));
  });

  test('Q04 a transient server error is not mistaken for quota', () async {
    await HiveService.updateScopedMeta({'encryptedSyncEnabled': true});
    await seedLocal(303);
    rest.failMethod = 'POST';
    rest.failTable = kEncryptedSyncTable;
    await SyncService.syncNow();
    expect(HiveService.readScopedMeta()['syncStatus'], 'error');
    expect(SyncService.isQuotaBlocked, isFalse);
    expect(
      servicePauseActive(),
      isFalse,
      reason: 'Another 5xx is not the stop switch (L2-223)',
    );
  });

  test(
    'real encrypted push excludes local-only intent from decrypted payload',
    () async {
      await HiveService.updateScopedMeta({'encryptedSyncEnabled': true});
      await seedLocal(210);
      await SyncService.syncNow();
      expect(
        HiveService.readScopedMeta()['syncStatus'],
        'success',
        reason: syncContext(),
      );
      final row = rest.tables[kEncryptedSyncTable]![_id(210)];
      expect(row, isNotNull);
      final decoded = await EncryptedSyncRowCodec.fromRow(
        row: row!,
        keyResolver: SyncKeyService.getKeyForVersion,
      );
      expect(decoded.payload['valueNum'], 210);
      expect(
        decoded.payload.keys.toSet().intersection(_internalFields),
        isEmpty,
      );
      expect(jsonEncode(decoded.payload), isNot(contains('localSync')));
      expect(rest.entries.containsKey(_id(210)), isFalse);
      await expectExport({_id(210)});
    },
  );

  test(
    'two encrypted syncs retain historical tracker/entry/plan author identity',
    () async {
      await HiveService.updateScopedMeta({'encryptedSyncEnabled': true});
      const author = 'author-device';
      expect(
        author.compareTo(_device),
        lessThan(0),
        reason:
            'Republishing with this running device would change version order',
      );
      final authored = now.subtract(const Duration(days: 90));
      final tracker = TrackerDto.fromRow({
        'id': _id(300),
        'user_id': _a,
        'title': 'Historical remote tracker',
        'value_type': 'number',
        'device_id': author,
        'created_at': authored.toIso8601String(),
        'updated_at': authored.toIso8601String(),
      }).toLocal();
      // The encrypted tracker wire format excludes these device-local settings.
      final trackerPayload = tracker.toMap()
        ..remove('pinnedRank')
        ..remove('targetValue')
        ..remove('targetDirection')
        ..remove('aggregation');
      final entryRow = remoteEntry(301, updated: authored)
        ..['tracker_id'] = tracker.id
        ..['device_id'] = author;
      final entry = TrackerEntryDto.fromRow(entryRow).toLocal();
      final plan = TrackerPlan(
        id: _id(302),
        trackerId: tracker.id,
        cadence: PlanCadence.weekly,
        title: 'Historical remote plan',
        body: 'Synthetic historical body',
        deviceId: author,
        createdAtEpochMs: authored.millisecondsSinceEpoch,
        updatedAtEpochMs: authored.millisecondsSinceEpoch,
      );
      final payloads = <String, Map<String, dynamic>>{
        tracker.id: trackerPayload,
        entry.id: entry.toMap(),
        plan.id: plan.toMap(),
      };
      final types = {tracker.id: 'tracker', entry.id: 'entry', plan.id: 'plan'};
      final originals = <String, Map<String, dynamic>>{};
      for (final id in payloads.keys) {
        final row = await encryptedRow(
          types[id]!,
          payloads[id]!,
          author: author,
        );
        rest.put(kEncryptedSyncTable, row);
        originals[id] = _copy(rest.tables[kEncryptedSyncTable]![id]!);
      }
      await setCursor(now.millisecondsSinceEpoch);
      expect(HiveService.readTracker(tracker.id), isNull);
      expect(HiveService.readEntry(entry.id), isNull);
      expect(HiveService.readTrackerPlan(plan.id), isNull);

      for (var run = 0; run < 2; run++) {
        await SyncService.syncNow();
        expect(
          HiveService.readScopedMeta()['syncStatus'],
          'success',
          reason:
              'Unchanged historical authors must not produce false CAS skips',
        );
        expect(HiveService.readTracker(tracker.id)!['deviceId'], author);
        expect(HiveService.readEntry(entry.id)!['deviceId'], author);
        expect(
          HiveService.readTrackerPlan(plan.id)!['deviceId'],
          author,
          reason: 'Full encrypted pull must hydrate a previously absent plan',
        );
        for (final id in payloads.keys) {
          final stored = rest.tables[kEncryptedSyncTable]![id]!;
          expect(
            stored,
            equals(originals[id]),
            reason:
                'A reading device must not republish unchanged author metadata',
          );
          final decoded = await EncryptedSyncRowCodec.fromRow(
            row: stored,
            keyResolver: SyncKeyService.getKeyForVersion,
          );
          expect(decoded.meta.deviceId, author);
          expect(decoded.payload, equals(payloads[id]));
          expect(decoded.payload['deviceId'], author);
        }
      }
      expect(
        rest.requests.where(
          (request) =>
              request.method == 'PATCH' &&
              request.url.pathSegments.last == kEncryptedSyncTable &&
              payloads.keys.any(
                (id) => request.url.queryParameters['id'] == 'eq.$id',
              ),
        ),
        isEmpty,
        reason: 'Unchanged imported history requires no replacement CAS',
      );
      expect(callbacks, 2);
    },
  );

  test(
    'unreadable encrypted row retains healthy progress but prevents success',
    () async {
      await HiveService.updateScopedMeta({'encryptedSyncEnabled': true});
      rest.rowCap = 1;
      final authored = now.subtract(const Duration(days: 90));
      final healthyPayload = TrackerEntryDto.fromRow(
        remoteEntry(310, updated: authored)..['device_id'] = 'author-device',
      ).toLocal().toMap();
      final repairPayload = TrackerEntryDto.fromRow(
        remoteEntry(311, updated: authored)..['device_id'] = 'author-device',
      ).toLocal().toMap();
      rest.put(
        kEncryptedSyncTable,
        await encryptedRow('entry', healthyPayload),
      );
      final repaired = await encryptedRow('entry', repairPayload);
      final unreadable = _copy(repaired)..['ciphertext_b64'] = 'not-base64***';
      rest.put(kEncryptedSyncTable, unreadable);
      final stored = _copy(rest.tables[kEncryptedSyncTable]![_id(311)]!);
      final previous = now.millisecondsSinceEpoch;
      await setCursor(previous);

      await SyncService.syncNow();
      expect(
        HiveService.readEntry(_id(310))!['valueNum'],
        310,
        reason:
            'A bad envelope must not discard the successfully decrypted row',
      );
      expect(HiveService.readEntry(_id(311)), isNull);
      expect(rest.tables[kEncryptedSyncTable]![_id(311)], equals(stored));
      expect(
        HiveService.readScopedMeta()['syncStatus'],
        'error',
        reason:
            'Partial encrypted read coverage must remain visible as incomplete',
      );
      expect(cursor(), previous);
      expect(callbacks, 0);
      await expectExport({_id(310)});

      // Synthetic remote repair only: no provider or real encrypted account.
      rest.put(kEncryptedSyncTable, repaired);
      await SyncService.syncNow();
      expect(
        HiveService.readScopedMeta()['syncStatus'],
        'success',
        reason: syncContext(),
      );
      expect(HiveService.readEntry(_id(310))!['deviceId'], 'author-device');
      expect(HiveService.readEntry(_id(311))!['valueNum'], 311);
      expect(HiveService.readEntry(_id(311))!['deviceId'], 'author-device');
      expect(callbacks, 1);
      await expectExport({_id(310), _id(311)});
    },
  );

  group('L2-129 pull in pages', () {
    /// Entries [ids], stored on the server in this order by another device.
    Future<void> serve(List<int> ids, {String? note, int agoDays = 90}) async {
      for (final id in ids) {
        final payload = TrackerEntryDto.fromRow(
          remoteEntry(id, updated: now.subtract(Duration(days: agoDays)))
            ..['device_id'] = 'author-device'
            ..['note'] = note,
        ).toLocal().toMap();
        rest.put(
          kEncryptedSyncTable,
          await encryptedRow('entry', payload, author: 'author-device'),
        );
      }
    }

    String? place(http.Request request) =>
        request.method == 'GET' &&
            request.url.pathSegments.last == kEncryptedSyncTable
        ? request.url.queryParameters['change_seq']
        : null;

    List<String> places() => [
      for (final request in rest.requests) ?place(request),
    ];

    Object? saved() => HiveService.readScopedMeta()[kEncryptedPullAfterMetaKey];

    List<Object?> toReview() => [
      for (final audit in HiveService.readConflictAudits())
        if (audit['needsReview'] == true) audit['entityId'],
    ];

    setUp(() async {
      await HiveService.updateScopedMeta({
        'encryptedSyncEnabled': true,
        'lastSyncAtEpochMs': 0,
      });
      rest.rowCap = 1;
    });

    /// The line drops when the reader asks for what follows [number].
    void dropAfter(int number) => rest.beforeRequest = (request) async {
      if (place(request) == 'gt.$number') {
        throw http.ClientException('synthetic drop');
      }
    };

    for (final restart in [false, true]) {
      test('interrupted between two pages, restart=$restart: goes on there, '
          'nothing is lost or applied twice', () async {
        // The order of the ids is the reverse of the order of the changes.
        await serve([404, 403, 402, 401]);
        dropAfter(2);
        await SyncService.syncNow();
        expect(HiveService.readScopedMeta()['syncStatus'], 'error');
        expect(saved(), 2);
        expect(HiveService.readEntry(_id(403)), isNotNull);
        expect(HiveService.readEntry(_id(402)), isNull);

        // Behind the reader: one row changes, one is new.
        await serve([404], note: 'changed', agoDays: 80);
        await serve([400]);
        if (restart) await reopen();
        rest.beforeRequest = null;
        rest.requests.clear();
        final written = <String>[];
        final watch = Hive.box<Map>(
          'lifeos_category_entries',
        ).watch().listen((event) => written.add(event.key.toString()));
        await SyncService.syncNow();
        await watch.cancel();

        expect(
          HiveService.readScopedMeta()['syncStatus'],
          'success',
          reason: syncContext(),
        );
        expect(places(), ['gt.2', 'gt.3', 'gt.4', 'gt.5', 'gt.6']);
        for (final id in [400, 401, 402, 403, 404]) {
          expect(HiveService.readEntry(_id(id)), isNotNull, reason: '$id');
        }
        expect(HiveService.readEntry(_id(404))!['note'], 'changed');
        expect(toReview(), isEmpty, reason: 'nobody edited here');
        for (final (id, times) in [(400, 1), (401, 1), (402, 1), (404, 1)]) {
          expect(
            written.where((key) => key.contains(_id(id))),
            hasLength(times),
            reason: '$id',
          );
        }
        expect(written.where((key) => key.contains(_id(403))), isEmpty);
        expect(saved(), isNull, reason: 'nothing is left to go on with');

        rest.requests.clear();
        await SyncService.syncNow();
        // The one row this device has sent itself, then nothing.
        expect(places(), ['gt.6', 'gt.7'], reason: 'only what is new');
        rest.requests.clear();
        await SyncService.syncNow();
        expect(places(), ['gt.7']);
        rest.requests.clear();
        await SyncService.syncNow(manual: true);
        expect(places().first, 'gt.0', reason: 'asked for by the person');
      });
    }

    test('a row changed or deleted while the pages are read arrives in its '
        'last version', () async {
      await serve([411, 412, 413]);
      var moved = false;
      rest.beforeRequest = (request) async {
        if (moved || place(request) != 'gt.2') return;
        moved = true;
        // Read already, and still ahead of the reader.
        await serve([411], note: 'changed', agoDays: 80);
        final deletedAt = now.millisecondsSinceEpoch;
        rest.put(kEncryptedSyncTable, {
          ...await encryptedRow('tombstone', {
            'id': _id(413),
            'entityType': 'entry',
            'deletedAtEpochMs': deletedAt,
            'updatedAtEpochMs': deletedAt,
            'deviceId': 'author-device',
          }),
          'deleted_at': DateTime.fromMillisecondsSinceEpoch(
            deletedAt,
            isUtc: true,
          ).toIso8601String(),
        });
      };
      await SyncService.syncNow();
      expect(moved, isTrue);
      expect(
        HiveService.readScopedMeta()['syncStatus'],
        'success',
        reason: syncContext(),
      );
      expect(places(), ['gt.0', 'gt.1', 'gt.2', 'gt.4', 'gt.5']);
      expect(HiveService.readEntry(_id(411))!['note'], 'changed');
      expect(toReview(), isEmpty, reason: 'nobody edited here');
      expect(HiveService.readEntry(_id(412)), isNotNull);
      expect(HiveService.readEntry(_id(413)), isNull);
    });

    test('an edit of this device between two pages is still shown as a '
        'conflict', () async {
      await serve([451, 452]);
      var moved = false;
      rest.beforeRequest = (request) async {
        if (moved || place(request) != 'gt.2') return;
        moved = true;
        await HiveService.writeTrackerEntry(_id(451), {
          ...HiveService.readEntry(_id(451))!,
          'note': 'mine',
          'updatedAtEpochMs': now
              .subtract(const Duration(days: 85))
              .millisecondsSinceEpoch,
        }, pendingSync: true);
        await serve([451], note: 'theirs', agoDays: 80);
      };
      await SyncService.syncNow();
      expect(moved, isTrue);
      expect(HiveService.readEntry(_id(451))!['note'], 'theirs');
      expect(toReview(), [_id(451)]);
    });

    test('an unreadable row is not left behind by an interruption', () async {
      await serve([421, 422, 423]);
      final whole = _copy(rest.tables[kEncryptedSyncTable]![_id(422)]!);
      rest.tables[kEncryptedSyncTable]![_id(422)] = _copy(whole)
        ..['ciphertext_b64'] = 'not-base64***';
      dropAfter(3);
      await SyncService.syncNow();
      expect(HiveService.readEntry(_id(423)), isNotNull);
      expect(saved(), 1, reason: 'the place stays before the unreadable row');

      rest.beforeRequest = null;
      rest.tables[kEncryptedSyncTable]![_id(422)] = whole;
      await SyncService.syncNow();
      expect(HiveService.readEntry(_id(422)), isNotNull);
      expect(saved(), isNull);
    });

    test('a pull that goes on in the middle takes no row it read before for '
        'one the server does not have', () async {
      await HiveService.updateScopedMeta({
        'lastSyncAtEpochMs': now
            .subtract(const Duration(days: 60))
            .millisecondsSinceEpoch,
        'syncRunAtEpochMs': now
            .subtract(const Duration(days: 60))
            .millisecondsSinceEpoch,
      });
      await serve([441, 442, 443]);
      dropAfter(2);
      await SyncService.syncNow();
      expect(saved(), 2);
      rest.beforeRequest = null;
      await SyncService.syncNow();
      expect(HiveService.readScopedMeta()['syncStatus'], 'success');
      expect(SyncService.heldResurrectionCount, isZero, reason: syncContext());
    });

    test('two devices write from one version: the loser stores nothing and '
        'keeps its own text', () async {
      await seedLocal(431);
      await SyncService.syncNow();
      final row = rest.tables[kEncryptedSyncTable]![_id(431)]!;
      expect(row['revision'], 1);

      final mine = {
        ...HiveService.readEntry(_id(431))!,
        'note': 'mine',
        'updatedAtEpochMs': DateTime.now().millisecondsSinceEpoch,
      };
      await HiveService.writeTrackerEntry(_id(431), mine);
      Map<String, dynamic>? other;
      rest.beforeRequest = (request) async {
        if (other != null || request.method != 'PATCH') return;
        // The other device stores first, with the same authored columns: only
        // the version of the server can tell the two apart.
        rest.put(kEncryptedSyncTable, _copy(row));
        other = _copy(rest.tables[kEncryptedSyncTable]![_id(431)]!);
      };
      final before = rest.writes.length;
      await SyncService.syncNow();
      expect(other, isNotNull);
      final patches = rest.writes
          .skip(before)
          .where((w) => w.method == 'PATCH')
          .toList();
      expect(patches.first.matched, 0, reason: 'the first write must lose');
      expect(HiveService.readEntry(_id(431))!['note'], 'mine');

      await SyncService.syncNow();
      final last = rest.tables[kEncryptedSyncTable]![_id(431)]!;
      expect(last['revision'], 3, reason: 'written once more, after reading');
      expect(HiveService.readScopedMeta()['syncStatus'], 'success');
    });

    test('the server refuses a version: the record is read again in the same '
        'run, the run does not fail', () async {
      await seedLocal(432);
      await SyncService.syncNow();
      await HiveService.writeTrackerEntry(_id(432), {
        ...HiveService.readEntry(_id(432))!,
        'note': 'mine',
        'updatedAtEpochMs': DateTime.now().millisecondsSinceEpoch,
      });
      rest
        ..refuseNextVersion = true
        ..requests.clear();
      await SyncService.syncNow();
      expect(rest.refuseNextVersion, isFalse);
      expect(
        places().where((at) => at == 'gt.0'),
        hasLength(1),
        reason: 'a conflict is an answer, not a fault that starts a new run',
      );
      expect(rest.tables[kEncryptedSyncTable]![_id(432)]!['revision'], 2);
      expect((await remotePayload(_id(432)))['note'], 'mine');
    });
  });

  // LIFE-096: eski C14, düz `tracker_entries` POST'una bağlıydı; hesap
  // izolasyonu sözleşmesi şifreli yazım yoluna taşındı (aynı iddialar).
  test(
    'C14 late A response cannot acknowledge B or change B content/status',
    () async {
      ScopeService.setCurrentUserId(_b);
      await seedLocal(
        220,
        occurred: _day(now.subtract(const Duration(days: 90))),
      );
      final bRows = _canonical(HiveService.readTrackerEntries());
      final bMeta = _canonical(HiveService.readScopedMeta());
      ScopeService.setCurrentUserId(_a);
      await seedLocal(221);
      final requested = Completer<void>();
      final release = Completer<void>();
      rest.beforeRequest = (request) async {
        // Kanca YALNIZ girdi (221) satırını taşıyan şifreli POST'ta durur: ilk
        // şifreli POST takipçinindir ve girdi onayı ancak bunda sınanır.
        if (rest.isEncryptedPostOf(request, 'entry')) {
          if (!requested.isCompleted) requested.complete();
          await release.future;
        }
      };
      final operation = SyncService.syncNow();
      try {
        await requested.future.timeout(const Duration(seconds: 5));
        await authAs(_b);
        final count = rest.requests.length;
        release.complete();
        await operation;
        expect(_canonical(HiveService.readTrackerEntries()), bRows);
        expect(_canonical(HiveService.readScopedMeta()), bMeta);
        expect(rest.requests.length, count);
        expect(callbacks, 0);
        ScopeService.setCurrentUserId(_a);
        // Pozitif kontrol: eski A isteği gerçekten gitti (sunucuda satır var);
        // yine de yerel onay yayımlanmadı.
        expect(rest.encryptedIds, contains(_id(221)));
        expect(
          HiveService.readEntry(_id(221))!['localSyncPending'],
          isTrue,
          reason: 'An obsolete A response cannot publish a local ack',
        );
      } finally {
        if (!release.isCompleted) release.complete();
        await operation;
      }
    },
  );

  // LIFE-096: düz yazım yoluna bağlı silinen uçuş-içi, silme ve CAS testlerinin
  // ŞİFRELİ yazım yolundaki karşılıkları (gözden geçiren AÇIK-1/2/3). Onay
  // (`_acknowledgeEntry`) ve yeniden deneme (`_completeSync`) iki yolda ortaktır;
  // burada şifreli POST/PATCH sırasında gelen eşzamanlı yazım ölçülür.
  group('encrypted push in-flight, delete and CAS contracts', () {
    Future<Map<String, dynamic>> remoteEncryptedEntry(
      int n, {
      required DateTime updated,
      double? value,
      String author = _device,
    }) async {
      final payload = TrackerEntryDto.fromRow(
        remoteEntry(n, updated: updated, value: value)..['device_id'] = author,
      ).toLocal().toMap();
      return encryptedRow('entry', payload, author: author);
    }

    for (final change in ['edit', 'delete']) {
      test('E1 same ID actual-writer $change during the INSERT POST is not '
          'acknowledged as the old row', () async {
        await seedLocal(140);
        var changed = false;
        rest.beforeRequest = (request) async {
          if (!changed && rest.isEncryptedPostOf(request, 'entry')) {
            changed = true;
            if (change == 'edit') {
              await updateWithWriter(_id(140), value: 991);
            } else {
              await TrackerEntryWriter.deleteEntry(_id(140));
              SyncService.stopBackground();
            }
          }
        };
        await SyncService.syncNow();
        expect(changed, isTrue);
        rest.beforeRequest = null;
        // TEK syncNow (iç yeniden deneme dahil) yakınsar: eski revizyon
        // onaylanmış sayılsaydı bekleyen bayrak inerdi, yeniden deneme hiç
        // gelmezdi ve sunucuda eski içerik kalırdı.
        final settled = await remotePayload(_id(140));
        expect(
          change == 'edit' ? settled['valueNum'] : settled['isDeleted'],
          change == 'edit' ? 991 : true,
          reason: syncContext(),
        );
        expect(
          HiveService.readEntry(_id(140))!['localSyncPending'],
          isNot(true),
        );
        await SyncService.syncNow();
        final local = HiveService.readEntry(_id(140))!;
        final remote = await remotePayload(_id(140));
        if (change == 'edit') {
          expect(local['valueNum'], 991);
          expect(remote['valueNum'], 991, reason: syncContext());
        } else {
          expect(local['isDeleted'], isTrue);
          expect(remote['isDeleted'], isTrue, reason: syncContext());
        }
        expect(local['localSyncPending'], isNot(true));
        await reopen();
        expect(
          HiveService.readEntry(_id(140))!['isDeleted'],
          change == 'delete',
        );
        await expectExport({_id(140)});
      });

      test(
        'E1 same ID actual-writer $change during PATCH is not acknowledged as '
        'the old row',
        () async {
          final authored = now.subtract(const Duration(days: 1));
          rest.put(
            kEncryptedSyncTable,
            await remoteEncryptedEntry(150, updated: authored),
          );
          await seedLocal(
            150,
            updated: authored,
            pending: false,
            created: false,
          );
          await updateWithWriter(_id(150), value: 88);
          var changed = false;
          rest.beforeRequest = (request) async {
            if (!changed &&
                request.method == 'PATCH' &&
                request.url.pathSegments.last == kEncryptedSyncTable &&
                request.url.queryParameters['id'] == 'eq.${_id(150)}') {
              changed = true;
              if (change == 'edit') {
                await updateWithWriter(_id(150), value: 992);
              } else {
                await TrackerEntryWriter.deleteEntry(_id(150));
                SyncService.stopBackground();
              }
            }
          };
          await SyncService.syncNow();
          expect(changed, isTrue);
          rest.beforeRequest = null;
          // Tek syncNow yakınsar (bkz. INSERT varyantı).
          final settled = await remotePayload(_id(150));
          expect(
            change == 'edit' ? settled['valueNum'] : settled['isDeleted'],
            change == 'edit' ? 992 : true,
            reason: syncContext(),
          );
          expect(
            HiveService.readEntry(_id(150))!['localSyncPending'],
            isNot(true),
          );
          await SyncService.syncNow();
          final local = HiveService.readEntry(_id(150))!;
          final remote = await remotePayload(_id(150));
          if (change == 'edit') {
            expect(local['valueNum'], 992);
            expect(remote['valueNum'], 992, reason: syncContext());
          } else {
            expect(local['isDeleted'], isTrue);
            expect(remote['isDeleted'], isTrue, reason: syncContext());
          }
          expect(local['localSyncPending'], isNot(true));
        },
      );
    }

    test('E2 explicit local delete reaches the encrypted table; a failed PATCH '
        'keeps it retryable across reopen', () async {
      final authored = now.subtract(const Duration(days: 1));
      rest.put(
        kEncryptedSyncTable,
        await remoteEncryptedEntry(190, updated: authored),
      );
      await seedLocal(190, updated: authored, pending: false, created: false);
      await TrackerEntryWriter.deleteEntry(_id(190));
      SyncService.stopBackground();
      rest.failMethod = 'PATCH';
      rest.failTable = kEncryptedSyncTable;
      await SyncService.syncNow();
      expect(HiveService.readScopedMeta()['syncStatus'], 'error');
      expect(HiveService.readEntry(_id(190))!['isDeleted'], isTrue);
      expect(HiveService.readEntry(_id(190))!['localSyncPending'], isTrue);
      expect(
        (await remotePayload(_id(190)))['isDeleted'],
        isNot(true),
        reason: 'the failed replace must leave the remote row untouched',
      );
      await reopen();
      expect(HiveService.readEntry(_id(190))!['isDeleted'], isTrue);
      expect(HiveService.readEntry(_id(190))!['localSyncPending'], isTrue);
      rest.failMethod = null;
      rest.failTable = null;
      await SyncService.syncNow();
      expect((await remotePayload(_id(190)))['isDeleted'], isTrue);
      expect(HiveService.readEntry(_id(190))!['isDeleted'], isTrue);
      expect(HiveService.readEntry(_id(190))!['localSyncPending'], isNot(true));
    });

    test(
      'E3 encrypted CAS: a concurrent same-time change makes the replace match '
      'nothing, and the filters carry updated_at, device_id and content_hash',
      () async {
        final authored = now.subtract(const Duration(days: 1));
        final original = await remoteEncryptedEntry(160, updated: authored);
        rest.put(kEncryptedSyncTable, original);
        await seedLocal(160, updated: authored, pending: false, created: false);
        await updateWithWriter(_id(160), value: 88);
        // Aynı yazar ve aynı zaman, farklı içerik: yalnız content_hash ayırt eder.
        final concurrent = await remoteEncryptedEntry(
          160,
          updated: authored,
          value: 555,
        );
        expect(concurrent['updated_at'], original['updated_at']);
        expect(concurrent['device_id'], original['device_id']);
        expect(concurrent['content_hash'], isNot(original['content_hash']));
        var collided = false;
        rest.beforeRequest = (request) async {
          if (!collided &&
              request.method == 'PATCH' &&
              request.url.pathSegments.last == kEncryptedSyncTable) {
            collided = true;
            rest.put(kEncryptedSyncTable, concurrent);
          }
        };
        await SyncService.syncNow();
        expect(collided, isTrue);
        expect(
          rest.writes.where(
            (write) =>
                write.method == 'PATCH' &&
                write.table == kEncryptedSyncTable &&
                write.matched == 0,
          ),
          isNotEmpty,
          reason: 'the first stale CAS must fail, even on a timestamp tie',
        );
        final patches = rest.requests
            .where(
              (request) =>
                  request.method == 'PATCH' &&
                  request.url.pathSegments.last == kEncryptedSyncTable,
            )
            .toList();
        expect(patches, isNotEmpty);
        for (final patch in patches) {
          for (final filter in [
            'user_id',
            'id',
            'updated_at',
            'device_id',
            'content_hash',
            'revision',
          ]) {
            expect(
              patch.url.queryParameters.keys,
              contains(filter),
              reason: 'real CAS port must filter on $filter',
            );
          }
        }
      },
    );

    test('E4 encrypted INSERT collision (23505) does not overwrite the newly '
        'observed remote row', () async {
      await seedLocal(170);
      var collided = false;
      rest.beforeRequest = (request) async {
        if (!collided && rest.isEncryptedPostOf(request, 'entry')) {
          collided = true;
          rest.put(
            kEncryptedSyncTable,
            await remoteEncryptedEntry(
              170,
              updated: now.add(const Duration(days: 1)),
              value: 999,
              author: 'author-device',
            ),
          );
        }
      };
      await SyncService.syncNow();
      expect(collided, isTrue);
      expect((await remotePayload(_id(170)))['valueNum'], 999);
      expect(HiveService.readEntry(_id(170))!['valueNum'], 999);
    });
  });

  // Silinmiş kaydın diriltilmesi (docs/CLOUD_SYNC_QUOTA_POLICY.md §5: açık
  // risk): bekleme süresinden uzun çevrimdışı kalan cihaz, sunucudan temizlenmiş
  // bir silmeyi göremez; yerelde duran, son senkrondan beri değişmemiş kaydı
  // sunucuda yokken geri yazmamalıdır.
  group('offline beyond tombstone retention', () {
    final longAgo = const Duration(days: 60);
    Future<void> staleCursor() => HiveService.updateScopedMeta({
      'encryptedSyncEnabled': true,
      'lastSyncAtEpochMs': DateTime.now()
          .subtract(longAgo)
          .millisecondsSinceEpoch,
      'syncRunAtEpochMs': DateTime.now()
          .subtract(longAgo)
          .millisecondsSinceEpoch,
    });
    DateTime beforeCursor() =>
        DateTime.now().subtract(const Duration(days: 90));

    test(
      'R01 long-offline device does not resurrect a record absent on server',
      () async {
        await staleCursor();
        // Önceki senkronda yüklenmiş, sonra başka cihazda silinip sunucudan
        // temizlenmiş kayıt: yerelde temiz, imleçten eski, sunucuda yok.
        await seedLocal(
          400,
          updated: beforeCursor(),
          pending: false,
          created: false,
        );
        await SyncService.syncNow();
        expect(
          rest.tables[kEncryptedSyncTable]!.containsKey(_id(400)),
          isFalse,
          reason: 'A purged deletion must not be written back',
        );
        expect(localIds(), contains(_id(400)), reason: 'Local data retained');
        expect(
          HiveService.readScopedMeta()['syncStatus'],
          'success',
          reason: 'Holding a record must not lock sync: ${syncContext()}',
        );
        expect(
          (HiveService.readScopedMeta()[kResurrectionHeldMetaKey] as Map).keys,
          contains(_id(400)),
        );
      },
    );

    test(
      'R05 hold is durable: later syncs (cursor advanced) never write it',
      () async {
        await staleCursor();
        await seedLocal(
          404,
          updated: beforeCursor(),
          pending: false,
          created: false,
        );
        await SyncService.syncNow();
        expect(
          HiveService.readScopedMeta()['lastSyncAtEpochMs'] as int,
          greaterThan(
            DateTime.now()
                .subtract(const Duration(days: 1))
                .millisecondsSinceEpoch,
          ),
          reason:
              'The cursor advanced, so the 30-day condition no longer holds',
        );
        await SyncService.syncNow();
        await SyncService.syncNow();
        expect(
          rest.tables[kEncryptedSyncTable]!.containsKey(_id(404)),
          isFalse,
          reason: 'A held record must stay held after the cursor moves on',
        );
      },
    );

    test(
      'R06 editing a held record is deliberate new data and uploads',
      () async {
        await staleCursor();
        await seedLocal(
          405,
          updated: beforeCursor(),
          pending: false,
          created: false,
        );
        await SyncService.syncNow();
        expect(
          rest.tables[kEncryptedSyncTable]!.containsKey(_id(405)),
          isFalse,
        );
        await updateWithWriter(_id(405));
        await SyncService.syncNow();
        expect(rest.tables[kEncryptedSyncTable]!.containsKey(_id(405)), isTrue);
        expect(
          (HiveService.readScopedMeta()[kResurrectionHeldMetaKey] as Map).keys,
          isNot(contains(_id(405))),
        );
      },
    );

    test(
      'R07 a held record that reappears on the server is released',
      () async {
        await staleCursor();
        await seedLocal(
          406,
          updated: beforeCursor(),
          pending: false,
          created: false,
        );
        await SyncService.syncNow();
        final payload = TrackerEntryDto.fromRow(
          remoteEntry(406, updated: beforeCursor()),
        ).toLocal().toMap();
        rest.put(kEncryptedSyncTable, await encryptedRow('entry', payload));
        await SyncService.syncNow();
        expect(
          (HiveService.readScopedMeta()[kResurrectionHeldMetaKey] as Map).keys,
          isNot(contains(_id(406))),
        );
      },
    );

    test(
      'R08 a tracker absent on server is held, plus its new children',
      () async {
        await staleCursor();
        // Sunucuda olmayan, imleçten eski tracker (setUp'taki yerel tracker'ı
        // eski bir tarihe çek) ve onun altında imleçten SONRA oluşan entry.
        final old = TrackerDto.fromRow({
          'id': _tracker,
          'user_id': _a,
          'title': 'Synthetic tracker',
          'value_type': 'number',
          'device_id': _device,
          'created_at': beforeCursor().toIso8601String(),
          'updated_at': beforeCursor().toIso8601String(),
        }).toLocal();
        // setUp düz tabloya da bir uzak satır koyar; çekme yerel tracker'ı ezmesin.
        rest.tables['trackers']!.remove(_tracker);
        await HiveService.writeTracker(_tracker, old.toMap());
        await seedLocal(407);
        await SyncService.syncNow();
        expect(
          rest.tables[kEncryptedSyncTable]!.containsKey(_tracker),
          isFalse,
          reason: 'Purged parent must not be resurrected',
        );
        expect(
          rest.tables[kEncryptedSyncTable]!.containsKey(_id(407)),
          isFalse,
          reason: 'A child of a held parent must not become an orphan upstream',
        );
        expect(localIds(), contains(_id(407)), reason: 'Local data retained');
        // Tutulan bekleyen çocuk "ertelenmiş revizyon" sayılmaz: senkron her
        // seferinde aynı hatayla düşüp kilitlenmemeli (reviewer bulgusu #347).
        expect(
          HiveService.readScopedMeta()['syncStatus'],
          'success',
          reason: 'A held pending child must not lock sync: ${syncContext()}',
        );
        expect(
          HiveService.readEntry(_id(407))!['localSyncPending'],
          isTrue,
          reason: 'The held child stays pending (never uploaded)',
        );
        await SyncService.syncNow();
        expect(
          HiveService.readScopedMeta()['syncStatus'],
          'success',
          reason: 'Second sync also completes: ${syncContext()}',
        );
        expect(
          rest.tables[kEncryptedSyncTable]!.containsKey(_id(407)),
          isFalse,
        );
      },
    );

    test(
      'R09 guard needs a real cursor: first sync (cursor 0) uploads',
      () async {
        await HiveService.updateScopedMeta({
          'encryptedSyncEnabled': true,
          'lastSyncAtEpochMs': 0,
        });
        await seedLocal(
          408,
          updated: beforeCursor(),
          pending: false,
          created: false,
        );
        await SyncService.syncNow();
        expect(rest.tables[kEncryptedSyncTable]!.containsKey(_id(408)), isTrue);
      },
    );

    test(
      'R10 the 30-day threshold is exact: 29 days offline uploads',
      () async {
        await HiveService.updateScopedMeta({
          'encryptedSyncEnabled': true,
          'lastSyncAtEpochMs': DateTime.now()
              .subtract(const Duration(days: 29))
              .millisecondsSinceEpoch,
          'syncRunAtEpochMs': DateTime.now()
              .subtract(const Duration(days: 29))
              .millisecondsSinceEpoch,
        });
        await seedLocal(
          409,
          updated: beforeCursor(),
          pending: false,
          created: false,
        );
        await SyncService.syncNow();
        expect(rest.tables[kEncryptedSyncTable]!.containsKey(_id(409)), isTrue);
      },
    );

    test(
      'R02 records created or edited after the cursor still upload',
      () async {
        await staleCursor();
        await seedLocal(401); // yeni, bekleyen, updated = şimdi
        await SyncService.syncNow();
        expect(rest.tables[kEncryptedSyncTable]!.containsKey(_id(401)), isTrue);
        expect(
          HiveService.readScopedMeta()['syncStatus'],
          'success',
          reason: syncContext(),
        );
      },
    );

    test('R03 record still present on server is not held', () async {
      await staleCursor();
      await seedLocal(
        402,
        updated: beforeCursor(),
        pending: false,
        created: false,
      );
      final payload = TrackerEntryDto.fromRow(
        remoteEntry(402, updated: beforeCursor()),
      ).toLocal().toMap();
      rest.put(kEncryptedSyncTable, await encryptedRow('entry', payload));
      await SyncService.syncNow();
      expect(
        HiveService.readScopedMeta()['syncStatus'],
        'success',
        reason: syncContext(),
      );
    });

    test('R04 guard is off when the device synced recently', () async {
      await HiveService.updateScopedMeta({
        'encryptedSyncEnabled': true,
        'lastSyncAtEpochMs': DateTime.now()
            .subtract(const Duration(days: 1))
            .millisecondsSinceEpoch,
        'syncRunAtEpochMs': DateTime.now()
            .subtract(const Duration(days: 1))
            .millisecondsSinceEpoch,
      });
      await seedLocal(
        403,
        updated: beforeCursor(),
        pending: false,
        created: false,
      );
      await SyncService.syncNow();
      expect(
        rest.tables[kEncryptedSyncTable]!.containsKey(_id(403)),
        isTrue,
        reason: 'Recent devices keep today\'s behavior (tombstones reach them)',
      );
    });
  });
  group('resync out of hold', () {
    Future<void> remoteTombstone(
      int n,
      DateTime at, {
      String? id,
      String entityType = 'entry',
    }) async {
      final ms = at.millisecondsSinceEpoch;
      final row = await EncryptedSyncRowCodec.toRow(
        payload: {
          'id': id ?? _id(n),
          'entityType': entityType,
          'deletedAtEpochMs': ms,
          'deviceId': 'author-device',
        },
        key: await SyncKeyService.getKeyForVersion(_a, 1),
        context: SyncRecordContext(
          userId: _a,
          recordType: 'tombstone',
          id: id ?? _id(n),
          schemaVersion: 1,
          keyVersion: 1,
          updatedAt: DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true),
        ),
        deviceId: 'author-device',
      );
      row['deleted_at'] = DateTime.fromMillisecondsSinceEpoch(
        ms,
        isUtc: true,
      ).toIso8601String();
      rest.put(kEncryptedSyncTable, row);
    }

    Map latestBackup() {
      final runs = ResyncBackupStore.read() as Map;
      final keys = runs.keys.map((k) => k.toString()).toList()..sort();
      return (runs[keys.last] as Map)['records'] as Map;
    }

    Future<void> holdOne() async {
      await HiveService.updateScopedMeta({
        'encryptedSyncEnabled': true,
        'lastSyncAtEpochMs': DateTime.now()
            .subtract(const Duration(days: 60))
            .millisecondsSinceEpoch,
        'syncRunAtEpochMs': DateTime.now()
            .subtract(const Duration(days: 60))
            .millisecondsSinceEpoch,
      });
      await seedLocal(
        420,
        updated: DateTime.now().subtract(const Duration(days: 90)),
        pending: false,
        created: false,
      );
      await SyncService.syncNow();
      expect(SyncService.heldResurrectionCount, 1, reason: syncContext());
    }

    test(
      'C01 backs up, server wins, tombstoned edits dropped, rest requeued',
      () async {
        await holdOne();
        await seedLocal(421); // gönderilmemiş düzenleme
        await remoteTombstone(
          421,
          DateTime.now().subtract(const Duration(days: 10)),
        );
        await seedLocal(422); // gönderilmemiş yeni kayıt

        final result = await SyncService.resync();
        expect(result, isNotNull);
        expect(
          result!.removedAbsent,
          1,
          reason: 'purged held record leaves local',
        );
        expect(result.discardedTombstoned, 1, reason: 'edit of a deleted id');
        expect(result.requeued, 1);
        expect(result.backedUp, greaterThanOrEqualTo(3));

        expect(localIds(), isNot(contains(_id(420))));
        expect(localIds(), isNot(contains(_id(421))));
        expect(localIds(), contains(_id(422)));
        final remote = rest.tables[kEncryptedSyncTable]!;
        expect(
          remote.containsKey(_id(420)),
          isFalse,
          reason: 'no resurrection',
        );
        expect(remote[_id(421)]!['record_type'], 'tombstone');
        expect(remote.containsKey(_id(422)), isTrue, reason: 'requeued upload');

        final meta = HiveService.readScopedMeta();
        final backup = latestBackup();
        expect(
          backup.keys,
          containsAll([_id(420), _id(421), _id(422)]),
          reason: 'Nothing is lost: everything touched is in the backup',
        );
        expect(SyncService.heldResurrectionCount, 0);
        expect(meta['syncStatus'], 'success', reason: syncContext());
      },
    );

    test('L2-129 resync reads from the front, also after an interrupted '
        'pull', () async {
      await HiveService.updateScopedMeta({'encryptedSyncEnabled': true});
      await seedLocal(423); // gönderilmemiş düzenleme
      await remoteTombstone(
        423,
        DateTime.now().subtract(const Duration(days: 10)),
      );
      await HiveService.updateScopedMeta({kEncryptedPullAfterMetaKey: 1});
      final result = await SyncService.resync();
      expect(result!.discardedTombstoned, 1);
      expect(localIds(), isNot(contains(_id(423))));
      expect(HiveService.readScopedMeta()[kEncryptedPullAfterMetaKey], isNull);
    });

    test(
      'C02 a held record that is present on the server survives resync',
      () async {
        await holdOne();
        final payload = TrackerEntryDto.fromRow(
          remoteEntry(
            420,
            updated: DateTime.now().subtract(const Duration(days: 90)),
          ),
        ).toLocal().toMap();
        rest.put(kEncryptedSyncTable, await encryptedRow('entry', payload));
        final result = await SyncService.resync();
        expect(result!.removedAbsent, 0);
        expect(localIds(), contains(_id(420)));
      },
    );

    test(
      'C04 server wins over an unsent edit, but the edit survives in the backup',
      () async {
        await holdOne();
        await seedLocal(
          423,
          note: 'local-unsent',
          updated: DateTime.now().subtract(const Duration(hours: 2)),
        );
        final payload = TrackerEntryDto.fromRow(
          remoteEntry(
            423,
            note: 'server-version',
            updated: DateTime.now().subtract(const Duration(hours: 1)),
          ),
        ).toLocal().toMap();
        rest.put(kEncryptedSyncTable, await encryptedRow('entry', payload));

        final r4 = await SyncService.resync();
        expect(
          r4!.requeued,
          0,
          reason: 'Server overwrote it: nothing left to resend',
        );

        expect(
          TrackerEntry.fromMap(HiveService.readEntry(_id(423))!).note,
          'server-version',
          reason: 'Server is the authority',
        );
        final backup = latestBackup();
        final saved = (backup[_id(423)] as Map)['record'] as Map;
        expect(
          saved['note'],
          'local-unsent',
          reason: 'The overwritten edit is kept',
        );
      },
    );

    test(
      'C05 removing a held tracker also removes its children, all backed up',
      () async {
        await HiveService.updateScopedMeta({
          'encryptedSyncEnabled': true,
          'lastSyncAtEpochMs': DateTime.now()
              .subtract(const Duration(days: 60))
              .millisecondsSinceEpoch,
          'syncRunAtEpochMs': DateTime.now()
              .subtract(const Duration(days: 60))
              .millisecondsSinceEpoch,
        });
        final old = TrackerDto.fromRow({
          'id': _tracker,
          'user_id': _a,
          'title': 'Synthetic tracker',
          'value_type': 'number',
          'device_id': _device,
          'created_at': DateTime.now()
              .subtract(const Duration(days: 90))
              .toIso8601String(),
          'updated_at': DateTime.now()
              .subtract(const Duration(days: 90))
              .toIso8601String(),
        }).toLocal();
        rest.tables['trackers']!.remove(_tracker);
        await HiveService.writeTracker(_tracker, old.toMap());
        await seedLocal(430);
        await SyncService.syncNow();
        expect(SyncService.heldResurrectionCount, greaterThanOrEqualTo(2));
        // Hold'dan sonra, tutulan tracker'ın altına yeni gönderilmemiş kayıt.
        await seedLocal(432);

        final r = await SyncService.resync();
        expect(r, isNotNull);
        expect(HiveService.readTracker(_tracker), isNull);
        expect(
          localIds(),
          isNot(contains(_id(430))),
          reason: 'No orphan child',
        );
        expect(
          latestBackup().keys,
          containsAll([_tracker, _id(430), _id(432)]),
        );
        final remote = rest.tables[kEncryptedSyncTable]!;
        expect(remote.containsKey(_tracker), isFalse);
        expect(
          remote.containsKey(_id(432)),
          isFalse,
          reason:
              'Unsent child of a removed tracker must not upload as an orphan',
        );
        expect(
          remote.containsKey(_id(430)),
          isFalse,
          reason: 'No orphan upstream',
        );
      },
    );

    test(
      'C06 discarded counts an edit even when the pull already removed it',
      () async {
        await holdOne();
        await seedLocal(
          431,
          updated: DateTime.now().subtract(const Duration(days: 50)),
        );
        await remoteTombstone(
          431,
          DateTime.now().subtract(const Duration(days: 20)),
        );
        final r = await SyncService.resync();
        expect(r!.discardedTombstoned, 1);
        expect(localIds(), isNot(contains(_id(431))));
      },
    );

    test(
      'C07 a tracker the pull already deleted also clears its unsent children',
      () async {
        await HiveService.updateScopedMeta({
          'encryptedSyncEnabled': true,
          'lastSyncAtEpochMs': DateTime.now()
              .subtract(const Duration(days: 60))
              .millisecondsSinceEpoch,
          'syncRunAtEpochMs': DateTime.now()
              .subtract(const Duration(days: 60))
              .millisecondsSinceEpoch,
        });
        final old = TrackerDto.fromRow({
          'id': _tracker,
          'user_id': _a,
          'title': 'Synthetic tracker',
          'value_type': 'number',
          'device_id': _device,
          'created_at': DateTime.now()
              .subtract(const Duration(days: 90))
              .toIso8601String(),
          'updated_at': DateTime.now()
              .subtract(const Duration(days: 90))
              .toIso8601String(),
        }).toLocal();
        rest.tables['trackers']!.remove(_tracker);
        await HiveService.writeTracker(_tracker, old.toMap());
        await seedLocal(430);
        await SyncService.syncNow();
        expect(SyncService.heldResurrectionCount, greaterThanOrEqualTo(2));
        await seedLocal(432); // hold'dan sonra, gönderilmemiş
        await remoteTombstone(
          0,
          DateTime.now().subtract(const Duration(days: 10)),
          id: _tracker,
          entityType: 'tracker',
        );

        final r = await SyncService.resync();
        expect(r, isNotNull);
        expect(
          HiveService.readTracker(_tracker),
          isNull,
          reason: 'The pull applied the tracker tombstone',
        );
        expect(localIds(), isNot(contains(_id(430))));
        expect(
          localIds(),
          isNot(contains(_id(432))),
          reason: 'Child of a tracker deleted by the pull must not survive',
        );
        expect(
          rest.tables[kEncryptedSyncTable]!.containsKey(_id(432)),
          isFalse,
          reason: 'No orphan entry uploaded by the final sync',
        );
        expect(latestBackup().keys, containsAll([_id(430), _id(432)]));
      },
    );

    test('C08 an edit made while the pull runs is not deleted as a stale held '
        'record', () async {
      await holdOne();
      var edited = false;
      rest.beforeRequest = (request) async {
        if (!edited &&
            request.method == 'GET' &&
            request.url.pathSegments.last == kEncryptedSyncTable) {
          edited = true;
          await updateWithWriter(_id(420));
        }
      };
      final r = await SyncService.resync();
      rest.beforeRequest = null;
      expect(edited, isTrue);
      expect(r, isNotNull);
      expect(
        localIds(),
        contains(_id(420)),
        reason: 'The user\'s concurrent edit must survive the resync',
      );
      expect(
        HiveService.readEntry(_id(420))!['valueNum'],
        77,
        reason: 'The edit is kept, not replaced by anything',
      );
      expect(
        rest.tables[kEncryptedSyncTable]!.containsKey(_id(420)),
        isTrue,
        reason: 'Deliberate new data uploads through the final sync',
      );
    });

    test('C03 resync is a no-op when encrypted sync is off', () async {
      await HiveService.updateScopedMeta({'encryptedSyncEnabled': false});
      expect(await SyncService.resync(), isNull);
    });
  });
}
