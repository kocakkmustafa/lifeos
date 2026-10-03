import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/auth_failure.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';

import '../../support/auth_sdk_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AuthSdkFixture fixture;

  setUp(() async {
    fixture = AuthSdkFixture();
    await fixture.initialize();
  });

  tearDown(() => fixture.dispose());

  test(
    'unchanged A succeeds without replacing or publishing singleton session',
    () async {
      final before = fixture.client.auth.currentSession;
      final token = before!.accessToken;
      final pending = fixture.updatePassword();
      await fixture.updateEntered.future;
      fixture.releaseUpdate.complete();

      expect(await pending, isNull);
      expect(fixture.updateCalls, 1);
      final request = fixture.requests.single;
      expect(request.headers['authorization'], 'Bearer $token');
      expect(request.headers['apikey'], AuthSdkFixture.publishableKey);
      expect(request.body, contains('Fixture-Password1!'));
      expect(
        identical(fixture.client.auth.currentSession, before),
        isTrue,
        reason: 'Password response must never replace shared SDK session.',
      );
      expect(fixture.events, isNot(contains(AuthChangeEvent.userUpdated)));
      expect(ScopeService.currentUserId(), 'user-a');
    },
  );

  for (final transition in ['A-to-B', 'A-to-B-to-A', 'A-to-guest']) {
    test('held password PUT rejects old lifetime after $transition', () async {
      final originalToken = fixture.client.auth.currentSession!.accessToken;
      final pending = fixture.updatePassword();
      await fixture.updateEntered.future;
      if (transition == 'A-to-guest') {
        await fixture.service.signOut();
      } else {
        await fixture.authAs('user-b');
        if (transition == 'A-to-B-to-A') await fixture.authAs('user-a');
      }
      final current = fixture.client.auth.currentSession;
      final expectedUser = fixture.service.currentUser?.id;
      fixture.events.clear();
      fixture.releaseUpdate.complete();
      final failure = await pending;

      expect(
        fixture.service.currentUser?.id,
        expectedUser,
        reason: 'An A response must not overwrite another active user.',
      );
      expect(
        identical(fixture.client.auth.currentSession, current),
        isTrue,
        reason: 'Even A→B→A is a different authentication lifetime.',
      );
      expect(fixture.events, isEmpty);
      expect(
        failure,
        isNotNull,
        reason: 'A retired form must not publish a successful password update.',
      );
      expect(failure.toString(), isNot(contains(AuthSdkFixture.password)));
      final put = fixture.requests.singleWhere((r) => r.method == 'PUT');
      expect(put.headers['authorization'], 'Bearer $originalToken');
      expect(fixture.updateCalls, 1);
    });
  }

  test(
    'a password response for another owner is rejected without SDK mutation',
    () async {
      final before = fixture.client.auth.currentSession;
      fixture.responseUserId = 'user-b';
      final pending = fixture.updatePassword();
      await fixture.updateEntered.future;
      fixture.releaseUpdate.complete();
      final failure = await pending;

      expect(fixture.service.currentUser!.id, 'user-a');
      expect(identical(fixture.client.auth.currentSession, before), isTrue);
      expect(fixture.events, isEmpty);
      expect(failure, isNotNull);
    },
  );

  test(
    'offline password attempt does not retry or mutate the active session',
    () async {
      final before = fixture.client.auth.currentSession;
      fixture.updateFailure = http.ClientException('fixture-offline-secret');
      final pending = fixture.updatePassword();
      await fixture.updateEntered.future;
      fixture.releaseUpdate.complete();
      expect(await pending, isNotNull);
      expect(
        fixture.updateCalls,
        1,
        reason: 'A password mutation with an unknown response must not retry.',
      );
      expect(identical(fixture.client.auth.currentSession, before), isTrue);
      expect(fixture.events, isEmpty);
    },
  );

  test('captured form owner cannot start a PUT after A-to-B-to-A', () async {
    final owner = fixture.service.capturePasswordUpdateOwner();
    await fixture.authAs('user-b');
    await fixture.authAs('user-a');
    await expectLater(
      fixture.service.updatePasswordForOwner(
        newPassword: AuthSdkFixture.password,
        owner: owner,
      ),
      throwsA(
        isA<AuthFailure>().having(
          (e) => e.kind,
          'kind',
          AuthFailureKind.sessionChanged,
        ),
      ),
    );
    expect(fixture.updateCalls, 0);
  });

  test(
    'new login of the same user retires the captured recovery form',
    () async {
      final owner = fixture.service.capturePasswordUpdateOwner();
      await fixture.authAs('user-a');
      expect(fixture.service.isPasswordUpdateOwnerCurrent(owner), isFalse);
      await expectLater(
        fixture.service.updatePasswordForOwner(
          newPassword: AuthSdkFixture.password,
          owner: owner,
        ),
        throwsA(isA<AuthFailure>()),
      );
      expect(fixture.updateCalls, 0);
    },
  );

  test(
    'wipe invalidates a held password result without singleton mutation',
    () async {
      final before = fixture.client.auth.currentSession;
      final pending = fixture.updatePassword();
      await fixture.updateEntered.future;
      await BackupLifecycle.wipe(() async {});
      fixture.releaseUpdate.complete();
      expect(
        await pending,
        isA<AuthFailure>().having(
          (e) => e.kind,
          'kind',
          AuthFailureKind.sessionChanged,
        ),
      );
      expect(identical(fixture.client.auth.currentSession, before), isTrue);
      expect(fixture.events, isEmpty);
    },
  );

  test(
    'same recovery session refresh permits completion and preserves refreshed SDK token',
    () async {
      final capturedToken = fixture.client.auth.currentSession!.accessToken;
      final pending = fixture.updatePassword();
      await fixture.updateEntered.future;
      await fixture.client.auth.refreshSession();
      final refreshed = fixture.client.auth.currentSession;
      expect(refreshed!.accessToken, isNot(capturedToken));
      fixture.events.clear();
      fixture.releaseUpdate.complete();
      expect(await pending, isNull);
      expect(identical(fixture.client.auth.currentSession, refreshed), isTrue);
      final put = fixture.requests.singleWhere((r) => r.method == 'PUT');
      expect(put.headers['authorization'], 'Bearer $capturedToken');
      expect(fixture.events, isEmpty);
    },
  );
}
