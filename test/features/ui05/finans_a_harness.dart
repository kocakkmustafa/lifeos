// LIFE-UI-05 Finans A ortak test yardımcıları: örnek veri, sağlayıcı
// geçersiz kılmaları (gerçek veritabanı açılmaz), yönlendirici.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/data/database/app_database.dart'
    show FinanceTransactionData;
import 'package:lifeos/features/finance/providers/cashflow_scenario_providers.dart';
import 'package:lifeos/features/finance/providers/finance_a_providers.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

export '../ui04/ui04_harness.dart' show expectMinFont;

FinanceTransactionData finTx(
  String id,
  String type,
  double amount, {
  String category = 'Market',
  String note = '',
  String date = '2026-11-18',
}) => FinanceTransactionData(
  id: id,
  ownerRef: 'guest',
  date: date,
  type: type,
  amount: amount,
  category: category,
  note: note,
  createdAt: DateTime(2026, 11, 18, 18, 42),
  updatedAt: DateTime(2026, 11, 18, 18, 42),
);

final sampleTxs = [
  finTx('a', 'expense', 640, note: 'Süpermarket'),
  finTx('b', 'expense', 95, category: 'Yeme-içme', note: 'Kahve'),
  finTx('c', 'income', 38500, category: 'Gelir', date: '2026-11-15'),
];

const sampleSubs = [
  SubscriptionView(
    id: 's1',
    title: 'İnternet',
    amount: 349,
    period: 'monthly',
    category: 'fatura',
    currency: 'TRY',
    nextChargeDate: '2026-11-25',
    kind: 'bill',
  ),
  SubscriptionView(
    id: 's2',
    title: 'Netflix',
    amount: 230,
    period: 'monthly',
    category: 'eğlence',
    currency: 'TRY',
    nextChargeDate: '2026-12-03',
  ),
];

const sampleGoals = [
  GoalView(
    id: 'g1',
    name: 'Acil durum fonu',
    targetAmount: 60000,
    currentAmount: 42000,
    monthlyContribution: 4000,
    currency: 'TRY',
  ),
];

const sampleBudgets = [
  BudgetRow(
    id: 'b1',
    category: 'Market',
    limit: 5000,
    actual: 3120,
    currency: 'TRY',
  ),
  BudgetRow(
    id: 'b2',
    category: 'Giyim',
    limit: 2000,
    actual: 2400,
    currency: 'TRY',
  ),
];

const sampleAssets = [
  AssetView(id: 'x1', assetName: 'Altın', assetType: 'Emtia', value: 46400),
  AssetView(id: 'x2', assetName: 'Hisse fonu', assetType: 'Fon', value: 68000),
];

/// Sağlayıcı geçersiz kılmaları; `null` verilen liste örnek veriyi kullanır.
List<Override> finansAOverrides({
  List<FinanceTransactionData>? txs,
  List<SubscriptionView>? subs,
  List<GoalView>? goals,
  List<BudgetRow>? budgets,
  List<AssetView>? assets,
  List<SubscriptionView> due = const [],
  bool forecast = false,
  String symbol = '₺',
  FinanceMonthSummary? month,
}) {
  final t = txs ?? sampleTxs;
  // "Bugün": örnek veri 2026-11-18'e sabit; testlerin kendi ürettiği kayıtlar
  // gerçek yerel bugünü kullanır (gece 00–03 TRT'de UTC tarihinden ileri).
  final n = DateTime.now();
  final localToday =
      '${n.year.toString().padLeft(4, '0')}-'
      '${n.month.toString().padLeft(2, '0')}-'
      '${n.day.toString().padLeft(2, '0')}';
  return [
    currencySymbolProvider.overrideWith((_) async => symbol),
    cashflowForecastEnabledProvider.overrideWithValue(forecast),
    dueSubscriptionsProvider.overrideWith((_) async => due),
    subscriptionsProvider.overrideWith((_) async => subs ?? sampleSubs),
    goalsProvider.overrideWith((_) async => goals ?? sampleGoals),
    budgetsProvider.overrideWith((_) async => budgets ?? sampleBudgets),
    assetsProvider.overrideWith((_) async => assets ?? sampleAssets),
    netWorthProvider.overrideWith((_) async => 0),
    monthlyIncomeProvider.overrideWith((_) async => 38500),
    budgetMethodologyProvider.overrideWith((_) async => 'flat'),
    weeklyReflectionProvider.overrideWith(
      (_) async =>
          const WeeklyReflectionData(total: 0, topCategory: null, done: true),
    ),
    todayTransactionsProvider.overrideWith(
      (_) async => [
        for (final x in t)
          if (x.date == '2026-11-18' || x.date == localToday) x,
      ],
    ),
    financeMonthTransactionsProvider.overrideWith((ref, month) async => t),
    financeMonthSummaryProvider.overrideWith(
      (ref, _) async =>
          month ??
          const FinanceMonthSummary(
            income: 38500,
            expenseByCategory: {'Market': 3120, 'Yeme-içme': 1460},
            lastDay: 18,
            prevSameDayExpense: 14910,
            prevMonthByCategory: {'Kira': 12000, 'Market': 4820},
            prevSameDayByCategory: {'Market': 2950},
          ),
    ),
    assetDetailProvider.overrideWith(
      (ref, id) async => const AssetDetail(
        id: 'x1',
        name: 'Altın',
        type: 'Emtia',
        quantity: 12,
        avgPrice: 3420,
        hasOverride: true,
        value: 46400,
      ),
    ),
  ];
}

/// Ekranı iki duraklı yönlendiriciyle (`/` ve `/chat`) çizer.
Future<List<String>> pumpFinansA(
  WidgetTester tester,
  Widget screen, {
  List<Override>? overrides,
  String language = 'tr',
  double width = 390,
  double scale = 1,
  Brightness brightness = Brightness.light,
}) async {
  tester.view.physicalSize = Size(width, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final pushed = <String>[];
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => screen),
      GoRoute(
        path: '/chat',
        builder: (_, _) {
          pushed.add('/chat');
          return const Scaffold(body: Text('chat-page'));
        },
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides ?? finansAOverrides(),
      child: MaterialApp.router(
        routerConfig: router,
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAppTheme(brightness: brightness),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            disableAnimations: true,
          ),
          child: child!,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return pushed;
}
