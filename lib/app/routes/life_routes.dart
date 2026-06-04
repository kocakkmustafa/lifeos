import 'package:go_router/go_router.dart';
import 'package:lifeos/features/life/life_dashboard_screen.dart';
import 'package:lifeos/features/insights/insights_page.dart';
import 'package:lifeos/features/paywall/paywall_sheet.dart';
import 'package:lifeos/features/brain/presentation/domain_content_screen.dart';
import 'package:lifeos/features/life/screens/goal_setting_screen.dart';
import 'package:lifeos/features/vehicle/vehicle_screen.dart';
import 'package:lifeos/features/z_raporu/z_raporu_screen.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/features/life/screens/breathing_screen.dart';
import 'package:lifeos/features/templates/universal_template_screen.dart';
import 'package:lifeos/features/life/presentation/screens/habits_screen.dart';
import 'package:lifeos/features/life/screens/lifestyle_activities_screen.dart';
import 'package:lifeos/features/life/presentation/screens/quarterly_plan_screen.dart';
import 'package:lifeos/features/life/screens/gratitude_journal_screen.dart';
import 'package:lifeos/features/life/screens/meditation_programs_screen.dart';
import 'package:lifeos/features/life/screens/character_detail_screen.dart';
import 'package:lifeos/features/life/screens/vision_detail_screen.dart';
import 'package:lifeos/features/life/screens/freedom_simulator_screen.dart';
import 'package:lifeos/features/life/screens/project_detail_screen.dart';
import 'package:lifeos/features/life/models/life_models.dart';
import 'package:lifeos/features/today/presentation/screens/lifestyle_journal_screen.dart';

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
        child: DomainContentScreen(
            title: 'Günlük Özet',
            items: [],
            emptyMessage: 'Bugünün özeti birikince burada belirir.')),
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
      builder: (_, __) => const BrainInsightsScreen(asTab: true)),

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

  // ── Character ────────────────────────────────────
  GoRoute(
    path: '/life/character',
    builder: (_, __) => CharacterDetailScreen(
      trait: CharacterTrait(
        id: 'overview',
        name: 'Sabır',
        description: 'Karakter özellikleri ve uzun-vade alışkanlık eşleşmesi.',
        currentLevel: 8,
        targetLevel: 10,
      ),
    ),
  ),

  // ── Vision ───────────────────────────────────────
  GoRoute(
    path: '/life/vision',
    builder: (_, __) => LifeVision(
      id: 'default-10yr',
      timeframe: VisionTimeframe.year10,
    ).let((v) => VisionDetailScreen(vision: v)),
  ),

  // ── Freedom Simulator ────────────────────────────
  GoRoute(
    path: '/life/freedom',
    builder: (_, __) => FreedomSimulatorScreen(
      freedomScore: LifeMetric(label: 'Özgürlük Skoru', value: 64, trend: 2.4),
      currentRunway: 18,
    ),
  ),

  // ── Project detail ───────────────────────────────
  GoRoute(
    path: '/life/project',
    builder: (_, __) => ProjectDetailScreen(
      project: LifeProject(
        id: 'default',
        title: 'Acil fon · 6 ay gider',
        category: ProjectCategory.financial,
        progress: 0.72,
        milestones: const ['₺50k', '₺100k', '₺162k', '₺225k'],
      ),
    ),
  ),

  // ── Lifestyle journal ────────────────────────────
  GoRoute(
      path: '/life/lifestyle-journal',
      builder: (_, __) => const LifestyleJournalScreen()),
];

/// Tiny helper to inline-build screens that need a constructed model.
extension _Let<T> on T {
  R let<R>(R Function(T) f) => f(this);
}

