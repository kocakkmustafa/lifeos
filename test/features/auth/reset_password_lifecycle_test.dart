import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;

import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/features/auth/reset_password_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../../support/auth_sdk_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AuthSdkFixture fixture;
  late GoRouter router;

  setUp(() async {
    fixture = AuthSdkFixture();
    await fixture.initialize();
    await fixture.recoverAs('user-a');
    router = GoRouter(
      initialLocation: '/reset-password',
      routes: [
        GoRoute(
          path: '/reset-password',
          builder: (_, _) => const ResetPasswordScreen(),
        ),
        GoRoute(
          path: '/home',
          builder: (_, _) => const Scaffold(body: Text('HOME-STUB')),
        ),
        GoRoute(
          path: '/auth',
          builder: (_, _) => const Scaffold(body: Text('AUTH-STUB')),
        ),
        GoRoute(
          path: '/elsewhere',
          builder: (_, _) => const Scaffold(body: Text('ELSEWHERE-STUB')),
        ),
      ],
    );
  });

  tearDown(() async {
    router.dispose();
    await fixture.dispose();
  });

  Future<void> mount(WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authServiceProvider.overrideWithValue(fixture.service)],
        child: MaterialApp.router(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows whose password is being set', (tester) async {
    await mount(tester);
    expect(find.text('user-a@example.test'), findsOneWidget);
  });

  Future<void> submit(WidgetTester tester) async {
    await tester.enterText(
      find.byKey(const Key('reset_password_field')),
      AuthSdkFixture.password,
    );
    await tester.tap(find.byKey(const Key('reset_password_submit')));
    await tester.pump();
    expect(fixture.updateEntered.isCompleted, isTrue);
  }

  Future<void> releaseAndDrain(WidgetTester tester) async {
    await tester.runAsync(() async {
      fixture.releaseUpdate.complete();
      // MockClient's streamed HTTP body can finish without scheduling a frame.
      // Drain that event loop before pumpAndSettle observes UI completion.
      await Future<void>.delayed(Duration.zero);
    });
    await tester.pumpAndSettle();
  }

  testWidgets('unchanged recovery owner can save and return home', (
    tester,
  ) async {
    await http.runWithClient(() async {
      await mount(tester);
      await submit(tester);
      await releaseAndDrain(tester);
      expect(find.text('HOME-STUB'), findsOneWidget);
      expect(find.text('Your password has been updated.'), findsOneWidget);
    }, () => fixture.httpClient);
  });

  for (final transition in ['A-to-B', 'A-to-B-to-A']) {
    testWidgets(
      'held recovery save does not publish success after $transition',
      (tester) async {
        await http.runWithClient(() async {
          await mount(tester);
          await submit(tester);
          await fixture.authAs('user-b');
          if (transition == 'A-to-B-to-A') await fixture.authAs('user-a');
          await tester.pump();
          final current = fixture.client.auth.currentSession;
          await releaseAndDrain(tester);

          expect(
            identical(fixture.client.auth.currentSession, current),
            isTrue,
          );
          expect(find.text('Your password has been updated.'), findsNothing);
          expect(
            find.text('HOME-STUB'),
            findsNothing,
            reason: 'A retired form cannot navigate as a successful reset.',
          );
          expect(tester.takeException(), isNull);
        }, () => fixture.httpClient);
      },
    );
  }

  testWidgets(
    'disposal during PUT cannot change B or publish a stale snackbar',
    (tester) async {
      await http.runWithClient(() async {
        await mount(tester);
        await submit(tester);
        router.go('/elsewhere');
        await tester.pumpAndSettle();
        await fixture.authAs('user-b');
        final current = fixture.client.auth.currentSession;
        await releaseAndDrain(tester);

        expect(fixture.service.currentUser!.id, 'user-b');
        expect(identical(fixture.client.auth.currentSession, current), isTrue);
        expect(find.text('ELSEWHERE-STUB'), findsOneWidget);
        expect(find.text('Your password has been updated.'), findsNothing);
        expect(tester.takeException(), isNull);
      }, () => fixture.httpClient);
    },
  );

  testWidgets('close is disabled while the password mutation is pending', (
    tester,
  ) async {
    await http.runWithClient(() async {
      await mount(tester);
      await submit(tester);
      final close = tester.widget<IconButton>(
        find.byKey(const Key('reset_password_close')),
      );
      expect(close.onPressed, isNull);
      await releaseAndDrain(tester);
    }, () => fixture.httpClient);
  });
}
