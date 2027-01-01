// L2-121: the message about an ended session never leaves the app without a
// page to go back to, and never stays when it is no longer true.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/app/session_ended_notice.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/l10n/app_localizations_en.dart';
import 'package:lifeos/shared/widgets/staying_snack_bar.dart';

void main() {
  final loc = AppLocalizationsEn();
  late GoRouter router;
  late ValueNotifier<bool> booted;
  late SessionEndedNotice notice;
  final key = GlobalKey<ScaffoldMessengerState>();

  Future<void> start(WidgetTester tester) async {
    router = GoRouter(
      initialLocation: '/home',
      errorBuilder: (_, _) => const Scaffold(body: Text('UNKNOWN')),
      routes: [
        GoRoute(
          path: '/',
          redirect: (_, state) => state.uri.path == '/' ? '/home' : null,
        ),
        GoRoute(
          path: '/home',
          builder: (_, _) => const Scaffold(body: Text('HOME')),
        ),
        GoRoute(
          path: '/auth',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('AUTH'),
            ),
          ),
        ),
      ],
    );
    booted = ValueNotifier(false);
    notice = SessionEndedNotice(router);
    addTearDown(router.dispose);
    addTearDown(booted.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        scaffoldMessengerKey: key,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        routerConfig: router,
        builder: (_, child) => ValueListenableBuilder(
          valueListenable: booted,
          builder: (_, done, _) =>
              done ? child! : const Scaffold(body: Text('BOOT')),
        ),
      ),
    );
  }

  Future<void> boot(WidgetTester tester) async {
    booted.value = true;
    await tester.pumpAndSettle();
    router.refresh();
    await tester.pumpAndSettle();
  }

  final message = find.text(loc.authErrorSessionEnded);
  final signIn = find.widgetWithText(SnackBarAction, loc.authSignIn);

  testWidgets('waits for the first page; the sign-in opens above it and '
      'leads back', (tester) async {
    await start(tester);
    expect(notice.canShow, isFalse);
    await boot(tester);
    expect(notice.canShow, isTrue);
    notice.show(key.currentState!, loc);
    await tester.pumpAndSettle();
    expect(message, findsOneWidget);
    await tester.tap(signIn);
    await tester.pumpAndSettle();
    expect(find.text('AUTH'), findsOneWidget);
    await tester.tap(find.text('AUTH'));
    await tester.pumpAndSettle();
    expect(find.text('HOME'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('no second sign-in page when one is open', (tester) async {
    await start(tester);
    await boot(tester);
    router.push('/auth');
    await tester.pumpAndSettle();
    notice.show(key.currentState!, loc);
    await tester.pumpAndSettle();
    await tester.tap(signIn);
    await tester.pumpAndSettle();
    await tester.tap(find.text('AUTH'));
    await tester.pumpAndSettle();
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('works from the page for an unknown address', (tester) async {
    await start(tester);
    await boot(tester);
    notice.show(key.currentState!, loc);
    router.go('/nowhere');
    await tester.pumpAndSettle();
    await tester.tap(signIn);
    await tester.pumpAndSettle();
    await tester.tap(find.text('AUTH'));
    await tester.pumpAndSettle();
    expect(find.text('HOME'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('goes away with a sign-in and lets the next message through', (
    tester,
  ) async {
    await start(tester);
    await boot(tester);
    // Other messages are waiting already.
    for (final text in ['one', 'two']) {
      key.currentState!.showSnackBar(SnackBar(content: Text(text)));
    }
    await tester.pump();
    notice.show(key.currentState!, loc);
    await tester.pumpAndSettle();
    expect(message, findsOneWidget);
    notice.close();
    key.currentState!.showSnackBar(const SnackBar(content: Text('next')));
    await tester.pumpAndSettle();
    expect(message, findsNothing);
    expect(find.text('next'), findsOneWidget);
    notice.close();
    await tester.pumpAndSettle();
    expect(find.text('next'), findsOneWidget, reason: 'only its own message');
    expect(tester.takeException(), isNull);
  });

  testWidgets('a newer message takes its place and it comes back after it', (
    tester,
  ) async {
    await start(tester);
    await boot(tester);
    notice.show(key.currentState!, loc);
    await tester.pumpAndSettle();
    key.currentState!.showInPlace(const SnackBar(content: Text('newer')));
    await tester.pumpAndSettle();
    expect(find.text('newer'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(message, findsOneWidget);
    notice.close();
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
  });
}
