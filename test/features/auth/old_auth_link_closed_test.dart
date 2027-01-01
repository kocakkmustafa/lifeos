// L2-118: what the person sees when a mail link of the earlier form (`code`)
// is opened, with the switch off (as built) and on. The real router receives
// the full address, the way the operating system hands it over.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/auth/auth_link.dart';
import 'package:lifeos/core/auth/auth_link_inbox.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/features/auth/turnstile_widget.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class _Auth extends Fake implements AuthService, EmailLinkAuthService {
  @override
  AuthUser? currentUser;
  final opened = <String>[];
  final mails = <String>[];

  @override
  Stream<AuthUser?> get onAuthStateChange => const Stream.empty();
  @override
  Stream<void> get onPasswordRecovery => const Stream.empty();
  @override
  Future<bool> prepareEmailLinks() async => true;

  @override
  Future<AuthUser> openEmailLink(
    AuthLink link, {
    required String? replacing,
    bool Function()? stillAgreed,
  }) async {
    opened.add(link.tokenHash);
    return currentUser = _b;
  }

  @override
  Future<void> resendSignupConfirmation({
    required String email,
    String? captchaToken,
  }) async => mails.add('signup $email');

  @override
  Future<void> sendPasswordReset({
    required String email,
    String? captchaToken,
  }) async => mails.add('recovery $email');
}

const _a = AuthUser(id: 'a', email: 'a@example.test');
const _b = AuthUser(id: 'b', email: 'b@example.test');

const _signup = 'io.supabase.lifeos://login-callback?code=SECRET';
const _reset = 'io.supabase.lifeos://reset-password?code=SECRET';
const _resetRefused =
    'io.supabase.lifeos://reset-password#error=access_denied'
    '&error_code=otp_expired&error_description=SECRET';
const _present =
    'https://links.yulalab.com/lifeos/auth/confirm?token_hash=NEW&type=signup';

void main() {
  late _Auth auth;
  late AuthLinkInbox inbox;
  late GoRouter router;

  setUp(() {
    auth = _Auth();
    inbox = AuthLinkInbox();
  });
  tearDown(() => router.dispose());

  /// [url] starts the app.
  Future<void> start(
    WidgetTester t,
    String url, {
    bool closed = true,
    Locale locale = const Locale('en'),
  }) async {
    t.view.physicalSize = const Size(900, 1900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    router = buildAppRouter(linkInbox: inbox, oldLinksClosed: closed);
    router.go(url);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          authServiceProvider.overrideWithValue(auth),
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

  void expectExpired(AppLocalizations l) {
    expect(find.text(l.authLinkFailedTitle), findsOneWidget);
    expect(find.text(l.authLinkExpired), findsOneWidget);
    expect(find.text(l.authLinkDamaged), findsNothing);
    expect(byKey('auth_link_retry'), findsNothing);
    expect(auth.opened, isEmpty);
    // Nothing of the address is kept.
    expect(
      router.routeInformationProvider.value.uri.toString(),
      kAuthLinkOpenPath,
    );
    expect(
      router.routerDelegate.currentConfiguration.toString(),
      isNot(contains('SECRET')),
    );
    expect(find.textContaining('SECRET'), findsNothing);
  }

  final en = lookupAppLocalizations(const Locale('en'));

  testWidgets('on: an earlier sign-up link says expired, offers its mail', (
    t,
  ) async {
    await start(t, _signup);
    expectExpired(en);
    expect(byKey('auth_link_send_recovery'), findsNothing);
    expect(byKey('auth_link_sign_in'), findsOneWidget);
    await t.enterText(byKey('auth_link_email'), 'b@example.test');
    await t.tap(byKey('auth_link_send_signup'));
    await t.pumpAndSettle();
    expect(auth.mails, ['signup b@example.test']);
  });

  for (final url in const [_reset, _resetRefused]) {
    testWidgets('on: an earlier reset link says expired, offers its mail: '
        '${url.split('SECRET').first}', (t) async {
      await start(t, url);
      expectExpired(en);
      expect(byKey('auth_link_send_signup'), findsNothing);
      await t.enterText(byKey('auth_link_email'), 'b@example.test');
      await t.tap(byKey('auth_link_send_recovery'));
      await t.pumpAndSettle();
      expect(auth.mails, ['recovery b@example.test']);
    });
  }

  testWidgets('on: another host of the app says expired, offers both', (
    t,
  ) async {
    await start(t, 'io.supabase.lifeos://other?code=SECRET');
    expectExpired(en);
    expect(byKey('auth_link_send_signup'), findsOneWidget);
    expect(byKey('auth_link_send_recovery'), findsOneWidget);
  });

  testWidgets('on: the signed-in account stays, no question is asked', (
    t,
  ) async {
    auth.currentUser = _a;
    await start(t, _reset);
    expectExpired(en);
    expect(find.text(en.authLinkSwitchTitle), findsNothing);
    expect(auth.currentUser, _a);
  });

  testWidgets('on: a present link still opens, also after an earlier one', (
    t,
  ) async {
    await start(t, _signup);
    router.go(_present);
    await t.pumpAndSettle();
    expect(auth.opened, ['NEW']);
    expect(find.text(en.authLinkConfirmedTitle), findsOneWidget);

    // And an earlier one after it: said again, the account stays.
    router.go(_reset);
    await t.pumpAndSettle();
    expect(find.text(en.authLinkExpired), findsOneWidget);
    expect(auth.opened, ['NEW']);
    expect(auth.currentUser, _b);
  });

  testWidgets('on: the words are there in every language', (t) async {
    for (final locale in AppLocalizations.supportedLocales) {
      await start(t, _signup, locale: locale);
      expectExpired(lookupAppLocalizations(locale));
      await t.pumpWidget(const SizedBox());
      if (locale != AppLocalizations.supportedLocales.last) router.dispose();
    }
  });

  testWidgets('off: the link screen does not open for an earlier link', (
    t,
  ) async {
    router = buildAppRouter(linkInbox: inbox);
    await t.pumpWidget(const SizedBox());
    final context = t.element(find.byType(SizedBox));
    for (final url in const [_signup, _reset, _resetRefused]) {
      final match = await router.routeInformationParser
          .parseRouteInformationWithDependencies(
            RouteInformation(uri: Uri.parse(url)),
            context,
          );
      expect(match.isError, isFalse);
      expect(match.uri.path, '/home');
      expect(inbox.hasWaiting, isFalse);
    }
  });
}
