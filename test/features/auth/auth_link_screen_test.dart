// L2-118: what the user sees when a mail link is opened. The router receives
// the full address, the way the operating system hands it over.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/auth/auth_link.dart';
import 'package:lifeos/core/auth/auth_link_inbox.dart';
import 'package:lifeos/core/services/auth_failure.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/features/auth/auth_link_screen.dart';
import 'package:lifeos/features/auth/turnstile_widget.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class _Auth extends Fake implements AuthService, EmailLinkAuthService {
  @override
  AuthUser? currentUser;

  /// Next answers: an [AuthUser], an [AuthFailure], or a Completer to wait on.
  final answers = <Object>[];
  final opened = <(String, String?)>[];
  final mails = <String>[];
  Object? mailFailure;
  Completer<void>? mailGate;
  bool ready = true;
  Completer<void>? preparing;

  @override
  Stream<AuthUser?> get onAuthStateChange => const Stream.empty();
  @override
  Stream<void> get onPasswordRecovery => const Stream.empty();
  @override
  Future<bool> prepareEmailLinks() async {
    await preparing?.future;
    return ready;
  }

  @override
  Future<AuthUser> openEmailLink(
    AuthLink link, {
    required String? replacing,
    bool Function()? stillAgreed,
  }) async {
    opened.add((link.tokenHash, replacing));
    var answer = answers.removeAt(0);
    if (answer is Completer<Object>) answer = await answer.future;
    if (answer is AuthUser) return currentUser = answer;
    throw answer;
  }

  @override
  Future<void> resendSignupConfirmation({
    required String email,
    String? captchaToken,
  }) async {
    mails.add('signup $email $captchaToken');
    await mailGate?.future;
    if (mailFailure != null) throw mailFailure!;
  }

  @override
  Future<void> sendPasswordReset({
    required String email,
    String? captchaToken,
  }) async {
    mails.add('recovery $email $captchaToken');
    if (mailFailure != null) throw mailFailure!;
  }
}

class _NoBackend extends Fake implements AuthService {
  @override
  AuthUser? get currentUser => null;
}

class _Host implements TurnstileHost {
  @override
  Widget build(BuildContext context) => const SizedBox();
  int resets = 0;
  @override
  Future<void> reset() async => resets++;
}

const _a = AuthUser(id: 'a', email: 'a@example.test');
const _b = AuthUser(id: 'b', email: 'b@example.test');

String _url(String token, [String type = 'signup']) =>
    'https://links.yulalab.com/lifeos/auth/confirm?token_hash=$token&type=$type';

