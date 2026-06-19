import 'package:go_router/go_router.dart';
import 'package:lifeos/features/finance/finance_screen.dart';
import 'package:lifeos/features/finance/screens/portfolio_screen.dart';
import 'package:lifeos/features/finance/screens/budget_screen.dart';
import 'package:lifeos/features/finance/screens/goals_screen.dart';
import 'package:lifeos/features/finance/presentation/screens/finance_entry_screen.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/screens/finance_quick_entry_screen.dart';
import 'package:lifeos/features/finance/screens/subscriptions_screen.dart';

final List<RouteBase> financeRoutes = [
  GoRoute(
    path: '/finance',
    builder: (_, _) => const FinanceScreen(),
  ),
  GoRoute(path: '/finance-dashboard', redirect: (_, _) => '/finance'),
  GoRoute(
    path: '/finance/portfolio',
    builder: (_, _) => const PortfolioScreen(),
  ),
  GoRoute(
    path: '/finance/budget',
    builder: (_, _) => const BudgetScreen(),
  ),
  GoRoute(
    path: '/finance/goals',
    builder: (_, _) => const GoalsScreen(),
  ),

  // ── Today > Finance front screens ──────────────────────
  GoRoute(
    path: '/today/finance/income',
    builder: (_, _) =>
        const FinanceEntryScreen(entryType: FinanceEntryType.income),
  ),
  GoRoute(
    path: '/today/finance/expense',
    builder: (_, _) =>
        const FinanceEntryScreen(entryType: FinanceEntryType.expense),
  ),
  GoRoute(
    path: '/today/finance/savings',
    builder: (_, _) =>
        const FinanceEntryScreen(entryType: FinanceEntryType.savings),
  ),

  // ── Finance Quick Entry & Subscriptions ────────────
  GoRoute(
      path: '/finance/quick-entry',
      builder: (_, _) => const FinanceQuickEntryScreen()),
  GoRoute(
      path: '/finance/subscriptions',
      builder: (_, _) => const SubscriptionsScreen()),
];
