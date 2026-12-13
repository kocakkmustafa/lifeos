import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import 'package:lifeos/core/services/auth_failure.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/features/auth/auth_failure_message.dart';
import 'package:lifeos/features/auth/auth_screen.dart';
import 'package:lifeos/features/auth/check_email_screen.dart';
import 'package:lifeos/features/auth/turnstile_widget.dart';
import 'package:lifeos/l10n/app_localizations.dart';

// Cloudflare's documented always-pass test key is public and not a secret, but
// the tests inject a fake host, so no real key is needed.
const _siteKey = 'fixture-site-key';

class _Call {
  _Call(this.name, this.captchaToken);
  final String name;
  final String? captchaToken;
}

class _RecordingAuth extends Fake implements AuthService {
  final calls = <_Call>[];

  @override
  Future<void> resendSignupConfirmation({
    required String email,
    String? captchaToken,
  }) async {
    calls.add(_Call('resend', captchaToken));
  }

  @override
  AuthUser? get currentUser => null;
  @override
  Stream<AuthUser?> get onAuthStateChange => const Stream.empty();
  @override
  Stream<void> get onPasswordRecovery => const Stream.empty();
  @override
  Future<AuthUser?> signInWithPassword({
    required String email,
    required String password,
    String? captchaToken,
  }) async {
    calls.add(_Call('signIn', captchaToken));
    return null;
  }

  @override
  Future<AuthUser?> signUp({
    required String email,
    required String password,
    String? captchaToken,
  }) async {
    calls.add(_Call('signUp', captchaToken));
    return AuthUser(id: 'u', email: email);
  }

  @override
  Future<void> sendPasswordReset({
    required String email,
    String? captchaToken,
  }) async {
    calls.add(_Call('reset', captchaToken));
  }
}

class _FakeHost implements TurnstileHost {
  _FakeHost(this.onMessage);
  final void Function(String) onMessage;
  int resets = 0;

  void emitToken(String token) =>
      onMessage(jsonEncode({'type': 'token', 'token': token}));

  @override
  Widget build(BuildContext context) =>
      const SizedBox(key: Key('fake_turnstile_view'));

  @override
  Future<void> reset() async => resets++;
}

Future<_FakeHost?> _mount(
  WidgetTester tester,
  _RecordingAuth auth, {
  required String siteKey,
}) async {
  tester.view.physicalSize = const Size(900, 1900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  _FakeHost? host;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authServiceProvider.overrideWithValue(auth),
        turnstileSiteKeyProvider.overrideWithValue(siteKey),
        turnstileHostFactoryProvider.overrideWithValue(({
          required String html,
          required String baseUrl,
          required void Function(String) onMessage,
        }) {
          expect(html, contains(siteKey));
          return host = _FakeHost(onMessage);
        }),
      ],
      child: const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AuthScreen(popOnSuccess: false),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return host;
}

Future<void> _fill(WidgetTester tester) async {
  await tester.enterText(
    find.byKey(const Key('auth_email')),
    'fixture@example.test',
  );
  await tester.enterText(find.byKey(const Key('auth_password')), 'Fixture1!x');
  await tester.pump();
}

bool _submitEnabled(WidgetTester tester) =>
    tester
        .widget<FilledButton>(find.byKey(const Key('auth_submit')))
        .onPressed !=
    null;

