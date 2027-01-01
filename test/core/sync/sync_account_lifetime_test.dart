import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/services/supabase_dtos.dart';
import 'package:lifeos/core/crypto/sync_envelope.dart';
import 'package:lifeos/core/crypto/sync_key_service.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/resync_backup_restore.dart';
import 'package:lifeos/core/sync/sync_offline_guard.dart';
import 'package:lifeos/core/sync/sync_root_gate.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/erased_record_copies.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/resync_backup_store.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/aes_gcm_inverse_cipher.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_hive_executor.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';

import '../../domain/write_gate/write_gate_test_support.dart';

import '../../support/encrypted_sync_server.dart';

/// L2-123: the check value the server confirmed for this key, kept on the
/// device, so that a device that already synced does not claim its key again.
Future<String> _confirmedCheck(List<int> bytes) =>
    syncRootKeyCheck(SecretKey(bytes), userId: 'user-a', keyVersion: 1);

void main() {
  // Senkron motoru testleri: yayında kapalı olan bulut senkronu burada açık.
  setUpAll(() => SyncService.debugCloudSyncAvailableOverride = true);
  tearDownAll(() => SyncService.debugCloudSyncAvailableOverride = null);
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late SupabaseClient client;
  late Completer<void> requested;
  late Completer<void> release;
  late List<http.Request> requests;
  late String heldTable;
  late DateTime timestamp;
  late Future<http.Response> Function(http.Request) responder;
  var callbacks = 0;
  SyncService.setOnDataChanged(() => callbacks++);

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

  Map<String, dynamic> remoteTracker() => {
    'id': 'remote-tracker',
    'user_id': 'user-a',
    'title': 'seeded-private-A-tracker',
    'value_type': 'number',
    'device_id': 'remote-device',
    'created_at': timestamp.toIso8601String(),
    'updated_at': timestamp.toIso8601String(),
  };
  Map<String, dynamic> remoteEntry() => {
    'id': 'remote-entry',
    'user_id': 'user-a',
    'tracker_id': 'remote-tracker',
    'note': 'seeded-private-A-entry',
    'value_num': 73.25,
    'device_id': 'remote-device',
    'occurred_at': timestamp.toIso8601String(),
    'entry_date': timestamp.toIso8601String(),
    'created_at': timestamp.toIso8601String(),
    'updated_at': timestamp.toIso8601String(),
  };

  /// LIFE-096: yazım yalnız şifreli tabloya gider; `entry` türündeki satırlar
  /// (POST gövdeleri). Düz değer alanları sunucuya gitmez.
  List<Map<String, dynamic>> encryptedEntryUploads() => [
    for (final r in requests)
      if (r.method == 'POST' &&
          r.url.pathSegments.last == 'encrypted_sync_records')
        for (final raw in switch (jsonDecode(r.body)) {
          final List<dynamic> list => list,
          final Object single => [single],
          _ => const <Object>[],
        })
          if ((raw as Map)['record_type'] == 'entry')
            Map<String, dynamic>.from(raw),
  ];

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_sync_lifetime_');
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': 'fixture-device',
    });
    DeviceIdService.debugResetCacheForTesting();
    await HiveService.initForTesting(
      fixture.path,
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 19 + 5) % 256)),
    );
    for (final id in ['user-a', 'user-b', null]) {
      ScopeService.setCurrentUserId(id);
      await HiveService.updateScopedMeta({
        'syncEnabled': true,
        'syncStatus': 'idle',
        'lastSyncAtEpochMs': 0,
        // LIFE-096: düz yazım yolu kapalı; eşitleme yalnız şifreli yolla koşar.
        'encryptedSyncEnabled': true,
      });
    }
    ScopeService.setCurrentUserId('user-a');
    timestamp = DateTime.now().subtract(const Duration(minutes: 1));
    heldTable = 'trackers';
    requested = Completer<void>();
    release = Completer<void>();
    requests = [];
    callbacks = 0;
    responder = (request) async {
      final table = request.url.pathSegments.last;
      if (request.method == 'GET' && table == heldTable) {
        if (!requested.isCompleted) requested.complete();
        await release.future;
      }
      final List<Map<String, dynamic>> rows;
      if (request.method != 'GET') {
        // Nothing is kept here, so every new row counts as stored.
        rows = newRowsOf(request) ?? [];
      } else if (table == 'trackers') {
        rows = heldTable == 'trackers' ? [remoteTracker()] : [];
      } else if (table == 'tracker_entries') {
        rows = heldTable == 'tracker_entries' ? [remoteEntry()] : [];
      } else if (table == 'tracker_erasure_markers') {
        // New erasure preflight, no pending intent in this lifetime fixture.
        rows = [];
      } else if (table == 'encrypted_sync_records') {
        // LIFE-096: eşitleme yalnız şifreli yolla koşar; sunucuda şifreli satır yok.
        rows = [];
      } else if (table == 'sync_root_claims' ||
          table == 'sync_recovery_wrappers') {
        // L2-123: no root claim and no wrapper of the account yet.
        rows = [];
      } else {
        throw StateError('Unexpected fixture request: ${request.url.path}');
      }
      // Honour the client's PostgREST keyset/owner filters (LO-K02): a page
      // after the last seen ID must not repeat it.
      final query = request.url.queryParameters;
      final after = query['id']?.startsWith('gt.') == true
          ? query['id']!.substring(3)
          : null;
      final owner = query['user_id']?.startsWith('eq.') == true
          ? query['user_id']!.substring(3)
          : null;
      final page = [
        for (final row in rows)
          if ((after == null || (row['id'] as String).compareTo(after) > 0) &&
              (owner == null || row['user_id'] == owner))
            row,
      ];
      return http.Response(
        jsonEncode(page),
        200,
        headers: {'content-type': 'application/json'},
        request: request,
      );
    };
    client = SupabaseClient(
      'https://lifeos-sync-fixture.invalid',
      'fixture-publishable-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient((request) async {
        expect(request.url.host, 'lifeos-sync-fixture.invalid');
        requests.add(request);
        return responder(request);
      }),
    );
    await authAs('user-a');
    SyncService.clientForTesting = client;
  });

  tearDown(() async {
    SyncService.stopBackground();
    SyncService.clientForTesting = null;
    await client.dispose();
    ScopeService.setCurrentUserId(null);
    DeviceIdService.debugResetCacheForTesting();
    DeviceIdService.debugBeforeHivePersist = null;
    await Hive.close();
    await fixture.delete(recursive: true);
  });

  http.Response reply(http.Request request, Object? body, {int status = 200}) =>
      http.Response(
        jsonEncode(body),
        status,
        headers: {'content-type': 'application/json'},
        request: request,
      );

  for (final transition in ['none', 'before', 'during']) {
    test(
      'markSyncedNow keeps status within its lifetime $transition',
      () async {
        if (transition == 'before') ScopeService.setCurrentUserId('user-b');
        StreamSubscription<BoxEvent>? watcher;
        var changed = false;
        if (transition == 'during') {
          watcher = Hive.box<Map>('app_meta').watch().listen((_) {
            if (changed) return;
            changed = true;
            ScopeService.setCurrentUserId('user-b');
          });
        }
        await SyncService.markSyncedNow();
        await watcher?.cancel();
        expect(requests, isEmpty);
        expect(
          HiveService.readScopedMeta()['syncStatus'],
          transition == 'none' ? 'success' : 'idle',
        );
        expect(callbacks, transition == 'none' ? 1 : 0);
        if (transition == 'during') expect(changed, isTrue);
      },
    );
  }

  test(
    'persistent server failure reports error and releases the next run',
    () async {
      final normal = responder;
      responder = (request) async =>
          reply(request, {'message': 'fixture server failure'}, status: 400);
      await SyncService.syncNow();
      expect(requests, hasLength(2));
      expect(HiveService.readScopedMeta()['syncStatus'], 'error');
      expect(HiveService.readScopedMeta()['lastSyncAtEpochMs'], 0);
      expect(callbacks, 0);
      responder = normal;
      release.complete();
      await SyncService.syncNow();
      expect(HiveService.readScopedMeta()['syncStatus'], 'success');
      expect(callbacks, 1);
    },
  );

  for (final scenario in ['scope-mismatch', 'disabled', 'wipe-active']) {
    test('$scenario does not start network or publish status', () async {
      Future<void>? wipe;
      final finishWipe = Completer<void>();
      if (scenario == 'scope-mismatch') ScopeService.setCurrentUserId('user-b');
      if (scenario == 'disabled') await SyncService.setEnabled(false);
      if (scenario == 'wipe-active') {
        wipe = BackupLifecycle.wipe(() => finishWipe.future);
      }
      final before = jsonEncode(HiveService.readAppMeta());
      release.complete();
      await SyncService.syncNow();
      expect(requests, isEmpty);
      expect(jsonEncode(HiveService.readAppMeta()), before);
      expect(callbacks, 0);
      finishWipe.complete();
      await wipe;
    });
  }

  test(
    'account changes while device identity persists before first query',
    () async {
      FlutterSecureStorage.setMockInitialValues({});
      DeviceIdService.debugBeforeHivePersist = () async {
        ScopeService.setCurrentUserId('user-b');
      };
      release.complete();
      await SyncService.syncNow();
      expect(requests, isEmpty);
      expect(HiveService.readScopedMeta()['syncStatus'], 'idle');
      expect(callbacks, 0);
    },
  );

  for (final change in [false, true]) {
    test('retry retains original lifetime changed=$change', () async {
      final normal = responder;
      responder = (request) async {
        if (requests.length == 1) {
          requested.complete();
          return reply(request, {
            'message': 'fixture permanent first failure',
          }, status: 400);
        }
        return normal(request);
      };
      release.complete();
      final pending = SyncService.syncNow();
      await requested.future;
      if (change) {
        // Let the 400 response reach SyncService's own two-second retry delay.
        await Future<void>.delayed(const Duration(milliseconds: 20));
        ScopeService.setCurrentUserId('user-b');
      }
      final before = jsonEncode(HiveService.readAppMeta());
      await pending;
      if (change) {
        expect(requests, hasLength(1));
        expect(jsonEncode(HiveService.readAppMeta()), before);
        expect(HiveService.readTrackers(), isEmpty);
      } else {
        expect(requests.length, greaterThan(1));
        expect(
          HiveService.readTrackers().single['title'],
          'seeded-private-A-tracker',
        );
        expect(HiveService.readScopedMeta()['syncStatus'], 'success');
      }
    });
  }

  test(
    'actual local conflict write cannot continue into new-scope audit/status',
    () async {
      heldTable = 'tracker_entries';
      final local = TrackerEntryDto.fromRow(remoteEntry()).toLocal();
      await HiveService.writeTrackerEntry(local.id, {
        ...local.toMap(),
        'note': 'seeded-local-A-note',
        // Sunucudaki sürüm daha yeni: gerçek bir içerik yazımı olur.
        'valueNum': null,
        'updatedAtEpochMs': local.updatedAtEpochMs - 1000,
      });
      var transitioned = false;
      final watcher = Hive.box<Map>('lifeos_category_entries').watch().listen((
        event,
      ) {
        if (transitioned) return;
        transitioned = true;
        ScopeService.setCurrentUserId('user-b');
      });
      release.complete();
      await SyncService.syncNow();
      await watcher.cancel();
      expect(transitioned, isTrue);
      expect(HiveService.readTrackerEntries(), isEmpty);
      expect(HiveService.readConflictAudits(), isEmpty);
      expect(HiveService.readScopedMeta()['syncStatus'], 'idle');
      expect(callbacks, 0);
      expect(requests.every((r) => r.method == 'GET'), isTrue);
    },
  );

  for (final observed in [false, true]) {
    for (final change in [false, true]) {
      test('encrypted CAS observed=$observed changed=$change', () async {
        await HiveService.updateScopedMeta({'encryptedSyncEnabled': true});
        final local = TrackerDto.fromRow(remoteTracker()).toLocal();
        await HiveService.writeTracker(local.id, local.toMap());
        final bytes = List<int>.generate(32, (i) => (i * 7 + 1) % 256);
        FlutterSecureStorage.setMockInitialValues({
          'lifeos_device_id': 'fixture-device',
          'lifeos_sync_key_active_version_user-a': '1',
          'lifeos_sync_key_v1_user-a': base64Encode(bytes),
          'lifeos_sync_key_confirmed_v1_user-a': await _confirmedCheck(bytes),
        });
        SyncKeyService.setStorage(const FlutterSecureStorage());
        final older = timestamp.subtract(const Duration(days: 1));
        final oldRow = await EncryptedSyncRowCodec.toRow(
          payload: {
            ...local.toMap(),
            'updatedAtEpochMs': older.millisecondsSinceEpoch,
          },
          key: SecretKey(bytes),
          context: SyncRecordContext(
            userId: 'user-a',
            recordType: 'tracker',
            id: local.id,
            schemaVersion: 1,
            keyVersion: 1,
            updatedAt: older,
          ),
          deviceId: 'remote-device',
        );
        responder = (request) async {
          if (request.method == 'GET' &&
              request.url.queryParameters.containsKey('id')) {
            requested.complete();
            await release.future;
            return reply(
              request,
              observed ? numbered([oldRow]) : const <Object>[],
            );
          }
          return reply(
            request,
            request.method == 'PATCH'
                ? [
                    {'id': local.id},
                  ]
                : [],
          );
        };
        final pending = SyncService.syncNow();
        await requested.future;
        if (change) ScopeService.setCurrentUserId('user-b');
        final before = jsonEncode(HiveService.readAppMeta());
        release.complete();
        await pending;
        if (change) {
          expect(requests.where((r) => r.method != 'GET'), isEmpty);
          expect(jsonEncode(HiveService.readAppMeta()), before);
          expect(callbacks, 0);
        } else {
          final writes = requests.where((r) => r.method != 'GET').toList();
          expect(writes, hasLength(1));
          expect(writes.single.method, observed ? 'PATCH' : 'POST');
          expect(jsonDecode(writes.single.body)['user_id'], 'user-a');
          // A replacement names the version after the one that was read.
          expect(
            jsonDecode(writes.single.body)['revision'],
            observed ? 2 : null,
          );
          expect(HiveService.readScopedMeta()['syncStatus'], 'success');
          expect(callbacks, 1);
        }
      });
    }
  }

  for (final kind in ['tracker', 'entry', 'plan', 'tombstone']) {
    for (final change in [false, true]) {
      test('encrypted pull $kind changed=$change', () async {
        await HiveService.updateScopedMeta({'encryptedSyncEnabled': true});
        final bytes = List<int>.generate(32, (i) => (i * 7 + 1) % 256);
        FlutterSecureStorage.setMockInitialValues({
          'lifeos_device_id': 'fixture-device',
          'lifeos_sync_key_active_version_user-a': '1',
          'lifeos_sync_key_v1_user-a': base64Encode(bytes),
        });
        SyncKeyService.setStorage(const FlutterSecureStorage());
        final payload = switch (kind) {
          'tracker' => TrackerDto.fromRow(remoteTracker()).toLocal().toMap(),
          'entry' => TrackerEntryDto.fromRow(remoteEntry()).toLocal().toMap(),
          'plan' => <String, dynamic>{
            'id': 'remote-plan',
            'trackerId': 'remote-tracker',
            'cadence': 'daily',
            'title': 'seeded-private-A-plan',
            'createdAtEpochMs': timestamp.millisecondsSinceEpoch,
            'updatedAtEpochMs': timestamp.millisecondsSinceEpoch,
            'deviceId': 'remote-device',
          },
          _ => <String, dynamic>{
            'id': 'remote-tombstone',
            'entityType': 'tracker_entry',
            'deletedAtEpochMs': timestamp.millisecondsSinceEpoch,
            'deviceId': 'remote-device',
          },
        };
        final row = await EncryptedSyncRowCodec.toRow(
          payload: payload,
          key: SecretKey(bytes),
          context: SyncRecordContext(
            userId: 'user-a',
            recordType: kind,
            id: payload['id'] as String,
            schemaVersion: 1,
            keyVersion: 1,
            updatedAt: timestamp,
          ),
          deviceId: 'remote-device',
        );
        if (kind == 'tombstone') {
          row['deleted_at'] = timestamp.toIso8601String();
        }
        responder = (request) async {
          if (request.method == 'GET' &&
              request.url.pathSegments.last == kEncryptedSyncTable) {
            // An `id=eq.` lookup (upload readback) finds nothing; a page
            // after the single row is empty (LO-K02).
            final query = request.url.queryParameters;
            if (query['id'] != null) return reply(request, []);
            if (query['change_seq'] != 'gt.0') return reply(request, []);
            requested.complete();
            await release.future;
            return reply(request, numbered([row]));
          }
          return reply(request, []);
        };
        final pending = SyncService.syncNow();
        await requested.future;
        if (change) ScopeService.setCurrentUserId('user-b');
        final before = jsonEncode(HiveService.readAppMeta());
        release.complete();
        await pending;
        final rows = switch (kind) {
          'tracker' => HiveService.readTrackers(),
          'entry' => HiveService.readTrackerEntries(),
          'plan' => HiveService.readTrackerPlans(),
          _ => HiveService.readTombstones(),
        };
        if (change) {
          expect(rows, isEmpty);
          expect(jsonEncode(HiveService.readAppMeta()), before);
          expect(requests.where((r) => r.method != 'GET'), isEmpty);
          expect(callbacks, 0);
        } else {
          expect(rows.single['id'], payload['id']);
          expect(HiveService.readScopedMeta()['syncStatus'], 'success');
          expect(callbacks, 1);
        }
      });
    }
  }

  test(
    'late plaintext upload cannot prune a new account or advance its cursor',
    () async {
      final oldDate = timestamp.subtract(const Duration(days: 60));
      final oldEntry = TrackerEntryDto.fromRow({
        ...remoteEntry(),
        'id': 'old-B-entry',
        'entry_date': oldDate.toIso8601String(),
        'occurred_at': oldDate.toIso8601String(),
      }).toLocal();
      ScopeService.setCurrentUserId('user-b');
      await HiveService.writeTrackerEntry(oldEntry.id, oldEntry.toMap());
      final beforeRows = jsonEncode(HiveService.readTrackerEntries());
      final beforeMeta = jsonEncode(HiveService.readScopedMeta());
      ScopeService.setCurrentUserId('user-a');
      final local = TrackerDto.fromRow(remoteTracker()).toLocal();
      await HiveService.writeTracker(local.id, local.toMap());
      responder = (request) async {
        if (request.method == 'POST') {
          requested.complete();
          await release.future;
        }
        return reply(request, []);
      };
      final pending = SyncService.syncNow();
      await requested.future;
      ScopeService.setCurrentUserId('user-b');
      final count = requests.length;
      release.complete();
      await pending;
      expect(jsonEncode(HiveService.readTrackerEntries()), beforeRows);
      expect(jsonEncode(HiveService.readScopedMeta()), beforeMeta);
      expect(requests, hasLength(count));
      expect(callbacks, 0);
    },
  );

  test('wipe drains local identity persistence, not pending HTTP', () async {
    FlutterSecureStorage.setMockInitialValues({});
    DeviceIdService.debugBeforeHivePersist = () async {
      requested.complete();
      await release.future;
    };
    final pending = SyncService.syncNow();
    await requested.future;
    var erased = false;
    final wipe = BackupLifecycle.wipe(() async {
      await HiveService.writeAppMeta({});
      await const FlutterSecureStorage().deleteAll();
      erased = true;
    });
    await Future<void>.delayed(Duration.zero);
    expect(erased, isFalse);
    release.complete();
    await pending;
    await wipe;
    expect(erased, isTrue);
    expect(HiveService.readAppMeta(), isEmpty);
    expect(requests, isEmpty);
    expect(callbacks, 0);
  });

  for (final table in ['trackers', 'tracker_entries']) {
    for (final transition in [
      'other',
      'guest',
      'roundtrip',
      'auth',
      'session',
      'wipe',
    ]) {
      test('$table late response is rejected after $transition', () async {
        heldTable = table;
        final pending = SyncService.syncNow();
        await requested.future;
        switch (transition) {
          case 'other':
            ScopeService.setCurrentUserId('user-b');
          case 'guest':
            ScopeService.setCurrentUserId(null);
          case 'roundtrip':
            ScopeService.setCurrentUserId('user-b');
            ScopeService.setCurrentUserId('user-a');
          case 'auth':
            await authAs('user-b');
          case 'session':
            await authAs('user-a');
          case 'wipe':
            await BackupLifecycle.wipe(() async {});
        }
        final metaBefore = jsonEncode(HiveService.readAppMeta());
        final requestCount = requests.length;
        release.complete();
        await pending;
        expect(HiveService.readTrackers(), isEmpty);
        expect(HiveService.readTrackerEntries(), isEmpty);
        expect(jsonEncode(HiveService.readAppMeta()), metaBefore);
        expect(
          requests,
          hasLength(requestCount),
          reason: 'No stale continuation or retry',
        );
        expect(callbacks, 0);
      });
    }
  }

  for (final table in ['trackers', 'tracker_entries']) {
    test(
      '$table unchanged account applies real response and records success',
      () async {
        // L2-123: a device whose key the server already confirmed.
        final bytes = List<int>.generate(32, (i) => (i * 7 + 1) % 256);
        await SyncKeyService.activate('user-a', 1, SecretKey(bytes));
        await SyncKeyService.writeConfirmedCheck(
          'user-a',
          1,
          await _confirmedCheck(bytes),
        );
        heldTable = table;
        release.complete();
        await SyncService.syncNow();
        if (table == 'trackers') {
          expect(
            HiveService.readTrackers().single['title'],
            'seeded-private-A-tracker',
          );
        } else {
          expect(
            HiveService.readTrackerEntries().single['note'],
            'seeded-private-A-entry',
          );
          expect(HiveService.readTrackerEntries().single['valueNum'], 73.25);
        }
        expect(HiveService.readScopedMeta()['syncStatus'], 'success');
        expect(
          HiveService.readScopedMeta()['lastSyncAtEpochMs'],
          greaterThan(0),
        );
        expect(callbacks, 1);
        // LIFE-096: düz yazım yolu kapalı. Çekilen düz satır göç penceresinde
        // YALNIZ şifreli tabloya yazılabilir (4c320e28'in "yankılama yok"
        // özelliği düz yola aitti); düz tablolara hiçbir yazım gitmez ve hiçbir
        // gövde düz içerik taşımaz.
        final writes = requests.where((r) => r.method != 'GET').toList();
        expect(
          writes.where(
            (r) => r.url.pathSegments.last != 'encrypted_sync_records',
          ),
          isEmpty,
          reason: 'plaintext tables must never be written',
        );
        // Pozitif kontrol: göç penceresinde çekilen kayıt şifreli tabloya
        // gerçekten yazılır (boş `writes` ile testin kendiliğinden geçmesini önler).
        expect(
          writes,
          isNotEmpty,
          reason: 'the pulled record must be re-written encrypted',
        );
        for (final write in writes) {
          expect(write.body, isNot(contains('seeded-private')));
        }
        for (final request in requests.where(
          (r) => r.method == 'GET' && !r.url.queryParameters.containsKey('id'),
        )) {
          expect(request.url.queryParameters['user_id'], 'eq.user-a');
        }
      },
    );
  }
  test(
    'manual writers finish locally without transport or advancing sync cursor',
    () async {
      final cursor = DateTime.now()
          .subtract(const Duration(minutes: 1))
          .millisecondsSinceEpoch;
      await HiveService.updateScopedMeta({
        'lastSyncAtEpochMs': cursor,
        'lastSyncUserId': 'user-a',
      });
      final trackerId = await TrackerWriter.createTracker(
        title: 'Synthetic offline tracker',
        unit: 'unit',
        valueType: TrackerValueType.numeric,
      );
      final id = await TrackerEntryWriter.addEntryWithId(
        trackerId: trackerId,
        occurredAt: DateTime(2026, 10, 10),
        valueNum: 3.5,
        note: 'Synthetic offline note',
        meta: {'source': 'quick_add'},
      );
      final first = HiveService.readEntry(id)!;
      await TrackerEntryWriter.updateEntry(
        id: id,
        trackerId: trackerId,
        occurredAt: DateTime(2026, 10, 10),
        valueNum: 7,
        note: 'Synthetic edit',
        meta: first['meta'] as Map<String, dynamic>,
        createdAtEpochMs: first['createdAtEpochMs'] as int,
      );
      await TrackerEntryWriter.deleteEntry(id);
      SyncService.stopBackground();
      expect(requests, isEmpty);
      expect(HiveService.readEntry(id)?['isDeleted'], isTrue);
      expect(HiveService.readEntry(id)?['valueNum'], 7);
      expect(HiveService.readScopedMeta()['lastSyncAtEpochMs'], cursor);
      expect(HiveService.readScopedMeta()['syncStatus'], 'idle');
    },
  );

  test(
    'new local row after a completed sync is uploaded when absent remotely',
    () async {
      final cursor = DateTime.now()
          .subtract(const Duration(minutes: 1))
          .millisecondsSinceEpoch;
      await HiveService.updateScopedMeta({
        'lastSyncAtEpochMs': cursor,
        'lastSyncUserId': 'user-a',
      });
      final created = cursor + 1000;
      await HiveService.writeTrackerEntry(
        'fresh-offline-entry',
        {
          'id': 'fresh-offline-entry',
          'trackerId': 'synthetic-tracker',
          'valueNum': 8.5,
          'note': 'Synthetic pending record',
          'createdAtEpochMs': created,
          'updatedAtEpochMs': created,
          'occurredAtEpochMs': created,
          'entryDateEpochMs': created,
          'deviceId': 'fixture-device',
          'isDeleted': false,
          // Written the way the manual writers queue it (4c320e28): only a
          // locally created, pending row may be created remotely when absent.
        },
        pendingSync: true,
        locallyCreated: true,
      );
      heldTable = 'none';
      release.complete();
      await SyncService.syncNow();
      expect(
        HiveService.readEntry('fresh-offline-entry')?['isDeleted'],
        isFalse,
      );
      final uploads = encryptedEntryUploads();
      expect(uploads, hasLength(1));
      final row = uploads.single;
      expect(row['id'], 'fresh-offline-entry');
      expect(row['user_id'], 'user-a');
      // Şifreli: düz değer ve not sunucuya gitmez (düz yolda value_num görünürdü).
      expect(row.containsKey('value_num'), isFalse);
      expect(jsonEncode(row), isNot(contains('Synthetic pending record')));
      expect(HiveService.readScopedMeta()['syncStatus'], 'success');
    },
  );

  test(
    'failed sync retains a queued manual entry for a later explicit run',
    () async {
      final cursor = DateTime.now()
          .subtract(const Duration(minutes: 1))
          .millisecondsSinceEpoch;
      await HiveService.updateScopedMeta({
        'lastSyncAtEpochMs': cursor,
        'lastSyncUserId': 'user-a',
      });
      final id = await TrackerEntryWriter.addEntryWithId(
        trackerId: 'synthetic-tracker',
        occurredAt: DateTime(2026, 10, 10),
        valueText: 'Synthetic offline draft',
        meta: {'source': 'manual'},
      );
      SyncService.stopBackground();
      final original = HiveService.readEntry(id);
      final normal = responder;
      responder = (r) async =>
          reply(r, {'message': 'Synthetic network failure'}, status: 400);
      await SyncService.syncNow();
      expect(HiveService.readEntry(id), original);
      expect(HiveService.readScopedMeta()['lastSyncAtEpochMs'], cursor);
      expect(HiveService.readScopedMeta()['syncStatus'], 'error');
      responder = normal;
      heldTable = 'none';
      release.complete();
      await SyncService.syncNow();
      expect(HiveService.readEntry(id)?['isDeleted'], isFalse);
      expect(
        HiveService.readEntry(id)?['valueText'],
        'Synthetic offline draft',
      );
      final uploads = encryptedEntryUploads();
      expect(uploads, hasLength(1));
      expect(uploads.single['id'], id);
      expect(jsonEncode(uploads.single), isNot(contains('Synthetic offline')));
      expect(HiveService.readScopedMeta()['syncStatus'], 'success');
    },
  );

  // L2-028: geri yükle, (eşitle,) düzenle, sunucudaki sürümü çek.
  for (final table in ['trackers', 'tracker_entries']) {
    for (final syncedBefore in [true, false]) {
      test('$table: geri yüklenen kaydın düzenlemesi çekişten sonra kalır '
          've gönderilir, önce eşitlendi=$syncedBefore', () async {
        final tracker = table == 'trackers';
        final id = tracker ? 'remote-tracker' : 'remote-entry';
        final ahead = DateTime.now().millisecondsSinceEpoch + 3600000;
        await HiveService.writeTombstoneRaw({
          'id': id,
          'entityType': tracker ? 'tracker' : 'entry',
          'deletedAtEpochMs': ahead,
          'deviceId': 'remote-device',
        });
        final restored = await restoreResyncBackup(
          parseResyncBackups({
            'r': {
              'at': 1000,
              'records': {
                'remote-tracker': {
                  'kind': 'tracker',
                  'record': TrackerDto.fromRow(
                    remoteTracker(),
                  ).toLocal().toMap(),
                },
                'remote-entry': {
                  'kind': 'entry',
                  'record': TrackerEntryDto.fromRow(
                    remoteEntry(),
                  ).toLocal().toMap(),
                },
              },
            },
          }).single,
          syncAfter: false,
        );
        expect(restored.restored, 2);
        Map<String, dynamic> row() => (tracker
            ? HiveService.readTracker(id)
            : HiveService.readEntry(id))!;
        expect(row()['updatedAtEpochMs'], ahead + 1);
        // Sunucu bundan sonra geri yüklenen sürümü döndürür.
        timestamp = DateTime.fromMillisecondsSinceEpoch(ahead + 1, isUtc: true);
        heldTable = table;
        release.complete();
        if (syncedBefore) {
          await SyncService.syncNow();
          expect(HiveService.readScopedMeta()['syncStatus'], 'success');
          expect(
            HiveService.readScopedMeta()['lastSyncAtEpochMs'],
            greaterThan(ahead),
          );
          requests.clear();
        }

        if (tracker) {
          await TrackerWriter.updateTracker(id: id, title: 'Yeni');
        } else {
          await TrackerEntryWriter.updateEntry(
            id: id,
            trackerId: 'remote-tracker',
            occurredAt: timestamp.toLocal(),
            valueNum: 5,
            note: 'Yeni',
          );
        }
        await SyncService.syncNow();

        expect(HiveService.readScopedMeta()['syncStatus'], 'success');
        expect(
          requests.where(
            (r) => r.method == 'GET' && r.url.pathSegments.last == table,
          ),
          isNotEmpty,
          reason: 'sunucudaki sürüm çekildi',
        );
        expect(row()['updatedAtEpochMs'], ahead + 2);
        expect(row()[tracker ? 'title' : 'note'], 'Yeni');
        if (!tracker) expect(row()['valueNum'], 5);
        final sent = [
          for (final r in requests)
            if (r.method == 'POST' &&
                r.url.pathSegments.last == 'encrypted_sync_records')
              for (final raw in switch (jsonDecode(r.body)) {
                final List<dynamic> list => list,
                final Object single => [single],
                _ => const <Object>[],
              })
                if ((raw as Map)['id'] == id)
                  DateTime.parse(
                    raw['updated_at'] as String,
                  ).millisecondsSinceEpoch,
        ];
        expect(sent, contains(ahead + 2));
      });
    }
  }

  test(
    'restore uploads a fresh copy without resurrecting the old synchronized tombstone',
    () async {
      final cursor = DateTime.now()
          .add(const Duration(minutes: 1))
          .millisecondsSinceEpoch;
      final trackerId = await TrackerWriter.createTracker(
        title: 'Synthetic restore sync',
        unit: 'unit',
        valueType: TrackerValueType.numeric,
      );
      final id = await TrackerEntryWriter.addEntryWithId(
        trackerId: trackerId,
        occurredAt: DateTime(2026, 10, 10),
        valueNum: 6.5,
        meta: {'source': 'manual'},
      );
      await TrackerEntryWriter.deleteEntry(id);
      // The old tombstone was synchronized before the cursor: no local sync
      // intent remains on it (as a completed sync's acknowledgement leaves).
      await HiveService.writeTrackerEntry(
        id,
        HiveService.readEntry(id)!,
        pendingSync: false,
        locallyCreated: false,
      );
      final original = HiveService.readEntry(id)!;
      expect(original.containsKey('localSyncPending'), isFalse);
      await HiveService.updateScopedMeta({
        'lastSyncAtEpochMs': cursor,
        'lastSyncUserId': 'user-a',
      });
      final restoredId = await TrackerEntryWriter.restoreEntry(
        id: id,
        trackerId: trackerId,
      );
      SyncService.stopBackground();
      expect(requests, isEmpty);
      expect(
        HiveService.readEntry(restoredId)?['createdAtEpochMs'],
        greaterThan(cursor),
      );
      heldTable = 'none';
      release.complete();
      await SyncService.syncNow();
      expect(HiveService.readEntry(id), original);
      expect(HiveService.readEntry(restoredId)?['isDeleted'], false);
      final uploads = encryptedEntryUploads();
      // Şifreli yolda silme bayrağı şifreli yükün İÇİNDEDİR (telde görünmez);
      // eski silinmiş kayıt yeniden gönderilebilir. Diriltme yok ölçütü: eski
      // kimlik gönderilirse güncelleme zamanı DEĞİŞMEMİŞ olmalı (yeni bir
      // düzenleme değil, aynı silinmiş durum); yeni yükleme yalnız geri
      // yüklenen kopyadır.
      final fresh = uploads.where((r) => r['id'] != id).toList();
      expect(fresh, hasLength(1));
      final row = fresh.single;
      expect(row['id'], restoredId);
      // Eski silinmiş kimlik gönderilirse YÜKÜ ÇÖZÜLÜP bakılır: hâlâ silinmiş,
      // aynı güncelleme zamanı (diriltilmemiş, yeniden düzenlenmemiş).
      for (final sent in uploads.where((r) => r['id'] == id)) {
        expect(
          DateTime.parse(sent['updated_at'] as String).millisecondsSinceEpoch,
          original['updatedAtEpochMs'],
          reason: 'old tombstone must not be re-edited or resurrected',
        );
        final decodedOld = await EncryptedSyncRowCodec.fromRow(
          row: sent,
          keyResolver: SyncKeyService.getKeyForVersion,
        );
        expect(
          decodedOld.payload['isDeleted'],
          isTrue,
          reason: 'old tombstone must stay deleted on the wire',
        );
      }
      expect(row['user_id'], 'user-a');
      expect(row.containsKey('value_num'), isFalse);
      // Geri yüklenen kopya: yük çözülür; canlı kayıt ve geri yükleme kaynağı
      // üstverisi telde (şifreli yükte) gerçekten gider, yalnız yerelde kalmaz.
      final decodedNew = await EncryptedSyncRowCodec.fromRow(
        row: row,
        keyResolver: SyncKeyService.getKeyForVersion,
      );
      expect(decodedNew.payload['isDeleted'], isFalse);
      expect(decodedNew.payload['valueNum'], 6.5);
      expect(decodedNew.payload['meta'], {
        'source': 'manual',
        trackerEntryRestoreSourceKey: id,
      });
      expect(HiveService.readEntry(restoredId)?['meta'], {
        'source': 'manual',
        trackerEntryRestoreSourceKey: id,
      });
      expect(HiveService.readScopedMeta()['syncStatus'], 'success');
    },
  );

  for (final table in ['trackers', 'tracker_entries']) {
    test(
      '$table: aynı satır yeniden çekilince günlüğe satır eklenmez',
      () async {
        heldTable = table;
        release.complete();
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        final journal = DriftWriteJournalStore(db);
        TrackerEntryGateWriter.executor = DriftJournalExecutor(
          journal: journal,
          data: TrackerHiveExecutor(others: FakeExecutor()),
          inverseCipher: AesGcmInverseCipher(
            () async =>
                Uint8List.fromList(List<int>.generate(32, (i) => i + 9)),
          ),
        );
        addTearDown(() async {
          TrackerEntryGateWriter.executor = null;
          await db.close();
        });
        // İlk çekiş satırı yazar; sabitleme ve hedef yalnız bu cihazdadır.
        await SyncService.syncNow();
        Future<int> rows() async =>
            (await journal.journalByStatus(JournalStatus.applied)).length;
        expect(await rows(), 1);
        if (table == 'trackers') {
          await HiveService.writeTracker('remote-tracker', {
            ...HiveService.readTracker('remote-tracker')!,
            'pinnedRank': 1,
            'targetValue': 8.0,
          });
        }
        await SyncService.syncNow();
        await SyncService.syncNow();
        expect(HiveService.readScopedMeta()['syncStatus'], 'success');
        expect(await rows(), 1);
        if (table == 'trackers') {
          final row = HiveService.readTracker('remote-tracker')!;
          expect((row['pinnedRank'], row['targetValue']), (1, 8.0));
        }
      },
    );
  }

  /// Yazma kapısını günlükle bağlar; [onIntent] ilk niyetten sonra, kayıt
  /// yazılmadan önce bir kez çalışır.
  DriftWriteJournalStore bindGate({Future<void> Function()? onIntent}) {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    var hook = onIntent;
    final journal = _HookedJournal(db, () async {
      final run = hook;
      hook = null;
      await run?.call();
    });
    TrackerEntryGateWriter.executor = DriftJournalExecutor(
      journal: journal,
      data: TrackerHiveExecutor(others: FakeExecutor()),
      inverseCipher: AesGcmInverseCipher(
        () async => Uint8List.fromList(List<int>.generate(32, (i) => i + 9)),
      ),
    );
    addTearDown(() async {
      TrackerEntryGateWriter.executor = null;
      await db.close();
    });
    return journal;
  }

  for (final (deleted, withPlain, stuck) in [
    (false, true, false),
    (true, true, false),
    (false, true, true),
    (true, true, true),
    (false, false, true),
    (true, false, true),
  ]) {
    test('aynı girdi yeniden çekilince yazılmaz: silinmiş=$deleted, eski düz '
        'satır=$withPlain, imleç ilerlemiyor=$stuck', () async {
      final bytes = List<int>.generate(32, (i) => (i * 7 + 1) % 256);
      FlutterSecureStorage.setMockInitialValues({
        'lifeos_device_id': 'fixture-device',
        'lifeos_sync_key_active_version_user-a': '1',
        'lifeos_sync_key_v1_user-a': base64Encode(bytes),
      });
      SyncKeyService.setStorage(const FlutterSecureStorage());
      final plain = {...remoteEntry(), 'device_id': 'fixture-device'};
      final newer = timestamp.add(const Duration(seconds: 10)).toUtc();
      final payload = {
        ...TrackerEntryDto.fromRow(remoteEntry()).toLocal().toMap(),
        'note': 'Yeni',
        'isDeleted': deleted,
        'deviceId': 'remote-device',
        'updatedAtEpochMs': newer.millisecondsSinceEpoch,
      };
      final encrypted = await EncryptedSyncRowCodec.toRow(
        payload: payload,
        key: SecretKey(bytes),
        context: SyncRecordContext(
          userId: 'user-a',
          recordType: 'entry',
          id: 'remote-entry',
          schemaVersion: 1,
          keyVersion: 1,
          updatedAt: newer,
        ),
        deviceId: 'remote-device',
      );
      responder = (request) async {
        final id = request.url.queryParameters['id'];
        final table = request.url.pathSegments.last;
        // Gönderim düşerse eşitleme başarısız olur ve imleç ilerlemez.
        if (stuck && request.method != 'GET') {
          return reply(request, {'message': 'fixture'}, status: 500);
        }
        if (id != null && id.startsWith('eq.')) return reply(request, null);
        if (request.method != 'GET' || id != null) return reply(request, []);
        return reply(request, [
          if (table == 'tracker_entries' && withPlain) plain,
          if (table == kEncryptedSyncTable)
            ...afterChange(numbered([encrypted]), request.url.queryParameters),
        ]);
      };
      final journal = bindGate();
      Future<int> rows() async =>
          (await journal.journalByStatus(JournalStatus.applied)).length;

      final status = stuck ? isNot('success') : 'success';
      await SyncService.syncNow();
      expect(HiveService.readScopedMeta()['syncStatus'], status);
      await SyncService.syncNow();
      final settled = await rows();
      if (!withPlain) expect(settled, 1);
      for (var i = 0; i < 3; i++) {
        await SyncService.syncNow();
      }
      expect(HiveService.readScopedMeta()['syncStatus'], status);
      if (stuck) expect(HiveService.readScopedMeta()['lastSyncAtEpochMs'], 0);
      expect(await rows(), settled);
      final row = HiveService.readEntry('remote-entry')!;
      expect(row['note'], 'Yeni');
      expect(row['isDeleted'], deleted);
      expect(row['updatedAtEpochMs'], newer.millisecondsSinceEpoch);
      expect(row['deviceId'], 'remote-device');
    });
  }

  for (final table in ['trackers', 'tracker_entries']) {
    test('$table: çekiş yazılırken gelen daha yeni yerel düzenleme '
        'kalır', () async {
      heldTable = table;
      release.complete();
      final tracker = table == 'trackers';
      final id = tracker ? 'remote-tracker' : 'remote-entry';
      Map<String, dynamic>? row() =>
          tracker ? HiveService.readTracker(id) : HiveService.readEntry(id);
      Future<void> put(int at, String text) {
        final base = tracker
            ? TrackerDto.fromRow(remoteTracker()).toLocal().toMap()
            : TrackerEntryDto.fromRow(remoteEntry()).toLocal().toMap();
        final next = {
          ...base,
          tracker ? 'title' : 'note': text,
          'updatedAtEpochMs': at,
          'deviceId': 'fixture-device',
        };
        return tracker
            ? HiveService.writeTracker(id, next)
            : HiveService.writeTrackerEntry(id, next);
      }

      final at = timestamp.millisecondsSinceEpoch;
      // A plain time counts from the first zone it was seen in (L2-133).
      await put(plainVersionTime(timestamp.toIso8601String()) - 1000, 'Eski');
      var reached = false;
      bindGate(
        onIntent: () async {
          reached = true;
          await put(at + 1000, 'Yerel');
        },
      );
      await SyncService.syncNow();
      expect(reached, isTrue);
      expect(row()![tracker ? 'title' : 'note'], 'Yerel');
      expect(row()!['updatedAtEpochMs'], at + 1000);
    });
  }

  for (final edited in [false, true]) {
    test('yeniden eşitleme: silinirken düzenlenen kayıt kalır, '
        'düzenlendi=$edited', () async {
      heldTable = 'none';
      release.complete();
      final at = timestamp.millisecondsSinceEpoch;
      final entry = {
        ...TrackerEntryDto.fromRow(remoteEntry()).toLocal().toMap(),
        'updatedAtEpochMs': at,
      };
      await HiveService.writeTrackerEntry(
        'remote-entry',
        entry,
        pendingSync: false,
        locallyCreated: false,
      );
      await HiveService.updateScopedMeta({
        'lastSyncAtEpochMs': at + 1000,
        'lastSyncUserId': 'user-a',
        kResurrectionHeldMetaKey: {'remote-entry': at},
      });
      var reached = false;
      bindGate(
        onIntent: () async {
          reached = true;
          if (!edited) return;
          await HiveService.writeTrackerEntry('remote-entry', {
            ...entry,
            'note': 'Yerel',
            'updatedAtEpochMs': at + 5000,
          });
        },
      );
      final result = await SyncService.resync();
      expect(reached, isTrue);
      expect(result!.removedAbsent, edited ? 0 : 1);
      expect(
        HiveService.readEntry('remote-entry')?['note'],
        edited ? 'Yerel' : isNull,
      );
    });
  }

  test('yeniden eşitleme sürerken kalıcı silinen kaydın kopyası yedeğe geri '
      'yazılmaz', () async {
    heldTable = 'none';
    release.complete();
    final entry = TrackerEntryDto.fromRow(remoteEntry()).toLocal().toMap();
    for (final id in ['e-gone', 'e-stay']) {
      await HiveService.writeTrackerEntry(id, {...entry, 'id': id});
    }
    final inner = responder;
    var erased = false;
    // Sondaki eşitleme kopyayı yeniden temizler: her yazım tek tek izlenir.
    final written = <String>[];
    StreamSubscription<BoxEvent>? watch;
    addTearDown(() => watch?.cancel());
    responder = (request) async {
      if (!erased && request.url.pathSegments.last == kEncryptedSyncTable) {
        erased = true;
        expect(jsonEncode(ResyncBackupStore.read()), contains('e-gone'));
        await HiveService.writePermanentErasures({'e-gone': 'entry'});
        await ErasedRecordCopies.purge();
        expect(jsonEncode(ResyncBackupStore.read()), isNot(contains('e-gone')));
        await pumpEventQueue();
        watch = Hive.box<dynamic>(
          ResyncBackupStore.boxName,
        ).watch().listen((event) => written.add(jsonEncode(event.value)));
      }
      return inner(request);
    };
    expect(await SyncService.resync(), isNotNull);
    expect(erased, isTrue);
    await pumpEventQueue();
    expect(written, isNotEmpty);
    expect(written.join(), isNot(contains('e-gone')));
    final backup = jsonEncode(ResyncBackupStore.read());
    expect(backup, contains('e-stay'));
    expect(backup, isNot(contains('e-gone')));
  });
}

class _HookedJournal extends DriftWriteJournalStore {
  _HookedJournal(super.db, this._onIntent);
  final Future<void> Function() _onIntent;

  @override
  Future<void> putJournal(JournalEntry e) async {
    await super.putJournal(e);
    if (e.status == JournalStatus.intent) await _onIntent();
  }
}
