import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lifeos/core/crypto/sync_envelope.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  final algorithm = AesGcm.with256bits();
  Future<SecretKey> newKey() => algorithm.newSecretKey();

  SyncRecordContext ctx({
    String userId = 'user-1',
    String recordType = 'entry',
    String id = 'entry-1',
    int schemaVersion = 1,
    int keyVersion = 1,
    DateTime? updatedAt,
  }) {
    return SyncRecordContext(
      userId: userId,
      recordType: recordType,
      id: id,
      schemaVersion: schemaVersion,
      keyVersion: keyVersion,
      updatedAt: updatedAt ?? DateTime.utc(2026, 8, 19, 12, 0, 0),
    );
  }

  const payload = <String, dynamic>{'valueNum': 42.5, 'note': 'kahve'};

  group('EncryptedSyncRepository paged pulls', () {
    late SupabaseClient client;
    late List<http.Request> requests;
    late List<Map<String, dynamic>> remote;
    late int serverCap;
    late Future<List<Map<String, dynamic>>> Function(http.Request) respond;

    String idAt(int index) =>
        '00000000-0000-0000-0000-${index.toString().padLeft(12, '0')}';

    Future<Map<String, dynamic>> encryptedRow(
      int index,
      SecretKey key, {
      DateTime? updatedAt,
      int keyVersion = 1,
    }) => EncryptedSyncRowCodec.toRow(
      payload: <String, dynamic>{'valueNum': index},
      key: key,
      context: ctx(
        id: idAt(index),
        updatedAt: updatedAt,
        keyVersion: keyVersion,
      ),
      deviceId: 'device-a',
    );

    void expectPageQuery(http.Request request, {DateTime? since}) {
      expect(request.method, 'GET');
      expect(request.url.path, '/rest/v1/$kEncryptedSyncTable');
      expect(request.url.queryParameters['user_id'], 'eq.user-1');
      expect(request.url.queryParameters['order'], 'id.asc.nullslast');
      expect(request.url.queryParameters['limit'], '200');
      expect(
        request.url.queryParameters['updated_at'],
        since == null ? isNull : 'gt.${since.toUtc().toIso8601String()}',
      );
    }

    setUp(() {
      requests = [];
      remote = [];
      serverCap = 2;
      respond = (request) async {
        final parameters = request.url.queryParameters;
        final user = parameters['user_id']?.substring(3);
        final after = parameters['id']?.substring(3);
        final sinceRaw = parameters['updated_at']?.substring(3);
        final since = sinceRaw == null ? null : DateTime.parse(sinceRaw);
        final matching =
            remote.where((row) {
              return row['user_id'] == user &&
                  (after == null ||
                      (row['id'] as String).compareTo(after) > 0) &&
                  (since == null ||
                      DateTime.parse(
                        row['updated_at'] as String,
                      ).isAfter(since));
            }).toList()..sort(
              (a, b) => (a['id'] as String).compareTo(b['id'] as String),
            );
        return matching.take(serverCap).toList();
      };
      client = SupabaseClient(
        'https://encrypted-sync-fixture.invalid',
        'fixture-publishable-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
        httpClient: MockClient((request) async {
          expect(request.url.host, 'encrypted-sync-fixture.invalid');
          requests.add(request);
          return http.Response(
            jsonEncode(await respond(request)),
            200,
            headers: const {'content-type': 'application/json'},
            request: request,
          );
        }),
      );
    });

    tearDown(() async {
      await client.dispose();
    });

    test('pullAll crosses short server pages until an empty page', () async {
      final key = await newKey();
      for (var index = 1; index <= 5; index++) {
        remote.add(
          await encryptedRow(
            index,
            key,
            updatedAt: DateTime.utc(2020),
            keyVersion: index.isEven ? 2 : 1,
          ),
        );
      }
      remote[2]['deleted_at'] = '2020-01-02T00:00:00.000Z';
      remote.add({...remote.first, 'id': idAt(6), 'user_id': 'other-user'});
      final versions = <int>[];

      final result = await EncryptedSyncRepository(client).pullAll(
        userId: 'user-1',
        keyResolver: (userId, version) async {
          expect(userId, 'user-1');
          versions.add(version);
          return key;
        },
      );

      expect(result.records.map((row) => row.meta.id), [
        for (var index = 1; index <= 5; index++) idAt(index),
      ]);
      expect(result.records[2].meta.deletedAt, DateTime.utc(2020, 1, 2));
      expect(versions, [1, 2, 1, 2, 1]);
      expect(result.failedRowIds, isEmpty);
      expect(requests, hasLength(4));
      for (final request in requests) {
        expectPageQuery(request);
      }
      expect(requests.map((r) => r.url.queryParameters['id']), [
        null,
        'gt.${idAt(2)}',
        'gt.${idAt(4)}',
        'gt.${idAt(5)}',
      ]);
    });

    test('pullSince preserves its timestamp filter on every ID page', () async {
      final key = await newKey();
      final since = DateTime.utc(2026, 8, 19, 12);
      for (var index = 1; index <= 7; index++) {
        remote.add(
          await encryptedRow(
            index,
            key,
            updatedAt: index <= 2 ? since : since.add(Duration(days: index)),
          ),
        );
      }

      final result = await EncryptedSyncRepository(client).pullSince(
        userId: 'user-1',
        since: since,
        keyResolver: (_, _) async => key,
      );

      expect(result.records.map((row) => row.meta.id), [
        for (var index = 3; index <= 7; index++) idAt(index),
      ]);
      expect(requests, hasLength(4));
      for (final request in requests) {
        expectPageQuery(request, since: since);
      }
      expect(requests.map((r) => r.url.queryParameters['id']), [
        null,
        'gt.${idAt(4)}',
        'gt.${idAt(6)}',
        'gt.${idAt(7)}',
      ]);
    });

    test('an undecryptable row still advances the page cursor', () async {
      final key = await newKey();
      serverCap = 1;
      for (var index = 1; index <= 3; index++) {
        remote.add(await encryptedRow(index, key));
      }
      remote[1].remove('nonce_b64');

      final result = await EncryptedSyncRepository(
        client,
      ).pullAll(userId: 'user-1', keyResolver: (_, _) async => key);

      expect(result.records.map((row) => row.meta.id), [idAt(1), idAt(3)]);
      expect(result.failedRowIds, [idAt(2)]);
      expect(requests, hasLength(4));
      expect(requests[2].url.queryParameters['id'], 'gt.${idAt(2)}');
    });

    test('an empty first page completes without resolving keys', () async {
      final result = await EncryptedSyncRepository(client).pullAll(
        userId: 'user-1',
        keyResolver: (_, _) async => throw StateError('no row to decrypt'),
      );

      expect(result.records, isEmpty);
      expect(result.failedRowIds, isEmpty);
      expect(requests, hasLength(1));
      expectPageQuery(requests.single);
    });

    for (final owner in <Object?>['other-user', null, 42]) {
      test(
        'unexpected row owner $owner aborts before key resolution',
        () async {
          final key = await newKey();
          final row = await encryptedRow(1, key);
          var keyLookups = 0;
          respond = (_) async => [
            <String, dynamic>{...row, 'user_id': owner},
          ];

          await expectLater(
            EncryptedSyncRepository(client).pullAll(
              userId: 'user-1',
              keyResolver: (_, _) async {
                keyLookups++;
                return key;
              },
            ),
            throwsA(isA<EncryptedSyncPageException>()),
          );
          expect(keyLookups, 0);
          expect(requests, hasLength(1));
        },
      );
    }

    final invalidPages = <String, List<Map<String, dynamic>>>{
      'missing ID': [<String, dynamic>{}],
      'null ID': [
        <String, dynamic>{'id': null},
      ],
      'non-string ID': [
        <String, dynamic>{'id': 1},
      ],
      'empty ID': [
        <String, dynamic>{'id': ''},
      ],
      'whitespace ID': [
        <String, dynamic>{'id': '   '},
      ],
      'duplicate IDs': [
        <String, dynamic>{'id': 'b'},
        <String, dynamic>{'id': 'b'},
      ],
      'out-of-order IDs': [
        <String, dynamic>{'id': 'b'},
        <String, dynamic>{'id': 'a'},
      ],
    };
    for (final invalid in invalidPages.entries) {
      test('${invalid.key} aborts the pull instead of skipping it', () async {
        respond = (_) async => [
          for (final row in invalid.value)
            <String, dynamic>{...row, 'user_id': 'user-1'},
        ];

        await expectLater(
          EncryptedSyncRepository(
            client,
          ).pullAll(userId: 'user-1', keyResolver: (_, _) => newKey()),
          throwsA(isA<EncryptedSyncPageException>()),
        );
        expect(requests, hasLength(1));
      });
    }

    for (final nextId in [1, 2]) {
      test(
        'page boundary ID $nextId must advance beyond the prior page',
        () async {
          final key = await newKey();
          final first = await encryptedRow(2, key);
          final next = await encryptedRow(nextId, key);
          respond = (_) async => requests.length == 1 ? [first] : [next];

          await expectLater(
            EncryptedSyncRepository(
              client,
            ).pullAll(userId: 'user-1', keyResolver: (_, _) async => key),
            throwsA(isA<EncryptedSyncPageException>()),
          );
          expect(requests, hasLength(2));
          expect(requests.last.url.queryParameters['id'], 'gt.${idAt(2)}');
        },
      );
    }

    test('expired lifetime before the first page sends no request', () async {
      await expectLater(
        EncryptedSyncRepository(
          client,
          checkCurrent: () => throw StateError('owner changed'),
        ).pullAll(userId: 'user-1', keyResolver: (_, _) => newKey()),
        throwsStateError,
      );
      expect(requests, isEmpty);
    });

    test(
      'lifetime is checked after awaiting a page and before decode',
      () async {
        final key = await newKey();
        final row = await encryptedRow(1, key);
        var current = true;
        var keyLookups = 0;
        respond = (_) async {
          current = false;
          return [row];
        };

        await expectLater(
          EncryptedSyncRepository(
            client,
            checkCurrent: () {
              if (!current) throw StateError('owner changed');
            },
          ).pullAll(
            userId: 'user-1',
            keyResolver: (_, _) async {
              keyLookups++;
              return key;
            },
          ),
          throwsStateError,
        );
        expect(keyLookups, 0);
        expect(requests, hasLength(1));
      },
    );

    for (final resolverFails in [false, true]) {
      test('lifetime change during decode cannot become partial success '
          '(resolver failure: $resolverFails)', () async {
        final key = await newKey();
        remote.add(await encryptedRow(1, key));
        var current = true;

        await expectLater(
          EncryptedSyncRepository(
            client,
            checkCurrent: () {
              if (!current) throw StateError('owner changed');
            },
          ).pullAll(
            userId: 'user-1',
            keyResolver: (_, _) async {
              current = false;
              if (resolverFails) throw StateError('cancelled key lookup');
              return key;
            },
          ),
          throwsStateError,
        );
        expect(requests, hasLength(1));
      });
    }

    test('an empty final page still checks the operation lifetime', () async {
      final key = await newKey();
      final row = await encryptedRow(1, key);
      var current = true;
      respond = (_) async {
        if (requests.length == 1) return [row];
        current = false;
        return [];
      };

      await expectLater(
        EncryptedSyncRepository(
          client,
          checkCurrent: () {
            if (!current) throw StateError('owner changed');
          },
        ).pullAll(userId: 'user-1', keyResolver: (_, _) async => key),
        throwsStateError,
      );
      expect(requests, hasLength(2));
    });
  });

  group('encrypted sync replacement update row', () {
    EncryptedSyncCandidate candidate(Map<String, dynamic> row) {
      return EncryptedSyncCandidate(
        row: row,
        version: EncryptedSyncVersion(
          updatedAt: DateTime.utc(2026, 8, 28),
          deviceId: 'device-a',
          payload: const <String, dynamic>{'id': 'plan-1'},
        ),
      );
    }

    test('newer live replacement explicitly clears a prior deleted_at', () {
      final update = encryptedSyncReplacementUpdateRow(
        candidate(<String, dynamic>{
          'id': 'plan-1',
          'user_id': 'user-1',
          'record_type': 'plan',
        }),
      );

      expect(update.containsKey('deleted_at'), isTrue);
      expect(update['deleted_at'], isNull);
    });

    test('tombstone replacement preserves its authored deletion instant', () {
      const deletedAt = '2026-08-28T00:00:00.000Z';
      final update = encryptedSyncReplacementUpdateRow(
        candidate(<String, dynamic>{
          'id': 'plan-1',
          'user_id': 'user-1',
          'record_type': 'tombstone',
          'deleted_at': deletedAt,
        }),
      );

      expect(update['deleted_at'], deletedAt);
    });
  });

  group('EncryptedSyncRowCodec.toRow', () {
    test('produces the exact encrypted_sync_records column shape', () async {
      final key = await newKey();
      final row = await EncryptedSyncRowCodec.toRow(
        payload: payload,
        key: key,
        context: ctx(),
        deviceId: 'device-a',
      );
      expect(row.keys.toSet(), {
        'id',
        'user_id',
        'record_type',
        'schema_version',
        'key_version',
        'nonce_b64',
        'ciphertext_b64',
        'content_hash',
        'device_id',
        'updated_at',
      });
      expect(row['id'], 'entry-1');
      expect(row['user_id'], 'user-1');
      expect(row['record_type'], 'entry');
      expect(row['schema_version'], 1);
      expect(row['key_version'], 1);
      expect(row['device_id'], 'device-a');
      expect(row['updated_at'], '2026-08-19T12:00:00.000Z');
      expect(row['nonce_b64'], isA<String>());
      expect(row['ciphertext_b64'], isA<String>());
      expect(row['content_hash'], SyncEnvelope.hashPayload(payload));
    });

    test(
      'two calls for the same payload produce different ciphertext (fresh nonce)',
      () async {
        final key = await newKey();
        final a = await EncryptedSyncRowCodec.toRow(
          payload: payload,
          key: key,
          context: ctx(),
          deviceId: 'd',
        );
        final b = await EncryptedSyncRowCodec.toRow(
          payload: payload,
          key: key,
          context: ctx(),
          deviceId: 'd',
        );
        expect(a['ciphertext_b64'], isNot(equals(b['ciphertext_b64'])));
      },
    );
  });

  group('EncryptedSyncRowCodec.fromRow round-trip', () {
    test('decrypts a row back to the original payload + metadata', () async {
      final key = await newKey();
      final context = ctx();
      final row = await EncryptedSyncRowCodec.toRow(
        payload: payload,
        key: key,
        context: context,
        deviceId: 'device-a',
      );

      final decrypted = await EncryptedSyncRowCodec.fromRow(
        row: row,
        keyResolver: (userId, version) async => key,
      );

      expect(decrypted.payload, equals(payload));
      expect(decrypted.meta.id, 'entry-1');
      expect(decrypted.meta.recordType, 'entry');
      expect(decrypted.meta.schemaVersion, 1);
      expect(decrypted.meta.deviceId, 'device-a');
      expect(decrypted.meta.updatedAt, DateTime.utc(2026, 8, 19, 12, 0, 0));
      expect(decrypted.meta.deletedAt, isNull);
    });

    test('carries deleted_at through when present', () async {
      final key = await newKey();
      final row = await EncryptedSyncRowCodec.toRow(
        payload: payload,
        key: key,
        context: ctx(),
        deviceId: 'device-a',
      );
      row['deleted_at'] = '2026-08-19T13:00:00.000Z';

      final decrypted = await EncryptedSyncRowCodec.fromRow(
        row: row,
        keyResolver: (userId, version) async => key,
      );
      expect(decrypted.meta.deletedAt, DateTime.utc(2026, 8, 19, 13, 0, 0));
    });

    test(
      'asks the key resolver for the ROW\'s own key_version, not a fixed one',
      () async {
        final keyV1 = await newKey();
        final keyV2 = await newKey();
        final row = await EncryptedSyncRowCodec.toRow(
          payload: payload,
          key: keyV2,
          context: ctx(keyVersion: 2),
          deviceId: 'device-a',
        );

        int? requestedVersion;
        final decrypted = await EncryptedSyncRowCodec.fromRow(
          row: row,
          keyResolver: (userId, version) async {
            requestedVersion = version;
            return version == 2 ? keyV2 : keyV1;
          },
        );

        expect(requestedVersion, 2);
        expect(decrypted.payload, equals(payload));
      },
    );
  });

  group('EncryptedSyncRowCodec.fromRow failure handling', () {
    test(
      'throws EncryptedSyncRowException for a corrupted row instead of crashing',
      () async {
        final key = await newKey();
        final row = await EncryptedSyncRowCodec.toRow(
          payload: payload,
          key: key,
          context: ctx(),
          deviceId: 'device-a',
        );
        row['ciphertext_b64'] = 'corrupted-not-matching-tag==';

        expect(
          () => EncryptedSyncRowCodec.fromRow(
            row: row,
            keyResolver: (userId, version) async => key,
          ),
          throwsA(isA<EncryptedSyncRowException>()),
        );
      },
    );

    test(
      'throws when the key resolver cannot supply a key for this row\'s version',
      () async {
        final key = await newKey();
        final row = await EncryptedSyncRowCodec.toRow(
          payload: payload,
          key: key,
          context: ctx(),
          deviceId: 'device-a',
        );

        expect(
          () => EncryptedSyncRowCodec.fromRow(
            row: row,
            keyResolver: (userId, version) async {
              throw StateError('no key for version $version');
            },
          ),
          throwsA(isA<EncryptedSyncRowException>()),
        );
      },
    );

    test(
      'throws a clear error when a required column is missing from the row',
      () async {
        final key = await newKey();
        final row = await EncryptedSyncRowCodec.toRow(
          payload: payload,
          key: key,
          context: ctx(),
          deviceId: 'device-a',
        );
        row.remove('nonce_b64');

        expect(
          () => EncryptedSyncRowCodec.fromRow(
            row: row,
            keyResolver: (userId, version) async => key,
          ),
          throwsA(isA<EncryptedSyncRowException>()),
        );
      },
    );
  });
}
