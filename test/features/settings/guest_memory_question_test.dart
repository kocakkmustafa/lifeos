import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/guest_memory_move.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/features/settings/guest_memory_question.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/l10n/app_localizations_en.dart';

final _en = AppLocalizationsEn();

class _SignedIn extends Fake implements AuthService {
  _SignedIn(this.email);
  final String email;

  @override
  AuthUser get currentUser => AuthUser(id: 'a', email: email);
}

/// Answers like the coordinator, without a store behind it.
class _Move extends GuestMemoryMove {
  _Move(super.ref);

  int cells = 3;
  int staying = 0;
  bool answered = false;
  bool unfinished = false;
  bool? tookGuestRecords;
  bool storesAnswer = true;
  GuestMemoryMoveResult result = GuestMemoryMoveResult.moved;
  Completer<void>? gate;
  final calls = <String>[];

  @override
  Future<void> resume() async {}

  @override
  Future<GuestMemoryOffer?> offer() async {
    final scope = ScopeService.currentScope();
    if (scope == ScopeService.guestScope || cells == 0) return null;
    return GuestMemoryOffer(
      scope: scope,
      cells: cells,
      facts: 2,
      staying: staying,
      answered: answered,
      unfinished: unfinished,
      tookGuestRecords: tookGuestRecords,
    );
  }

  @override
  Future<GuestMemoryMoveResult> accept(String scope) async {
    calls.add('accept $scope');
    await gate?.future;
    if (result == GuestMemoryMoveResult.moved) cells = 0;
    _container.invalidate(guestMemoryOfferProvider);
    return result;
  }

  @override
  Future<void> decline(String scope) async {
    calls.add('decline $scope');
    if (storesAnswer) answered = true;
    _container.invalidate(guestMemoryOfferProvider);
  }
}

late ProviderContainer _container;

