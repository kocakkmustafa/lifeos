import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/features/auth/auth_screen.dart';
import 'package:lifeos/features/auth/check_email_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class _FailingAuth extends Fake implements AuthService {
  _FailingAuth(this.failure, {this.unconfirmedSignup = false});

  final Object failure;
  final bool unconfirmedSignup;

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
  }) async => throw failure;
  @override
  Future<AuthUser?> signUp({
    required String email,
    required String password,
    String? captchaToken,
  }) async {
    if (!unconfirmedSignup) throw failure;
    return AuthUser(id: 'unconfirmed-user', email: email);
  }

  @override
  Future<void> sendPasswordReset({
    required String email,
    String? captchaToken,
  }) async => throw failure;
}

void main() {
  const sensitive =
      'fixture-secret https://callback.invalid/?code=fixture-code';

  Future<void> mount(
    WidgetTester tester,
    AuthService auth,
    String language,
  ) async {
    tester.view.physicalSize = const Size(900, 1900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authServiceProvider.overrideWithValue(auth)],
        child: MaterialApp(
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const AuthScreen(popOnSuccess: false),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('auth_email')),
      'fixture@example.test',
    );
    await tester.enterText(
      find.byKey(const Key('auth_password')),
      'Fixture-Password1!',
    );
  }

  final failures = <(String, Object, String, String)>[
    (
      'offline',
      http.ClientException(sensitive),
      "You're offline. Check your connection and try again.",
      'Bağlantı kurulamadı. İnternetini kontrol edip yeniden dene.',
    ),
    (
      'rate-limited',
      const AuthException(
        sensitive,
        statusCode: '429',
        code: 'over_request_rate_limit',
      ),
      'Too many attempts in a short time. To protect accounts we pause new tries for a few minutes. Check the address and password, then try again; a mail that was asked for may take up to an hour.',
      'Kısa sürede çok fazla deneme oldu. Hesapları korumak için yeni denemeleri birkaç dakika durduruyoruz. Adresi ve şifreyi kontrol et, sonra yeniden dene; istenen bir e-postanın gelmesi bir saati bulabilir.',
    ),
    // email_not_confirmed no longer shows an inline message: it opens
    // CheckEmailScreen (covered by check_email_screen_test.dart).
  ];
  for (final language in ['en', 'tr']) {
    for (final (name, failure, english, turkish) in failures) {
      testWidgets('$language sign-in gives redacted typed $name feedback', (
        tester,
      ) async {
        await mount(tester, _FailingAuth(failure), language);
        final loc = AppLocalizations.of(
          tester.element(find.byType(AuthScreen)),
        )!;
        await tester.tap(find.byKey(const Key('auth_submit')));
        await tester.pumpAndSettle();

        expect(find.text(language == 'en' ? english : turkish), findsOneWidget);
        expect(find.text(loc.authErrorCredentialsMismatch), findsNothing);
        expect(find.textContaining('fixture-secret'), findsNothing);
        expect(find.textContaining('fixture-code'), findsNothing);
      });
    }

    testWidgets(
      '$language reset email failure never displays raw callback data',
      (tester) async {
        await mount(
          tester,
          _FailingAuth(
            const AuthException(sensitive, code: 'unexpected_failure'),
          ),
          language,
        );
        final loc = AppLocalizations.of(
          tester.element(find.byType(AuthScreen)),
        )!;
        await tester.tap(find.text(loc.authForgotPasswordLink));
        await tester.pumpAndSettle();
        await tester.tap(find.text(loc.authSend));
        await tester.pumpAndSettle();

        expect(find.textContaining('fixture-secret'), findsNothing);
        expect(find.textContaining('fixture-code'), findsNothing);
        expect(
          find.text(
            language == 'en'
                ? "We couldn't complete this request. Try again."
                : 'İşlem tamamlanamadı. Yeniden dene.',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('$language unconfirmed signup keeps its confirmation notice', (
      tester,
    ) async {
      await mount(
        tester,
        _FailingAuth(StateError(sensitive), unconfirmedSignup: true),
        language,
      );
      final loc = AppLocalizations.of(tester.element(find.byType(AuthScreen)))!;
      await tester.tap(find.text(loc.authSignUpTab));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('auth_submit')));
      await tester.pumpAndSettle();

      expect(find.byType(CheckEmailScreen), findsOneWidget);
      expect(find.text(loc.authErrorCredentialsMismatch), findsNothing);
    });
  }
}
