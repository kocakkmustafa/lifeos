// L2-118: the user agreed to switch the account and the answer is slow. The
// agreement stands only while the link screen is there. Real locked SDK.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/auth/auth_link.dart';
import 'package:lifeos/core/auth/auth_link_inbox.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/auth/auth_link_screen.dart';
import 'package:lifeos/features/auth/turnstile_widget.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../../support/auth_sdk_fixture.dart';

const _url =
    'https://links.yulalab.com/lifeos/auth/confirm?token_hash=fixture-hash&type=';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AuthSdkFixture fixture;
  late AuthLinkInbox inbox;
  late GoRouter router;
  late Completer<void> answer;

  setUp(() async {
    BackupLifecycle.debugResetForTesting();
    fixture = AuthSdkFixture();
    await fixture.initialize(); // `user-a` is signed in.
    answer = Completer<void>();
    fixture.onVerify = () => answer.future; // The link belongs to `user-b`.
    inbox = AuthLinkInbox();
    router = GoRouter(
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
          path: kAuthLinkOpenPath,
          builder: (_, _) => AuthLinkScreen(inbox: inbox),
        ),
      ],
    );
  });

  tearDown(() async {
    router.dispose();
    await fixture.dispose();
  });

  Finder byKey(String key) => find.byKey(Key(key));

  /// The working step shows an endless spinner: no `pumpAndSettle` there.
  /// The SDK client lives outside the fake clock, so real time passes as well.
  Future<void> frames(WidgetTester t) async {
    for (var i = 0; i < 10; i++) {
      await t.runAsync(pumpEventQueue);
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tapLink(WidgetTester t, String type) async {
    router.go('$_url$type');
    await frames(t);
  }

  Future<void> agree(WidgetTester t, {String type = 'signup'}) async {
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
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await t.pump();
    await tapLink(t, type);
    await t.tap(byKey('auth_link_switch'));
    await frames(t);
    expect(find.text('Opening your link…'), findsOneWidget);
    expect(fixture.requests, hasLength(1));
  }

  int verifications() =>
      fixture.requests.where((r) => r.url.path.endsWith('/verify')).length;

  Future<void> expectNothingChanged(WidgetTester t, {String at = '/'}) async {
    await frames(t);
    expect(fixture.service.currentUser!.id, 'user-a');
    expect(fixture.events, isEmpty);
    expect(find.text('AT $at'), findsOneWidget);
    // The session nobody uses is ended at the server.
    expect(fixture.requests.last.url.path, '/auth/v1/logout');
    expect(fixture.requests.last.url.query, 'scope=local');
  }

  for (final type in ['signup', 'recovery']) {
    testWidgets('$type: left by the home button', (t) async {
      await agree(t, type: type);
      await t.tap(byKey('auth_link_leave'));
      await frames(t);
      answer.complete();
      await expectNothingChanged(t);
    });
  }

  testWidgets('left by back', (t) async {
    await agree(t);
    await t.binding.handlePopRoute();
    await frames(t);
    answer.complete();
    await expectNothingChanged(t);
  });

  testWidgets('left by another way through the app', (t) async {
    await agree(t);
    router.go('/start');
    await frames(t);
    answer.complete();
    await expectNothingChanged(t, at: '/start');
  });

  testWidgets('the answer comes in the frame of the tap', (t) async {
    await agree(t);
    await t.tap(byKey('auth_link_leave'));
    answer.complete();
    await expectNothingChanged(t);
  });

  testWidgets('in the background and back again: the agreement stands', (
    t,
  ) async {
    await agree(t);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      t.binding.handleAppLifecycleStateChanged(state);
      await t.pump();
    }
    answer.complete();
    await frames(t);
    expect(fixture.service.currentUser!.id, 'user-b');
    expect(find.text('Email confirmed'), findsOneWidget);
  });

  group('left, then the same link is tapped again', () {
    Future<void> again(WidgetTester t) async {
      await agree(t);
      await t.tap(byKey('auth_link_leave'));
      await frames(t);
      await tapLink(t, 'signup');
      expect(byKey('auth_link_switch'), findsOneWidget);
    }

    testWidgets('it asks again; a new yes joins the same request', (t) async {
      await again(t);
      await t.tap(byKey('auth_link_switch'));
      await frames(t);
      answer.complete();
      await frames(t);
      expect(fixture.service.currentUser!.id, 'user-b');
      expect(find.text('Email confirmed'), findsOneWidget);
      expect(verifications(), 1);
    });

    testWidgets('no yes before the answer: nothing changes', (t) async {
      await again(t);
      answer.complete();
      await frames(t);
      expect(fixture.service.currentUser!.id, 'user-a');
      expect(fixture.events, isEmpty);

      // The link is spent by now; the server is not asked a second time.
      await t.tap(byKey('auth_link_switch'));
      await frames(t);
      expect(
        find.textContaining('expired or was already used'),
        findsOneWidget,
      );
      expect(fixture.service.currentUser!.id, 'user-a');
      expect(verifications(), 1);
    });
  });
}
