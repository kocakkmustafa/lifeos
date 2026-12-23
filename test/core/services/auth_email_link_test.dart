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
      // The account is announced first, then what the link was for. The app
      // hears nothing of the link before its answer was accepted.
      expect(fixture.events, [AuthChangeEvent.tokenRefreshed, event]);
      expect(
        fixture.service.isRecoverySession,
        event == AuthChangeEvent.passwordRecovery,
      );
      expect(ScopeService.isRestoredSession, isFalse);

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
      final accounts = <String?>[];
      fixture.onVerify = () => fixture.authAs('user-c');
      final watch = fixture.client.auth.onAuthStateChange.listen(
        (state) => accounts.add(state.session?.user.id),
      );
      await pumpEventQueue();
      accounts.clear();
      fixture.events.clear();
      final failure = await refusal(
        fixture.service.openEmailLink(link, replacing: null),
      );
      await pumpEventQueue();
      await watch.cancel();
      expect(accounts, ['user-c'], reason: 'the link never showed up');
      expect(fixture.events, [AuthChangeEvent.signedIn]);
      expect(fixture.service.isRecoverySession, isFalse);
      // The session nobody uses is ended at the server.
      expect(fixture.requests.last.url.path, '/auth/v1/logout');
      expect(fixture.requests.last.url.query, 'scope=local');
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

  for (final link in [_signup, _recovery]) {
    for (final opened in ['user-b', 'user-a']) {
      test('${link.type}: agreement taken back, the link was for $opened: '
          'nothing changes', () async {
        fixture.verifyUserId = opened;
        final before = fixture.client.auth.currentSession!.accessToken;
        var agreed = true;
        fixture.onVerify = () async => agreed = false;
        final failure = await refusal(
          fixture.service.openEmailLink(
            link,
            replacing: 'user-a',
            stillAgreed: () => agreed,
          ),
        );
        await pumpEventQueue();
        expect(failure.kind, AuthFailureKind.recoveryExpired);
        expect(fixture.client.auth.currentSession!.accessToken, before);
        expect(fixture.service.isRecoverySession, isFalse);
        expect(fixture.events, isEmpty);
        expect(fixture.requests.last.url.path, '/auth/v1/logout');
      });
    }
  }

  test('the agreed account signs in anew: that session stays', () async {
    fixture.onVerify = () async {
      await fixture.service.signOut();
      await fixture.authAs('user-a');
    };
    final failure = await refusal(
      fixture.service.openEmailLink(_signup, replacing: 'user-a'),
    );
    expect(failure.kind, AuthFailureKind.recoveryExpired);
    expect(fixture.service.currentUser!.id, 'user-a');
  });

  test('a phone erased during the request keeps no session', () async {
    await signOut();
    fixture.onVerify = () => BackupLifecycle.wipe(() async {});
    await refusal(fixture.service.openEmailLink(_signup, replacing: null));
    expect(fixture.client.auth.currentSession, isNull);
  });

  for (final link in [_signup, _recovery]) {
    test('${link.type}: an answer without a session changes nothing', () async {
      fixture.verifyWithoutSession = true;
      final failure = await refusal(
        fixture.service.openEmailLink(link, replacing: 'user-a'),
      );
      await pumpEventQueue();
      expect(failure.kind, AuthFailureKind.recoveryExpired);
      expect(fixture.service.currentUser!.id, 'user-a');
      expect(fixture.events, isEmpty);
      expect(fixture.requests, hasLength(1));
    });
  }

  test('a session that cannot be taken over opens nothing', () async {
    // This client does not renew, so the takeover of a finished session fails.
    await signOut();
    fixture.verifyExpired = true;
    final failure = await refusal(
      fixture.service.openEmailLink(_recovery, replacing: null),
    );
    await pumpEventQueue();
    expect(failure.kind, AuthFailureKind.recoveryExpired);
    expect(fixture.client.auth.currentSession, isNull);
    expect(fixture.service.isRecoverySession, isFalse);
    expect(fixture.events, isNot(contains(AuthChangeEvent.passwordRecovery)));
    expect(fixture.requests.last.url.path, '/auth/v1/logout');
  });

  test('the same account: the session of the link takes over', () async {
    fixture.verifyUserId = 'user-a';
    final before = fixture.client.auth.currentSession!.accessToken;
    await fixture.service.openEmailLink(_recovery, replacing: 'user-a');
    await pumpEventQueue();
    expect(fixture.client.auth.currentSession!.accessToken, isNot(before));
    expect(fixture.service.isRecoverySession, isTrue);
    // This event is what stores the new session on the phone.
    expect(fixture.events, [AuthChangeEvent.passwordRecovery]);
  });

  group('the clock of the phone runs ahead', () {
    setUp(() async {
      await fixture.dispose();
      fixture = AuthSdkFixture()..autoRefresh = true;
      await fixture.initialize();
      await signOut();
      fixture.verifyExpired = true;
    });

    test('the session is renewed first, then the link counts', () async {
      final user = await fixture.service.openEmailLink(
        _recovery,
        replacing: null,
      );
      await pumpEventQueue();
      expect(user.id, 'user-b');
      expect(fixture.client.auth.currentSession!.isExpired, isFalse);
      expect(fixture.service.isRecoverySession, isTrue);
      expect(fixture.events, [
        AuthChangeEvent.tokenRefreshed,
        AuthChangeEvent.passwordRecovery,
      ]);
    });

    test('an account that signs in during the renewal stays', () async {
      fixture.onRefresh = () => fixture.authAs('user-c');
      final failure = await refusal(
        fixture.service.openEmailLink(_recovery, replacing: null),
      );
      await pumpEventQueue();
      expect(failure.kind, AuthFailureKind.recoveryExpired);
      expect(fixture.service.currentUser!.id, 'user-c');
      expect(fixture.service.isRecoverySession, isFalse);
      expect(fixture.events, [AuthChangeEvent.signedIn]);
    });

    test('a phone erased during the renewal keeps no session', () async {
      fixture.onRefresh = () => BackupLifecycle.wipe(() async {});
      await refusal(fixture.service.openEmailLink(_recovery, replacing: null));
      expect(fixture.client.auth.currentSession, isNull);
    });
  });
}
