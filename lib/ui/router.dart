import 'package:go_router/go_router.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/ui/screens/advanced/baselines_screen.dart';
import 'package:lifeos/ui/screens/advanced/education_advanced.dart';
import 'package:lifeos/ui/screens/advanced/finance_advanced.dart';
import 'package:lifeos/ui/screens/advanced/life_advanced.dart';
import 'package:lifeos/ui/screens/ai_companion/ai_companion_screen.dart';
import 'package:lifeos/ui/screens/analytics/analytics_screen.dart';
import 'package:lifeos/ui/screens/auth/auth_screen.dart';
import 'package:lifeos/ui/screens/education/education_screen.dart';
import 'package:lifeos/ui/screens/finance/finance_screen.dart';
import 'package:lifeos/ui/screens/health/health_screen.dart';
import 'package:lifeos/ui/screens/health/lab_results/lab_marker_trend_screen.dart';
import 'package:lifeos/ui/screens/health/lab_results/lab_panel_detail_screen.dart';
import 'package:lifeos/ui/screens/health/lab_results/lab_results_screen.dart';
import 'package:lifeos/ui/screens/health/pss10_screen.dart';
import 'package:lifeos/ui/screens/home/home_screen.dart';
import 'package:lifeos/ui/screens/journal/journal_screen.dart';
import 'package:lifeos/ui/screens/library/library_screens.dart';
import 'package:lifeos/ui/screens/life/life_screen.dart';
import 'package:lifeos/ui/screens/onboarding/medical_disclaimer_screen.dart';
import 'package:lifeos/ui/screens/onboarding/onboarding_screen.dart';
import 'package:lifeos/ui/screens/settings/settings_screen.dart';
import 'package:lifeos/ui/screens/settings/settings_subscreens.dart';
import 'package:lifeos/ui/screens/settings/tweaks_screen.dart';
import 'package:lifeos/ui/screens/today/today_screen.dart';
import 'package:lifeos/ui/screens/utility/utility_screens.dart';
import 'package:lifeos/ui/screens/vehicle/vehicle_screen.dart';
import 'package:lifeos/ui/screens/z_raporu/z_raporu_screen.dart';
import 'package:lifeos/ui/shell/app_shell.dart';

