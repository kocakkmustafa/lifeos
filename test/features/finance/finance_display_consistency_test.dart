import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/models/finance/finance_transaction.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/domain/finance_entry_service.dart';
import 'package:lifeos/features/finance/finance_screen.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/finance/screens/finance_quick_entry_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';

void _configureView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _flush(WidgetTester tester) async {
  // Quick-entry has a repeating cursor, so pumpAndSettle never settles.
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _tapKey(WidgetTester tester, String key) async {
  await tester.tap(find.text(key).last);
  await tester.pump();
}

Future<void> _enterAmount(WidgetTester tester, String separator) async {
  for (final key in ['4', '5', separator, '6', '7']) {
    await _tapKey(tester, key);
  }
}

FinanceTransactionData _transaction(
  String type,
  double amount, {
  String note = '',
}) => FinanceTransactionData(
  id: '$type-$note',
  ownerRef: 'guest',
  date: '2026-09-08',
  type: type,
  amount: amount,
  category: 'User category $type',
  note: note,
  createdAt: DateTime(2026, 9, 8, 10, 30),
  updatedAt: DateTime(2026, 9, 8, 10, 30),
);

Future<void> _pumpQuickEntry(
  WidgetTester tester, {
  required String locale,
  required String symbol,
  required FinanceEntryService service,
}) async {
  final router = GoRouter(
    initialLocation: '/finance/quick-entry',
    routes: [
      GoRoute(path: '/finance', builder: (_, _) => const Text('Finance hub')),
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
        currencySymbolProvider.overrideWith((_) async => symbol),
        financeEntryServiceProvider.overrideWithValue(service),
      ],
      child: MaterialApp.router(
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await _flush(tester);
}

void main() {
  const cases = [
    (locale: 'en', symbol: r'$', separator: '.', total: r'$1,234.56'),
    (locale: 'en', symbol: '₺', separator: '.', total: '₺1,234.56'),
    (locale: 'tr', symbol: r'$', separator: ',', total: r'$1.234,56'),
    (locale: 'tr', symbol: '€', separator: ',', total: '€1.234,56'),
  ];

  for (final config in cases) {
    testWidgets(
      'hub ${config.locale}/${config.symbol} preserves cents and labels',
      (tester) async {
        _configureView(tester);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              currencySymbolProvider.overrideWith((_) async => config.symbol),
              netWorthProvider.overrideWith((_) async => 1234.56),
              dueSubscriptionsProvider.overrideWith(
                (_) async => [
                  const SubscriptionView(
                    id: 'due',
                    title: 'User subscription',
                    amount: 8.99,
                    period: 'monthly',
                    category: 'User category',
                    currency: 'USD',
                  ),
                ],
              ),
              weeklyReflectionProvider.overrideWith(
                (_) async => const WeeklyReflectionData(
                  total: 0,
                  topCategory: null,
                  done: true,
                ),
              ),
              todayTransactionsProvider.overrideWith(
                (_) async => [
                  _transaction('expense', 45.67),
                  _transaction('income', 12.05),
                  _transaction('savings', 0.50),
                  _transaction('saving', 1.02),
                  _transaction('investment_allocation', 3.10),
                  _transaction('expense', 4.20, note: 'My original note'),
                  _transaction('unknown_legacy_type', 5.60),
                ],
              ),
            ],
            child: MaterialApp(
              locale: Locale(config.locale),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const FinanceScreen(),
            ),
          ),
        );
        await _flush(tester);

        expect(find.text(config.total), findsOneWidget);
        expect(
          find.text('${config.symbol}8${config.separator}99'),
          findsOneWidget,
        );
        final rows = tester
            .widgetList<TimelineRow>(find.byType(TimelineRow))
            .toList();
        expect(rows.map((row) => row.trailing), [
          '-${config.symbol}45${config.separator}67',
          '+${config.symbol}12${config.separator}05',
          '+${config.symbol}0${config.separator}50',
          '+${config.symbol}1${config.separator}02',
          '+${config.symbol}3${config.separator}10',
          '-${config.symbol}4${config.separator}20',
          '-${config.symbol}5${config.separator}60',
        ]);
        expect(
          rows.map((row) => row.detail),
          config.locale == 'tr'
              ? [
                  'Gider',
                  'Gelir',
                  'Tasarruf',
                  'Tasarruf',
                  'Transfer',
                  'My original note',
                  'Kayıt',
                ]
              : [
                  'Expense',
                  'Income',
                  'Savings',
                  'Savings',
                  'Transfer',
                  'My original note',
                  'Record',
                ],
        );
        expect(rows.first.title, 'User category expense');
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'quick entry ${config.locale}/${config.symbol} saves visible cents',
      (tester) async {
        _configureView(tester);
        final hive = <DailyFinanceEntry>[];
        final drift = <FinanceTransaction>[];
        await _pumpQuickEntry(
          tester,
          locale: config.locale,
          symbol: config.symbol,
          service: FinanceEntryService(
            (entry) async => hive.add(entry),
            (tx) async => drift.add(tx),
          ),
        );
        expect(find.text(config.symbol), findsOneWidget);
        await _enterAmount(tester, config.separator);
        expect(find.text('45'), findsOneWidget);
        expect(find.text('${config.separator}67'), findsOneWidget);
        await tester.tap(
          find.text(
            config.locale == 'tr' ? 'İşlemi kaydet' : 'Save transaction',
          ),
        );
        await _flush(tester);

        expect(hive.single.amount, 45.67);
        expect(drift.single.amount, 45.67);
        expect(hive.single.id, drift.single.id);
        expect(drift.single.type, 'expense');
        expect(find.text('Finance hub'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'locale and profile symbol changes preserve the in-progress draft',
    (tester) async {
      _configureView(tester);
      final locale = ValueNotifier(const Locale('tr'));
      addTearDown(locale.dispose);
      var symbol = '₺';
      await tester.pumpWidget(
        ProviderScope(
          overrides: [currencySymbolProvider.overrideWith((_) async => symbol)],
          child: ValueListenableBuilder<Locale>(
            valueListenable: locale,
            builder: (_, value, _) => MaterialApp(
              locale: value,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const FinanceQuickEntryScreen(),
            ),
          ),
        ),
      );
      await _flush(tester);
      await _enterAmount(tester, ',');
      final container = ProviderScope.containerOf(
        tester.element(find.byType(FinanceQuickEntryScreen)),
        listen: false,
      );
      symbol = '€';
      container.invalidate(currencySymbolProvider);
      locale.value = const Locale('en');
      await _flush(tester);
      expect(find.text('€'), findsOneWidget);
      expect(find.text('45'), findsOneWidget);
      expect(find.text('.67'), findsOneWidget);
      expect(find.text(',67'), findsNothing);
      await _tapKey(tester, '⌫');
      await _tapKey(tester, '8');
      expect(find.text('.68'), findsOneWidget);
    },
  );

  testWidgets(
    'pending save blocks duplicate writes and submitted-draft edits',
    (tester) async {
      _configureView(tester);
      final pending = Completer<void>();
      final hive = <DailyFinanceEntry>[];
      final drift = <FinanceTransaction>[];
      await _pumpQuickEntry(
        tester,
        locale: 'tr',
        symbol: r'$',
        service: FinanceEntryService((entry) async {
          hive.add(entry);
          await pending.future;
        }, (tx) async => drift.add(tx)),
      );
      await _enterAmount(tester, ',');
      await tester.tap(find.text('İşlemi kaydet'));
      await tester.pump();
      await tester.tap(find.text('İşlemi kaydet'));
      await _tapKey(tester, '⌫');
      expect(hive, hasLength(1));
      expect(find.text(',67'), findsOneWidget);
      pending.complete();
      await _flush(tester);
      expect(drift, hasLength(1));
      expect(drift.single.amount, 45.67);
      expect(find.text('Finance hub'), findsOneWidget);
    },
  );

  for (final locale in ['en', 'tr']) {
    testWidgets(
      '$locale writer failure preserves draft without claiming success',
      (tester) async {
        _configureView(tester);
        var hiveCalls = 0;
        var driftCalls = 0;
        await _pumpQuickEntry(
          tester,
          locale: locale,
          symbol: r'$',
          service: FinanceEntryService(
            (_) async {
              hiveCalls++;
            },
            (_) async {
              driftCalls++;
              throw StateError('write failed');
            },
          ),
        );
        final separator = locale == 'tr' ? ',' : '.';
        await _enterAmount(tester, separator);
        final l10n = AppLocalizations.of(
          tester.element(find.byType(FinanceQuickEntryScreen)),
        )!;
        await tester.tap(find.text(l10n.financeQuickSaveButton));
        await _flush(tester);
        expect(find.text('45'), findsOneWidget);
        expect(find.text('${separator}67'), findsOneWidget);
        expect(find.text(l10n.genericError), findsOneWidget);
        expect(find.text(l10n.todaySaved), findsNothing);
        expect(find.text('Finance hub'), findsNothing);
        expect(hiveCalls, 1);
        expect(driftCalls, 1);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
