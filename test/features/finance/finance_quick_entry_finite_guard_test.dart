// Candidate widget regressions. UNRUN: no SDK/formatter was invoked.
// Real screen + real FinanceEntryService, with recording persistence callbacks.
// These do not exercise real Hive/Drift files or claim provider acceptance.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/models/finance/finance_transaction.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/domain/finance_entry_service.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/finance/screens/finance_quick_entry_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class _ObservedEntries extends FinanceEntryService {
  _ObservedEntries(List<DailyFinanceEntry> hive, List<FinanceTransaction> drift)
    : super(
        (entry) async {
          hive.add(entry);
        },
        (transaction) async {
          drift.add(transaction);
        },
      );
  var recordCalls = 0;

  @override
  Future<String> record({
    required String type,
    required double amount,
    String? category,
    String? note,
    String? targetAssetId,
    DateTime? date,
  }) {
    recordCalls++;
    return super.record(
      type: type,
      amount: amount,
      category: category,
      note: note,
      targetAssetId: targetAssetId,
      date: date,
    );
  }
}

Future<void> _mount(WidgetTester tester, _ObservedEntries service) async {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final router = GoRouter(
    initialLocation: '/finance/quick-entry',
    routes: [
      GoRoute(
        path: '/finance',
        builder: (_, _) =>
            const Scaffold(body: Text('Synthetic finance destination')),
      ),
      GoRoute(
        path: '/finance/quick-entry',
        builder: (_, _) => const FinanceQuickEntryScreen(),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currencySymbolProvider.overrideWith((_) async => r'$'),
        financeEntryServiceProvider.overrideWithValue(service),
        todayTransactionsProvider.overrideWith(
          (_) async => const <FinanceTransactionData>[],
        ),
      ],
      child: MaterialApp.router(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 50));
}

Future<void> _key(WidgetTester tester, String label) async {
  // Match the actual keypad, not a possibly identical amount-display Text.
  final finder = find.descendant(
    of: find.byType(GridView).last,
    matching: find.text(label),
  );
  expect(finder, findsOneWidget);
  await tester.tap(finder);
  await tester.pump();
}

Future<void> _save(WidgetTester tester) async {
  final context = tester.element(find.byType(FinanceQuickEntryScreen));
  final label = AppLocalizations.of(context)!.financeQuickSaveButton;
  final button = find.text(label);
  expect(button.hitTestable(), findsOneWidget);
  await tester.tap(button);
  // The real screen has a perpetual blinking cursor; do not pumpAndSettle.
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _waitForErrorSnackBarTimeout(
  WidgetTester tester,
  Finder errorSnackFinder,
) async {
  final snack = tester.widget<SnackBar>(errorSnackFinder);
  expect(
    snack.persist,
    isFalse,
    reason: 'The real invalid-amount snackbar must dismiss naturally.',
  );
  expect(snack.animation, isNotNull);
  final animation = snack.animation!;
  const frame = Duration(milliseconds: 50);
  const maximumFrames = 40; // Bounded 2s entrance and 2s exit windows.
  for (
    var i = 0;
    i < maximumFrames && animation.status != AnimationStatus.completed;
    i++
  ) {
    await tester.pump(frame);
  }
  expect(
    animation.status,
    AnimationStatus.completed,
    reason: 'ScaffoldMessenger starts the display timer after entrance.',
  );
  // Allow the completion-triggered messenger build to arm its display timer.
  await tester.pump();
  await tester.pump(snack.duration);
  for (
    var i = 0;
    i < maximumFrames && find.byType(SnackBar).evaluate().isNotEmpty;
    i++
  ) {
    await tester.pump(frame);
  }
  expect(
    find.byType(SnackBar),
    findsNothing,
    reason: 'Natural timeout and exit must uncover the real save target.',
  );
}

void main() {
  testWidgets(
    'overflowing real keypad draft is rejected before record and becomes saveable after correction',
    (tester) async {
      final hive = <DailyFinanceEntry>[];
      final drift = <FinanceTransaction>[];
      final service = _ObservedEntries(hive, drift);
      await _mount(tester, service);
      final context = tester.element(find.byType(FinanceQuickEntryScreen));
      final router = GoRouter.of(context);
      final invalid = AppLocalizations.of(
        context,
      )!.financeEntryInvalidAmountSnack;
      final overflow = List<String>.filled(310, '9').join();
      expect(
        double.tryParse('$overflow.0'),
        double.infinity,
        reason: 'The fixture must reach the nonfinite parse boundary.',
      );
      for (var i = 0; i < overflow.length; i++) {
        await _key(tester, '9');
      }
      expect(find.text(overflow), findsOneWidget);
      await _save(tester);
      expect(find.widgetWithText(SnackBar, invalid), findsOneWidget);
      expect(find.byType(FinanceQuickEntryScreen), findsOneWidget);
      expect(
        find.text(overflow),
        findsOneWidget,
        reason: 'Invalid draft stays editable.',
      );
      expect(
        service.recordCalls,
        0,
        reason: 'UI must reject before reaching the service.',
      );
      expect(hive, isEmpty);
      expect(drift, isEmpty);

      // Wait for the actual entrance, display timeout and natural exit. The
      // display timer starts after entrance completion, not at showSnackBar.
      await _waitForErrorSnackBarTimeout(
        tester,
        find.widgetWithText(SnackBar, invalid),
      );

      // No new arbitrary length/maximum rule: two real backspaces turn 310
      // nines into a finite 308-digit value, which the prior contract permits.
      await _key(tester, '⌫');
      await _key(tester, '⌫');
      final corrected = double.parse(
        '${List<String>.filled(308, '9').join()}.0',
      );
      expect(corrected.isFinite, isTrue);
      await _save(tester);
      expect(service.recordCalls, 1);
      expect(hive.single.amount, corrected);
      expect(drift.single.amount, corrected);
      expect(hive.single.id, drift.single.id);
      // Observe the real product navigation after its one successful save.
      // A fixed pump budget is not proof that the themed route has disposed.
      final allEntryScreens = find.byType(
        FinanceQuickEntryScreen,
        skipOffstage: false,
      );
      final destination = find.text('Synthetic finance destination');
      const navigationFrame = Duration(milliseconds: 50);
      const maximumNavigationFrames = 20; // At most 1s; never pumpAndSettle.
      for (var i = 0; i < maximumNavigationFrames; i++) {
        final arrived =
            router.routerDelegate.currentConfiguration.uri.path == '/finance';
        final removed = !context.mounted && allEntryScreens.evaluate().isEmpty;
        final visible = destination.hitTestable().evaluate().isNotEmpty;
        if (arrived && removed && visible) {
          break;
        }
        await tester.pump(navigationFrame);
      }
      final path = router.routerDelegate.currentConfiguration.uri.path;
      final navigationState =
          'uri=$path, entryMounted=${context.mounted}, '
          'entryInstances=${allEntryScreens.evaluate().length}, '
          'visibleDestination=${destination.hitTestable().evaluate().length}';
      expect(
        path,
        '/finance',
        reason: 'The real save must navigate to finance. $navigationState',
      );
      expect(
        context.mounted,
        isFalse,
        reason: 'The saved entry element must unmount. $navigationState',
      );
      expect(
        allEntryScreens,
        findsNothing,
        reason: 'Offstage entry instances must also be gone. $navigationState',
      );
      expect(
        destination.hitTestable(),
        findsOneWidget,
        reason:
            'The existing routed destination must be visible. $navigationState',
      );
      expect(find.byType(FinanceQuickEntryScreen), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'empty zero keypad draft retains the existing rejection before record',
    (tester) async {
      final hive = <DailyFinanceEntry>[];
      final drift = <FinanceTransaction>[];
      final service = _ObservedEntries(hive, drift);
      await _mount(tester, service);
      final context = tester.element(find.byType(FinanceQuickEntryScreen));
      final invalid = AppLocalizations.of(
        context,
      )!.financeEntryInvalidAmountSnack;
      await _save(tester);
      expect(find.widgetWithText(SnackBar, invalid), findsOneWidget);
      expect(service.recordCalls, 0);
      expect(hive, isEmpty);
      expect(drift, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'finite keypad amount keeps its existing two-decimal and currency display contract',
    (tester) async {
      final hive = <DailyFinanceEntry>[];
      final drift = <FinanceTransaction>[];
      final service = _ObservedEntries(hive, drift);
      await _mount(tester, service);
      expect(find.text(r'$'), findsWidgets);
      for (final digit in ['1', '2', '.', '3', '4', '5']) {
        await _key(tester, digit);
      }
      // The existing keypad ignores a third fractional digit; this guard does
      // not introduce rounding, locale reparsing or currency conversion.
      await _save(tester);
      expect(service.recordCalls, 1);
      expect(hive.single.amount, 12.34);
      expect(drift.single.amount, 12.34);
      expect(hive.single.id, drift.single.id);
      expect(tester.takeException(), isNull);
    },
  );
}