/// V2 router. StatefulShellRoute keeps each of the four bottom tabs in its
/// own navigator stack, so jumping between Bugün ↔ Alanlar ↔ İçgörü ↔ Ben
/// preserves history.
GoRouter buildAppRouter() {
  return GoRouter(
    initialLocation: '/today',
    redirect: (context, state) {
      final path = state.uri.path;
      if (!HiveService.isInitialized) return null;
      if (path == '/auth') return null;

      final completed = HiveService.readOnboardingCompleted();
      final isOnboarding =
          path == '/onboarding' || path.startsWith('/onboarding/');

      if (completed && path == '/onboarding') return '/today';
      if (!completed) {
        final exitMode = HiveService.readOnboardingExitMode();
        if (exitMode == 'finish_later') return null;
        if (!isOnboarding) return '/onboarding';
        return null;
      }

      // Onboarding done — gate everything except /disclaimer until the
      // user has acknowledged the current medical/finance disclaimer.
      if (!isMedicalDisclaimerAccepted() && path != '/disclaimer') {
        return '/disclaimer';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', redirect: (_, __) => '/today'),
      GoRoute(path: '/auth', builder: (_, __) => const AuthScreen()),
      GoRoute(
          path: '/onboarding',
          builder: (_, __) => const OnboardingScreen()),
      GoRoute(
          path: '/disclaimer',
          builder: (_, __) => const MedicalDisclaimerScreen()),

      // Stateful shell — 4 tabs, each with its own stack.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          // ── Branch 0 · Bugün ────────────────────────────────────────────
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/today',
                builder: (_, __) => const TodayScreen(),
                routes: [
                  GoRoute(
                      path: 'journal',
                      builder: (_, __) => const JournalScreen()),
                  GoRoute(
                      path: 'ai',
                      builder: (_, __) => const AiCompanionScreen()),
                  GoRoute(
                      path: 'z-raporu',
                      builder: (_, __) => const ZRaporuScreen()),
                ],
              ),
              GoRoute(
                  path: '/journal',
                  builder: (_, __) => const JournalScreen()),
              GoRoute(
                  path: '/ai-companion',
                  builder: (_, __) => const AiCompanionScreen()),
              GoRoute(
                  path: '/z-raporu',
                  builder: (_, __) => const ZRaporuScreen()),
              GoRoute(
                  path: '/trackers',
                  builder: (_, __) => const TrackersScreen()),
            ],
          ),

          // ── Branch 1 · Alanlar (Home + 5 domain) ────────────────────────
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (_, __) => const HomeScreen(),
              ),
              GoRoute(
                  path: '/health',
                  builder: (_, __) => const HealthScreen(),
                  routes: [
                    GoRoute(
                        path: 'stress/pss10',
                        builder: (_, __) => const Pss10Screen()),
                    GoRoute(
                        path: 'programs',
                        builder: (_, __) =>
                            const WorkoutProgramsLibraryScreen()),
                    GoRoute(
                        path: 'exercises',
                        builder: (_, __) => const ExerciseLibraryScreen()),
                    GoRoute(
                        path: 'diet-plans',
                        builder: (_, __) => const DietPlansLibraryScreen()),
                    GoRoute(
                        path: 'meditation',
                        builder: (_, __) => const MeditationLibraryScreen()),
                    GoRoute(
                        path: 'labs',
                        builder: (_, __) => const LabResultsScreen(),
                        routes: [
                          GoRoute(
                            path: 'panel/:id',
                            builder: (_, state) => LabPanelDetailScreen(
                                panelId: state.pathParameters['id']!),
                          ),
                          GoRoute(
                            path: 'marker/:id',
                            builder: (_, state) => LabMarkerTrendScreen(
                                markerId: state.pathParameters['id']!),
                          ),
                        ]),
                  ]),
              GoRoute(
                  path: '/finance',
                  builder: (_, __) => const FinanceScreen(),
                  routes: [
                    GoRoute(
                        path: 'debt',
                        builder: (_, __) => const DebtScreen()),
                    GoRoute(
                        path: 'fire',
                        builder: (_, __) => const FireScreen()),
                    GoRoute(
                        path: 'risk',
                        builder: (_, __) => const RiskScoreScreen()),
                    GoRoute(
                        path: 'budget-rules',
                        builder: (_, __) => const BudgetRulesScreen()),
                    GoRoute(
                        path: 'performance',
                        builder: (_, __) => const PerformanceScreen()),
                    GoRoute(
                        path: 'strategies',
                        builder: (_, __) =>
                            const FinanceStrategiesLibraryScreen()),
                  ]),
              GoRoute(
                  path: '/education',
                  builder: (_, __) => const EducationScreen(),
                  routes: [
                    GoRoute(
                        path: 'flashcards',
                        builder: (_, __) => const FlashcardsScreen()),
                    GoRoute(
                        path: 'gamification',
                        builder: (_, __) => const GamificationScreen()),
                    GoRoute(
                        path: 'growth',
                        builder: (_, __) => const GrowthFeedScreen()),
                    GoRoute(
                        path: 'routines',
                        builder: (_, __) =>
                            const RoutineTemplatesScreen()),
                  ]),
              GoRoute(
                  path: '/life-dashboard',
                  builder: (_, __) => const LifeScreen(),
                  routes: [
                    GoRoute(
                        path: 'quarterly',
                        builder: (_, __) =>
                            const QuarterlyPlannerScreen()),
                    GoRoute(
                        path: 'radar',
                        builder: (_, __) => const LifeRadarScreen()),
                    GoRoute(
                        path: 'freedom',
                        builder: (_, __) =>
                            const FreedomSimulatorScreen()),
                  ]),
              GoRoute(
                  path: '/life',
                  redirect: (_, __) => '/life-dashboard'),
              GoRoute(
                  path: '/vehicle',
                  builder: (_, __) => const VehicleScreen()),
            ],
          ),

          // ── Branch 2 · İçgörü ───────────────────────────────────────────
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/analytics',
                builder: (_, __) => const AnalyticsScreen(),
              ),
              GoRoute(
                  path: '/weekly',
                  builder: (_, __) => const WeeklyDigestScreen()),
              GoRoute(
                  path: '/monthly',
                  builder: (_, __) => const MonthlyDigestScreen()),
              GoRoute(
                  path: '/archive',
                  builder: (_, __) => const ArchiveScreen()),
              GoRoute(
                  path: '/search',
                  builder: (_, __) => const SearchScreen()),
              GoRoute(
                  path: '/baselines',
                  builder: (_, __) =>
                      const PersonalBaselinesScreen()),
            ],
          ),

          // ── Branch 3 · Ben ──────────────────────────────────────────────
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (_, __) => const SettingsScreen(),
                routes: [
                  GoRoute(
                      path: 'profile',
                      builder: (_, __) => const ProfileScreen()),
                  GoRoute(
                      path: 'tweaks',
                      builder: (_, __) => const TweaksScreen()),
                  GoRoute(
                      path: 'backup',
                      builder: (_, __) => const BackupScreen()),
                  GoRoute(
                      path: 'export',
                      builder: (_, __) => const ExportScreen()),
                  GoRoute(
                      path: 'privacy',
                      builder: (_, __) => const PrivacyScreen()),
                  GoRoute(
                      path: 'notifications',
                      builder: (_, __) => const NotificationsScreen()),
                  GoRoute(
                      path: 'diagnostics',
                      builder: (_, __) => const DiagnosticsScreen()),
                  GoRoute(
                      path: 'health-connect',
                      builder: (_, __) => const HealthConnectScreen()),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

/// Top-level router instance. main.dart consumes this directly.
final GoRouter appRouter = buildAppRouter();
