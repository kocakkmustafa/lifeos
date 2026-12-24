import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/services/auth_call_limit.dart';
import 'package:lifeos/core/services/auth_failure.dart';
import 'package:lifeos/core/services/auth_service.dart';

/// L2-117: a sign-in the form gave up on never takes the place of a newer one.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  String jwt(String sub) {
    String part(Object o) =>
        base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
    final exp = DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600;
    return '${part({'alg': 'HS256', 'typ': 'JWT'})}.'
        '${part({'sub': sub, 'exp': exp, 'aud': 'authenticated'})}.sig';
  }

  http.Response session(String id, String email) => http.Response(
    jsonEncode({
      'access_token': jwt(id),
      'token_type': 'bearer',
      'expires_in': 3600,
      'refresh_token': 'refresh-$id',
      'user': {
        'id': id,
        'aud': 'authenticated',
        'email': email,
        'app_metadata': <String, Object?>{},
        'user_metadata': <String, Object?>{},
        'created_at': '2026-01-01T00:00:00Z',
      },
    }),
    200,
    headers: {'content-type': 'application/json'},
  );

  /// The first request waits for [late]; every later one answers at once as
  /// the second account.
  ({SupabaseClient client, Completer<http.Response> late}) fixture({
    required bool abandonable,
  }) {
    final late = Completer<http.Response>();
    var calls = 0;
    final inner = MockClient((request) {
      calls++;
      if (calls == 1) return late.future;
      return Future.value(session('user-new', 'new@example.test'));
    });
    final client = SupabaseClient(
      'https://lifeos-auth-fixture.invalid',
      'fixture-publishable-key',
      httpClient: abandonable ? AbandonableAuthHttpClient(inner) : inner,
      authOptions: const AuthClientOptions(
        autoRefreshToken: false,
        authFlowType: AuthFlowType.implicit,
      ),
    );
    return (client: client, late: late);
  }

  Future<void> lateThenNewer(
    SupabaseClient client,
    Completer<http.Response> late,
  ) async {
    final service = SupabaseAuthService(
      client: client,
      callTimeout: const Duration(milliseconds: 50),
    );
    await expectLater(
      service.signInWithPassword(email: 'old@example.test', password: 'x'),
      throwsA(
        isA<AuthFailure>().having(
          (f) => f.kind,
          'kind',
          AuthFailureKind.unavailable,
        ),
      ),
    );
    final newer = await service.signInWithPassword(
      email: 'new@example.test',
      password: 'x',
    );
    expect(newer?.id, 'user-new');
    late.complete(session('user-old', 'old@example.test'));
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }

  test('the late answer of an abandoned sign-in is dropped', () async {
    final f = fixture(abandonable: true);
    addTearDown(f.client.dispose);
    final events = <String?>[];
    final sub = f.client.auth.onAuthStateChange.listen(
      (e) => events.add(e.session?.user.id),
    );
    addTearDown(sub.cancel);
    await lateThenNewer(f.client, f.late);
    expect(f.client.auth.currentUser?.id, 'user-new');
    expect(events, isNot(contains('user-old')));
  });

  test(
    'without the wrapper the late answer would win (the guard matters)',
    () async {
      final f = fixture(abandonable: false);
      addTearDown(f.client.dispose);
      await lateThenNewer(f.client, f.late);
      expect(f.client.auth.currentUser?.id, 'user-old');
    },
  );

  test('an answer whose body comes after the limit is dropped too', () async {
    final body = StreamController<List<int>>();
    var calls = 0;
    final inner = MockClient.streaming((request, _) async {
      calls++;
      if (calls == 1) {
        return http.StreamedResponse(
          body.stream,
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      final fresh = session('user-new', 'new@example.test');
      return http.StreamedResponse(
        Stream.value(fresh.bodyBytes),
        200,
        headers: fresh.headers,
      );
    });
    final client = SupabaseClient(
      'https://lifeos-auth-fixture.invalid',
      'fixture-publishable-key',
      httpClient: AbandonableAuthHttpClient(inner),
      authOptions: const AuthClientOptions(
        autoRefreshToken: false,
        authFlowType: AuthFlowType.implicit,
      ),
    );
    addTearDown(client.dispose);
    final service = SupabaseAuthService(
      client: client,
      callTimeout: const Duration(milliseconds: 50),
    );
    await expectLater(
      service.signInWithPassword(email: 'old@example.test', password: 'x'),
      throwsA(isA<AuthFailure>()),
    );
    await service.signInWithPassword(email: 'new@example.test', password: 'x');
    body.add(session('user-old', 'old@example.test').bodyBytes);
    await body.close();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(client.auth.currentUser?.id, 'user-new');
  });

  test('a request outside an auth call passes the wrapper unchanged', () async {
    final client = AbandonableAuthHttpClient(
      MockClient((_) async => http.Response('ok', 200)),
    );
    final response = await client.get(Uri.https('fixture.invalid', '/x'));
    expect(response.body, 'ok');
  });

  test('a request started after its call was abandoned never leaves', () async {
    var sent = 0;
    final client = AbandonableAuthHttpClient(
      MockClient((_) async {
        sent++;
        return http.Response('ok', 200);
      }),
    );
    final signal = AuthCallAbandon()..abandon();
    await expectLater(
      runAbandonable(
        signal,
        () => client.get(Uri.https('fixture.invalid', '/x')),
      ),
      throwsA(isA<http.ClientException>()),
    );
    expect(sent, 0);
  });

  test('the app client is built with the wrapper', () {
    // Source guard: the wrapper only helps when the real client uses it.
    final source = File(
      'lib/core/services/supabase_service.dart',
    ).readAsStringSync();
    expect(
      RegExp(
        r'Supabase\.initialize\([\s\S]*?httpClient:\s*'
        r'AbandonableAuthHttpClient\(StartGatedHttpClient\(\)\)',
      ).hasMatch(source),
      isTrue,
    );
  });
}
