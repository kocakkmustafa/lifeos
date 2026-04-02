import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/auth/auth_screen.dart';
import 'package:lifeos/features/today/today_screen.dart';
import 'package:lifeos/features/weekly/weekly_screen.dart';
import 'package:lifeos/features/monthly/monthly_screen.dart';
import 'package:lifeos/features/log_edit/log_edit_screen.dart';
import 'package:lifeos/features/categories/archived_categories_screen.dart';
import 'package:lifeos/features/health_logs/health_logs_screen.dart';
import 'package:lifeos/features/backup_restore/backup_restore_screen.dart';
import 'package:lifeos/features/quick_add/quick_add_screen.dart';
import 'package:lifeos/features/search/search_screen.dart';
import 'package:lifeos/features/archive_center/archive_center_screen.dart';
import 'package:lifeos/features/export/export_screen.dart';
import 'package:lifeos/features/privacy/privacy_data_screen.dart';
import 'package:lifeos/features/diagnostics/diagnostics_screen.dart';
import 'package:lifeos/features/onboarding/onboarding_screen.dart';
import 'package:lifeos/features/onboarding/presentation/screens/education_onboarding_flow.dart';
import 'package:lifeos/features/onboarding/presentation/screens/finance_onboarding_flow.dart';
import 'package:lifeos/features/onboarding/presentation/screens/life_onboarding_flow.dart';
import 'package:lifeos/features/onboarding/presentation/screens/health_onboarding_flow.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/settings/settings_screen.dart';

import 'package:lifeos/features/trackers/trackers_screen.dart';
import 'package:lifeos/features/trackers/tracker_detail_screen.dart';
import 'package:lifeos/app/shell/app_shell.dart';
import 'package:lifeos/features/home/home_screen.dart';
import 'package:lifeos/features/health/health_screen.dart';
import 'package:lifeos/features/health/screens/fitness_detail_screen.dart';
import 'package:lifeos/features/health/screens/diet_detail_screen.dart';
import 'package:lifeos/features/health/screens/biology_detail_screen.dart';
import 'package:lifeos/features/health/screens/medication_detail_screen.dart';
import 'package:lifeos/features/health/models/health_score_models.dart';
import 'package:lifeos/features/health/screens/health_score_detail_screen.dart';
import 'package:lifeos/features/finance/screens/finance_dashboard_screen.dart';
import 'package:lifeos/features/finance/screens/portfolio_screen.dart';
import 'package:lifeos/features/finance/screens/budget_screen.dart';
import 'package:lifeos/features/finance/screens/goals_screen.dart';
import 'package:lifeos/features/finance/screens/news_feed_screen.dart';
import 'package:lifeos/features/education/education_screen.dart';
import 'package:lifeos/features/life/life_screen.dart';
import 'package:lifeos/features/journal/journal_screen.dart';
import 'package:lifeos/features/insights/insights_page.dart';
import 'package:lifeos/features/domains/domain_module_screen.dart';
import 'package:lifeos/features/paywall/paywall_sheet.dart';
import 'package:lifeos/features/calendar/calendar_page.dart';
import 'package:lifeos/features/today/presentation/screens/workout_program_screen.dart';
import 'package:lifeos/features/today/presentation/screens/cardio_program_screen.dart';
import 'package:lifeos/features/today/presentation/screens/stretch_program_screen.dart';
import 'package:lifeos/features/today/presentation/screens/diet_front_screen.dart';
import 'package:lifeos/features/today/presentation/screens/hydration_front_screen.dart';
import 'package:lifeos/features/today/presentation/screens/sleep_front_screen.dart';
import 'package:lifeos/features/today/presentation/screens/stress_front_screen.dart';
import 'package:lifeos/features/today/presentation/screens/meds_front_screen.dart';
import 'package:lifeos/features/education/presentation/screens/task_detail_screen.dart';
import 'package:lifeos/features/finance/presentation/screens/finance_entry_screen.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/lifecenter/presentation/screens/lifecenter_screen.dart';
import 'package:lifeos/features/today/presentation/screens/ai_journal_entry_screen.dart';
import 'package:lifeos/features/vehicle/vehicle_screen.dart';
import 'package:lifeos/features/z_raporu/z_raporu_screen.dart';
import 'package:lifeos/features/insights/cross_domain_insights_screen.dart';
import 'package:lifeos/features/settings/user_profile_screen.dart';
import 'package:lifeos/features/life/screens/goal_setting_screen.dart';
import 'package:lifeos/features/health/screens/body_measurements_screen.dart';
import 'package:lifeos/features/health/screens/vitals_entry_screen.dart';
import 'package:lifeos/features/today/presentation/screens/mood_tracker_screen.dart';
import 'package:lifeos/features/routines/routine_templates_screen.dart';
import 'package:lifeos/features/finance/screens/finance_quick_entry_screen.dart';
import 'package:lifeos/features/finance/screens/subscriptions_screen.dart';