/// Runs one raw SDK call through [SupabaseAuthService] and returns the
/// `captcha_token` of the request body (null when absent).
Future<Object?> _sdkCaptcha(String op, {String? token}) async {
  final requests = <http.Request>[];
  final transport = MockClient((request) async {
    requests.add(request);
    if (request.url.path == '/auth/v1/token') {
      return http.Response(
        jsonEncode({'error_code': 'captcha_failed', 'msg': 'x'}),
        400,
        headers: {'content-type': 'application/json'},
        request: request,
      );
    }
    return http.Response(
      jsonEncode(
        request.url.path == '/auth/v1/signup'
            ? {
                'id': 'fixture-user',
                'email': 'fixture@example.test',
                'aud': 'authenticated',
                'created_at': '2026-10-02T00:00:00Z',
                'app_metadata': <String, Object?>{},
                'user_metadata': <String, Object?>{},
              }
            : <String, Object?>{},
      ),
      200,
      headers: {'content-type': 'application/json'},
      request: request,
    );
  });
  final client = SupabaseClient(
    'https://lifeos-auth-fixture.invalid',
    'fixture-publishable-key',
    httpClient: transport,
    authOptions: const AuthClientOptions(
      autoRefreshToken: false,
      authFlowType: AuthFlowType.implicit,
    ),
  );
  final service = SupabaseAuthService(client: client);
  try {
    switch (op) {
      case 'signIn':
        await service.signInWithPassword(
          email: 'fixture@example.test',
          password: 'Fixture1!',
          captchaToken: token,
        );
      case 'signUp':
        await service.signUp(
          email: 'fixture@example.test',
          password: 'Fixture1!',
          captchaToken: token,
        );
      default:
        await service.sendPasswordReset(
          email: 'fixture@example.test',
          captchaToken: token,
        );
    }
  } on AuthException {
    // sign-in fixture answers captcha_failed on purpose.
  } finally {
    await client.dispose();
  }
  final body = jsonDecode(requests.single.body) as Map<String, dynamic>;
  final meta = body['gotrue_meta_security'] as Map<String, dynamic>?;
  return meta?['captcha_token'];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SDK passes captchaToken', () {
    for (final op in ['signIn', 'signUp', 'reset']) {
      test('$op without token sends none', () async {
        expect(await _sdkCaptcha(op), isNull);
      });
      test('$op with token forwards it', () async {
        expect(await _sdkCaptcha(op, token: 'tok-$op'), 'tok-$op');
      });
    }
  });

  group('no site key', () {
    testWidgets('no widget; all three calls get null token', (tester) async {
      final auth = _RecordingAuth();
      final host = await _mount(tester, auth, siteKey: '');
      expect(host, isNull);
      expect(find.byType(TurnstileWidget), findsNothing);
      expect(_submitEnabled(tester), isTrue);

      await _fill(tester);
      await tester.tap(find.byKey(const Key('auth_submit')));
      await tester.pumpAndSettle();

      final loc = AppLocalizations.of(tester.element(find.byType(AuthScreen)))!;
      await tester.tap(find.text(loc.authSignUpTab));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('auth_submit')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      // Unconfirmed sign-up opens CheckEmailScreen; go back to the form.
      expect(find.byType(CheckEmailScreen), findsOneWidget);
      await tester.tap(find.byKey(const Key('check_email_change')));
      await tester.pumpAndSettle();

      await tester.tap(find.text(loc.authSignInTab));
      await tester.pumpAndSettle();
      await tester.tap(find.text(loc.authForgotPasswordLink));
      await tester.pumpAndSettle();
      await tester.tap(find.text(loc.authSend));
      await tester.pumpAndSettle();

      expect(auth.calls.map((c) => c.name), ['signIn', 'signUp', 'reset']);
      expect(auth.calls.map((c) => c.captchaToken), everyElement(isNull));
    });
  });

  group('platform support', () {
    for (final platform in [TargetPlatform.linux, TargetPlatform.windows]) {
      testWidgets('$platform: no host built, sign-in works without token', (
        tester,
      ) async {
        debugDefaultTargetPlatformOverride = platform;
        try {
          final auth = _RecordingAuth();
          final host = await _mount(tester, auth, siteKey: 'site-key');
          expect(host, isNull);
          expect(find.byType(TurnstileWidget), findsNothing);
          expect(_submitEnabled(tester), isTrue);

          await _fill(tester);
          await tester.tap(find.byKey(const Key('auth_submit')));
          await tester.pumpAndSettle();
          expect(auth.calls.map((c) => c.name), ['signIn']);
          expect(auth.calls.single.captchaToken, isNull);
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      });
    }

    for (final platform in [
      TargetPlatform.android,
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    ]) {
      testWidgets('$platform: widget shown', (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        try {
          final host = await _mount(tester, _RecordingAuth(), siteKey: 'k');
          expect(host, isNotNull);
          expect(find.byType(TurnstileWidget), findsOneWidget);
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      });
    }
  });

  group('with site key', () {
    testWidgets('submit disabled until token, then token reaches the call, '
        'challenge resets after submit', (tester) async {
      final auth = _RecordingAuth();
      final host = (await _mount(tester, auth, siteKey: _siteKey))!;
      expect(find.byType(TurnstileWidget), findsOneWidget);
      await _fill(tester);
      expect(_submitEnabled(tester), isFalse);

      host.emitToken('tok-1');
      await tester.pump();
      expect(_submitEnabled(tester), isTrue);

      await tester.tap(find.byKey(const Key('auth_submit')));
      await tester.pumpAndSettle();
      expect(auth.calls.single.name, 'signIn');
      expect(auth.calls.single.captchaToken, 'tok-1');
      // Fresh token required for the next submission.
      expect(host.resets, 1);
      expect(_submitEnabled(tester), isFalse);

      host.emitToken('tok-2');
      await tester.pump();
      final loc = AppLocalizations.of(tester.element(find.byType(AuthScreen)))!;
      await tester.tap(find.text(loc.authSignUpTab));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('auth_submit')));
      await tester.pumpAndSettle();
      expect(auth.calls.last.name, 'signUp');
      expect(auth.calls.last.captchaToken, 'tok-2');
    });

    testWidgets('password reset carries the token', (tester) async {
      final auth = _RecordingAuth();
      final host = (await _mount(tester, auth, siteKey: _siteKey))!;
      final loc = AppLocalizations.of(tester.element(find.byType(AuthScreen)))!;
      host.emitToken('tok-r');
      await tester.pump();
      await tester.tap(find.text(loc.authForgotPasswordLink));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'a@example.test');
      await tester.tap(find.text(loc.authSend));
      await tester.pumpAndSettle();
      expect(auth.calls.single.name, 'reset');
      expect(auth.calls.single.captchaToken, 'tok-r');
    });

    testWidgets('error and expiry clear the token and reset the challenge', (
      tester,
    ) async {
      final auth = _RecordingAuth();
      final host = (await _mount(tester, auth, siteKey: _siteKey))!;
      await _fill(tester);
      host.emitToken('tok-1');
      await tester.pump();
      expect(_submitEnabled(tester), isTrue);

      host.onMessage(jsonEncode({'type': 'expired'}));
      await tester.pump();
      expect(_submitEnabled(tester), isFalse);
      host.emitToken('tok-2');
      await tester.pump();
      host.onMessage(jsonEncode({'type': 'error'}));
      await tester.pump();
      expect(_submitEnabled(tester), isFalse);
      expect(host.resets, 2);
      // Garbage from the page is ignored.
      host.onMessage('not json');
      host.onMessage(jsonEncode({'type': 'token', 'token': ''}));
      await tester.pump();
      expect(_submitEnabled(tester), isFalse);
    });
  });

  group('captcha_failed', () {
    test('classified from the GoTrue error code', () {
      expect(
        classifyAuthFailure(
          const AuthApiException(
            'x',
            statusCode: '400',
            code: 'captcha_failed',
          ),
        ),
        AuthFailureKind.captchaFailed,
      );
    });

    test('maps to its own message in all 14 languages', () async {
      for (final locale in AppLocalizations.supportedLocales) {
        final loc = await AppLocalizations.delegate.load(locale);
        final text = authFailureMessage(loc, AuthFailureKind.captchaFailed);
        expect(text.trim(), isNotEmpty, reason: '$locale message');
        expect(
          loc.authCaptchaLabel.trim(),
          isNotEmpty,
          reason: '$locale label',
        );
        if (locale.languageCode != 'en') {
          expect(
            text,
            isNot(authFailureMessage(loc, AuthFailureKind.unavailable)),
            reason: '$locale distinct from unavailable',
          );
        }
      }
    });
  });

  group('Turnstile page hardening', () {
    test('site key cannot close the script element', () {
      final html = turnstileHtml('k</script><img src=x>');
      expect(html.contains('</script><img'), isFalse);
      expect(html.contains(r'\x3c/script>\x3cimg src=x>'), isTrue);
    });

    test('navigation stays on the page or Cloudflare challenge frames', () {
      const base = 'https://yulalab.com/';
      bool allowed(String url) =>
          turnstileNavigationAllowed(url, baseUrl: base);
      expect(allowed(base), isTrue);
      expect(allowed('about:blank'), isTrue);
      expect(
        allowed('https://challenges.cloudflare.com/cdn-cgi/challenge'),
        isTrue,
      );
      expect(allowed('https://yulalab.com/other'), isFalse);
      expect(allowed('https://evil.example/'), isFalse);
      expect(allowed('http://challenges.cloudflare.com/'), isFalse);
      expect(
        allowed('https://challenges.cloudflare.com.evil.example/'),
        isFalse,
      );
    });
  });
}
