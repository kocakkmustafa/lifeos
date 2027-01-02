// A message that stays never holds back a later one, is not lost by it, and
// can be taken out wherever it stands.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/app/session_ended_notice.dart';
import 'package:lifeos/core/error/app_failure.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/l10n/app_localizations_en.dart';
import 'package:lifeos/shared/widgets/app_messenger.dart';
import 'package:lifeos/shared/widgets/failure_detail.dart';
import 'package:lifeos/shared/widgets/staying_snack_bar.dart';

final _key = GlobalKey<AppMessengerState>();
final _close = find.byKey(const Key('stayingSnackBarClose'));

Future<AppMessengerState> _app(
  WidgetTester tester, {
  bool accessible = false,
  GoRouter? router,
}) async {
  final go =
      router ??
      GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const Scaffold(body: SizedBox.expand()),
          ),
        ],
      );
  addTearDown(go.dispose);
  await tester.pumpWidget(
    MaterialApp.router(
      routerConfig: go,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(accessibleNavigation: accessible),
        child: AppMessenger(key: _key, child: child!),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return _key.currentState!;
}

Future<void> _wait(WidgetTester tester, [int seconds = 0]) async {
  await tester.pumpAndSettle();
  await tester.pump(Duration(seconds: seconds));
  await tester.pumpAndSettle();
}

SnackBar _short(String text) => SnackBar(content: Text(text));

SnackBar _undo(String text, VoidCallback onUndo) => SnackBar(
  content: Text(text),
  persist: false,
  duration: const Duration(seconds: 6),
  action: SnackBarAction(label: 'Undo', onPressed: onUndo),
);

SnackBar _stays(String text) => stayingSnackBar(text, matter: text);

final _long = find.text('Long one');
final _other = find.text('Other long one');

void main() {
  for (final accessible in [false, true]) {
    final how = accessible ? ' (screen reader)' : '';

    testWidgets('a later message is seen at once and the staying one comes '
        'back$how', (tester) async {
      final messenger = await _app(tester, accessible: accessible);
      messenger.showSnackBar(_stays('Long one'));
      await _wait(tester, 30);
      messenger.showSnackBar(_short('Saved'));
      await tester.pumpAndSettle();
      expect(find.text('Saved'), findsOneWidget);
      expect(_long, findsNothing);
      await _wait(tester, 5);
      expect(find.text('Saved'), findsNothing);
      expect(_long, findsOneWidget);
      await tester.tap(_close);
      await _wait(tester, 30);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('callers that hide or remove the current bar first do not '
        'lose the staying one$how', (tester) async {
      final messenger = await _app(tester, accessible: accessible);
      messenger.showSnackBar(_stays('Long one'));
      await tester.pumpAndSettle();
      var undone = 0;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(_undo('Deleted', () => undone++));
      await tester.pumpAndSettle();
      expect(find.text('Deleted'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(undone, 1);
      expect(_long, findsOneWidget);
      messenger
        ..removeCurrentSnackBar()
        ..showSnackBar(_short('Saved'));
      await tester.pumpAndSettle();
      expect(find.text('Saved'), findsOneWidget);
      await _wait(tester, 5);
      expect(_long, findsOneWidget);
    });

    for (final (kind, first) in [
      ('a short message', () => _short('Deleted')),
      ('an undo button', () => _undo('Deleted', () {})),
    ]) {
      testWidgets('a staying one does not cut off $kind$how', (tester) async {
        final messenger = await _app(tester, accessible: accessible);
        messenger
          ..showSnackBar(first())
          ..showSnackBar(_stays('Long one'));
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 3));
        expect(find.text('Deleted'), findsOneWidget);
        expect(_long, findsNothing);
        await _wait(tester, 4);
        expect(_long, findsOneWidget);
      });
    }

    testWidgets('a newer staying one is in front, the older one follows, the '
        'same words never twice$how', (tester) async {
      final messenger = await _app(tester, accessible: accessible);
      messenger
        ..showSnackBar(_stays('Long one'))
        ..showSnackBar(_stays('Other long one'))
        ..showSnackBar(_stays('Other long one'))
        ..showSnackBar(_stays('Long one'))
        ..showSnackBar(_stays('Other long one'));
      await tester.pumpAndSettle();
      expect(_other, findsOneWidget);
      await tester.tap(_close);
      await tester.pumpAndSettle();
      expect(_long, findsOneWidget);
      await tester.tap(_close);
      await _wait(tester, 30);
      expect(find.byType(SnackBar), findsNothing);
    });
  }

  testWidgets('short messages keep their order, a staying one follows them '
      'and a swipe closes it', (tester) async {
    final messenger = await _app(tester);
    messenger
      ..showSnackBar(_short('one'))
      ..showSnackBar(_short('two'));
    await tester.pumpAndSettle();
    expect(find.text('one'), findsOneWidget);
    await _wait(tester, 5);
    expect(find.text('two'), findsOneWidget);
    messenger.showSnackBar(_stays('Long one'));
    await _wait(tester, 5);
    expect(_long, findsOneWidget);
    await tester.fling(_long, const Offset(0, 200), 1000);
    await _wait(tester, 30);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('a failure with details comes back after a later message', (
    tester,
  ) async {
    final messenger = await _app(tester);
    messenger.showSnackBar(
      failureSnackBar(
        tester.element(find.byType(Scaffold)),
        const NetworkUnavailableFailure(),
      ),
    );
    await tester.pumpAndSettle();
    messenger.showSnackBar(_short('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);
    await _wait(tester, 5);
    expect(_close, findsOneWidget);
  });

  testWidgets('two undo bars that stay and read alike both stay reachable', (
    tester,
  ) async {
    final messenger = await _app(tester);
    final undone = <int>[];
    for (final id in [1, 2]) {
      messenger.showSnackBar(
        SnackBar(
          content: const Text('Added'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => undone.add(id),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(undone, [2, 1]);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('clearing takes the ones that wait too', (tester) async {
    final messenger = await _app(tester);
    messenger
      ..showSnackBar(_stays('Long one'))
      ..showSnackBar(_short('Saved'));
    await tester.pumpAndSettle();
    messenger.clearSnackBars();
    await _wait(tester, 30);
    expect(find.byType(SnackBar), findsNothing);
  });

  group('the notice of an ended session', () {
    final loc = AppLocalizationsEn();
    final message = find.text(loc.authErrorSessionEnded);

    Future<(AppMessengerState, SessionEndedNotice)> start(
      WidgetTester tester,
    ) async {
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const Scaffold(body: SizedBox.expand()),
          ),
        ],
      );
      final messenger = await _app(tester, router: router);
      final notice = SessionEndedNotice(router);
      notice.show(messenger, loc);
      await tester.pumpAndSettle();
      return (messenger, notice);
    }

    for (final (name, later) in [
      ('a staying message', () => _stays('Long one')),
      ('a short message', () => _short('Long one')),
    ]) {
      testWidgets('behind $name it is taken out by a sign-in, without an '
          'error', (tester) async {
        final (messenger, notice) = await start(tester);
        messenger.showSnackBar(later());
        await tester.pumpAndSettle();
        expect(_long, findsOneWidget);
        notice.close();
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(_long, findsOneWidget, reason: 'only its own message');
        messenger.hideCurrentSnackBar(reason: SnackBarClosedReason.dismiss);
        await _wait(tester, 30);
        expect(message, findsNothing);
        expect(find.byType(SnackBar), findsNothing);
      });

      testWidgets('it comes back after $name', (tester) async {
        final (messenger, _) = await start(tester);
        messenger.showSnackBar(later());
        await tester.pumpAndSettle();
        messenger.hideCurrentSnackBar(reason: SnackBarClosedReason.dismiss);
        await _wait(tester, 30);
        expect(message, findsOneWidget);
      });
    }

    testWidgets('an account change keeps it and takes the rest', (
      tester,
    ) async {
      final (messenger, notice) = await start(tester);
      messenger.showSnackBar(_stays('Long one'));
      await tester.pumpAndSettle();
      messenger.dropStaying(signedOut: true, keep: notice.bar);
      await _wait(tester, 30);
      expect(message, findsOneWidget);
      expect(_long, findsNothing);
      notice.close();
      await _wait(tester);
      expect(find.byType(SnackBar), findsNothing);
    });
  });
}
