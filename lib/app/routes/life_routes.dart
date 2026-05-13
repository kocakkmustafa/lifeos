import 'package:go_router/go_router.dart';
import 'package:lifeos/features/life/life_dashboard_screen.dart';
import 'package:lifeos/features/insights/insights_page.dart';
import 'package:lifeos/features/paywall/paywall_sheet.dart';
import 'package:lifeos/features/domains/domain_module_screen.dart';
import 'package:lifeos/features/life/screens/goal_setting_screen.dart';
import 'package:lifeos/features/vehicle/vehicle_screen.dart';
import 'package:lifeos/features/z_raporu/z_raporu_screen.dart';
import 'package:lifeos/features/insights/cross_domain_insights_screen.dart';
import 'package:lifeos/features/life/screens/breathing_screen.dart';
import 'package:lifeos/features/templates/universal_template_screen.dart';
import 'package:lifeos/features/life/presentation/screens/habits_screen.dart';
import 'package:lifeos/features/life/screens/lifestyle_activities_screen.dart';
import 'package:lifeos/features/life/presentation/screens/quarterly_plan_screen.dart';
import 'package:lifeos/features/life/screens/gratitude_journal_screen.dart';
import 'package:lifeos/features/life/screens/meditation_programs_screen.dart';

final List<RouteBase> lifeRoutes = [
  // ── Life — canonical route ────────────────────────────
  GoRoute(
    path: '/life-dashboard',
    builder: (_, __) => const LifeDashboardScreen(),
  ),
  GoRoute(path: '/life', redirect: (_, __) => '/life-dashboard'),
  GoRoute(path: '/life-center', redirect: (_, __) => '/life-dashboard'),
  GoRoute(
    path: '/life/goals/new',
    builder: (_, __) => const GoalSettingScreen(),
  ),
  // Journal — redirected to Today; legacy screen removed.
  GoRoute(
    path: '/life/journal',
    redirect: (_, __) => '/today',
  ),
  GoRoute(
    path: '/life/daily-summary',
    builder: (_, __) => const PremiumGate(
        domain: 'Life',
        child: DomainModuleScreen(title: 'Daily Summary')),
  ),
  GoRoute(
      path: '/life/insights', builder: (_, __) => const InsightsPage()),

  // ── Vehicle ──────────────────────────────────────────
  GoRoute(
      path: '/vehicle',
      builder: (_, __) => const VehicleScreen()),

  // ── Z-Raporu (Daily Debrief) ────────────────────────
  GoRoute(
      path: '/z-raporu',
      builder: (_, __) => const ZRaporuScreen()),

  // ── Cross-Domain Insights ───────────────────────────
  GoRoute(
      path: '/insights/cross-domain',
      builder: (_, __) => const CrossDomainInsightsScreen()),

  // ── Breathing ────────────────────────────────────────
  GoRoute(
      path: '/life/breathing',
      builder: (_, __) => const BreathingScreen()),

  // ── Universal template / library browser ────────────
  GoRoute(
      path: '/templates',
      builder: (_, __) => const UniversalTemplateScreen()),

  // ── Habit programs (8 programs, 30/60/90 day) ──────
  GoRoute(
      path: '/life/habits',
      builder: (_, __) => const HabitsScreen()),

  // ── Lifestyle activities ───────────────────────────
  GoRoute(
      path: '/life/lifestyle',
      builder: (_, __) => const LifestyleActivitiesScreen()),

  // ── Quarterly plan ─────────────────────────────────
  GoRoute(
      path: '/life/quarterly-plan',
      builder: (_, __) => const QuarterlyPlanScreen()),

  // ── Gratitude Journal (full screen) ───────────────
  GoRoute(
      path: '/life/gratitude',
      builder: (_, __) => const GratitudeJournalScreen()),

  // ── Meditation Programs (6 programs) ──────────────
  GoRoute(
      path: '/life/meditation',
      builder: (_, __) => const MeditationProgramsScreen()),
];
