import 'package:go_router/go_router.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/ui/screens/ai_companion/ai_companion_screen.dart';
import 'package:lifeos/ui/screens/analytics/analytics_screen.dart';
import 'package:lifeos/ui/screens/auth/auth_screen.dart';
import 'package:lifeos/ui/screens/education/education_screen.dart';
import 'package:lifeos/ui/screens/finance/finance_screen.dart';
import 'package:lifeos/ui/screens/health/health_screen.dart';
import 'package:lifeos/ui/screens/home/home_screen.dart';
import 'package:lifeos/ui/screens/journal/journal_screen.dart';
import 'package:lifeos/ui/screens/life/life_screen.dart';
import 'package:lifeos/ui/screens/onboarding/onboarding_screen.dart';
import 'package:lifeos/ui/screens/settings/settings_screen.dart';
import 'package:lifeos/ui/screens/today/today_screen.dart';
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
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', redirect: (_, __) => '/today'),
      GoRoute(path: '/auth', builder: (_, __) => const AuthScreen()),
      GoRoute(
          path: '/onboarding',
          builder: (_, __) => const OnboardingScreen()),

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
            ],
          ),

          // ── Branch 1 · Alanlar (Home + 5 domain) ────────────────────────
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (_, __) => const HomeScreen(),
                routes: [
                  GoRoute(
                      path: 'health',
                      builder: (_, __) => const HealthScreen()),
                  GoRoute(
                      path: 'finance',
                      builder: (_, __) => const FinanceScreen()),
                  GoRoute(
                      path: 'education',
                      builder: (_, __) => const EducationScreen()),
                  GoRoute(
                      path: 'life',
                      builder: (_, __) => const LifeScreen()),
                  GoRoute(
                      path: 'vehicle',
                      builder: (_, __) => const VehicleScreen()),
                ],
              ),
              GoRoute(
                  path: '/health', builder: (_, __) => const HealthScreen()),
              GoRoute(
                  path: '/finance',
                  builder: (_, __) => const FinanceScreen()),
              GoRoute(
                  path: '/education',
                  builder: (_, __) => const EducationScreen()),
              GoRoute(
                  path: '/life-dashboard',
                  builder: (_, __) => const LifeScreen()),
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
            ],
          ),

          // ── Branch 3 · Ben ──────────────────────────────────────────────
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (_, __) => const SettingsScreen(),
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
