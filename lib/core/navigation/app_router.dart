import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/ai_coach/presentation/screens/chat_screen.dart';
import '../../features/alter_ego/presentation/screens/alter_ego_screen.dart';
import '../../features/analytics/presentation/screens/analytics_hub_screen.dart';
import '../../features/correlation/presentation/screens/insights_screen.dart';
import '../../features/custom_metrics/presentation/screens/custom_metric_screen.dart';
import '../../features/decisions/presentation/screens/decisions_screen.dart';
import '../../features/education/presentation/screens/education_dashboard_screen.dart';
import '../../features/energy/presentation/screens/energy_budget_screen.dart';
import '../../features/finance/presentation/screens/finance_dashboard_screen.dart';
import '../../features/goals/presentation/screens/goals_screen.dart';
import '../../features/habits/presentation/screens/habits_screen.dart';
import '../../features/health/presentation/screens/health_hub_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/journal/presentation/screens/journal_screen.dart';
import '../../features/life/presentation/screens/life_dashboard_screen.dart';
import '../../features/life_score/presentation/screens/life_score_screen.dart';
import '../../features/location/presentation/screens/location_setup_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/persona/presentation/screens/persona_screen.dart';
import '../../features/predictive/presentation/screens/predictive_screen.dart';
import '../../features/premium/presentation/screens/paywall_screen.dart';
import '../../features/routines/presentation/screens/routine_list_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/shadow/presentation/screens/shadow_screen.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';
import '../../features/today/presentation/screens/today_screen.dart';
import '../../features/vault/presentation/screens/vault_screen.dart';
import 'main_scaffold.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, _) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (_, _) => const OnboardingScreen(),
      ),
      // ── Main Shell ──
      ShellRoute(
        builder: (_, state, child) => MainScaffold(child: child),
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (_, _) => const NoTransitionPage(
              child: HomeScreen(),
            ),
          ),
          GoRoute(
            path: '/today',
            pageBuilder: (_, _) => const NoTransitionPage(
              child: TodayScreen(),
            ),
          ),
          GoRoute(
            path: '/journal',
            pageBuilder: (_, _) => const NoTransitionPage(
              child: JournalScreen(),
            ),
          ),
          GoRoute(
            path: '/analytics',
            pageBuilder: (_, _) => const NoTransitionPage(
              child: AnalyticsHubScreen(),
            ),
          ),
          GoRoute(
            path: '/settings',
            pageBuilder: (_, _) => const NoTransitionPage(
              child: SettingsScreen(),
            ),
          ),
        ],
      ),
      // ── Feature Routes ──
      GoRoute(path: '/health', builder: (_, _) => const HealthHubScreen()),
      GoRoute(path: '/finance', builder: (_, _) => const FinanceDashboardScreen()),
      GoRoute(path: '/education', builder: (_, _) => const EducationDashboardScreen()),
      GoRoute(path: '/life', builder: (_, _) => const LifeDashboardScreen()),
      GoRoute(path: '/habits', builder: (_, _) => const HabitsScreen()),
      GoRoute(path: '/goals', builder: (_, _) => const GoalsScreen()),
      GoRoute(path: '/routines', builder: (_, _) => const RoutineListScreen()),
      GoRoute(path: '/ai-coach', builder: (_, _) => const ChatScreen()),
      GoRoute(path: '/life-score', builder: (_, _) => const LifeScoreScreen()),
      GoRoute(path: '/insights', builder: (_, _) => const InsightsScreen()),
      GoRoute(path: '/predictive', builder: (_, _) => const PredictiveScreen()),
      GoRoute(path: '/vault', builder: (_, _) => const VaultScreen()),
      GoRoute(path: '/custom-metrics', builder: (_, _) => const CustomMetricScreen()),
      GoRoute(path: '/location-setup', builder: (_, _) => const LocationSetupScreen()),
      GoRoute(path: '/energy-budget', builder: (_, _) => const EnergyBudgetScreen()),
      GoRoute(path: '/alter-ego', builder: (_, _) => const AlterEgoScreen()),
      GoRoute(path: '/decisions', builder: (_, _) => const DecisionsScreen()),
      GoRoute(path: '/shadow', builder: (_, _) => const ShadowScreen()),
      GoRoute(path: '/persona', builder: (_, _) => const PersonaScreen()),
      GoRoute(path: '/premium', builder: (_, _) => const PaywallScreen()),
    ],
  );
});
