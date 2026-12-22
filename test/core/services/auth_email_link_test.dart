// L2-118: the one-time token of a mail link against the real locked SDK; only
// HTTP is a double.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import 'package:lifeos/core/auth/auth_link.dart';
import 'package:lifeos/core/services/auth_failure.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/supabase_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';

import '../../support/auth_sdk_fixture.dart';

const _token = 'pkce_fixture-token-hash';
const _signup = AuthLink(tokenHash: _token, type: 'signup');
const _recovery = AuthLink(tokenHash: _token, type: 'recovery');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AuthSdkFixture fixture;

  setUp(() async {
    BackupLifecycle.debugResetForTesting();
    fixture = AuthSdkFixture();
    await fixture.initialize();
  });
  tearDown(() => fixture.dispose());

  Future<void> signOut() async {
    await fixture.service.signOut();
    await pumpEventQueue();
    fixture.requests.clear();
    fixture.events.clear();
  }

  Future<AuthFailure> refusal(Future<AuthUser> call) async {
    try {
      await call;
    } on AuthFailure catch (failure) {
      expect('$failure', isNot(contains(_token)));
      return failure;
    }
    fail('the link must be refused');
  }

  for (final (link, event) in [
    (_signup, AuthChangeEvent.signedIn),
    (_recovery, AuthChangeEvent.passwordRecovery),
  ]) {
    test('${link.type}: spends the hash and opens the session', () async {
      await signOut();
      expect(await fixture.service.prepareEmailLinks(), isTrue);
      final user = await fixture.service.openEmailLink(link, replacing: null);
      await pumpEventQueue();
      expect(user.id, 'user-b');
      expect(fixture.service.currentUser!.id, 'user-b');
      expect(fixture.events, [event]);

      final request = fixture.requests.single;
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['token_hash'], _token);
      expect(body['type'], link.type);
      // The hash travels in the body only: an address ends up in server logs.
      expect(request.url.toString(), isNot(contains(_token)));
    });
  }

  test('a signed-in account is replaced only when it was agreed to', () async {
    final failure = await refusal(
      fixture.service.openEmailLink(_signup, replacing: null),
    );
    expect(failure.kind, AuthFailureKind.sessionChanged);
    final other = await refusal(
      fixture.service.openEmailLink(_signup, replacing: 'user-c'),
    );
    expect(other.kind, AuthFailureKind.sessionChanged);
    expect(fixture.requests, isEmpty, reason: 'the link must stay unspent');
    expect(fixture.service.currentUser!.id, 'user-a');

    await fixture.service.openEmailLink(_signup, replacing: 'user-a');
    expect(fixture.service.currentUser!.id, 'user-b');
  });

  for (final (name, status, body, kind) in [
    (
      'used or expired',
      403,
      {
        'code': 403,
        'error_code': 'otp_expired',
        'msg': 'Email link is invalid or has expired',
      },
      AuthFailureKind.recoveryExpired,
    ),
    (
      'unknown to the server',
      400,
      {'code': 400, 'error_code': 'validation_failed', 'msg': 'bad'},
      AuthFailureKind.recoveryExpired,
    ),
    (
      'rate limit',
      429,
      {'code': 429, 'error_code': 'over_request_rate_limit', 'msg': 'slow'},
      AuthFailureKind.rateLimited,
    ),
    (
      'refused app key',
      401,
      {'message': 'Invalid API key'},
      AuthFailureKind.unavailable,
    ),
    ('server fault', 500, {'msg': 'oops'}, AuthFailureKind.unavailable),
  ]) {
    test('$name: no session, typed failure, old account untouched', () async {
      fixture
        ..verifyStatus = status
        ..verifyRefusal = body;
      final failure = await refusal(
        fixture.service.openEmailLink(_signup, replacing: 'user-a'),
      );
      expect(failure.kind, kind);
      expect(fixture.service.currentUser!.id, 'user-a');

      await signOut();
      await refusal(fixture.service.openEmailLink(_signup, replacing: null));
      expect(fixture.client.auth.currentSession, isNull);
    });
  }

  test('a stored session that could not be read blocks every link', () async {
    // The SDK client exists already, exactly as after a failed keychain read.
    expect(await fixture.service.prepareEmailLinks(), isTrue);
    await expectLater(
      SupabaseService.trackSessionRead(() async => throw StateError('keys')),
      throwsStateError,
    );
    expect(await fixture.service.prepareEmailLinks(), isFalse);
    await SupabaseService.trackSessionRead(() async => null);
    expect(await fixture.service.prepareEmailLinks(), isTrue);
  });

  test('offline is not a dead link', () async {
    await signOut();
    fixture.onVerify = () async =>
        throw http.ClientException('no route $_token');
    final failure = await refusal(
      fixture.service.openEmailLink(_recovery, replacing: null),
    );
    expect(failure.kind, AuthFailureKind.offline);
    expect(fixture.client.auth.currentSession, isNull);
  });

  for (final link in [_signup, _recovery]) {
    test('${link.type}: an account that signs in meanwhile stays', () async {
      await signOut();
      fixture.onVerify = () => fixture.authAs('user-c');
      final failure = await refusal(
        fixture.service.openEmailLink(link, replacing: null),
      );
      await pumpEventQueue();
      expect(failure.kind, AuthFailureKind.recoveryExpired);
      expect(fixture.service.currentUser!.id, 'user-c');
      expect(ScopeService.currentUserId(), 'user-c');
    });
  }

  test(
    'agreed for one account, another one signs in: that one stays',
    () async {
      fixture.onVerify = () => fixture.authAs('user-c');
      await refusal(
        fixture.service.openEmailLink(_signup, replacing: 'user-a'),
      );
      expect(fixture.service.currentUser!.id, 'user-c');
    },
  );

  test('the agreed account renewing its session does not stop it', () async {
    fixture.onVerify = () => fixture.client.auth.refreshSession();
    final user = await fixture.service.openEmailLink(
      _signup,
      replacing: 'user-a',
    );
    expect(user.id, 'user-b');
    expect(fixture.service.currentUser!.id, 'user-b');
  });

  test('the agreed account signing out meanwhile does not stop it', () async {
    fixture.onVerify = () => fixture.service.signOut();
    final user = await fixture.service.openEmailLink(
      _signup,
      replacing: 'user-a',
    );
    expect(user.id, 'user-b');
    expect(fixture.service.currentUser!.id, 'user-b');
  });

  test('a phone erased during the request keeps no session', () async {
    await signOut();
    fixture.onVerify = () => BackupLifecycle.wipe(() async {});
    await refusal(fixture.service.openEmailLink(_signup, replacing: null));
    expect(fixture.client.auth.currentSession, isNull);
  });
}
