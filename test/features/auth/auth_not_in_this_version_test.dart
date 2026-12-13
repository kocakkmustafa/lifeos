import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/services/auth_failure.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/features/auth/auth_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// A server failure in a configured build: must keep the generic text.
class _ServerFailingAuth extends Fake implements AuthService {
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
  }) async => throw const AuthFailure(AuthFailureKind.unavailable);
  @override
  Future<AuthUser?> signUp({
    required String email,
    required String password,
    String? captchaToken,
  }) async => throw const AuthFailure(AuthFailureKind.unavailable);
  @override
  Future<void> sendPasswordReset({
    required String email,
    String? captchaToken,
  }) async => throw const AuthFailure(AuthFailureKind.unavailable);
}

void main() {
  Future<void> mount(
    WidgetTester tester,
    AuthService auth,
    Locale locale,
  ) async {
    tester.view.physicalSize = const Size(900, 1900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authServiceProvider.overrideWithValue(auth)],
        child: MaterialApp(
          locale: locale,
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

  test(
    'the not-in-this-version text differs from the generic one in all locales',
    () {
      for (final locale in AppLocalizations.supportedLocales) {
        final loc = lookupAppLocalizations(locale);
        expect(loc.authErrorNotInThisVersion, isNotEmpty, reason: '$locale');
        expect(
          loc.authErrorNotInThisVersion,
          isNot(loc.authErrorUnavailable),
          reason: '$locale',
        );
      }
    },
  );

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('$locale unconfigured sign-in shows the clear sentence', (
      tester,
    ) async {
      await mount(tester, const UnavailableAuthService(), locale);
      final loc = AppLocalizations.of(tester.element(find.byType(AuthScreen)))!;
      await tester.tap(find.byKey(const Key('auth_submit')));
      await tester.pumpAndSettle();

      expect(find.text(loc.authErrorNotInThisVersion), findsOneWidget);
      expect(find.text(loc.authErrorUnavailable), findsNothing);
    });

    testWidgets(
      '$locale unconfigured password reset shows the clear sentence',
      (tester) async {
        await mount(tester, const UnavailableAuthService(), locale);
        final loc = AppLocalizations.of(
          tester.element(find.byType(AuthScreen)),
        )!;
        await tester.tap(find.text(loc.authForgotPasswordLink));
        await tester.pumpAndSettle();
        await tester.tap(find.text(loc.authSend));
        await tester.pumpAndSettle();

        expect(find.text(loc.authErrorNotInThisVersion), findsOneWidget);
        expect(find.text(loc.authErrorUnavailable), findsNothing);
      },
    );
  }

  for (final language in ['en', 'tr']) {
    testWidgets('$language configured build keeps the old generic text', (
      tester,
    ) async {
      await mount(tester, _ServerFailingAuth(), Locale(language));
      final loc = AppLocalizations.of(tester.element(find.byType(AuthScreen)))!;
      await tester.tap(find.byKey(const Key('auth_submit')));
      await tester.pumpAndSettle();

      expect(find.text(loc.authErrorUnavailable), findsOneWidget);
      expect(find.text(loc.authErrorNotInThisVersion), findsNothing);
    });

    testWidgets('$language configured build keeps the old text on sign-up', (
      tester,
    ) async {
      await mount(tester, _ServerFailingAuth(), Locale(language));
      final loc = AppLocalizations.of(tester.element(find.byType(AuthScreen)))!;
      await tester.tap(find.text(loc.authSignUpTab));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('auth_submit')));
      await tester.pumpAndSettle();

      expect(find.text(loc.authErrorUnavailable), findsOneWidget);
      expect(find.text(loc.authErrorNotInThisVersion), findsNothing);
    });

    testWidgets('$language configured build keeps the old text on reset', (
      tester,
    ) async {
      await mount(tester, _ServerFailingAuth(), Locale(language));
      final loc = AppLocalizations.of(tester.element(find.byType(AuthScreen)))!;
      await tester.tap(find.text(loc.authForgotPasswordLink));
      await tester.pumpAndSettle();
      await tester.tap(find.text(loc.authSend));
      await tester.pumpAndSettle();

      expect(find.text(loc.authErrorUnavailable), findsOneWidget);
      expect(find.text(loc.authErrorNotInThisVersion), findsNothing);
    });
  }

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('$locale unconfigured sign-up shows the clear sentence', (
      tester,
    ) async {
      await mount(tester, const UnavailableAuthService(), locale);
      final loc = AppLocalizations.of(tester.element(find.byType(AuthScreen)))!;
      await tester.tap(find.text(loc.authSignUpTab));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('auth_submit')));
      await tester.pumpAndSettle();

      expect(find.text(loc.authErrorNotInThisVersion), findsOneWidget);
      expect(find.text(loc.authErrorUnavailable), findsNothing);
    });
  }
}
