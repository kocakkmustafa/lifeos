// L2-123: a refusal of the server leaves the root gate and the pairing only as
// its code. The text of the server can name ids or values; it never travels
// into an error, a log or a crash report. The server is an in-memory REST
// fake with a synthetic account.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lifeos/core/sync/sync_error_code.dart';
import 'package:lifeos/core/sync/sync_pairing.dart';
import 'package:lifeos/core/sync/sync_root_gate.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _probe = 'SERVER-TEXT-PROBE-31f6';
const _user = '10000000-0000-4000-8000-000000000001';

void main() {
  late String code;
  late int status;

  SupabaseClient client() => SupabaseClient(
    'https://lifeos-root-server.invalid',
    'synthetic-publishable-key',
    authOptions: const AuthClientOptions(autoRefreshToken: false),
    httpClient: MockClient(
      (request) async => http.Response(
        jsonEncode({
          'code': code,
          'message': 'refused for $_probe',
          'details': 'Key (user_id)=($_probe) already exists.',
          'hint': _probe,
        }),
        status,
        headers: {'content-type': 'application/json'},
        request: request,
      ),
    ),
  );

  Matcher refusedAs(String sqlState, String syncCode) => throwsA(
    isA<SyncServerRefused>()
        .having((e) => e.code, 'code', sqlState)
        .having((e) => '$e', 'text', isNot(contains(_probe)))
        .having(classifySyncError, 'sync code', syncCode),
  );

  final cases = <(String, int, String)>[
    ('XX000', 500, kSyncErrServer),
    ('42501', 403, kSyncErrForbidden),
    ('PGRST301', 401, kSyncErrAuth),
    ('57014', 500, kSyncErrTimeout),
  ];

  for (final (sqlState, httpStatus, syncCode) in cases) {
    group(sqlState, () {
      setUp(() {
        code = sqlState;
        status = httpStatus;
      });

      test('root claim read, state look and record read', () async {
        final server = SupabaseSyncRootServer(client());
        await expectLater(
          server.readClaim(_user, 1),
          refusedAs(sqlState, syncCode),
        );
        await expectLater(
          server.hasEncryptedState(_user),
          refusedAs(sqlState, syncCode),
        );
        await expectLater(
          server.readOneRecord(_user, 1),
          refusedAs(sqlState, syncCode),
        );
      });

      test('root claim insert', () async {
        await expectLater(
          SupabaseSyncRootServer(client()).insertClaim(
            userId: _user,
            keyVersion: 1,
            keyCheck: 'A' * 43,
            newRoot: true,
          ),
          refusedAs(sqlState, syncCode),
        );
      });

      test('pairing create, read, answer, reveal, approve and use', () async {
        final server = SupabaseSyncPairingServer(client());
        await expectLater(
          server.create(
            userId: _user,
            requesterDeviceId: 'new-phone',
            commitmentB64: 'A' * 43,
          ),
          refusedAs(sqlState, syncCode),
        );
        await expectLater(server.read('s'), refusedAs(sqlState, syncCode));
        await expectLater(
          server.answer(
            id: 's',
            approverDeviceId: 'old-phone',
            approverPublicKeyB64: 'A' * 43,
          ),
          refusedAs(sqlState, syncCode),
        );
        await expectLater(
          server.reveal(
            id: 's',
            approverPublicKeyB64: 'A' * 43,
            publicKeyB64: 'B' * 43,
            digestB64: 'C' * 43,
          ),
          refusedAs(sqlState, syncCode),
        );
        await expectLater(
          server.approve(id: 's', sealedB64: 'A' * 82),
          refusedAs(sqlState, syncCode),
        );
        await expectLater(server.consume('s'), refusedAs(sqlState, syncCode));
      });
    });
  }

  test('the known answers keep their meaning', () async {
    status = 409;
    code = '23505';
    await expectLater(
      SupabaseSyncRootServer(client()).insertClaim(
        userId: _user,
        keyVersion: 1,
        keyCheck: 'A' * 43,
        newRoot: true,
      ),
      throwsA(isA<SyncRootClaimTaken>()),
    );
    status = 400;
    code = kSyncRootStateExistsCode;
    await expectLater(
      SupabaseSyncRootServer(client()).insertClaim(
        userId: _user,
        keyVersion: 1,
        keyCheck: 'A' * 43,
        newRoot: true,
      ),
      throwsA(isA<SyncRootStateExists>()),
    );
    code = '55000';
    expect(await SupabaseSyncPairingServer(client()).consume('s'), isFalse);
  });

  test('a code that is not a code is not carried', () {
    expect(SyncServerRefused('bad code $_probe').code, '');
    expect(classifySyncError(SyncServerRefused(null)), kSyncErrServer);
  });

  group('L2-124 the newest root and a claim after the first one', () {
    late List<http.Request> sent;
    late Object answer;

    SupabaseClient recording() => SupabaseClient(
      'https://lifeos-root-server.invalid',
      'synthetic-publishable-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient((request) async {
        sent.add(request);
        return http.Response(
          jsonEncode(answer),
          request.method == 'GET' ? 200 : 201,
          headers: {'content-type': 'application/json'},
          request: request,
        );
      }),
    );

    setUp(() {
      sent = [];
      answer = [];
    });

    test('the newest claim is the highest version of the account', () async {
      answer = [
        {'key_version': 3, 'key_check_b64': 'C' * 43, 'after_restart': true},
      ];
      final claim = await SupabaseSyncRootServer(
        recording(),
      ).readCurrentClaim(_user);
      expect(claim?.version, 3);
      expect(claim?.check, 'C' * 43);
      expect(claim?.afterRestart, isTrue);
      final query = sent.single.url.queryParameters;
      expect(query['user_id'], 'eq.$_user');
      expect(query['order'], startsWith('key_version.desc'));
      expect(query['limit'], '1');
      answer = [];
      expect(
        await SupabaseSyncRootServer(recording()).readCurrentClaim(_user),
        isNull,
      );
    });

    test('half an answer is unclear, never a version', () async {
      for (final row in [
        {'key_version': '2', 'key_check_b64': 'C' * 43},
        {'key_version': 0, 'key_check_b64': 'C' * 43},
        {'key_version': 2, 'key_check_b64': ''},
        {'key_version': 2},
        {'key_version': 2, 'key_check_b64': 'C' * 43, 'after_restart': 'f'},
      ]) {
        answer = [row];
        await expectLater(
          SupabaseSyncRootServer(recording()).readCurrentClaim(_user),
          throwsA(isA<SyncRootAnswerUnclear>()),
          reason: '$row',
        );
      }
    });

    test('a link names the root it carries; half a link is unclear', () async {
      answer = [
        {'prev_root_sealed_b64': 'S' * 80, 'prev_key_version': 2},
      ];
      final link = await SupabaseSyncRootServer(
        recording(),
      ).readPreviousLink(_user, 5);
      expect(link?.sealed, 'S' * 80);
      expect(link?.version, 2);
      expect(sent.single.url.queryParameters['key_version'], 'eq.5');
      answer = [
        {'prev_root_sealed_b64': null, 'prev_key_version': null},
      ];
      expect(
        await SupabaseSyncRootServer(recording()).readPreviousLink(_user, 5),
        isNull,
      );
      answer = [
        {'prev_root_sealed_b64': 'S' * 80},
      ];
      expect(
        (await SupabaseSyncRootServer(
          recording(),
        ).readPreviousLink(_user, 5))?.version,
        4,
      );
      for (final row in [
        {'prev_root_sealed_b64': 'S' * 80, 'prev_key_version': '2'},
        {'prev_root_sealed_b64': 'S' * 80, 'prev_key_version': 5},
        {'prev_root_sealed_b64': 'S' * 80, 'prev_key_version': 0},
        {'prev_root_sealed_b64': '', 'prev_key_version': 2},
      ]) {
        answer = [row];
        await expectLater(
          SupabaseSyncRootServer(recording()).readPreviousLink(_user, 5),
          throwsA(isA<SyncRootAnswerUnclear>()),
          reason: '$row',
        );
      }
    });

    test('the newest start over above a version, and when', () async {
      answer = [
        {'origin': 'restart', 'created_at': '2026-12-24T22:02:00+00:00'},
      ];
      expect(
        await SupabaseSyncRootServer(recording()).readStartedOver(_user, 1),
        DateTime.utc(2026, 12, 24, 22, 2),
      );
      final query = sent.single.url.queryParameters;
      expect(query['origin'], 'in.("restart","back")');
      expect(query['key_version'], 'gt.1');
      expect(query['order'], startsWith('key_version.desc'));
      answer = [];
      expect(
        await SupabaseSyncRootServer(recording()).readStartedOver(_user, 1),
        isNull,
      );
      // A take-back after it: nothing to show.
      answer = [
        {'origin': 'back', 'created_at': '2026-12-24T22:04:00+00:00'},
      ];
      expect(
        await SupabaseSyncRootServer(recording()).readStartedOver(_user, 1),
        isNull,
      );
      for (final row in [
        {'origin': 'restart', 'created_at': 'yesterday'},
        {'origin': 'next', 'created_at': '2026-12-24T22:04:00+00:00'},
      ]) {
        answer = [row];
        await expectLater(
          SupabaseSyncRootServer(recording()).readStartedOver(_user, 1),
          throwsA(isA<SyncRootAnswerUnclear>()),
          reason: '$row',
        );
      }
    });

    test('a take-back says back', () async {
      await SupabaseSyncRootServer(recording()).insertClaim(
        userId: _user,
        keyVersion: 4,
        keyCheck: 'D' * 43,
        newRoot: true,
        nextVerifier: 'V' * 43,
        previousProof: 'P' * 43,
        previousSealed: 'S' * 80,
        takeBack: true,
      );
      expect(jsonDecode(sent.single.body)['origin'], 'back');
    });

    test('a claim after the first one says next and carries its proof; the '
        'first one carries only the verifier', () async {
      final server = SupabaseSyncRootServer(recording());
      await server.insertClaim(
        userId: _user,
        keyVersion: 2,
        keyCheck: 'D' * 43,
        newRoot: true,
        nextVerifier: 'V' * 43,
        previousProof: 'P' * 43,
      );
      await server.insertClaim(
        userId: _user,
        keyVersion: 1,
        keyCheck: 'E' * 43,
        newRoot: false,
        nextVerifier: 'W' * 43,
      );
      final bodies = [for (final r in sent) jsonDecode(r.body)];
      expect(bodies.first, {
        'user_id': _user,
        'key_version': 2,
        'key_check_b64': 'D' * 43,
        'origin': 'next',
        'next_verifier_b64': 'V' * 43,
        'prev_proof_b64': 'P' * 43,
      });
      expect(bodies.last, {
        'user_id': _user,
        'key_version': 1,
        'key_check_b64': 'E' * 43,
        'origin': 'kept',
        'next_verifier_b64': 'W' * 43,
      });
    });
  });
}
