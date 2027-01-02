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
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/services/tracker_erasure_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/erasure_read_place.dart';
import 'package:lifeos/core/sync/sync_send_queue.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../support/encrypted_sync_server.dart';

const owner = '11111111-1111-1111-1111-111111111111';
const other = '22222222-2222-2222-2222-222222222222';
const root = '10000000-0000-0000-0000-000000000001';
const retained = '10000000-0000-0000-0000-000000000002';
const entry = '11000000-0000-0000-0000-000000000001';
const remoteEntry = '11000000-0000-0000-0000-000000000002';
const encryptedEntry = '11000000-0000-0000-0000-000000000003';
const plan = '12000000-0000-0000-0000-000000000001';

void main() {
  // Senkron motoru testleri: yayında kapalı olan bulut senkronu burada açık.
  setUpAll(() => SyncService.debugCloudSyncAvailableOverride = true);
  tearDownAll(() => SyncService.debugCloudSyncAvailableOverride = null);
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late SupabaseClient client;
  late Map<String, List<Map<String, dynamic>>> tables;
  late List<http.Request> requests;
  late int serverPageCap;
  late List<({String table, Map<String, String> query, List<String> ids})>
  collectionPages;
  Future<http.Response?> Function(http.Request)? intercept;
  final keyBytes = List.generate(32, (i) => (i * 7 + 3) % 256);
  final at = DateTime.utc(2026, 9, 13, 9);

  http.Response response(http.Request r, Object value, [int status = 200]) =>
      http.Response(
        jsonEncode(value),
        status,
        request: r,
        headers: {'content-type': 'application/json'},
      );

  void marker(String id, String type) {
    if (tables['tracker_erasure_markers']!.any((r) => r['id'] == id)) return;
    tables['tracker_erasure_markers']!.add({
      'user_id': owner,
      'id': id,
      'entity_type': type,
      'deleted_at': at.toIso8601String(),
    });
  }

  Future<void> authAs(String user) async {
    String encode(Object v) =>
        base64Url.encode(utf8.encode(jsonEncode(v))).replaceAll('=', '');
    final token =
        '${encode({'alg': 'HS256'})}.${encode({'sub': user, 'exp': DateTime.now().add(const Duration(hours: 2)).millisecondsSinceEpoch ~/ 1000})}.fixture-signature';
    await client.auth.recoverSession(
      jsonEncode(
        Session(
          accessToken: token,
          refreshToken: 'synthetic-refresh',
          tokenType: 'bearer',
          user: User(
            id: user,
            appMetadata: {},
            userMetadata: {},
            aud: 'authenticated',
            createdAt: at.toIso8601String(),
          ),
        ).toJson(),
      ),
    );
  }

  Map<String, dynamic> localTracker(String id, {bool archived = true}) => {
    'id': id,
    'title': 'synthetic-private-title',
    'icon': 'category',
    'colorHex': '#5B8DEF',
    'sortOrder': 0,
    'isArchived': archived,
    'valueType': 'numeric',
    'unit': 'count',
    'createdAtEpochMs': at.millisecondsSinceEpoch,
    'updatedAtEpochMs': at.millisecondsSinceEpoch,
  };

  Future<void> localContent() async {
    await HiveService.writeTracker(root, localTracker(root));
    await HiveService.writeTrackerEntry(entry, {
      'id': entry,
      'trackerId': root,
      'note': 'synthetic-private-note',
      'occurredAtEpochMs': at.millisecondsSinceEpoch,
      'entryDateEpochMs': at.millisecondsSinceEpoch,
      'createdAtEpochMs': at.millisecondsSinceEpoch,
      'updatedAtEpochMs': at.millisecondsSinceEpoch,
      'isDeleted': false,
    });
    await HiveService.writeTrackerPlan(plan, {
      'id': plan,
      'trackerId': root,
      'title': 'synthetic-private-plan',
      'cadence': 'weekly',
      'createdAtEpochMs': at.millisecondsSinceEpoch,
      'updatedAtEpochMs': at.millisecondsSinceEpoch,
    });
  }

  Future<void> encryptedChild(
    String id,
    String parent, {
    int version = 1,
  }) async {
    tables[kEncryptedSyncTable]!.add(
      await EncryptedSyncRowCodec.toRow(
        payload: {'id': id, 'trackerId': parent, 'note': 'synthetic-secret'},
        key: SecretKey(keyBytes),
        deviceId: 'remote-device',
        context: SyncRecordContext(
          userId: owner,
          recordType: 'entry',
          id: id,
          schemaVersion: 1,
          keyVersion: version,
          updatedAt: at,
        ),
      ),
    );
  }

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_erasure_sdk_');
    ScopeService.setCurrentUserId(owner);
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': 'fixture-device',
      'lifeos_sync_key_v1_$owner': base64Encode(keyBytes),
      'lifeos_sync_key_active_version_$owner': '1',
    });
    SyncKeyService.setStorage(const FlutterSecureStorage());
    DeviceIdService.debugResetCacheForTesting();
    await HiveService.initForTesting(
      fixture.path,
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 19 + 5) % 256)),
    );
    await HiveService.updateScopedMeta({
      'syncEnabled': true,
      'lastSyncAtEpochMs': 0,
      // LIFE-096: düz yazım yolu kapalı; eşitleme yalnız şifreli yolla koşar.
      'encryptedSyncEnabled': true,
    });
    tables = {
      'trackers': [
        for (final id in [root, retained])
          {
            'user_id': owner,
            'id': id,
            'title': 'synthetic-private-title',
            'value_type': 'number',
            'is_archived': true,
            'created_at': at.toIso8601String(),
            'updated_at': at.toIso8601String(),
          },
      ],
      'tracker_entries': [
        for (final id in [entry, remoteEntry])
          {
            'user_id': owner,
            'id': id,
            'tracker_id': root,
            'note': 'synthetic-private-note',
            'occurred_at': at.toIso8601String(),
            'created_at': at.toIso8601String(),
            'updated_at': at.toIso8601String(),
          },
      ],
      'tracker_erasure_markers': [],
      kEncryptedSyncTable: [],
    };
    requests = [];
    serverPageCap = 1;
    collectionPages = [];
    intercept = null;
    client = SupabaseClient(
      'https://fixture.invalid',
      'synthetic-anon-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient((r) async {
        requests.add(r);
        final overridden = await intercept?.call(r);
        if (overridden != null) return overridden;
        final table = r.url.pathSegments.last;
        if (table == 'erase_tracker_records') {
          final data = jsonDecode(r.body) as Map;
          final roots = List<String>.from(data['tracker_ids'] as List);
          final entries = List<String>.from(data['entry_ids'] as List);
          final plans = List<String>.from(data['plan_ids'] as List);
          for (final id in roots) {
            marker(id, 'tracker');
          }
          for (final row in tables['tracker_entries']!) {
            if (roots.contains(row['tracker_id'])) {
              marker(row['id'] as String, 'entry');
            }
          }
          for (final id in entries) {
            marker(id, 'entry');
          }
          for (final id in plans) {
            marker(id, 'plan');
          }
          tables['trackers']!.removeWhere((e) => roots.contains(e['id']));
          tables['tracker_entries']!.removeWhere(
            (e) => roots.contains(e['tracker_id']) || entries.contains(e['id']),
          );
          final ids = tables['tracker_erasure_markers']!
              .map((e) => e['id'])
              .toSet();
          tables[kEncryptedSyncTable]!.removeWhere(
            (e) => ids.contains(e['id']),
          );
          return response(r, true);
        }
        if (r.method == 'PATCH' &&
            (table == 'trackers' || table == 'tracker_entries')) {
          final query = r.url.queryParameters;
          // A PATCH must evaluate every observed-content filter against the
          // current server row. Returning an empty response without applying
          // the mutation would make an unrelated post-erasure edit look lost.
          expect(query['user_id'], startsWith('eq.'));
          expect(query['id'], startsWith('eq.'));
          expect(query['select'], 'id');
          final replacement = Map<String, dynamic>.from(
            jsonDecode(r.body) as Map,
          );
          final matched = <Map<String, dynamic>>[];
          for (final row in tables[table]!) {
            var accepts = true;
            for (final filter in query.entries) {
              if (filter.key == 'select') continue;
              final actual = row[filter.key];
              if (filter.value == 'is.null') {
                accepts = actual == null;
              } else if (filter.value.startsWith('eq.')) {
                final expected = filter.value.substring(3);
                accepts =
                    actual != null &&
                    (actual is num ||
                            actual is bool ||
                            actual is Map ||
                            actual is List
                        ? equals(jsonDecode(expected)).matches(actual, {})
                        : actual.toString() == expected);
              } else {
                throw StateError('Unsupported PATCH filter: $filter');
              }
              if (!accepts) break;
            }
            if (!accepts) continue;
            expect(replacement['user_id'], row['user_id']);
            expect(replacement['id'], row['id']);
            row.addAll(replacement);
            matched.add({'id': row['id']});
          }
          return response(r, matched);
        }
        if (r.method != 'GET') return response(r, newRowsOf(r) ?? []);
        var rows = [...tables[table] ?? <Map<String, dynamic>>[]];
        if (table == kEncryptedSyncTable) {
          rows = afterChange(numbered(rows), r.url.queryParameters);
        }
        for (final e in r.url.queryParameters.entries) {
          if (e.value.startsWith('eq.')) {
            rows = rows
                .where((row) => row[e.key].toString() == e.value.substring(3))
                .toList();
          } else if (e.value.startsWith('gt.') && e.key != 'change_seq') {
            rows = rows
                .where(
                  (row) =>
                      row[e.key].toString().compareTo(e.value.substring(3)) > 0,
                )
                .toList();
          } else if (e.value.startsWith('in.(')) {
            final values = e.value
                .substring(4, e.value.length - 1)
                .replaceAll('"', '')
                .split(',');
            rows = rows
                .where((row) => values.contains(row[e.key].toString()))
                .toList();
          }
        }
        final ordering = r.url.queryParameters['order'];
        if (ordering != null) {
          // Apply the real client's URI, including its direction. Sorting
          // ascending unconditionally would hide a descending/keyset mismatch.
          rows.sort((a, b) {
            for (final term in ordering.split(',')) {
              final parts = term.split('.');
              final column = parts.first;
              final left = a[column];
              final right = b[column];
              if (left is num && right is num) {
                final order = left.compareTo(right);
                if (order != 0) return parts.contains('desc') ? -order : order;
                continue;
              }
              if (left == null || right == null) {
                if (left == right) continue;
                final nullFirst = parts.contains('nullsfirst');
                return left == null
                    ? (nullFirst ? -1 : 1)
                    : (nullFirst ? 1 : -1);
              }
              var comparison = left.toString().compareTo(right.toString());
              if (parts.contains('desc')) comparison = -comparison;
              if (comparison != 0) return comparison;
            }
            return 0;
          });
        }
        final limit = int.tryParse(r.url.queryParameters['limit'] ?? '');
        if (limit != null) rows = rows.take(limit).toList();
        // A synthetic server cap can be smaller than the requested page size.
        if (table == 'tracker_erasure_markers' ||
            table == kEncryptedSyncTable) {
          rows = rows.take(serverPageCap).toList();
          collectionPages.add((
            table: table,
            query: Map<String, String>.from(r.url.queryParameters),
            ids: rows.map((row) => row['id'] as String).toList(),
          ));
        }
        return response(r, rows);
      }),
    );
    await authAs(owner);
    SyncService.clientForTesting = client;
    TrackerErasureService.clientForTesting = client;
  });

  tearDown(() async {
    SyncService.clientForTesting = null;
    TrackerErasureService.clientForTesting = null;
    await client.dispose();
    HiveService.debugClearOnDataChangedForTesting();
    await Hive.close();
    ScopeService.setCurrentUserId(null);
    await fixture.delete(recursive: true);
  });

  for (final cap in [1, 2]) {
    test(
      'remote marker pagination covers every owner ID under synthetic cap $cap',
      () async {
        serverPageCap = cap;
        tables['trackers'] = [];
        tables['tracker_entries'] = [];
        final ids = {
          for (var i = 1; i <= 5; i++)
            '50000000-0000-0000-0000-${i.toString().padLeft(12, '0')}',
        };
        // Reverse insertion order so the fixture must implement order=id.asc.
        for (final id in ids.toList().reversed) {
          marker(id, 'entry');
          await HiveService.writeTrackerEntry(id, {
            'id': id,
            'trackerId': root,
            'note': 'synthetic stale content',
            'createdAtEpochMs': at.millisecondsSinceEpoch,
            'updatedAtEpochMs': at.millisecondsSinceEpoch,
          });
        }
        // An independent owner must never enter the local marker set.
        tables['tracker_erasure_markers']!.add({
          'user_id': other,
          'id': '50000000-0000-0000-0000-000000000006',
          'entity_type': 'entry',
          'deleted_at': at.toIso8601String(),
        });

        expect(await TrackerErasureService.synchronize(), isTrue);
        expect(TrackerErasureService.isPending, isFalse);
        expect(
          HiveService.readTombstones().map((row) => row['id']).toSet(),
          ids,
        );
        for (final id in ids) {
          expect(HiveService.readEntry(id), isNull);
          expect(HiveService.readTombstone(id)?['permanent'], isTrue);
        }
        expect(
          HiveService.readTombstone('50000000-0000-0000-0000-000000000006'),
          isNull,
        );

        final pages = collectionPages
            .where((page) => page.table == 'tracker_erasure_markers')
            .toList();
        final firstPass = pages
            .takeWhile((page) => page.ids.isNotEmpty)
            .toList();
        final observed = [for (final page in firstPass) ...page.ids];
        expect(observed, ids.toList()..sort());
        expect(observed.toSet().length, ids.length);
        expect(
          pages[firstPass.length].ids,
          isEmpty,
          reason: 'Only an empty page proves the first full pass ended',
        );
        expect(firstPass.length, (ids.length / cap).ceil());
        for (var index = 0; index < firstPass.length; index++) {
          final page = firstPass[index];
          expect(page.query['user_id'], 'eq.$owner');
          expect(page.query['order'], 'id.asc.nullslast');
          expect(page.query['limit'], '200');
          expect(page.ids.length, lessThanOrEqualTo(cap));
          if (index == 0) {
            expect(page.query.containsKey('id'), isFalse);
          } else {
            expect(page.query['id'], 'gt.${firstPass[index - 1].ids.last}');
          }
        }
      },
    );
  }

  test(
    'SDK archive delete erases plaintext remote-only children and encrypted copies while preserving unrelated data',
    () async {
      await localContent();
      await encryptedChild(encryptedEntry, root);
      await encryptedChild('11000000-0000-0000-0000-000000000004', retained);
      // L2-130: a record that waits for room is asked again at once.
      final queue = SyncSendQueue.read()
        ..wait(
          retained,
          kind: 'tracker',
          at: 1,
          reason: SyncSendReason.quota,
          now: DateTime.now().millisecondsSinceEpoch,
        );
      expect(queue[retained]!.nextTryAt, isPositive);
      await HiveService.updateScopedMeta({
        'syncEnabled': false,
        kSyncSendQueueMetaKey: queue.toMeta(),
      });
      final result = await TrackerErasureService.deleteArchived([root]);
      expect(result.deletedCount, 1);
      expect(result.remotePending, false);
      expect(TrackerErasureService.isPending, false);
      expect(SyncSendQueue.read()[retained]!.nextTryAt, 0);
      expect(tables['trackers']!.map((r) => r['id']), [retained]);
      expect(tables['tracker_entries'], isEmpty);
      expect(tables[kEncryptedSyncTable]!.map((r) => r['id']), [
        '11000000-0000-0000-0000-000000000004',
      ]);
      expect(HiveService.readTracker(root), isNull);
      expect(HiveService.readEntry(entry), isNull);
      expect(HiveService.readTrackerPlan(plan), isNull);
      for (final id in [root, entry, remoteEntry, encryptedEntry, plan]) {
        expect(HiveService.readTombstone(id)?['permanent'], true);
      }
      expect(HiveService.readScopedMeta()['syncEnabled'], false);
      expect(
        requests.where(
          (r) =>
              r.method != 'GET' &&
              r.url.pathSegments.last != 'erase_tracker_records',
        ),
        isEmpty,
      );
      expect(
        requests
            .where((r) => r.method == 'GET')
            .every((r) => r.url.queryParameters['user_id'] == 'eq.$owner'),
        true,
      );
    },
  );

  test(
    'fresh-cursor sync drains offline intent BEFORE pulling old private content',
    () async {
      await localContent();
      TrackerErasureService.clientForTesting = null;
      final deleted = await TrackerErasureService.deleteArchived([root]);
      expect(deleted.remotePending, true);
      await SyncService.syncNow();
      expect(tables['trackers']!.any((r) => r['id'] == root), false);
      expect(tables['tracker_entries'], isEmpty);
      expect(HiveService.readTracker(root), isNull);
      expect(HiveService.readEntry(entry), isNull);
      expect(HiveService.readScopedMeta()['syncStatus'], 'success');
      expect(requests.first.url.pathSegments.last, 'tracker_erasure_markers');
    },
  );

  test(
    'another device applies owner markers before uploading its stale local copy',
    () async {
      await localContent();
      marker(root, 'tracker');
      await SyncService.syncNow();
      expect(HiveService.readTracker(root), isNull);
      expect(HiveService.readEntry(entry), isNull);
      expect(HiveService.readTrackerPlan(plan), isNull);
      // Full reconciliation can skip an unchanged remote tracker. Make an
      // explicit edit to prove unrelated data remains writable after erasure.
      final unrelated = HiveService.readTracker(retained);
      expect(unrelated, isNotNull);
      await HiveService.writeTracker(retained, {
        ...unrelated!,
        'title': 'synthetic unrelated edit',
        'updatedAtEpochMs': at
            .add(const Duration(seconds: 1))
            .millisecondsSinceEpoch,
      });
      // Yalnız İKİNCİ koşunun (düzenlemeden sonraki) istekleri ölçülür.
      final beforeEdit = requests.length;
      await SyncService.syncNow();
      // LIFE-096: düzenleme yalnız şifreli tabloya gider; düz tablo DEĞİŞMEZ.
      expect(
        tables['trackers']!.single['title'],
        isNot('synthetic unrelated edit'),
      );
      expect(HiveService.readTracker(root), isNull);
      final uploaded = requests
          .skip(beforeEdit)
          .where(
            (r) =>
                (r.method == 'POST' || r.method == 'PATCH') &&
                r.url.pathSegments.last == kEncryptedSyncTable,
          )
          .toList();
      expect(
        uploaded,
        isNotEmpty,
        reason: 'Unrelated tracker remains writable',
      );
      final sentTitles = <String>[];
      for (final request in uploaded) {
        final decoded = jsonDecode(request.body);
        final rows = decoded is List ? decoded : [decoded];
        expect(rows.map((r) => r['id']), [retained]);
        for (final row in rows) {
          final opened = await EncryptedSyncRowCodec.fromRow(
            row: Map<String, dynamic>.from(row as Map),
            keyResolver: SyncKeyService.getKeyForVersion,
          );
          sentTitles.add(opened.payload['title'] as String);
        }
      }
      expect(
        sentTitles,
        contains('synthetic unrelated edit'),
        reason: 'the edit itself (not only the id) must reach the wire',
      );
    },
  );

  // Kinds of a later app: `record`, and one no app of today has a name for.
  for (final kind in ['record', 'later_kind']) {
    test('a marker of the kind $kind stops nothing, and its id stays '
        'erased', () async {
      marker(other, kind);
      await HiveService.writeTracker(retained, localTracker(retained));
      for (var run = 0; run < 2; run++) {
        await SyncService.syncNow();
        expect(HiveService.readScopedMeta()['syncStatus'], 'success');
      }
      expect(TrackerErasureService.isPending, isFalse);
      expect(HiveService.readTombstone(other)?['permanent'], isTrue);
      expect(HiveService.readTombstone(other)?['entityType'], kind);
      expect(HiveService.isPermanentlyErased(other), isTrue);
      expect(HiveService.readTracker(retained), isNotNull);
      // Only its own kinds are erased by this service.
      expect(
        requests.where(
          (r) => r.url.pathSegments.last == 'erase_tracker_records',
        ),
        isEmpty,
      );
    });

    test('a marker of the kind $kind beside an erased tracker is not sent '
        'and not waited for', () async {
      await localContent();
      marker(other, kind);
      final result = await TrackerErasureService.deleteArchived([root]);
      expect(result.remotePending, isFalse);
      // The server lost it, as after a restored copy.
      tables['tracker_erasure_markers']!.removeWhere((m) => m['id'] == other);
      expect(await TrackerErasureService.synchronize(), isTrue);
      final sent = requests.where(
        (r) => r.url.pathSegments.last == 'erase_tracker_records',
      );
      expect(sent, isNotEmpty);
      for (final request in sent) {
        expect(request.body, isNot(contains(other)));
      }
    });
  }

  test('a row of the kind record beside an erased tracker stops nothing, and '
      'an entry of the tracker is still found', () async {
    await localContent();
    final record = await EncryptedSyncRowCodec.toRow(
      payload: {'id': other, 'form': 'synthetic'},
      key: SecretKey(keyBytes),
      deviceId: 'remote-device',
      context: SyncRecordContext(
        userId: owner,
        recordType: 'record',
        id: other,
        schemaVersion: 2,
        keyVersion: 1,
        updatedAt: at,
      ),
    );
    tables[kEncryptedSyncTable]!.add(record);
    await encryptedChild(encryptedEntry, root);
    marker(root, 'tracker');

    await SyncService.syncNow();

    expect(TrackerErasureService.isPending, isFalse);
    expect(
      HiveService.readScopedMeta()['syncStatus'],
      kSyncStatusUpdateApp,
      reason: 'the record waits for a later app, nothing failed',
    );
    expect(HiveService.isPermanentlyErased(encryptedEntry), isTrue);
    final left = tables[kEncryptedSyncTable]!.map((r) => r['id']);
    expect(left, contains(other));
    expect(left, isNot(contains(encryptedEntry)));
  });

  test('a row of a kind without a name here leaves the check open', () async {
    await localContent();
    tables[kEncryptedSyncTable]!.add({
      'user_id': owner,
      'id': other,
      'record_type': 'later_kind',
    });
    final result = await TrackerErasureService.deleteArchived([root]);
    expect(result.remotePending, isTrue);
  });

  test('more than 1,000 pages are read to the end after an erase', () async {
    await localContent();
    tables[kEncryptedSyncTable] = [
      for (var n = 1; n <= 1001; n++)
        {
          'user_id': owner,
          'id': '10000000-0000-0000-0001-${'$n'.padLeft(12, '0')}',
          'record_type': 'tracker',
        },
    ];
    // Behind all of them.
    await encryptedChild('f1000000-0000-0000-0000-000000000001', root);
    final result = await TrackerErasureService.deleteArchived([root]);
    expect(result.remotePending, isFalse);
    expect(tables[kEncryptedSyncTable], hasLength(1001));
    expect(
      collectionPages.where((p) => p.table == kEncryptedSyncTable).length,
      greaterThan(2000),
    );
  }, timeout: const Timeout(Duration(minutes: 2)));

  for (final problem in [
    'missing-migration',
    'missing-key',
    'corrupt-cipher',
    'rpc-false',
    'readback-content',
  ]) {
    test(
      '$problem leaves remote erasure pending without restoring local content',
      () async {
        await localContent();
        if (problem == 'missing-key') {
          await encryptedChild(encryptedEntry, root, version: 2);
        }
        if (problem == 'corrupt-cipher') {
          await encryptedChild(encryptedEntry, root);
          tables[kEncryptedSyncTable]!.single['ciphertext_b64'] = 'broken';
        }
        intercept = (r) async {
          final table = r.url.pathSegments.last;
          if (problem == 'missing-migration' &&
              table == 'tracker_erasure_markers') {
            return response(r, {
              'code': '42P01',
              'message': 'missing migration',
            }, 404);
          }
          if (problem == 'rpc-false' && table == 'erase_tracker_records') {
            return response(r, false);
          }
          if (problem == 'readback-content' && table == 'trackers') {
            return response(r, [
              {'id': root},
            ]);
          }
          return null;
        };
        final result = await TrackerErasureService.deleteArchived([root]);
        expect(result.remotePending, true);
        expect(TrackerErasureService.isPending, true);
        expect(HiveService.readTracker(root), isNull);
        expect(HiveService.readTrackerPlan(plan), isNull);
        expect(HiveService.readTombstone(root)?['permanent'], true);
      },
    );
  }

  test(
    'retry after outage is idempotent and clears pending only after readback',
    () async {
      await localContent();
      intercept = (r) async => response(r, {'message': 'unavailable'}, 400);
      expect(
        (await TrackerErasureService.deleteArchived([root])).remotePending,
        true,
      );
      intercept = null;
      expect(await TrackerErasureService.synchronize(), true);
      final first = jsonEncode(tables);
      expect(await TrackerErasureService.synchronize(), true);
      expect(jsonEncode(tables), first);
      expect(TrackerErasureService.isPending, false);
    },
  );

  test(
    'RPC true without a persisted owner marker is not a completed erasure',
    () async {
      await localContent();
      tables['trackers'] = [];
      tables['tracker_entries'] = [];
      intercept = (r) async =>
          r.url.pathSegments.last == 'erase_tracker_records'
          ? response(r, true)
          : null;
      final result = await TrackerErasureService.deleteArchived([root]);
      expect(result.remotePending, true);
      expect(TrackerErasureService.isPending, true);
    },
  );

  for (final transition in ['scope', 'session', 'wipe']) {
    // Account/wipe lifetimes are independent of erasure completion ordering.
    test(
      'late $transition cannot apply markers or write another account',
      () async {
        marker(root, 'tracker');
        final requested = Completer<void>();
        final release = Completer<void>();
        intercept = (r) async {
          if (!requested.isCompleted) {
            requested.complete();
            await release.future;
          }
          return null;
        };
        final pending = TrackerErasureService.synchronize();
        final assertion = expectLater(
          pending,
          throwsA(isA<BackupOperationCancelled>()),
        );
        await requested.future;
        if (transition == 'scope') ScopeService.setCurrentUserId(other);
        if (transition == 'session') await authAs(owner);
        if (transition == 'wipe') await BackupLifecycle.wipe(() async {});
        release.complete();
        await assertion;
        expect(HiveService.readTombstones(), isEmpty);
        expect(requests.length, 1);
      },
    );
  }

  for (final held in ['trackers', 'tracker_entries', kEncryptedSyncTable]) {
    test(
      'late $held response cannot resurrect a concurrently erased record',
      () async {
        await localContent();
        final snapshot = held == kEncryptedSyncTable
            ? [
                await EncryptedSyncRowCodec.toRow(
                  payload: HiveService.readEntry(entry)!,
                  key: SecretKey(keyBytes),
                  deviceId: 'remote-device',
                  context: SyncRecordContext(
                    userId: owner,
                    recordType: 'entry',
                    id: entry,
                    schemaVersion: 1,
                    keyVersion: 1,
                    updatedAt: at,
                  ),
                ),
              ]
            : [Map<String, dynamic>.from(tables[held]!.first)];
        if (held == kEncryptedSyncTable) {
          await HiveService.updateScopedMeta({'encryptedSyncEnabled': true});
        }
        final requested = Completer<void>();
        final release = Completer<void>();
        intercept = (r) async {
          if (r.method == 'GET' &&
              r.url.pathSegments.last == held &&
              r.url.queryParameters['user_id'] == 'eq.$owner' &&
              r.url.queryParameters.containsKey('order') &&
              !(r.url.queryParameters['id'] ?? '').startsWith('eq.') &&
              !requested.isCompleted) {
            requested.complete();
            await release.future;
            return response(
              r,
              held == kEncryptedSyncTable ? numbered(snapshot) : snapshot,
            );
          }
          return null;
        };
        final sync = SyncService.syncNow();
        await requested.future;
        expect(
          (await TrackerErasureService.deleteArchived([root])).remotePending,
          false,
        );
        release.complete();
        await sync;
        expect(HiveService.readTracker(root), isNull);
        expect(HiveService.readEntry(entry), isNull);
        expect(HiveService.readTrackerPlan(plan), isNull);
        expect(HiveService.readScopedMeta()['syncStatus'], 'success');
      },
    );
  }

  test('an older readback cannot acknowledge a newly queued erasure', () async {
    await localContent();
    var queued = false;
    intercept = (r) async {
      if (!queued &&
          r.method == 'GET' &&
          r.url.pathSegments.last == 'trackers') {
        queued = true;
        await HiveService.writePermanentErasures({retained: 'tracker'});
        await HiveService.updateScopedMeta({'trackerErasurePending': true});
      }
      return null;
    };
    final result = await TrackerErasureService.deleteArchived([root]);
    expect(queued, true);
    expect(result.remotePending, true);
    expect(TrackerErasureService.isPending, true);
    expect(
      tables['tracker_erasure_markers']!.any((r) => r['id'] == retained),
      false,
    );
    intercept = null;
    expect(await TrackerErasureService.synchronize(), true);
    expect(tables['trackers'], isEmpty);
  });

  for (final malformed in ['owner', 'id', 'type', 'repeated-page']) {
    test('malformed $malformed marker coverage fails closed', () async {
      await localContent();
      final row = <String, dynamic>{
        'id': root,
        'entity_type': 'tracker',
        'user_id': owner,
        'deleted_at': at.toIso8601String(),
      };
      if (malformed == 'owner') row['user_id'] = other;
      if (malformed == 'id') row['id'] = 'invalid';
      if (malformed == 'type') row['entity_type'] = 'Not a name';
      intercept = (r) async =>
          r.url.pathSegments.last == 'tracker_erasure_markers'
          ? response(r, [row])
          : null;
      final result = await TrackerErasureService.deleteArchived([root]);
      expect(result.remotePending, true);
      expect(TrackerErasureService.isPending, true);
      expect(requests.where((r) => r.method != 'GET'), isEmpty);
    });
  }

  test(
    'more than one RPC batch preserves every permanent ID with capped pages',
    () async {
      tables['trackers'] = [];
      tables['tracker_entries'] = [];
      final ids = {
        for (var i = 0; i < 201; i++)
          '80000000-0000-0000-0000-${i.toString().padLeft(12, '0')}': 'tracker',
      };
      await HiveService.writePermanentErasures(ids);
      expect(await TrackerErasureService.synchronize(), true);
      expect(
        tables['tracker_erasure_markers']!.map((r) => r['id']).toSet(),
        ids.keys.toSet(),
      );
      final calls = requests.where(
        (r) => r.url.pathSegments.last == 'erase_tracker_records',
      );
      expect(
        calls.length,
        4,
        reason: 'Two bounded batches, replayed idempotently',
      );
      for (final request in calls) {
        final data = jsonDecode(request.body) as Map;
        expect((data['tracker_ids'] as List).length, lessThanOrEqualTo(200));
      }
    },
  );

  group('the place up to which rows were looked through', () {
    Object? place() => HiveService.readScopedMeta()[kErasureReadPlaceMetaKey];
    Future<bool> later() => TrackerErasureService.synchronize(readAll: false);
    Iterable<Map<String, String>> looks() => collectionPages
        .where((p) => p.table == kEncryptedSyncTable)
        .map((p) => p.query)
        .where((q) => q['select'] != 'change_seq');

    test('belongs to one account', () async {
      await localContent();
      await encryptedChild(encryptedEntry, retained);
      await TrackerErasureService.deleteArchived([root]);
      final mine = place();
      expect(mine, isNotNull);

      // The same record is erased in the other account: the same digest.
      ScopeService.setCurrentUserId(other);
      await authAs(other);
      expect(place(), isNull);
      await HiveService.writePermanentErasures({
        for (final mark in tables['tracker_erasure_markers']!)
          mark['id'] as String: mark['entity_type'] as String,
      });
      for (final mark in [...tables['tracker_erasure_markers']!]) {
        tables['tracker_erasure_markers']!.add({...mark, 'user_id': other});
      }
      collectionPages.clear();
      expect(await later(), isTrue);
      expect(looks(), isNotEmpty);
      expect(looks().where((q) => q.containsKey('change_seq')), isEmpty);
      expect(place(), isNotNull);

      ScopeService.setCurrentUserId(owner);
      await authAs(owner);
      expect(place(), mine);
      collectionPages.clear();
      expect(await later(), isTrue);
      expect(looks().where((q) => !q.containsKey('change_seq')), isEmpty);
    });

    test('is not kept when the account changes during the look', () async {
      await localContent();
      await encryptedChild(encryptedEntry, retained);
      var asked = false;
      intercept = (r) async {
        if (!asked && r.url.queryParameters['select'] == 'change_seq') {
          asked = true;
          ScopeService.setCurrentUserId(other);
        }
        return null;
      };
      await expectLater(
        TrackerErasureService.deleteArchived([root]),
        throwsA(isA<BackupOperationCancelled>()),
      );
      expect(asked, isTrue);
      expect(place(), isNull);
      ScopeService.setCurrentUserId(owner);
      expect(place(), isNull);
      expect(TrackerErasureService.isPending, isTrue);
      expect(await later(), isTrue);
      expect(place(), isNotNull);
    });
  });

  test(
    'guest erasure never borrows a signed-in account for remote deletion',
    () async {
      ScopeService.setCurrentUserId(null);
      await localContent();
      final result = await TrackerErasureService.deleteArchived([root]);
      expect(result.remotePending, false);
      expect(result.deletedCount, 1);
      expect(requests, isEmpty);
      expect(tables['trackers']!.length, 2);
    },
  );
}