Future<_Move> _pump(
  WidgetTester tester,
  Widget child, {
  String locale = 'en',
  double textScale = 1,
  String email = '',
  void Function(_Move move)? before,
}) async {
  _container = ProviderContainer(
    overrides: [
      guestMemoryMoveProvider.overrideWith(_Move.new),
      authServiceProvider.overrideWithValue(_SignedIn(email)),
      aiAvailableProvider.overrideWith((_) async => false),
    ],
  );
  addTearDown(_container.dispose);
  final move = _container.read(guestMemoryMoveProvider) as _Move;
  before?.call(move);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: _container,
      child: MaterialApp(
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: app!,
        ),
        home: Scaffold(body: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return move;
}

final _title = find.text(_en.guestMemoryTitle);
final _yes = find.byKey(const Key('guestMemoryMove'));
final _no = find.byKey(const Key('guestMemoryKeep'));

void main() {
  setUp(() => ScopeService.setCurrentUserId('a'));
  tearDown(() => ScopeService.setCurrentUserId(null));

  group('question after sign-in', () {
    testWidgets('says what moves, where to, and what saying no means', (
      tester,
    ) async {
      await _pump(tester, const GuestMemoryQuestion());
      expect(_title, findsOneWidget);
      expect(find.text(_en.guestMemoryCount(5)), findsOneWidget);
      expect(find.text(_en.guestMemoryToThisAccount), findsOneWidget);
      expect(
        find.text(_en.guestMemoryNoMeans(_en.settingsRowMemoryTitle)),
        findsOneWidget,
      );
      expect(find.text(_en.guestMemoryMoneyStays), findsOneWidget);
      expect(find.text(_en.guestMemoryStaying(0)), findsNothing);
      expect(find.text(_en.guestMemoryRecordsHere), findsNothing);
      expect(find.text(_en.guestMemoryRecordsStay), findsNothing);
    });

    testWidgets('names the account, what moves and what yes means', (
      tester,
    ) async {
      const email = 'someone@example.com';
      await _pump(tester, const GuestMemoryQuestion(), email: email);
      expect(_en.guestMemoryToAccount(email), contains(email));
      expect(find.text(_en.guestMemoryToAccount(email)), findsOneWidget);
      expect(find.text(_en.guestMemoryToThisAccount), findsNothing);
      expect(find.text(_en.guestMemoryWhat), findsOneWidget);
      expect(find.text(_en.guestMemoryYesMeans), findsOneWidget);
    });

    testWidgets('tells what stays behind, before and after the yes', (
      tester,
    ) async {
      await _pump(
        tester,
        const GuestMemoryQuestion(),
        before: (m) => m.staying = 3,
      );
      final text = _en.guestMemoryStaying(3);
      expect(find.text(text), findsOneWidget);
      await tester.tap(_yes);
      await tester.pumpAndSettle();
      expect(find.text('${_en.guestMemoryMoved} $text'), findsOneWidget);
    });

    for (final (took, text) in [
      (true, _en.guestMemoryRecordsHere),
      (false, _en.guestMemoryRecordsStay),
    ]) {
      testWidgets('tells where the other guest records are ($took)', (
        tester,
      ) async {
        await _pump(
          tester,
          const GuestMemoryQuestion(),
          before: (m) => m.tookGuestRecords = took,
        );
        expect(find.text(text), findsOneWidget);
      });
    }

    testWidgets('yes moves once and says so', (tester) async {
      final move = await _pump(tester, const GuestMemoryQuestion());
      await tester.tap(_yes);
      await tester.tap(_yes, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(move.calls, ['accept a']);
      expect(find.text(_en.guestMemoryMoved), findsOneWidget);
      expect(_title, findsNothing);
    });

    testWidgets('no moves nothing and does not come back', (tester) async {
      final move = await _pump(tester, const GuestMemoryQuestion());
      await tester.tap(_no);
      await tester.pumpAndSettle();
      expect(move.calls, ['decline a']);
      expect(_title, findsNothing);
    });

    testWidgets('the back button is a no, a tap beside it is nothing', (
      tester,
    ) async {
      final move = await _pump(tester, const GuestMemoryQuestion());
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      expect(_title, findsOneWidget);
      expect(move.calls, isEmpty);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(move.calls, ['decline a']);
      expect(_title, findsNothing);
    });

    testWidgets('an answer that was not stored does not ask in a circle', (
      tester,
    ) async {
      final move = await _pump(
        tester,
        const GuestMemoryQuestion(),
        before: (m) => m
          ..storesAnswer = false
          ..result = GuestMemoryMoveResult.notStarted,
      );
      await tester.tap(_yes);
      await tester.pumpAndSettle();
      expect(move.calls, ['accept a']);
      expect(find.text(_en.guestMemoryNotMoved), findsOneWidget);
      expect(_title, findsNothing);
    });

    testWidgets('signing out closes it without an answer', (tester) async {
      final move = await _pump(tester, const GuestMemoryQuestion());
      ScopeService.setCurrentUserId(null);
      await tester.pumpAndSettle();
      expect(_title, findsNothing);
      expect(move.calls, isEmpty);
    });

    testWidgets('closed by another page it is not answered', (tester) async {
      final move = await _pump(tester, const GuestMemoryQuestion());
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      unawaited(
        navigator.pushAndRemoveUntil(
          MaterialPageRoute<void>(builder: (_) => const Text('OTHER')),
          (_) => false,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('OTHER'), findsOneWidget);
      expect(_title, findsNothing);
      expect(move.calls, isEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('another account gets its own question', (tester) async {
      final move = await _pump(tester, const GuestMemoryQuestion());
      ScopeService.setCurrentUserId('b');
      await tester.pumpAndSettle();
      expect(_title, findsOneWidget);
      await tester.tap(_yes);
      await tester.pumpAndSettle();
      expect(move.calls, ['accept b']);
    });

    testWidgets('answered or unfinished is not asked again', (tester) async {
      await _pump(
        tester,
        const GuestMemoryQuestion(),
        before: (m) => m
          ..answered = true
          ..unfinished = true,
      );
      expect(_title, findsNothing);
    });

    testWidgets('waits until the sign-in page is gone', (tester) async {
      ScopeService.setCurrentUserId(null);
      await _pump(tester, const GuestMemoryQuestion());
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      unawaited(
        navigator.push(
          MaterialPageRoute<void>(builder: (_) => const Text('SIGN-IN')),
        ),
      );
      await tester.pumpAndSettle();
      ScopeService.setCurrentUserId('a');
      await tester.pumpAndSettle();
      expect(_title, findsNothing);
      navigator.pop();
      await tester.pumpAndSettle();
      expect(_title, findsOneWidget);
    });

    for (final locale in AppLocalizations.supportedLocales) {
      testWidgets('fits a small phone with large text ($locale)', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await _pump(
          tester,
          const GuestMemoryQuestion(),
          locale: locale.languageCode,
          textScale: 2,
          email: 'a.rather.long.address.of.somebody@example.com',
          before: (m) => m
            ..staying = 12
            ..tookGuestRecords = false,
        );
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(_yes);
        await tester.tap(_yes);
        await tester.pumpAndSettle();
        expect(_yes, findsNothing);
      });
    }
  });

  group('card on the memory screen', () {
    final button = find.byKey(const Key('guestMemoryCardMove'));

    testWidgets('after a no it still offers the move, with the question', (
      tester,
    ) async {
      final move = await _pump(
        tester,
        const GuestMemoryCard(),
        before: (m) => m.answered = true,
      );
      expect(_title, findsNothing);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(_title, findsOneWidget);
      await tester.tap(_yes);
      await tester.pumpAndSettle();
      expect(move.calls, ['accept a']);
      expect(button, findsNothing);
    });

    testWidgets('an unfinished move goes on without a second question', (
      tester,
    ) async {
      final move = await _pump(
        tester,
        const GuestMemoryCard(),
        before: (m) => m
          ..answered = true
          ..unfinished = true
          ..gate = Completer<void>(),
      );
      await tester.tap(button);
      await tester.pump();
      await tester.tap(button);
      await tester.pump();
      expect(_title, findsNothing);
      expect(move.calls, ['accept a']);
      move.gate!.complete();
      await tester.pumpAndSettle();
    });

    testWidgets('a guest sees nothing', (tester) async {
      ScopeService.setCurrentUserId(null);
      await _pump(tester, const GuestMemoryCard());
      expect(button, findsNothing);
    });
  });
}
