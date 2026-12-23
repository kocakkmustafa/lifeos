import 'dart:convert';
import 'package:flutter/foundation.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/auth_failure.dart';
import 'package:lifeos/features/auth/auth_failure_message.dart';
import 'package:lifeos/features/auth/auth_screen.dart';
import 'package:lifeos/features/auth/auth_widgets.dart';
import 'package:lifeos/features/auth/check_email_screen.dart';
import 'package:lifeos/features/auth/turnstile_widget.dart';
import 'package:lifeos/l10n/app_localizations.dart';

const _email = 'fixture@example.test';

class _Auth extends Fake implements AuthService {
  _Auth({
    this.signInFailure,
    this.resendFailure,
    this.signUpFailure,
    this.resetFailure,
  });

  final Object? resetFailure;

  final Object? signInFailure;
  final Object? resendFailure;
  final Object? signUpFailure;
  final resends = <String?>[];
  final signUpTokens = <String?>[];
  final resets = <String?>[];
  int signUps = 0;

  @override
  Future<void> sendPasswordReset({
    required String email,
    String? captchaToken,
  }) async {
    resets.add(captchaToken);
    if (resetFailure != null) throw resetFailure!;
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
    if (signInFailure != null) throw signInFailure!;
    return null;
  }

  @override
  Future<AuthUser?> signUp({
    required String email,
    required String password,
    String? captchaToken,
  }) async {
    signUps++;
    signUpTokens.add(captchaToken);
    if (signUpFailure != null) throw signUpFailure!;
    return AuthUser(id: 'u', email: email);
  }

  @override
  Future<void> resendSignupConfirmation({
    required String email,
    String? captchaToken,
  }) async {
    resends.add(captchaToken);
    if (resendFailure != null) throw resendFailure!;
  }
}

class _FakeHost implements TurnstileHost {
  _FakeHost(this.onMessage);
  final void Function(String) onMessage;
  @override
  Widget build(BuildContext context) => const SizedBox();
  @override
  Future<void> reset() async {}
}

