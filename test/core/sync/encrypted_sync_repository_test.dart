import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lifeos/core/crypto/sync_envelope.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/sync_record_format.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../support/encrypted_sync_server.dart';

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

  // A payload names its own record (L2-127: another id is refused).
  const payload = <String, dynamic>{
    'id': 'entry-1',
    'valueNum': 42.5,
    'note': 'kahve',
  };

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
      payload: <String, dynamic>{'id': idAt(index), 'valueNum': index},
      key: key,
      context: ctx(
        id: idAt(index),
        updatedAt: updatedAt,
        keyVersion: keyVersion,
      ),
      deviceId: 'device-a',
    );

    void expectPageQuery(http.Request request) {
      expect(request.method, 'GET');
      expect(request.url.path, '/rest/v1/$kEncryptedSyncTable');
      expect(request.url.queryParameters['user_id'], 'eq.user-1');
      expect(request.url.queryParameters['order'], 'change_seq.asc.nullslast');
      expect(request.url.queryParameters['limit'], '200');
      expect(
        request.url.queryParameters.keys,
        isNot(contains('updated_at')),
        reason: 'the clock of a device decides nothing here',
      );
    }

    setUp(() {
      requests = [];
      remote = [];
      serverCap = 2;
      respond = (request) async {
        final parameters = request.url.queryParameters;
        final user = parameters['user_id']?.substring(3);
        final mine = remote.where((row) => row['user_id'] == user).toList();
        if (parameters['select'] == 'id') {
          final after = parameters['id']?.substring(3) ?? '';
          final ids = [
            for (final row in mine)
              if ((row['id'] as String).compareTo(after) > 0)
                row['id'] as String,
          ]..sort();
          return [
            for (final id in ids.take(serverCap)) {'id': id},
          ];
        }
        return afterChange(numbered(mine), parameters).take(serverCap).toList();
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
      expect(requests.map((r) => r.url.queryParameters['change_seq']), [
        'gt.0',
        'gt.2',
        'gt.4',
        'gt.5',
      ]);
    });

    test('neither the time of the author nor the id decides what is read '
        'or in which order', () async {
      final key = await newKey();
      final same = DateTime.utc(2026, 8, 19, 12);
      for (final (index, at) in [
        (7, same),
        (2, DateTime.utc(1999)),
        (5, DateTime.utc(2099)),
        (1, same),
        (6, same),
      ]) {
        remote.add(await encryptedRow(index, key, updatedAt: at));
      }

      final result = await EncryptedSyncRepository(
        client,
      ).pullAll(userId: 'user-1', keyResolver: (_, _) async => key);

      expect(result.records.map((row) => row.meta.id), [
        for (final index in [7, 2, 5, 1, 6]) idAt(index),
      ]);
      requests.forEach(expectPageQuery);
    });

    test('a row that changes between two pages comes again, and only its '
        'new version', () async {
      final key = await newKey();
      final numbers = SyncServerNumbers();
      for (var index = 1; index <= 5; index++) {
        remote.add(numbers.stored(await encryptedRow(index, key)));
      }
      final server = respond;
      respond = (request) async {
        if (requests.length == 2) {
          for (final at in [0, 4]) {
            // 1 is read already, 5 is not.
            remote[at] = numbers.stored({
              ...await encryptedRow(at + 1, key),
              'device_id': 'device-b',
            }, before: remote[at]);
          }
          remote.sort(
            (a, b) =>
                (a['change_seq'] as int).compareTo(b['change_seq'] as int),
          );
        }
        return server(request);
      };

      final result = await EncryptedSyncRepository(
        client,
      ).pullAll(userId: 'user-1', keyResolver: (_, _) async => key);

      expect(result.records.map((r) => (r.meta.id, r.meta.deviceId)), [
        for (var index = 1; index <= 4; index++) (idAt(index), 'device-a'),
        (idAt(1), 'device-b'),
        (idAt(5), 'device-b'),
      ]);
    });

    test('a pull goes on after the last page it has applied', () async {
      final key = await newKey();
      for (var index = 1; index <= 5; index++) {
        remote.add(await encryptedRow(index, key));
      }
      final repository = EncryptedSyncRepository(client);
      Stream<EncryptedSyncPage> pages(int after) => repository.pages(
        userId: 'user-1',
        keyResolver: (_, _) async => key,
        after: after,
      );
      final first = await pages(0).first;
      expect(first.lastChange, 2);
      requests.clear();

      final rest = await pages(first.lastChange).toList();

      expect(requests.first.url.queryParameters['change_seq'], 'gt.2');
      expect(
        [
          for (final page in [first, ...rest])
            for (final record in page.records) record.meta.id,
        ],
        [for (var index = 1; index <= 5; index++) idAt(index)],
      );
    });

    test('readIds names every record of the account and no content', () async {
      final key = await newKey();
      for (final index in [4, 2, 5, 1, 3]) {
        remote.add(await encryptedRow(index, key));
      }
      remote.add({...remote.first, 'id': idAt(6), 'user_id': 'other-user'});

      final ids = await EncryptedSyncRepository(client).readIds('user-1');

      expect(ids, {for (var index = 1; index <= 5; index++) idAt(index)});
      expect(requests, hasLength(4));
      for (final request in requests) {
        expect(request.url.queryParameters['select'], 'id');
        expect(request.url.queryParameters['user_id'], 'eq.user-1');
        expect(request.url.queryParameters['order'], 'id.asc.nullslast');
      }
    });

    for (final ids in [
      ['b', 'b'],
      ['b', 'a'],
      [''],
      [null],
    ]) {
      test('readIds stops at the ids $ids', () async {
        respond = (_) async => [
          for (final id in ids) {'id': id},
        ];
        await expectLater(
          EncryptedSyncRepository(client).readIds('user-1'),
          throwsA(isA<EncryptedSyncPageException>()),
        );
        expect(requests, hasLength(1));
      });
    }

    test('500,001 rows are read to the end', () async {
      const count = 500001;
      final print = debugPrint;
      debugPrint = (_, {wrapWidth}) {};
      addTearDown(() => debugPrint = print);
      respond = (request) async {
        final after = int.parse(
          request.url.queryParameters['change_seq']!.substring(3),
        );
        // No columns to open: what counts here is that each row is reached.
        return [
          for (var n = after + 1; n <= count && n <= after + 200; n++)
            {'id': idAt(n), 'user_id': 'user-1', 'change_seq': n},
        ];
      };
      var seen = 0, pages = 0, last = 0;
      await for (final page in EncryptedSyncRepository(
        client,
      ).pages(userId: 'user-1', keyResolver: (_, _) => newKey())) {
        seen += page.failedRowIds.length;
        last = page.lastChange;
        pages++;
      }
      expect((seen, last), (count, count));
      expect(pages, 2501);
    }, timeout: const Timeout(Duration(minutes: 3)));

    test('1,000,001 ids are read to the end', () async {
      const count = 1000001;
      respond = (request) async {
        final id = request.url.queryParameters['id'];
        final after = id == null ? 0 : int.parse(id.split('-').last);
        return [
          for (var n = after + 1; n <= count && n <= after + 1000; n++)
            {'id': idAt(n)},
        ];
      };
      final ids = await EncryptedSyncRepository(client).readIds('user-1');
      expect(ids, hasLength(count));
      expect(requests, hasLength(1002));
    }, timeout: const Timeout(Duration(minutes: 3)));

    test(
      'a server that repeats a page ends the reading with an error',
      () async {
        final key = await newKey();
        final page = numbered([
          await encryptedRow(1, key),
          await encryptedRow(2, key),
        ]);
        respond = (_) async => page;
        final repository = EncryptedSyncRepository(client);
        await expectLater(
          repository.pullAll(
            userId: 'user-1',
            keyResolver: (_, _) async => key,
          ),
          throwsA(isA<EncryptedSyncPageException>()),
        );
        expect(requests, hasLength(2));
        requests.clear();
        await expectLater(
          repository.readIds('user-1'),
          throwsA(isA<EncryptedSyncPageException>()),
        );
        expect(requests, hasLength(2));
      },
    );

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
      expect(requests[2].url.queryParameters['change_seq'], 'gt.2');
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
          final row = numbered([await encryptedRow(1, key)]).single;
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
            throwsA(
              isA<EncryptedSyncPageException>().having(
                (e) => e.refusal,
                'refusal (L2-127)',
                SyncRefusal.notYours,
              ),
            ),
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
      'missing number': [
        <String, dynamic>{'id': 'a', 'change_seq': null},
      ],
      'text as number': [
        <String, dynamic>{'id': 'a', 'change_seq': '1'},
      ],
      'number at the start of the page': [
        <String, dynamic>{'id': 'a', 'change_seq': 0},
      ],
      'duplicate numbers': [
        <String, dynamic>{'id': 'a', 'change_seq': 2},
        <String, dynamic>{'id': 'b', 'change_seq': 2},
      ],
      'out-of-order numbers': [
        <String, dynamic>{'id': 'a', 'change_seq': 2},
        <String, dynamic>{'id': 'b', 'change_seq': 1},
      ],
    };
    for (final invalid in invalidPages.entries) {
      test('${invalid.key} aborts the pull instead of skipping it', () async {
        respond = (_) async => [
          for (final row in numbered(invalid.value))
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
        'page boundary number $nextId must advance beyond the prior page',
        () async {
          final key = await newKey();
          final first = {...await encryptedRow(2, key), 'change_seq': 2};
          final next = {...await encryptedRow(3, key), 'change_seq': nextId};
          respond = (_) async => requests.length == 1 ? [first] : [next];

          await expectLater(
            EncryptedSyncRepository(
              client,
            ).pullAll(userId: 'user-1', keyResolver: (_, _) async => key),
            throwsA(isA<EncryptedSyncPageException>()),
          );
          expect(requests, hasLength(2));
          expect(requests.last.url.queryParameters['change_seq'], 'gt.2');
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
        final row = numbered([await encryptedRow(1, key)]).single;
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
      final row = numbered([await encryptedRow(1, key)]).single;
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
      expect(row['content_hash'], isNot(SyncEnvelope.hashPayload(payload)));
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