final router = GoRouter(
  initialLocation: '/home',
  redirect: (context, state) {
    final path = state.uri.path;

    // 1. ALLOW-LIST: never redirect these paths
    if (path == '/auth') return null;

    // 2. Read fast cache (synchronous — Hive)
    final completed = HiveService.readOnboardingCompleted();
    final isOnboarding =
        path == '/onboarding' || path.startsWith('/onboarding/');

    // 3. If completed → block auto-open of /onboarding root
    //    BUT allow /onboarding/* sub-routes for "Update Setup" (edit mode)
    if (completed && path == '/onboarding') return '/home';

    // 4. If NOT completed → check exit mode
    if (!completed) {
      final exitMode = HiveService.readOnboardingExitMode();

      if (exitMode == 'finish_later') {
        // Don't auto-open. User chose to defer.
        // Banner will be shown on /home and /today.
        return null;
      }

      // exitMode == 'none' → either first launch or mid-flow crash
      if (!isOnboarding) return '/onboarding';
    }

    // 5. Default: no redirect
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
      path: '/onboarding',
      builder: (_, __) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/onboarding/education',
      builder: (_, __) => const EducationOnboardingFlow(),
    ),
    GoRoute(
      path: '/onboarding/finance',
      builder: (_, __) => const FinanceOnboardingFlow(),
    ),
    GoRoute(
      path: '/onboarding/life',
      builder: (_, __) => const LifeOnboardingFlow(),
    ),
    GoRoute(
      path: '/onboarding/health',
      builder: (_, __) => const HealthOnboardingFlow(),
    ),

    // ── Shell Route: persistent bottom bar on all screens ──────
    ShellRoute(
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        // ── Main tabs ──────────────────────────────────────────
        GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
        GoRoute(path: '/today', builder: (_, __) => const TodayScreen()),
        GoRoute(path: '/journal', builder: (_, __) => const JournalScreen()),
        GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),

        // ── Today > Health front screens ───────────────────────
        GoRoute(
            path: '/today/health/program/workout',
            builder: (_, __) => const WorkoutProgramScreen()),
        GoRoute(
            path: '/today/health/program/cardio',
            builder: (_, __) => const CardioProgramScreen()),
        GoRoute(
            path: '/today/health/program/stretch',
            builder: (_, __) => const StretchProgramScreen()),
        GoRoute(
            path: '/today/health/diet',
            builder: (_, __) => const DietFrontScreen()),
        GoRoute(
            path: '/today/health/hydration',
            builder: (_, __) => const HydrationFrontScreen()),
        GoRoute(
            path: '/today/health/sleep',
            builder: (_, __) => const SleepFrontScreen()),
        GoRoute(
            path: '/today/health/stress',
            builder: (_, __) => const StressFrontScreen()),
        GoRoute(
            path: '/today/health/meds',
            builder: (_, __) => const MedsFrontScreen()),

        // ── Today > Education front screens ────────────────────
        GoRoute(
          path: '/today/education/task/:id',
          builder: (context, state) {
            final id = state.pathParameters['id'];
            if (id == null || id.isEmpty) {
              return const Scaffold(
                  body: Center(child: Text('Missing task id')));
            }
            return TaskDetailScreen(taskId: id);
          },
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

        // ── Today > Life Center ────────────────────────────────
        GoRoute(
            path: '/today/lifecenter',
            builder: (_, __) => const LifeCenterScreen()),

        // ── Domain dashboards ──────────────────────────────────
        GoRoute(path: '/health', builder: (_, __) => const HealthScreen()),
        GoRoute(path: '/health-dashboard', redirect: (_, __) => '/health'),
        GoRoute(
            path: '/health/workout',
            builder: (_, __) => const FitnessDetailScreen()),
        GoRoute(
            path: '/health/nutrition',
            builder: (_, __) => const DietDetailScreen()),
        GoRoute(
            path: '/health/biology',
            builder: (_, __) => const BiologyDetailScreen()),
        GoRoute(
            path: '/health/medications',
            builder: (_, __) => const MedicationDetailScreen()),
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

        GoRoute(
          path: '/education',
          builder: (_, __) =>
              const PremiumGate(domain: 'Education', child: EducationScreen()),
        ),
        GoRoute(
            path: '/education-dashboard', redirect: (_, __) => '/education'),
        GoRoute(
          path: '/education/courses',
          builder: (_, __) => const PremiumGate(
              domain: 'Education', child: DomainModuleScreen(title: 'Courses')),
        ),
        GoRoute(
          path: '/education/books',
          builder: (_, __) => const PremiumGate(
              domain: 'Education', child: DomainModuleScreen(title: 'Books')),
        ),
        GoRoute(
          path: '/education/habits',
          builder: (_, __) => const PremiumGate(
              domain: 'Education', child: DomainModuleScreen(title: 'Habits')),
        ),
        GoRoute(
          path: '/education/goals',
          builder: (_, __) => const PremiumGate(
              domain: 'Education', child: DomainModuleScreen(title: 'Goals')),
        ),

        // ── Life — canonical route ────────────────────────────
        GoRoute(
          path: '/life-dashboard',
          builder: (_, __) => const LifeScreen(),
        ),
        GoRoute(path: '/life', redirect: (_, __) => '/life-dashboard'),
        GoRoute(path: '/life-center', redirect: (_, __) => '/life-dashboard'),
        GoRoute(
          path: '/life/goals/new',
          builder: (_, __) => const GoalSettingScreen(),
        ),
        GoRoute(
          path: '/life/journal',
          builder: (_, __) => const JournalScreen(),
        ),
        GoRoute(
          path: '/life/daily-summary',
          builder: (_, __) => const PremiumGate(
              domain: 'Life',
              child: DomainModuleScreen(title: 'Daily Summary')),
        ),
        GoRoute(
            path: '/life/insights', builder: (_, __) => const InsightsPage()),

        GoRoute(path: '/archive', builder: (_, __) => const CalendarPage()),
        GoRoute(path: '/weekly', builder: (_, __) => const WeeklyScreen()),
        GoRoute(path: '/monthly', builder: (_, __) => const MonthlyScreen()),

        // ── Settings sub-routes ────────────────────────────────
        GoRoute(
            path: '/settings/profile',
            builder: (_, __) => const UserProfileScreen()),
        GoRoute(
            path: '/settings/identity',
            builder: (_, __) => const OnboardingScreen()),
        GoRoute(
            path: '/settings/health-logs',
            builder: (_, __) => const HealthLogsScreen()),
        GoRoute(
            path: '/settings/backup',
            builder: (_, __) => const BackupRestoreScreen()),
        GoRoute(
            path: '/settings/export', builder: (_, __) => const ExportScreen()),
        GoRoute(
            path: '/settings/archive-center',
            builder: (_, __) => const ArchiveCenterScreen()),
        GoRoute(
            path: '/settings/privacy',
            builder: (_, __) => const PrivacyDataScreen()),
        GoRoute(
            path: '/settings/diagnostics',
            builder: (_, __) => const DiagnosticsScreen()),

        GoRoute(path: '/quick-add', builder: (_, __) => const QuickAddScreen()),
        GoRoute(path: '/search', builder: (_, __) => const SearchScreen()),

        GoRoute(
            path: '/categories/archived',
            builder: (_, __) => const ArchivedCategoriesScreen()),
        GoRoute(
          path: '/log/edit',
          builder: (context, state) {
            final date = state.uri.queryParameters['date'];
            if (date == null || date.isEmpty) {
              return const Scaffold(
                  body: Center(child: Text('Missing date parameter')));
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
                  body: Center(child: Text('Missing tracker id')));
            }
            return TrackerDetailScreen(trackerId: id);
          },
        ),

        // ── AI Journal entry ──────────────────────────────────
        GoRoute(
            path: '/ai-journal',
            builder: (_, __) => const AiJournalEntryScreen()),

        // ── Vehicle ──────────────────────────────────────────
        GoRoute(
            path: '/vehicle',
            builder: (_, __) => const VehicleScreen()),

        // ── AI Companion — redirects to home; floating button is primary entry ──
        GoRoute(
            path: '/ai-companion',
            redirect: (_, __) => '/home'),

        // ── Z-Raporu (Daily Debrief) ────────────────────────
        GoRoute(
            path: '/z-raporu',
            builder: (_, __) => const ZRaporuScreen()),

        // ── Cross-Domain Insights ───────────────────────────
        GoRoute(
            path: '/insights/cross-domain',
            builder: (_, __) => const CrossDomainInsightsScreen()),

        // ── Health data entry ───────────────────────────────
        GoRoute(
            path: '/health/body-measurements',
            builder: (_, __) => const BodyMeasurementsScreen()),
        GoRoute(
            path: '/health/vitals',
            builder: (_, __) => const VitalsEntryScreen()),

        // ── Mood tracker ────────────────────────────────────
        GoRoute(
            path: '/today/mood',
            builder: (_, __) => const MoodTrackerScreen()),

        // ── Routine Templates ──────────────────────────────
        GoRoute(
            path: '/routines/templates',
            builder: (_, __) => const RoutineTemplatesScreen()),

        // ── Finance Quick Entry & Subscriptions ────────────
        GoRoute(
            path: '/finance/quick-entry',
            builder: (_, __) => const FinanceQuickEntryScreen()),
        GoRoute(
            path: '/finance/subscriptions',
            builder: (_, __) => const SubscriptionsScreen()),

      ],
    ),
  ],
);