void main() {
  late _Auth auth;
  late GoRouter router;
  late AuthLinkInbox inbox;

  setUp(() {
    auth = _Auth();
    inbox = AuthLinkInbox();
  });

  /// The real home screen needs the whole app; a small one stands in for it.
  /// The first test and `auth_link_router_test.dart` use the real router.
  GoRouter small() => GoRouter(
    initialLocation: '/start',
    redirect: (_, state) {
      final target = authLinkRedirect(state.uri);
      if (target == kAuthLinkOpenPath) inbox.offer(state.uri);
      return target;
    },
    routes: [
      for (final path in ['/', '/start', '/reset-password'])
        GoRoute(
          path: path,
          builder: (_, _) => Scaffold(body: Text('AT $path')),
        ),
      GoRoute(
        path: '/auth',
        builder: (context, _) => Scaffold(
          body: TextButton(
            onPressed: () => context.pop(true),
            child: const Text('SIGN-IN-STUB'),
          ),
        ),
      ),
      GoRoute(
        path: kAuthLinkOpenPath,
        builder: (_, _) => AuthLinkScreen(inbox: inbox),
      ),
    ],
  );

  setUp(() => router = small());
  tearDown(() => router.dispose());

  Future<void> mount(
    WidgetTester t, {
    AuthService? service,
    String siteKey = '',
    _Host? host,
    void Function(void Function(String))? onHost,
    Locale locale = const Locale('en'),
  }) async {
    t.view.physicalSize = const Size(900, 1900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          authServiceProvider.overrideWithValue(service ?? auth),
          turnstileActiveSiteKeyProvider.overrideWithValue(siteKey),
          turnstileHostFactoryProvider.overrideWithValue(({
            required String html,
            required String baseUrl,
            required void Function(String) onMessage,
          }) {
            onHost?.call(onMessage);
            return host ?? _Host();
          }),
        ],
        child: MaterialApp.router(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await t.pump();
  }

  Future<void> open(WidgetTester t, String url) async {
    router.go(url);
    await t.pump();
    await t.pump();
    await t.pump();
  }

  Finder byKey(String key) => find.byKey(Key(key));

  testWidgets('confirmation: session, address shown, no token anywhere', (
    t,
  ) async {
    auth.answers.add(_b);
    router.dispose();
    router = buildAppRouter(linkInbox: inbox);
    router.go(_url('SECRET')); // The link starts the app.
    await mount(t);
    await t.pumpAndSettle();
    expect(auth.opened, [('SECRET', null)]);
    expect(find.text('Email confirmed'), findsOneWidget);
    expect(find.text("You're signed in as b@example.test."), findsOneWidget);
    expect(
      router.routeInformationProvider.value.uri.toString(),
      kAuthLinkOpenPath,
    );
    expect(
      router.routerDelegate.currentConfiguration.toString(),
      isNot(contains('SECRET')),
    );
    expect(find.textContaining('SECRET'), findsNothing);
  });

  testWidgets('recovery goes on to the new password screen', (t) async {
    auth.answers.add(_b);
    await mount(t);
    await open(t, _url('r1', 'recovery'));
    await t.pumpAndSettle();
    expect(find.text('AT /reset-password'), findsOneWidget);

    // Tapped again: back to the same form, the server is not asked twice.
    await open(t, _url('r1', 'recovery'));
    await t.pumpAndSettle();
    expect(find.text('AT /reset-password'), findsOneWidget);
    expect(auth.opened, hasLength(1));

    // Once that account is gone the used link opens nothing.
    auth.currentUser = _a;
    await open(t, _url('r1', 'recovery'));
    await t.pumpAndSettle();
    expect(find.textContaining('already used'), findsOneWidget);
    expect(auth.opened, hasLength(1));
  });

  testWidgets('tapped twice while it runs: one request', (t) async {
    final answer = Completer<Object>();
    auth.answers.add(answer);
    await mount(t);
    await open(t, _url('x'));
    expect(find.text('Opening your link…'), findsOneWidget);
    await open(t, _url('x'));
    answer.complete(_b);
    await t.pumpAndSettle();
    await open(t, _url('x'));
    await t.pumpAndSettle();
    expect(auth.opened, hasLength(1));
    expect(find.text('Email confirmed'), findsOneWidget);
  });

  testWidgets('the stored session is awaited before anything is sent', (
    t,
  ) async {
    auth.preparing = Completer();
    await mount(t);
    await open(t, _url('x'));
    expect(auth.opened, isEmpty);
    auth.currentUser = _a; // Restored late, during start.
    auth.preparing!.complete();
    await t.pumpAndSettle();
    expect(find.text('Switch accounts?'), findsOneWidget);
    expect(auth.opened, isEmpty);
  });

  testWidgets('signed in: asks first, cancel sends nothing', (t) async {
    auth.currentUser = _a;
    await mount(t);
    await open(t, _url('x'));
    await t.pumpAndSettle();
    expect(find.textContaining('a@example.test'), findsOneWidget);
    await t.tap(byKey('auth_link_cancel'));
    await t.pumpAndSettle();
    expect(find.text('AT /'), findsOneWidget);
    expect(auth.opened, isEmpty);
    expect(auth.currentUser, _a);

    // Not spent: the same link asks again and can be accepted.
    auth.answers.add(_b);
    await open(t, _url('x'));
    await t.pumpAndSettle();
    await t.tap(byKey('auth_link_switch'));
    await t.pumpAndSettle();
    expect(auth.opened, [('x', 'a')]);
    expect(find.textContaining('b@example.test'), findsOneWidget);
    await t.tap(byKey('auth_link_continue'));
    await t.pumpAndSettle();
    expect(find.text('AT /'), findsOneWidget);
  });

  testWidgets('the account changed while the question was open: asks again', (
    t,
  ) async {
    auth.currentUser = _a;
    auth.answers.add(const AuthFailure(AuthFailureKind.sessionChanged));
    await mount(t);
    await open(t, _url('x'));
    await t.pumpAndSettle();
    auth.currentUser = _b;
    await t.tap(byKey('auth_link_switch'));
    await t.pumpAndSettle();
    expect(find.text('Switch accounts?'), findsOneWidget);
    expect(find.textContaining('b@example.test'), findsOneWidget);
  });

  testWidgets('expired: clear message, new mail, sign-in; no session', (
    t,
  ) async {
    auth.answers.add(const AuthFailure(AuthFailureKind.recoveryExpired));
    await mount(t);
    await open(t, _url('x'));
    await t.pumpAndSettle();
    expect(find.text("This link didn't work"), findsOneWidget);
    expect(find.textContaining('expired or was already used'), findsOneWidget);
    expect(auth.currentUser, isNull);
    expect(byKey('auth_link_retry'), findsNothing);
    // The link said what it was for: only that mail is offered.
    expect(byKey('auth_link_send_recovery'), findsNothing);

    await t.tap(byKey('auth_link_send_signup'));
    await t.pumpAndSettle();
    expect(auth.mails, isEmpty);
    await t.enterText(byKey('auth_link_email'), ' b@example.test ');
    auth.mailFailure = const AuthFailure(AuthFailureKind.rateLimited);
    await t.tap(byKey('auth_link_send_signup'));
    await t.pumpAndSettle();
    expect(
      find.text(
        lookupAppLocalizations(const Locale('en')).authErrorRateLimitedMail,
      ),
      findsOneWidget,
      reason: 'a held mail request reads the mail text',
    );
    auth.mailFailure = null;
    await t.tap(byKey('auth_link_send_signup'));
    await t.pumpAndSettle();
    expect(auth.mails, List.filled(2, 'signup b@example.test null'));
    expect(find.textContaining('a new email is on its way'), findsOneWidget);
    expect(byKey('auth_link_send_signup'), findsNothing);

    await t.tap(byKey('auth_link_sign_in'));
    await t.pumpAndSettle();
    await t.tap(find.text('SIGN-IN-STUB'));
    await t.pumpAndSettle();
    expect(find.text('AT /'), findsOneWidget);
  });

  testWidgets('an expired reset link sends a reset mail', (t) async {
    auth.answers.add(const AuthFailure(AuthFailureKind.recoveryExpired));
    await mount(t);
    await open(t, _url('x', 'recovery'));
    await t.pumpAndSettle();
    expect(byKey('auth_link_send_signup'), findsNothing);
    await t.enterText(byKey('auth_link_email'), 'b@example.test');
    await t.tap(byKey('auth_link_send_recovery'));
    await t.pumpAndSettle();
    expect(auth.mails, ['recovery b@example.test null']);
  });

  for (final type in ['recovery', 'signup']) {
    testWidgets('L2-117: a $type mail answered "has an account" looks sent', (
      t,
    ) async {
      auth.answers.add(const AuthFailure(AuthFailureKind.recoveryExpired));
      auth.mailFailure = const AuthFailure(
        AuthFailureKind.emailAlreadyRegistered,
      );
      await mount(t);
      await open(t, _url('x', type));
      await t.pumpAndSettle();
      await t.enterText(byKey('auth_link_email'), 'b@example.test');
      await t.tap(byKey('auth_link_send_$type'));
      await t.pumpAndSettle();
      final l = lookupAppLocalizations(const Locale('en'));
      expect(auth.mails, ['$type b@example.test null']);
      expect(find.text(l.authErrorEmailAlreadyRegistered), findsNothing);
      expect(find.text(l.authLinkSent('b@example.test')), findsOneWidget);
      expect(
        byKey('auth_link_send_$type'),
        findsNothing,
        reason: 'the sent state replaces the form, as after a real mail',
      );
    });
  }

  testWidgets('L2-117: opening a link never says an account exists', (t) async {
    auth.answers.add(const AuthFailure(AuthFailureKind.emailAlreadyRegistered));
    await mount(t);
    await open(t, _url('x'));
    await t.pumpAndSettle();
    final l = lookupAppLocalizations(const Locale('en'));
    expect(find.text(l.authErrorEmailAlreadyRegistered), findsNothing);
    expect(find.text(l.authLinkExpired), findsOneWidget);
  });

  testWidgets('damaged: nothing is sent, both mails are offered', (t) async {
    await mount(t);
    await open(t, 'https://links.yulalab.com/lifeos/auth/confirm?type=signup');
    await t.pumpAndSettle();
    expect(find.textContaining('incomplete, damaged'), findsOneWidget);
    expect(byKey('auth_link_send_signup'), findsOneWidget);
    expect(byKey('auth_link_send_recovery'), findsOneWidget);
    expect(auth.opened, isEmpty);
  });

  testWidgets('offline: the same link can be tried again', (t) async {
    auth.answers.addAll([const AuthFailure(AuthFailureKind.offline), _b]);
    await mount(t);
    await open(t, _url('x'));
    await t.pumpAndSettle();
    expect(find.textContaining("You're offline"), findsOneWidget);
    await t.tap(byKey('auth_link_retry'));
    await t.pumpAndSettle();
    expect(auth.opened, hasLength(2));
    expect(find.text('Email confirmed'), findsOneWidget);
  });

  testWidgets('offline, then the mail link is tapped again: tries again', (
    t,
  ) async {
    auth.answers.addAll([const AuthFailure(AuthFailureKind.offline), _b]);
    await mount(t);
    await open(t, _url('x'));
    await t.pumpAndSettle();
    await open(t, _url('x'));
    await t.pumpAndSettle();
    expect(auth.opened, hasLength(2));
    expect(find.text('Email confirmed'), findsOneWidget);
  });

  testWidgets('no answer: the user can leave', (t) async {
    auth.answers.add(Completer<Object>());
    await mount(t);
    await open(t, _url('x'));
    await t.tap(byKey('auth_link_leave'));
    await t.pumpAndSettle();
    expect(find.text('AT /'), findsOneWidget);
  });

  testWidgets('left while waiting: a new tap joins the same request', (
    t,
  ) async {
    final answer = Completer<Object>();
    auth.answers.add(answer);
    await mount(t);
    await open(t, _url('x'));
    await t.tap(byKey('auth_link_leave'));
    await t.pumpAndSettle();
    await open(t, _url('x'));
    expect(find.text('Opening your link…'), findsOneWidget);
    answer.complete(_b);
    await t.pumpAndSettle();
    expect(find.text('Email confirmed'), findsOneWidget);
    expect(auth.opened, hasLength(1));
  });

  testWidgets('left while waiting, then no network: a new tap tries again', (
    t,
  ) async {
    final answer = Completer<Object>();
    auth.answers.addAll([answer, _b]);
    await mount(t);
    await open(t, _url('x'));
    await t.tap(byKey('auth_link_leave'));
    await t.pumpAndSettle();
    answer.complete(const AuthFailure(AuthFailureKind.offline));
    await t.pumpAndSettle();
    expect(find.text('AT /'), findsOneWidget);
    await open(t, _url('x'));
    await t.pumpAndSettle();
    expect(find.text('Email confirmed'), findsOneWidget);
    expect(auth.opened, hasLength(2));
  });

  testWidgets('left before anything was sent: a new tap starts again', (
    t,
  ) async {
    auth.preparing = Completer();
    await mount(t);
    await open(t, _url('x'));
    await t.tap(byKey('auth_link_leave'));
    await t.pumpAndSettle();
    auth.preparing = null;
    auth.answers.add(_b);
    await open(t, _url('x'));
    await t.pumpAndSettle();
    expect(find.text('Email confirmed'), findsOneWidget);
    expect(auth.opened, hasLength(1));
  });

  testWidgets('a newer link replaces the open question', (t) async {
    auth.currentUser = _a;
    auth.answers.add(_b);
    await mount(t);
    await open(t, _url('old'));
    await open(t, _url('new'));
    await t.pumpAndSettle();
    await t.tap(byKey('auth_link_switch'));
    await t.pumpAndSettle();
    expect(auth.opened, [('new', 'a')]);
  });

  testWidgets('a link that comes while another runs is opened after it', (
    t,
  ) async {
    final first = Completer<Object>();
    auth.answers.add(first);
    await mount(t);
    await open(t, _url('one'));
    await open(t, _url('two'));
    expect(auth.opened, hasLength(1));
    first.complete(_b);
    await t.pumpAndSettle();
    // The first link signed somebody in, so the second one asks.
    expect(find.text('Switch accounts?'), findsOneWidget);
    expect(auth.opened, hasLength(1));
  });

  testWidgets('no backend: says so and offers no mail', (t) async {
    await mount(t, service: _NoBackend());
    await open(t, _url('x'));
    await t.pumpAndSettle();
    expect(find.textContaining("isn't available"), findsOneWidget);
    expect(byKey('auth_link_email'), findsNothing);
  });

  testWidgets('backend not started: can be tried again, nothing sent', (
    t,
  ) async {
    auth.ready = false;
    await mount(t);
    await open(t, _url('x'));
    await t.pumpAndSettle();
    expect(byKey('auth_link_retry'), findsOneWidget);
    expect(auth.opened, isEmpty);
  });

  testWidgets('opened without a link: goes home', (t) async {
    await mount(t);
    router.go(kAuthLinkOpenPath);
    await t.pumpAndSettle();
    expect(find.text('AT /'), findsOneWidget);
  });

  testWidgets('with CAPTCHA on, the mail waits for its token', (t) async {
    late void Function(String) post;
    auth.answers.add(const AuthFailure(AuthFailureKind.recoveryExpired));
    await mount(t, siteKey: 'site-key', onHost: (p) => post = p);
    await open(t, _url('x'));
    await t.pumpAndSettle();
    await t.enterText(byKey('auth_link_email'), 'b@example.test');
    await t.tap(byKey('auth_link_send_signup'), warnIfMissed: false);
    await t.pumpAndSettle();
    expect(auth.mails, isEmpty);
    post('{"type":"token","token":"captcha"}');
    await t.pumpAndSettle();
    await t.tap(byKey('auth_link_send_signup'));
    await t.pumpAndSettle();
    expect(auth.mails, ['signup b@example.test captcha']);
  });

  testWidgets('a second damaged link asks for a new captcha', (t) async {
    late void Function(String) post;
    final host = _Host();
    await mount(t, siteKey: 'site-key', host: host, onHost: (p) => post = p);
    await open(t, _url('a.b'));
    await t.pumpAndSettle();
    post('{"type":"token","token":"old"}');
    await t.pumpAndSettle();
    await open(t, _url('c.d'));
    await t.pumpAndSettle();
    expect(host.resets, 1);
    // The token of the first challenge is gone with its link.
    await t.enterText(byKey('auth_link_email'), 'b@example.test');
    await t.tap(byKey('auth_link_send_signup'), warnIfMissed: false);
    await t.pumpAndSettle();
    expect(auth.mails, isEmpty);
    post('{"type":"token","token":"new"}');
    await t.pumpAndSettle();
    await t.tap(byKey('auth_link_send_signup'));
    await t.pumpAndSettle();
    expect(auth.mails, ['signup b@example.test new']);
  });

  testWidgets('an expired link after a damaged one asks for a new captcha', (
    t,
  ) async {
    late void Function(String) post;
    auth.answers.add(const AuthFailure(AuthFailureKind.recoveryExpired));
    await mount(t, siteKey: 'site-key', onHost: (p) => post = p);
    await open(t, _url('a.b'));
    await t.pumpAndSettle();
    post('{"type":"token","token":"old"}');
    await t.pumpAndSettle();
    await open(t, _url('x'));
    await t.pumpAndSettle();
    expect(auth.opened, hasLength(1));
    await t.enterText(byKey('auth_link_email'), 'b@example.test');
    await t.tap(byKey('auth_link_send_signup'), warnIfMissed: false);
    await t.pumpAndSettle();
    expect(auth.mails, isEmpty);
    post('{"type":"token","token":"new"}');
    await t.pumpAndSettle();
    await t.tap(byKey('auth_link_send_signup'));
    await t.pumpAndSettle();
    expect(auth.mails, ['signup b@example.test new']);
  });

  testWidgets('a link that comes during a retry asks for a new captcha', (
    t,
  ) async {
    late void Function(String) post;
    final retry = Completer<Object>();
    auth.answers.addAll([const AuthFailure(AuthFailureKind.offline), retry]);
    await mount(t, siteKey: 'site-key', onHost: (p) => post = p);
    await open(t, _url('x'));
    await t.pumpAndSettle();
    post('{"type":"token","token":"old"}');
    await t.pumpAndSettle();
    await t.tap(byKey('auth_link_retry'));
    await t.pump();
    await t.pump();
    expect(find.byType(TurnstileWidget), findsNothing);
    await open(t, _url('a.b')); // Damaged; waits for the running request.
    retry.complete(const AuthFailure(AuthFailureKind.offline));
    await t.pumpAndSettle();
    expect(find.textContaining('incomplete, damaged'), findsOneWidget);
    await t.enterText(byKey('auth_link_email'), 'b@example.test');
    await t.tap(byKey('auth_link_send_signup'), warnIfMissed: false);
    await t.pumpAndSettle();
    expect(auth.mails, isEmpty);
  });

  testWidgets('a mail sent for one link is not shown for the next', (t) async {
    auth.mailGate = Completer();
    await mount(t);
    await open(t, _url('a.b'));
    await t.pumpAndSettle();
    await t.enterText(byKey('auth_link_email'), 'b@example.test');
    await t.tap(byKey('auth_link_send_signup'));
    await t.pump();
    expect(auth.mails, hasLength(1));
    await open(t, _url('c.d'));
    auth.mailGate!.complete();
    await t.pumpAndSettle();
    expect(byKey('auth_link_send_signup'), findsOneWidget);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('small phone, large text: $locale fits', (t) async {
      // The list is lazy: its end is known only after it was laid out.
      Future<void> toEnd() async {
        for (var i = 0; i < 4; i++) {
          final position = t
              .state<ScrollableState>(find.byType(Scrollable).first)
              .position;
          position.jumpTo(position.maxScrollExtent);
          await t.pump();
        }
      }

      auth.currentUser = _a;
      t.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await mount(t, locale: locale);
      t.view.physicalSize = const Size(320, 568);
      await open(t, _url('x'));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      auth.answers.add(const AuthFailure(AuthFailureKind.recoveryExpired));
      await toEnd();
      await t.tap(byKey('auth_link_switch'));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      await toEnd();
      expect(byKey('auth_link_home').hitTestable(), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
