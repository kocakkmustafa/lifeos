import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/auth_screen.dart';
import '../features/debug/mvp_gate_screen.dart';
import '../features/today/today_screen.dart';
import '../features/weekly/weekly_screen.dart';
import '../features/monthly/monthly_screen.dart';
import '../features/log_edit/log_edit_screen.dart';
import '../features/categories/archived_categories_screen.dart';
import '../features/health_logs/health_logs_screen.dart';
import '../features/backup_restore/backup_restore_screen.dart';
import '../features/quick_add/quick_add_screen.dart';
import '../features/search/search_screen.dart';
import '../features/archive_center/archive_center_screen.dart';
import '../features/export/export_screen.dart';
import '../features/privacy/privacy_data_screen.dart';
import '../features/diagnostics/diagnostics_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../core/storage/hive_service.dart';
import '../features/workouts/workouts_screen.dart';
import '../features/nutrition/nutrition_screen.dart';
import '../features/finance/finance_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/settings/settings_state.dart';

import '../features/trackers/trackers_screen.dart';
import '../features/trackers/tracker_detail_screen.dart';
import '../app/shell/app_shell.dart';
import '../features/health/health_screen.dart';
import '../features/health/water_screen.dart';
import '../features/health/screens/fitness_detail_screen.dart';
import '../features/health/screens/diet_detail_screen.dart';
import '../features/health/screens/biology_detail_screen.dart';
import '../features/health/screens/medication_detail_screen.dart';
import '../features/health/models/health_score_models.dart';
import '../features/health/screens/health_score_detail_screen.dart';
import '../features/finance/screens/finance_dashboard_screen.dart';
import '../features/finance/screens/portfolio_screen.dart';
import '../features/finance/screens/budget_screen.dart';
import '../features/finance/screens/goals_screen.dart';
import '../features/finance/screens/news_feed_screen.dart';
import '../features/education/education_screen.dart';
import '../features/life/life_screen.dart';
import '../features/life/life_screen.dart';
import '../features/journal/journal_screen.dart';
import '../features/insights/insights_page.dart';
import '../features/domains/domain_module_screen.dart';
import '../features/domains/domain_module_screen.dart';
import '../features/paywall/paywall_sheet.dart';
import '../features/calendar/calendar_page.dart';


