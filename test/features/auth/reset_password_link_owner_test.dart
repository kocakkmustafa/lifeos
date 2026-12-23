// L2-118: the password form belongs to the account the link opened. Real locked
// SDK, real router and the app's own way from the recovery event to the form.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/auth/auth_link.dart';
import 'package:lifeos/core/auth/auth_link_inbox.dart';
import 'package:lifeos/core/services/auth_failure.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/auth/turnstile_widget.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../../support/auth_sdk_fixture.dart';

const _recovery = AuthLink(tokenHash: 'fixture-hash', type: 'recovery');

class _PkceStorage extends GotrueAsyncStorage {
  final _values = <String, String>{};
  @override
  Future<String?> getItem({required String key}) async => _values[key];
  @override
  Future<void> setItem({required String key, required String value}) async =>
      _values[key] = value;
  @override
  Future<void> removeItem({required String key}) async => _values.remove(key);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AuthSdkFixture fixture;
  late GoRouter router;
  late StreamSubscription<void> recovery;
  var formOpened = 0;

  setUp(() async {
    BackupLifecycle.debugResetForTesting();
    fixture = AuthSdkFixture()..pkceStorage = _PkceStorage();
    await fixture.initialize();
    await fixture.service.signOut();
    await pumpEventQueue();
    fixture.requests.clear();
    fixture.events.clear();
    formOpened = 0;
    router = buildAppRouter(linkInbox: AuthLinkInbox())
      ..go(kAuthLinkRefusedPath);
    // The same step as `LifeOSApp`.
    recovery = fixture.service.onPasswordRecovery.listen((_) {
      formOpened++;
      router.go('/reset-password');
    });
  });

  tearDown(() async {
    await recovery.cancel();
    router.dispose();
    await fixture.dispose();
  });

  Future<void> mount(
    WidgetTester t, {
    Locale locale = const Locale('en'),
  }) async {
    t.view.physicalSize = const Size(900, 1900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          authServiceProvider.overrideWithValue(fixture.service),
          turnstileActiveSiteKeyProvider.overrideWithValue(''),
        ],
        child: MaterialApp.router(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Finder byKey(String key) => find.byKey(Key(key));

  void expectNewMailOffered() {
    expect(byKey('reset_password_field'), findsNothing);
    expect(byKey('reset_password_submit'), findsNothing);
    expect(find.textContaining('expired or was already used'), findsOneWidget);
    expect(byKey('auth_link_send_recovery'), findsOneWidget);
    expect(byKey('auth_link_send_signup'), findsNothing);
  }

  testWidgets('the link opens the form for its own account', (t) async {
    await mount(t);
    await fixture.service.openEmailLink(_recovery, replacing: null);
    await t.pumpAndSettle();
    expect(formOpened, 1);
    expect(byKey('reset_password_field'), findsOneWidget);
    expect(find.text('user-b@example.test'), findsOneWidget);
  });

  testWidgets('another account signs in before the answer: no form', (t) async {
    await mount(t);
    fixture.onVerify = () => fixture.authAs('user-c');
    await expectLater(
      fixture.service.openEmailLink(_recovery, replacing: null),
      throwsA(
        isA<AuthFailure>().having(
          (f) => f.kind,
          'kind',
          AuthFailureKind.recoveryExpired,
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(formOpened, 0);
    expect(byKey('reset_password_field'), findsNothing);
    expect(fixture.service.currentUser!.id, 'user-c');

    // The address of the form opened by hand proves nothing either.
    router.go('/reset-password');
    await t.pumpAndSettle();
    expectNewMailOffered();
  });

  testWidgets('another account signs in after the answer: no form for it', (
    t,
  ) async {
    await mount(t);
    await fixture.service.openEmailLink(_recovery, replacing: null);
    // The event has asked for the form; no frame has built it yet.
    await fixture.authAs('user-c');
    await t.pumpAndSettle();
    expect(formOpened, 1);
    expect(find.text('user-c@example.test'), findsNothing);
    expectNewMailOffered();
  });

  testWidgets('another account signs in while the form is open: it is locked', (
    t,
  ) async {
    await mount(t);
    await fixture.service.openEmailLink(_recovery, replacing: null);
    await t.pumpAndSettle();
    await fixture.authAs('user-c');
    await t.pumpAndSettle();
    expect(find.text('user-c@example.test'), findsNothing);
    expect(
      t.widget<FilledButton>(byKey('reset_password_submit')).onPressed,
      isNull,
    );
  });

  testWidgets('a new sign-in of the same account is not the link', (t) async {
    await mount(t);
    await fixture.service.openEmailLink(_recovery, replacing: null);
    await fixture.authAs('user-b');
    await t.pumpAndSettle();
    expectNewMailOffered();
  });

  testWidgets('the opened session may renew its token', (t) async {
    await mount(t);
    await fixture.service.openEmailLink(_recovery, replacing: null);
    await fixture.client.auth.refreshSession();
    await t.pumpAndSettle();
    expect(byKey('reset_password_field'), findsOneWidget);
    expect(find.text('user-b@example.test'), findsOneWidget);
  });

  testWidgets('a confirmation link gives no right to the form', (t) async {
    await mount(t);
    await fixture.service.openEmailLink(
      const AuthLink(tokenHash: 'fixture-hash', type: 'signup'),
      replacing: null,
    );
    router.go('/reset-password');
    await t.pumpAndSettle();
    expect(formOpened, 0);
    expectNewMailOffered();
  });

  testWidgets('a reset link the SDK opens itself (`code`) proves its session', (
    t,
  ) async {
    await mount(t);
    await fixture.service.sendPasswordReset(email: 'user-b@example.test');
    final link = Uri.parse('io.supabase.lifeos://reset-password?code=fixture');
    await fixture.client.auth.getSessionFromUrl(link);
    await t.pumpAndSettle();
    expect(formOpened, 1);
    expect(byKey('reset_password_field'), findsOneWidget);
    expect(find.text('user-b@example.test'), findsOneWidget);
  });

  testWidgets('and only its own', (t) async {
    await mount(t);
    await fixture.service.sendPasswordReset(email: 'user-b@example.test');
    await fixture.client.auth.getSessionFromUrl(
      Uri.parse('io.supabase.lifeos://reset-password?code=fixture'),
    );
    await fixture.authAs('user-c');
    await t.pumpAndSettle();
    expect(formOpened, 1);
    expect(find.text('user-c@example.test'), findsNothing);
    expectNewMailOffered();
  });
}
