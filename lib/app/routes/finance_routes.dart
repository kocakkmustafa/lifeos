import 'package:go_router/go_router.dart';
import 'package:lifeos/core/config/runtime_flags.dart';
import 'package:lifeos/features/finance/finance_screen.dart';
import 'package:lifeos/features/finance/finance_transactions_screen.dart';
import 'package:lifeos/features/finance/screens/portfolio_screen.dart';
import 'package:lifeos/features/finance/screens/budget_screen.dart';
import 'package:lifeos/features/finance/screens/goals_screen.dart';
import 'package:lifeos/features/finance/screens/finance_quick_entry_screen.dart';
import 'package:lifeos/features/finance/screens/cashflow_scenario_screen.dart';
import 'package:lifeos/features/finance/screens/subscriptions_screen.dart';

final List<RouteBase> financeRoutes = buildFinanceRoutes();

/// [cashflowForecastEnabled] kapalıyken (varsayılan) `/finance/forecast`
/// tanımsızdır (404 ekranı); testte bayrak parametreyle verilir.
List<RouteBase> buildFinanceRoutes({
  bool cashflowForecastEnabled = kCashflowForecast,
}) => [
  GoRoute(path: '/finance', builder: (_, _) => const FinanceScreen()),
  GoRoute(path: '/finance-dashboard', redirect: (_, _) => '/finance'),
  GoRoute(
    path: '/finance/portfolio',
    builder: (_, _) => const PortfolioScreen(),
  ),
  GoRoute(path: '/finance/budget', builder: (_, _) => const BudgetScreen()),
  GoRoute(path: '/finance/goals', builder: (_, _) => const GoalsScreen()),
  // L2-080: the chat's answer to a correction leads here.
  GoRoute(
    path: '/finance/transactions',
    builder: (_, _) => const FinanceTransactionsScreen(),
  ),

  // v2 L-021 triyajı (onay 2026-07-25) — SİLİNDİ.
  // `/today/finance/{income,expense,savings}` üç rota TEK ekrana
  // (`FinanceEntryScreen`) bakıyordu ve ÜÇÜ DE öksüzdü: hiçbir UI kaynağı
  // yoktu. Canlı yol `/finance/quick-entry` (L-020'de Today çipine bağlandı).
  // ── Finance Quick Entry & Subscriptions ────────────
  GoRoute(
    path: '/finance/quick-entry',
    builder: (_, _) => const FinanceQuickEntryScreen(),
  ),
  GoRoute(
    path: '/finance/subscriptions',
    builder: (_, _) => const SubscriptionsScreen(),
  ),
  if (cashflowForecastEnabled)
    GoRoute(
      path: '/finance/forecast',
      builder: (_, _) => const CashflowScenarioScreen(),
    ),
];