final router = GoRouter(
  initialLocation: '/home',
  redirect: (context, state) {
    final completed = HiveService.readOnboardingCompleted();
    final isOnboarding = state.uri.path == '/onboarding';
    if (!completed && !isOnboarding) return '/onboarding';
    if (completed && isOnboarding) return '/home';
    return null;
  },
  routes: [
    GoRoute(
      path: '/',
      redirect: (_, __) => '/home',
    ),
    GoRoute(
      path: '/auth',
      builder: (_, __) => const AuthScreen(),
    ),
    GoRoute(
      path: '/home',
      builder: (_, __) => const AppShell(tab: AppTab.home),
    ),
    GoRoute(
      path: '/today',
      builder: (_, __) => const AppShell(tab: AppTab.today),
    ),
    GoRoute(path: '/weekly', builder: (_, __) => const WeeklyScreen()),
    GoRoute(path: '/monthly', builder: (_, __) => const MonthlyScreen()),
    GoRoute(
      path: '/settings/health-logs',
      builder: (_, __) => const HealthLogsScreen(),
    ),
    GoRoute(
      path: '/settings/backup',
      builder: (_, __) => const BackupRestoreScreen(),
    ),
    GoRoute(
      path: '/settings/export',
      builder: (_, __) => const ExportScreen(),
    ),
    GoRoute(
      path: '/quick-add',
      builder: (_, __) => const QuickAddScreen(),
    ),
    GoRoute(
      path: '/search',
      builder: (_, __) => const SearchScreen(),
    ),
    GoRoute(
      path: '/settings/archive-center',
      builder: (_, __) => const ArchiveCenterScreen(),
    ),
    GoRoute(
      path: '/settings/privacy',
      builder: (_, __) => const PrivacyDataScreen(),
    ),
    GoRoute(
      path: '/settings/diagnostics',
      builder: (_, __) => const DiagnosticsScreen(),
    ),
    GoRoute(path: '/health', builder: (_, __) => const HealthScreen()),
    GoRoute(path: '/health/workout', builder: (_, __) => const FitnessDetailScreen()),
    GoRoute(path: '/health/nutrition', builder: (_, __) => const DietDetailScreen()),
    GoRoute(path: '/health/biology', builder: (_, __) => const BiologyDetailScreen()),
    GoRoute(path: '/health/medications', builder: (_, __) => const MedicationDetailScreen()),
    GoRoute(
      path: '/health/score-detail',
      builder: (context, state) {
        final result = state.extra as HealthScoreResult?;
        return HealthScoreDetailScreen(scoreResult: result);
      },
    ),
    GoRoute(
      path: '/finance',
      builder: (_, __) => const PremiumGate(
        domain: 'Finance',
        child: FinanceDashboardScreen(),
      ),
    ),
    GoRoute(
      path: '/finance/portfolio',
      builder: (_, __) => const PremiumGate(
        domain: 'Finance',
        child: PortfolioScreen(),
      ),
    ),
    GoRoute(
      path: '/finance/budget',
      builder: (_, __) => const PremiumGate(
        domain: 'Finance',
        child: BudgetScreen(),
      ),
    ),
    GoRoute(
      path: '/finance/goals',
      builder: (_, __) => const PremiumGate(
        domain: 'Finance',
        child: GoalsScreen(),
      ),
    ),
    GoRoute(
      path: '/finance/news',
      builder: (_, __) => const PremiumGate(
        domain: 'Finance',
        child: NewsFeedScreen(),
      ),
    ),
    GoRoute(
      path: '/education',
      builder: (_, __) => const PremiumGate(
        domain: 'Education',
        child: EducationScreen(),
      ),
    ),
    GoRoute(
      path: '/education/courses',
      builder: (_, __) => const PremiumGate(
        domain: 'Education',
        child: DomainModuleScreen(title: 'Courses'),
      ),
    ),
    GoRoute(
      path: '/education/books',
      builder: (_, __) => const PremiumGate(
        domain: 'Education',
        child: DomainModuleScreen(title: 'Books'),
      ),
    ),
    GoRoute(
      path: '/education/habits',
      builder: (_, __) => const PremiumGate(
        domain: 'Education',
        child: DomainModuleScreen(title: 'Habits'),
      ),
    ),
    GoRoute(
      path: '/education/goals',
      builder: (_, __) => const PremiumGate(
        domain: 'Education',
        child: DomainModuleScreen(title: 'Goals'),
      ),
    ),
    GoRoute(
      path: '/life',
      builder: (_, __) => const PremiumGate(
        domain: 'Life',
        child: LifeScreen(),
      ),
    ),
    GoRoute(
      path: '/life/journal',
      builder: (_, __) => const JournalScreen(),
    ),
    GoRoute(
      path: '/life/daily-summary',
      builder: (_, __) => const PremiumGate(
        domain: 'Life',
        child: DomainModuleScreen(title: 'Daily Summary'),
      ),
    ),
    GoRoute(
      path: '/life/insights',
      builder: (_, __) => const InsightsPage(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (_, __) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/archive',
      builder: (_, __) => const CalendarPage(),
    ),

    GoRoute(
      path: '/categories/archived',
      builder: (_, __) => const ArchivedCategoriesScreen(),
    ),
    GoRoute(
      path: '/log/edit',
      builder: (context, state) {
        final date = state.uri.queryParameters['date'];
        if (date == null || date.isEmpty) {
          return const Scaffold(
            body: Center(child: Text('Missing date parameter')),
          );
        }
        return LogEditScreen(dateKey: date);
      },
    ),
    GoRoute(path: '/trackers', builder: (_, __) => const TrackersScreen()),
    GoRoute(
      path: '/trackers/:id',
      builder: (context, state) {
        final id = state.pathParameters['id'];
        if (id == null || id.isEmpty) {
          return const Scaffold(
            body: Center(child: Text('Missing tracker id')),
          );
        }
        return TrackerDetailScreen(trackerId: id);
      },
    ),
    GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
    GoRoute(
      path: '/settings/identity',
      builder: (_, __) => const OnboardingScreen(),
    ),
    if (kDebugMode)
      GoRoute(
        path: '/debug/mvp-gate',
        builder: (_, __) => const MvpGateScreen(),
      ),
  ],
);