Widget _app(
  _Auth auth,
  Widget home, {
  String siteKey = '',
  void Function(_FakeHost)? onHost,
  String language = 'en',
}) {
  return ProviderScope(
    overrides: [
      authServiceProvider.overrideWithValue(auth),
      turnstileSiteKeyProvider.overrideWithValue(siteKey),
      turnstileHostFactoryProvider.overrideWithValue(({
        required String html,
        required String baseUrl,
        required void Function(String) onMessage,
      }) {
        final h = _FakeHost(onMessage);
        onHost?.call(h);
        return h;
      }),
    ],
    child: MaterialApp(
      locale: Locale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  );
}

void _bigView(WidgetTester tester) {
  tester.view.physicalSize = const Size(900, 1900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

bool _resendEnabled(WidgetTester tester) =>
    tester
        .widget<FilledButton>(find.byKey(const Key('check_email_resend')))
        .onPressed !=
    null;

Future<void> _submitFromAuth(WidgetTester tester, {bool signUp = true}) async {
  final loc = AppLocalizations.of(tester.element(find.byType(AuthScreen)))!;
  if (signUp) {
    await tester.tap(find.text(loc.authSignUpTab));
    await tester.pumpAndSettle();
  }
  await tester.enterText(find.byKey(const Key('auth_email')), _email);
  await tester.enterText(find.byKey(const Key('auth_password')), 'Fixture1!x');
  await tester.pump();
  await tester.tap(find.byKey(const Key('auth_submit')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('navigation into the screen', () {
    testWidgets('sign-up without a session opens it with the address', (
      tester,
    ) async {
      _bigView(tester);
      await tester.pumpWidget(
        _app(_Auth(), const AuthScreen(popOnSuccess: false)),
      );
      await tester.pumpAndSettle();
      await _submitFromAuth(tester);
      expect(find.byType(CheckEmailScreen), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('check_email_body'))).data,
        contains(_email),
      );
    });

    testWidgets('email_not_confirmed sign-in opens it', (tester) async {
      _bigView(tester);
      final auth = _Auth(
        signInFailure: const AuthException(
          'x',
          statusCode: '400',
          code: 'email_not_confirmed',
        ),
      );
      await tester.pumpWidget(
        _app(auth, const AuthScreen(popOnSuccess: false)),
      );
      await tester.pumpAndSettle();
      await _submitFromAuth(tester, signUp: false);
      expect(find.byType(CheckEmailScreen), findsOneWidget);
      final loc = AppLocalizations.of(
        tester.element(find.byType(CheckEmailScreen)),
      )!;
      // L2-117: that sign-in sent no link, so the screen asks to confirm
      // first and offers the resend at once.
      expect(
        tester.widget<Text>(find.byKey(const Key('check_email_body'))).data,
        loc.authCheckEmailUnconfirmedBody(_email),
      );
      expect(_resendEnabled(tester), isTrue);
    });

    testWidgets(
      'L2-117: "sign in" returns to the sign-in tab with the address',
      (tester) async {
        _bigView(tester);
        await tester.pumpWidget(
          _app(_Auth(), const AuthScreen(popOnSuccess: false)),
        );
        await tester.pumpAndSettle();
        await _submitFromAuth(tester);
        await tester.tap(find.byKey(const Key('check_email_sign_in')));
        await tester.pumpAndSettle();
        expect(find.byType(CheckEmailScreen), findsNothing);
        final email = tester.widget<TextField>(
          find.byKey(const Key('auth_email')),
        );
        expect(email.controller!.text, _email);
        final loc = AppLocalizations.of(
          tester.element(find.byType(AuthScreen)),
        )!;
        expect(
          tester
              .widget<Text>(
                find.descendant(
                  of: find.byKey(const Key('auth_submit')),
                  matching: find.byType(Text),
                ),
              )
              .data,
          loc.authSignIn,
        );
      },
    );

    testWidgets(
      'L2-117: "forgot my password" opens the reset with the address',
      (tester) async {
        _bigView(tester);
        await tester.pumpWidget(
          _app(_Auth(), const AuthScreen(popOnSuccess: false)),
        );
        await tester.pumpAndSettle();
        await _submitFromAuth(tester);
        await tester.tap(find.byKey(const Key('check_email_reset')));
        await tester.pumpAndSettle();
        expect(find.byType(CheckEmailScreen), findsNothing);
        expect(find.byType(AlertDialog), findsOneWidget);
        final field = tester.widget<TextField>(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextField),
          ),
        );
        expect(field.controller!.text, _email);
      },
    );

    testWidgets(
      'L2-117: a sign-up waiting for its mail leaves the guest as is',
      (tester) async {
        _bigView(tester);
        ScopeService.setCurrentUserId(null);
        final generation = ScopeService.generation;
        await tester.pumpWidget(
          _app(_Auth(), const AuthScreen(popOnSuccess: false)),
        );
        await tester.pumpAndSettle();
        await _submitFromAuth(tester);
        expect(find.byType(CheckEmailScreen), findsOneWidget);
        // No half account: the guest's scope (and so every guest entry) is
        // untouched until the confirmed account signs in and the guest claim
        // runs (its own tests).
        expect(ScopeService.currentScope(), 'guest');
        expect(ScopeService.generation, generation);
        await tester.tap(find.byKey(const Key('check_email_change')));
        await tester.pumpAndSettle();
        expect(ScopeService.currentScope(), 'guest');
        expect(ScopeService.generation, generation);
      },
    );

    testWidgets(
      'L2-117: with the robot check on, the reset from the check-email '
      'screen never sends the token the sign-up spent',
      (tester) async {
        _bigView(tester);
        final auth = _Auth();
        final hosts = <_FakeHost>[];
        void token(String t) {
          for (final h in hosts) {
            h.onMessage(jsonEncode({'type': 'token', 'token': t}));
          }
        }

        await tester.pumpWidget(
          _app(
            auth,
            const AuthScreen(popOnSuccess: false),
            siteKey: 'fixture-site-key',
            onHost: hosts.add,
          ),
        );
        await tester.pumpAndSettle();
        token('tok-1');
        await tester.pump();
        await _submitFromAuth(tester);
        await tester.pumpAndSettle();
        expect(auth.signUpTokens, ['tok-1']);
        await tester.tap(find.byKey(const Key('check_email_reset')));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);
        final loc = AppLocalizations.of(
          tester.element(find.byType(AuthScreen)),
        )!;
        await tester.tap(find.text(loc.authSend));
        await tester.pumpAndSettle();
        expect(
          auth.resets,
          isEmpty,
          reason: 'the spent token is not sent again',
        );
        expect(find.text(loc.authErrorCaptchaFailed), findsOneWidget);
        // The fresh challenge answers: the reset goes with the new token.
        token('tok-2');
        await tester.pump();
        await tester.tap(find.text(loc.authForgotPasswordLink));
        await tester.pumpAndSettle();
        await tester.tap(find.text(loc.authSend));
        await tester.pumpAndSettle();
        expect(auth.resets, ['tok-2']);
        final submit = find.byKey(const Key('auth_submit'));
        expect(
          tester.widget<FilledButton>(submit).onPressed,
          isNull,
          reason: 'tok-2 is spent too; the submit waits for a fresh token',
        );
        token('tok-3');
        await tester.pump();
        expect(tester.widget<FilledButton>(submit).onPressed, isNotNull);
      },
    );

    testWidgets('L2-117: from a refused unconfirmed sign-in, "sign in" and '
        '"forgot my password" keep the address', (tester) async {
      _bigView(tester);
      final auth = _Auth(
        signInFailure: const AuthException(
          'x',
          statusCode: '400',
          code: 'email_not_confirmed',
        ),
      );
      await tester.pumpWidget(
        _app(auth, const AuthScreen(popOnSuccess: false)),
      );
      await tester.pumpAndSettle();
      await _submitFromAuth(tester, signUp: false);
      await tester.tap(find.byKey(const Key('check_email_sign_in')));
      await tester.pumpAndSettle();
      expect(find.byType(CheckEmailScreen), findsNothing);
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('auth_email')))
            .controller!
            .text,
        _email,
      );
      await tester.enterText(find.byKey(const Key('auth_password')), 'x');
      await tester.tap(find.byKey(const Key('auth_submit')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('check_email_reset')));
      await tester.pumpAndSettle();
      final field = tester.widget<TextField>(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        ),
      );
      expect(field.controller!.text, _email);
      final loc = AppLocalizations.of(tester.element(find.byType(AuthScreen)))!;
      await tester.tap(find.text(loc.authSend));
      await tester.pumpAndSettle();
      expect(auth.resets, [null]);
      expect(find.text(loc.authResetLinkSent(_email)), findsOneWidget);
    });

    testWidgets('L2-117: system back from the check-email screen leaves the '
        'sign-up form usable', (tester) async {
      _bigView(tester);
      await tester.pumpWidget(
        _app(_Auth(), const AuthScreen(popOnSuccess: false)),
      );
      await tester.pumpAndSettle();
      await _submitFromAuth(tester);
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      final loc = AppLocalizations.of(tester.element(find.byType(AuthScreen)))!;
      final submit = find.byKey(const Key('auth_submit'));
      expect(find.byType(CheckEmailScreen), findsNothing);
      expect(
        find.descendant(of: submit, matching: find.text(loc.authCreateAccount)),
        findsOneWidget,
      );
      // The password was cleared on purpose; with a new one the form sends.
      await tester.enterText(
        find.byKey(const Key('auth_password')),
        'Fixture1!x',
      );
      await tester.pump();
      expect(tester.widget<FilledButton>(submit).onPressed, isNotNull);
    });

    testWidgets(
      'L2-117: a sign-up held by the mail limit reads the mail text',
      (tester) async {
        _bigView(tester);
        final auth = _Auth(
          signUpFailure: const AuthException(
            'x',
            statusCode: '429',
            code: 'over_email_send_rate_limit',
          ),
        );
        await tester.pumpWidget(
          _app(auth, const AuthScreen(popOnSuccess: false)),
        );
        await tester.pumpAndSettle();
        await _submitFromAuth(tester);
        await tester.pumpAndSettle();
        final loc = AppLocalizations.of(
          tester.element(find.byType(AuthScreen)),
        )!;
        expect(find.text(loc.authErrorRateLimitedMail), findsOneWidget);
        expect(find.text(loc.authErrorRateLimited), findsNothing);
      },
    );

    testWidgets('L2-117: a resend answered "has an account" looks exactly '
        'like a sent mail', (tester) async {
      _bigView(tester);
      Future<List<String>> banners(_Auth auth) async {
        await tester.pumpWidget(
          _app(
            auth,
            const CheckEmailScreen(email: _email, cooldown: Duration.zero),
          ),
        );
        await tester.pump();
        await tester.tap(find.byKey(const Key('check_email_resend')));
        await tester.pump();
        final shown = [
          for (final b in tester.widgetList<AuthBanner>(
            find.byType(AuthBanner),
          ))
            '${b.text}|${b.label}|${b.color}|${b.tinted}|${b.icon}',
        ];
        await tester.pumpWidget(const SizedBox());
        return shown;
      }

      final sent = await banners(_Auth());
      final existing = await banners(
        _Auth(
          resendFailure: const AuthException(
            'x',
            statusCode: '422',
            code: 'email_exists',
          ),
        ),
      );
      expect(sent, hasLength(1));
      expect(existing, sent);
    });

    testWidgets('L2-117: a reset answered "has an account" shows the sent '
        'answer', (tester) async {
      _bigView(tester);
      final auth = _Auth(
        resetFailure: const AuthException(
          'x',
          statusCode: '422',
          code: 'email_exists',
        ),
      );
      await tester.pumpWidget(
        _app(auth, const AuthScreen(popOnSuccess: false)),
      );
      await tester.pumpAndSettle();
      final loc = AppLocalizations.of(tester.element(find.byType(AuthScreen)))!;
      await tester.enterText(find.byKey(const Key('auth_email')), _email);
      await tester.tap(find.text(loc.authForgotPasswordLink));
      await tester.pumpAndSettle();
      await tester.tap(find.text(loc.authSend));
      await tester.pumpAndSettle();
      expect(find.text(loc.authResetLinkSent(_email)), findsOneWidget);
      expect(find.text(loc.authErrorEmailAlreadyRegistered), findsNothing);
      expect(find.text(loc.authErrorLabel), findsNothing);
    });

    test('L2-117: a mail request never says that an account exists', () {
      for (final locale in AppLocalizations.supportedLocales) {
        final l = lookupAppLocalizations(locale);
        expect(
          authFailureMessage(
            l,
            AuthFailureKind.emailAlreadyRegistered,
            mailRequest: true,
          ),
          l.authCheckEmailResent,
          reason: locale.toLanguageTag(),
        );
      }
    });

    testWidgets('"use a different address" returns to the sign-up form', (
      tester,
    ) async {
      _bigView(tester);
      await tester.pumpWidget(
        _app(_Auth(), const AuthScreen(popOnSuccess: false)),
      );
      await tester.pumpAndSettle();
      await _submitFromAuth(tester);
      await tester.tap(find.byKey(const Key('check_email_change')));
      await tester.pumpAndSettle();
      expect(find.byType(CheckEmailScreen), findsNothing);
      expect(find.byKey(const Key('auth_email')), findsOneWidget);
      // No password leaks back into the form.
      final password = tester.widget<TextField>(
        find.byKey(const Key('auth_password')),
      );
      expect(password.controller!.text, isEmpty);
    });
  });

  group('resend', () {
    testWidgets('disabled during countdown, enabled after, one SDK call', (
      tester,
    ) async {
      _bigView(tester);
      final auth = _Auth();
      await tester.pumpWidget(
        _app(auth, const CheckEmailScreen(email: _email)),
      );
      expect(_resendEnabled(tester), isFalse);
      expect(find.text('Resend in 60 s'), findsOneWidget);
      await tester.pump(const Duration(seconds: 30));
      expect(_resendEnabled(tester), isFalse);
      expect(find.text('Resend in 30 s'), findsOneWidget);
      await tester.pump(const Duration(seconds: 30));
      expect(_resendEnabled(tester), isTrue);
      expect(find.text('Resend email'), findsOneWidget);

      await tester.tap(find.byKey(const Key('check_email_resend')));
      await tester.pump();
      expect(auth.resends, [null]);
      expect(
        find.text('If this address can receive a link, it is on its way.'),
        findsOneWidget,
      );
      // Countdown restarts after a send.
      expect(_resendEnabled(tester), isFalse);
      await tester.pump(const Duration(seconds: 60));
    });

    testWidgets(
      'L2-117: without the robot check on this platform resend still works',
      (tester) async {
        _bigView(tester);
        debugDefaultTargetPlatformOverride = TargetPlatform.linux;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        final auth = _Auth();
        await tester.pumpWidget(
          _app(
            auth,
            const CheckEmailScreen(email: _email, cooldown: Duration.zero),
            siteKey: 'site-key',
          ),
        );
        await tester.pump();
        expect(_resendEnabled(tester), isTrue);
        await tester.tap(find.byKey(const Key('check_email_resend')));
        await tester.pump();
        expect(auth.resends, [null], reason: 'no token is waited for');
        debugDefaultTargetPlatformOverride = null;
      },
    );

    testWidgets('rate limit shows the mail message and restarts', (
      tester,
    ) async {
      _bigView(tester);
      final auth = _Auth(
        resendFailure: const AuthException(
          'x',
          statusCode: '429',
          code: 'over_email_send_rate_limit',
        ),
      );
      await tester.pumpWidget(
        _app(
          auth,
          const CheckEmailScreen(email: _email, cooldown: Duration(seconds: 2)),
        ),
      );
      await tester.pump(const Duration(seconds: 2));
      await tester.tap(find.byKey(const Key('check_email_resend')));
      await tester.pump();
      final loc = AppLocalizations.of(
        tester.element(find.byType(CheckEmailScreen)),
      )!;
      // L2-117: a resend asked for no password, so its text speaks of mails.
      expect(find.text(loc.authErrorRateLimitedMail), findsOneWidget);
      expect(find.text(loc.authErrorRateLimited), findsNothing);
      expect(_resendEnabled(tester), isFalse);
      await tester.pump(const Duration(seconds: 2));
    });

    testWidgets('with a site key the resend needs a fresh token', (
      tester,
    ) async {
      _bigView(tester);
      final auth = _Auth();
      _FakeHost? host;
      await tester.pumpWidget(
        _app(
          auth,
          const CheckEmailScreen(email: _email, cooldown: Duration(seconds: 1)),
          siteKey: 'fixture-site-key',
          onHost: (h) => host = h,
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(_resendEnabled(tester), isFalse, reason: 'no token yet');
      host!.onMessage(jsonEncode({'type': 'token', 'token': 'tok-1'}));
      await tester.pump();
      expect(_resendEnabled(tester), isTrue);
      await tester.tap(find.byKey(const Key('check_email_resend')));
      await tester.pump();
      expect(auth.resends, ['tok-1']);
      await tester.pump(const Duration(seconds: 1));
      expect(_resendEnabled(tester), isFalse, reason: 'token was consumed');
    });

    testWidgets('no site key: no Turnstile widget on the screen', (
      tester,
    ) async {
      _bigView(tester);
      await tester.pumpWidget(
        _app(_Auth(), const CheckEmailScreen(email: _email)),
      );
      expect(find.byType(TurnstileWidget), findsNothing);
      await tester.pump(const Duration(seconds: 60));
    });
  });

  test('SDK resend sends type signup, email and captcha token', () async {
    final requests = <http.Request>[];
    final client = SupabaseClient(
      'https://lifeos-auth-fixture.invalid',
      'fixture-publishable-key',
      httpClient: MockClient((request) async {
        requests.add(request);
        return http.Response(
          jsonEncode(<String, Object?>{}),
          200,
          headers: {'content-type': 'application/json'},
          request: request,
        );
      }),
      authOptions: const AuthClientOptions(
        autoRefreshToken: false,
        authFlowType: AuthFlowType.implicit,
      ),
    );
    await SupabaseAuthService(
      client: client,
    ).resendSignupConfirmation(email: _email, captchaToken: 'tok');
    final req = requests.single;
    expect(req.url.path, '/auth/v1/resend');
    final body = jsonDecode(req.body) as Map<String, dynamic>;
    expect(body['type'], 'signup');
    expect(body['email'], _email);
    expect((body['gotrue_meta_security'] as Map)['captcha_token'], 'tok');
  });

  group('l10n', () {
    const keys = <String>[
      'authCheckEmailTitle',
      'authCheckEmailBody',
      'authCheckEmailResend',
      'authCheckEmailResendIn',
      'authCheckEmailResent',
      'authCheckEmailChange',
      'authCheckEmailUnconfirmedBody',
      'authErrorRateLimitedMail',
      'authResetLinkSent',
    ];
    test('every shipped language has all check-email keys, non-empty', () {
      for (final locale in AppLocalizations.supportedLocales) {
        final l = lookupAppLocalizations(locale);
        final values = [
          l.authCheckEmailTitle,
          l.authCheckEmailBody(_email),
          l.authCheckEmailResend,
          l.authCheckEmailResendIn(7),
          l.authCheckEmailResent,
          l.authCheckEmailChange,
          l.authCheckEmailUnconfirmedBody(_email),
          l.authErrorRateLimitedMail,
          l.authResetLinkSent(_email),
        ];
        expect(values.length, keys.length);
        for (final v in values) {
          expect(v.trim(), isNotEmpty, reason: locale.toLanguageTag());
        }
        expect(values[1], contains(_email), reason: locale.toLanguageTag());
        expect(values[3], contains('7'), reason: locale.toLanguageTag());
        expect(values[6], contains(_email), reason: locale.toLanguageTag());
        expect(values[8], contains(_email), reason: locale.toLanguageTag());
        expect(values[7], isNot(l.authErrorRateLimited));
      }
    });
  });
}
