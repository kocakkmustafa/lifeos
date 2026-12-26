// L2-220a: what the server answers to a mark. Only a mark it will never take
// is final; an ended session, another account or an outage is tried again.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/privacy/start_network_gate.dart';
import 'package:lifeos/core/privacy/supabase_usage_marks.dart';
import 'package:lifeos/core/privacy/usage_counting.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  late SupabaseClient client;
  late http.Response Function() reply;
  http.Request? seen;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('usage_marks_');
    Hive.init(dir.path);
    await Hive.openBox<dynamic>('secure_settings');
    await Hive.openBox<Map>('app_meta');
    StartNetworkGate.debugReset();
    expect(StartNetworkGate.openAfterRead(), isTrue);
    seen = null;
    client = SupabaseClient(
      'https://project.example',
      'anon-key-for-tests',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient((request) async {
        seen = request;
        final r = reply();
        return http.Response(r.body, r.statusCode, request: request);
      }),
    );
    String part(Object v) =>
        base64Url.encode(utf8.encode(jsonEncode(v))).replaceAll('=', '');
    final end = DateTime.now().add(const Duration(hours: 2));
    await client.auth.recoverSession(
      jsonEncode(
        Session(
          accessToken:
              '${part({'alg': 'HS256'})}.'
              '${part({'sub': 'acct-a', 'exp': end.millisecondsSinceEpoch ~/ 1000})}.'
              'made-up',
          refreshToken: 'made-up',
          tokenType: 'bearer',
          user: const User(
            id: 'acct-a',
            appMetadata: {},
            userMetadata: {},
            aud: 'authenticated',
            createdAt: '2026-01-01T00:00:00Z',
          ),
        ).toJson(),
      ),
    );
  });

  tearDown(() async {
    await client.dispose();
    StartNetworkGate.debugReset();
    await Hive.close();
    await dir.delete(recursive: true);
  });

  Future<UsageAnswer> send([String account = 'acct-a']) => SupabaseUsageMarks(
    () => client,
  ).send(account, UsageMark.day7, DateTime.utc(2027, 1, 11));

  http.Response error(int status, String code, String message) =>
      http.Response(jsonEncode({'code': code, 'message': message}), status);

  test('a mark carries the account, its name and the week, no more', () async {
    reply = () => http.Response('"counted"', 200);
    expect(await send(), UsageAnswer.counted);
    expect(seen!.url.path, endsWith('/rpc/usage_mark'));
    expect(jsonDecode(seen!.body), {
      'p_account': 'acct-a',
      'p_event': 'day_7',
      'p_cohort_week': '2027-01-11',
    });
  });

  test('the answers', () async {
    for (final (text, answer) in [
      ('consent_required', UsageAnswer.consentRequired),
      ('no_first_entry', UsageAnswer.refused),
      ('not_new', UsageAnswer.refused),
      ('too_early', UsageAnswer.tooEarly),
      ('already', UsageAnswer.already),
    ]) {
      reply = () => http.Response(jsonEncode(text), 200);
      expect(await send(), answer, reason: text);
    }
  });

  test('only a mark the server never takes is final', () async {
    reply = () => error(400, '22023', 'invalid_mark');
    expect(await send(), UsageAnswer.refused);
    for (final r in [
      error(401, '28000', 'not_authenticated'),
      error(403, '42501', 'wrong_account'),
      error(500, 'XX000', 'internal'),
    ]) {
      reply = () => r;
      await expectLater(send(), throwsA(isA<PostgrestException>()));
    }
  });

  test('another account than the signed-in one is never asked for', () async {
    reply = () => http.Response('"counted"', 200);
    await expectLater(send('acct-b'), throwsA(isA<StateError>()));
    expect(seen, isNull);
  });
}
