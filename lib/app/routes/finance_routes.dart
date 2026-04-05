import 'package:go_router/go_router.dart';
import 'package:lifeos/features/finance/screens/finance_dashboard_screen.dart';
import 'package:lifeos/features/finance/screens/portfolio_screen.dart';
import 'package:lifeos/features/finance/screens/budget_screen.dart';
import 'package:lifeos/features/finance/screens/goals_screen.dart';
import 'package:lifeos/features/finance/screens/news_feed_screen.dart';
import 'package:lifeos/features/paywall/paywall_sheet.dart';
import 'package:lifeos/features/finance/presentation/screens/finance_entry_screen.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/screens/finance_quick_entry_screen.dart';
import 'package:lifeos/features/finance/screens/subscriptions_screen.dart';

final List<RouteBase> financeRoutes = [
  GoRoute(
    path: '/finance',
    builder: (_, __) => const PremiumGate(
        domain: 'Finance', child: FinanceDashboardScreen()),
  ),
  GoRoute(path: '/finance-dashboard', redirect: (_, __) => '/finance'),
  GoRoute(
    path: '/finance/portfolio',
    builder: (_, __) =>
        const PremiumGate(domain: 'Finance', child: PortfolioScreen()),
  ),
  GoRoute(
    path: '/finance/budget',
    builder: (_, __) =>
        const PremiumGate(domain: 'Finance', child: BudgetScreen()),
  ),
  GoRoute(
    path: '/finance/goals',
    builder: (_, __) =>
        const PremiumGate(domain: 'Finance', child: GoalsScreen()),
  ),
  GoRoute(
    path: '/finance/news',
    builder: (_, __) =>
        const PremiumGate(domain: 'Finance', child: NewsFeedScreen()),
  ),

  // ── Today > Finance front screens ──────────────────────
  GoRoute(
    path: '/today/finance/income',
    builder: (_, __) =>
        const FinanceEntryScreen(entryType: FinanceEntryType.income),
  ),
  GoRoute(
    path: '/today/finance/expense',
    builder: (_, __) =>
        const FinanceEntryScreen(entryType: FinanceEntryType.expense),
  ),
  GoRoute(
    path: '/today/finance/savings',
    builder: (_, __) =>
        const FinanceEntryScreen(entryType: FinanceEntryType.savings),
  ),

  // ── Finance Quick Entry & Subscriptions ────────────
  GoRoute(
      path: '/finance/quick-entry',
      builder: (_, __) => const FinanceQuickEntryScreen()),
  GoRoute(
      path: '/finance/subscriptions',
      builder: (_, __) => const SubscriptionsScreen()),
];
