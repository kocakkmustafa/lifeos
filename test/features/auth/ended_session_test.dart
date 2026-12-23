// L2-121: the server ended this phone's session. The app says so and offers
// the sign-in. The records: ended_session_records_test.dart.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/app/app.dart';
import 'package:lifeos/app/router.dart' as app_router;
import 'package:lifeos/core/services/auth_failure.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/features/auth/auth_screen.dart';
import 'package:lifeos/features/system/recovery/boot_screen.dart';
import 'package:lifeos/features/transfer/transfer_boot_gate.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import '../../support/auth_sdk_fixture.dart';

class _PendingBootPath extends PathProviderPlatform {
  final read = Completer<String?>()..future.ignore();
  @override
  Future<String?> getApplicationSupportPath() => read.future;
}

class _IdleSubscription extends Fake implements SubscriptionService {
  @override
  Future<void> initialize() async {}
}

/// The next refresh of the token, as the SDK does it before the token runs out.
Future<void> _refresh(AuthSdkFixture fixture) async {
  await fixture.client.auth.refreshSession().then<void>(
    (_) {},
    onError: (Object _) {},
  );
  await pumpEventQueue();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('the auth stream', () {
    late AuthSdkFixture fixture;
    late List<Object?> seen;
    late StreamSubscription<AuthUser?> sub;

    setUp(() async {
      fixture = AuthSdkFixture();
      await fixture.initialize();
      seen = [];
      sub = fixture.service.onAuthStateChange.listen(
        (user) => seen.add(user?.id),
        onError: (Object error) =>
            seen.add(error is AuthFailure ? error.kind.name : error),
      );
      await pumpEventQueue();
      seen.clear();
    });

    tearDown(() async {
      await sub.cancel();
      await fixture.dispose();
    });

    test('says that the server ended the session, after the account is '
        'gone', () async {
      fixture.sessionEnded = true;
      await _refresh(fixture);
      expect(fixture.service.currentUser, isNull);
      expect(seen, [null, 'sessionEnded']);
    });

    test('says it again when it happens again', () async {
      final errors = <Object>[];
      final other = fixture.service.onAuthStateChange.listen(
        (_) {},
        onError: errors.add,
      );
      for (var round = 0; round < 2; round++) {
        fixture.sessionEnded = false;
        await fixture.authAs('user-a');
        fixture.sessionEnded = true;
        await _refresh(fixture);
      }
      await other.cancel();
      expect(errors, hasLength(2));
      expect(
        identical(errors.first, errors.last),
        isFalse,
        reason: 'the app shows one error object only once',
      );
    });

    test('stays quiet when the person signs out', () async {
      await fixture.service.signOut();
      await pumpEventQueue();
      expect(seen, [null]);
    });

    test('says it to an app that starts to listen later', () async {
      fixture.sessionEnded = true;
      await _refresh(fixture);
      final late = <Object?>[];
      final other = fixture.service.onAuthStateChange.listen(
        (user) => late.add(user?.id),
        onError: (Object error) => late.add((error as AuthFailure).kind.name),
      );
      await pumpEventQueue();
      await other.cancel();
      expect(late, [null, 'sessionEnded']);
    });

    test('the account provider turns to signed out, not to an error', () async {
      final container = ProviderContainer(
        overrides: [authServiceProvider.overrideWithValue(fixture.service)],
      );
      final states = <AsyncValue<AuthUser?>>[];
      container.listen(authUserProvider, (_, next) => states.add(next));
      await pumpEventQueue();
      expect(states.last.value?.id, 'user-a');
      fixture.sessionEnded = true;
      await _refresh(fixture);
      expect(states.last.hasError, isFalse);
      expect(states.last.asData, isNotNull);
      expect(states.last.value, isNull);
      container.dispose();
    });

    test('a server that cannot be reached ends nothing', () async {
      fixture.onRefresh = () async =>
          throw AuthRetryableFetchException(message: 'offline');
      await _refresh(fixture);
      expect(fixture.service.currentUser?.id, 'user-a');
      expect(seen, isNot(contains(null)));
      expect(seen, isNot(contains('sessionEnded')));
    });
  });

  for (final language in ['en', 'tr']) {
    testWidgets('$language: the app says it and opens the sign-in', (
      tester,
    ) async {
      final fixture = AuthSdkFixture();
      final previousPaths = PathProviderPlatform.instance;
      final paths = _PendingBootPath();
      PathProviderPlatform.instance = paths;
      tester.binding.platformDispatcher.localesTestValue = [Locale(language)];
      tester.view.physicalSize = const Size(900, 1400);
      tester.view.devicePixelRatio = 1;
      Future<void> drain() =>
          tester.runAsync(() => Future<void>.delayed(Duration.zero));
      // The SDK works on the real event loop, not in the widget test's zone.
      await tester.runAsync(fixture.initialize);
      try {
        app_router.router.go('/');
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(900, 1400),
              disableAnimations: true,
            ),
            child: ProviderScope(
              overrides: [
                transferBootGateProvider.overrideWithValue(
                  () async => TransferGateOutcome.proceed,
                ),
                authServiceProvider.overrideWithValue(fixture.service),
                subscriptionServiceProvider.overrideWithValue(
                  _IdleSubscription(),
                ),
              ],
              child: const LifeOSApp(),
            ),
          ),
        );
        await drain();
        await tester.pump();
        final loc = AppLocalizations.of(
          tester.element(find.byType(BootScreen)),
        )!;
        expect(find.byType(SnackBar), findsNothing);

        fixture.sessionEnded = true;
        await tester.runAsync(() => _refresh(fixture));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(
          find.byType(SnackBar),
          findsNothing,
          reason:
              'the router has no page yet: the sign-in would be the only one',
        );
        final delegate = app_router.router.routerDelegate;
        await delegate.setNewRoutePath(
          app_router.router.configuration.findMatch(Uri.parse('/')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.byType(SnackBar), findsOneWidget);
        expect(
          find.textContaining(
            language == 'en'
                ? 'Your records are still on this phone'
                : 'Kayıtların bu telefonda duruyor',
          ),
          findsOneWidget,
        );

        // It does not go away before it was read.
        await tester.pump(const Duration(seconds: 30));
        final action = find.widgetWithText(SnackBarAction, loc.authSignIn);
        expect(action, findsOneWidget);
        tester.widget<SnackBarAction>(action).onPressed();
        await tester.pump();
        expect(
          app_router.router.routeInformationProvider.value.uri.path,
          '/auth',
        );

        // It happens again, and this time somebody signs in another way.
        await tester.runAsync(() async {
          fixture.sessionEnded = false;
          await fixture.authAs('user-a');
          fixture.sessionEnded = true;
          await _refresh(fixture);
        });
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(find.byType(SnackBar), findsOneWidget);
        await tester.runAsync(() async {
          fixture.sessionEnded = false;
          await fixture.authAs('user-a');
          await pumpEventQueue();
        });
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(find.byType(SnackBar), findsNothing);
        expect(tester.takeException(), isNull);
        expect(find.byType(AuthScreen), findsNothing, reason: 'boot is held');
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        paths.read.completeError(StateError('fixture complete'));
        await drain();
        await tester.pump();
        PathProviderPlatform.instance = previousPaths;
        tester.binding.platformDispatcher.clearLocalesTestValue();
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        app_router.router.go('/');
        // The next run starts without a page again, as an app does.
        app_router.router.routerDelegate.currentConfiguration = RouteMatchList(
          matches: const [],
          uri: Uri(),
          pathParameters: const {},
        );
        await tester.runAsync(fixture.dispose);
      }
    });
  }
}
