import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import 'package:lifeos/core/services/auth_failure.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/features/auth/auth_failure_message.dart';
import 'package:lifeos/features/auth/auth_screen.dart';
import 'package:lifeos/features/auth/check_email_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class _SignUpAuth extends Fake implements AuthService {
  _SignUpAuth({this.failure});

  final Object? failure;

  @override
  AuthUser? get currentUser => null;
  @override
  Stream<AuthUser?> get onAuthStateChange => const Stream.empty();
  @override
  Stream<void> get onPasswordRecovery => const Stream.empty();
  @override
  Future<AuthUser?> signUp({
    required String email,
    required String password,
    String? captchaToken,
  }) async {
    if (failure != null) throw failure!;
    return AuthUser(id: 'unconfirmed-user', email: email);
  }
}

Future<AppLocalizations> _mountSignUp(
  WidgetTester tester,
  AuthService auth,
  String language,
  String password,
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
  final loc = AppLocalizations.of(tester.element(find.byType(AuthScreen)))!;
  await tester.tap(find.text(loc.authSignUpTab));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byKey(const Key('auth_email')),
    'fixture@example.test',
  );
  await tester.enterText(find.byKey(const Key('auth_password')), password);
  await tester.pump();
  return loc;
}

void main() {
  group('password hints follow the app language', () {
    testWidgets('tr sign-up shows Turkish rule hints, no English', (
      tester,
    ) async {
      await _mountSignUp(tester, _SignUpAuth(), 'tr', 'a');
      for (final text in [
        'En az 8 karakter',
        'En az 1 büyük harf',
        'En az 1 küçük harf',
        'En az 1 rakam',
        'En az 1 özel karakter (!@#\$%^&*...)',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      expect(find.textContaining('At least'), findsNothing);
    });

    testWidgets('en sign-up keeps the English rule hints', (tester) async {
      await _mountSignUp(tester, _SignUpAuth(), 'en', 'a');
      expect(find.text('At least 8 characters'), findsOneWidget);
      expect(find.text('At least 1 uppercase letter'), findsOneWidget);
      expect(
        find.text('At least 1 special character (!@#\$%^&*...)'),
        findsOneWidget,
      );
    });

    test('every language defines all five rule hints', () {
      for (final locale in AppLocalizations.supportedLocales) {
        final loc = lookupAppLocalizations(locale);
        for (final id in [
          'min_length',
          'uppercase',
          'lowercase',
          'digit',
          'special',
        ]) {
          expect(
            passwordRuleText(loc, id).trim(),
            isNotEmpty,
            reason: '$locale $id',
          );
        }
        if (locale.languageCode != 'en') {
          expect(
            passwordRuleText(loc, 'uppercase'),
            isNot('At least 1 uppercase letter'),
            reason: '$locale still shows the English hint',
          );
        }
      }
    });
  });

  group('a registered e-mail gets the same answer as a new one (L2-117)', () {
    for (final language in ['en', 'tr']) {
      testWidgets(
        '$language: existing account opens the same check-email screen',
        (tester) async {
          Future<String> answerFor(AuthService auth) async {
            await _mountSignUp(tester, auth, language, 'Fixture-Password1!');
            await tester.tap(find.byKey(const Key('auth_submit')));
            await tester.pumpAndSettle();
            expect(find.byType(CheckEmailScreen), findsOneWidget);
            final texts = tester
                .widgetList<Text>(find.byType(Text))
                .map((t) => t.data ?? '')
                .join('|');
            await tester.pumpWidget(const SizedBox());
            return texts;
          }

          final existing = await answerFor(
            _SignUpAuth(
              failure: const AuthFailure(
                AuthFailureKind.emailAlreadyRegistered,
              ),
            ),
          );
          final fresh = await answerFor(_SignUpAuth());
          expect(existing, fresh, reason: 'nothing tells the two apart');
          final loc = lookupAppLocalizations(Locale(language));
          expect(
            existing.contains(loc.authErrorEmailAlreadyRegistered),
            isFalse,
          );
        },
      );
    }
  });

  group('sign-up classification', () {
    test('GoTrue error codes classify as emailAlreadyRegistered', () {
      for (final code in ['user_already_exists', 'email_exists']) {
        expect(
          classifyAuthFailure(
            AuthException('fixture-secret', statusCode: '422', code: code),
          ),
          AuthFailureKind.emailAlreadyRegistered,
          reason: code,
        );
      }
    });

    test(
      'obfuscated existing-account response is detected, others are not',
      () {
        User user({List<UserIdentity>? identities}) => User(
          id: 'u1',
          appMetadata: const {},
          userMetadata: const {},
          aud: 'authenticated',
          createdAt: '2026-11-06T00:00:00Z',
          identities: identities,
        );
        expect(
          isObfuscatedExistingAccount(AuthResponse(user: user(identities: []))),
          isTrue,
        );
        expect(
          isObfuscatedExistingAccount(AuthResponse(user: user())),
          isFalse,
        );
        expect(isObfuscatedExistingAccount(AuthResponse()), isFalse);
      },
    );
  });
}
