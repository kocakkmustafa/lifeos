import 'package:go_router/go_router.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/life/life_dashboard_screen.dart';
import 'package:lifeos/features/brain/presentation/domain_content_screen.dart';
import 'package:lifeos/features/life/screens/goal_setting_screen.dart';
import 'package:lifeos/features/assets/screens/assets_list_screen.dart';
import 'package:lifeos/features/assets/screens/asset_form_screen.dart';
import 'package:lifeos/features/assets/screens/asset_detail_screen.dart';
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
    builder: (_, _) => const LifeDashboardScreen(),
  ),
  GoRoute(path: '/life', redirect: (_, _) => '/life-dashboard'),
  GoRoute(path: '/life-center', redirect: (_, _) => '/life-dashboard'),
  GoRoute(
    path: '/life/goals/new',
    builder: (_, _) => const GoalSettingScreen(),
  ),
  // Journal — redirected to Today; legacy screen removed.
  GoRoute(
    path: '/life/journal',
    redirect: (_, _) => '/today',
  ),
  GoRoute(
    path: '/life/daily-summary',
    builder: (context, _) => DomainContentScreen(
        title: AppLocalizations.of(context)!.lifeDailySummaryTitle,
        items: const [],
        emptyMessage:
            AppLocalizations.of(context)!.brainDomainDailySummaryEmpty),
  ),
  // ── Assets (v2 L5 — vehicle_screen'in yerini alır) ──
  GoRoute(
      path: '/assets',
      builder: (_, _) => const AssetsListScreen()),
  GoRoute(
      path: '/assets/new',
      builder: (_, _) => const AssetFormScreen()),
  GoRoute(
    path: '/assets/:id',
    builder: (context, state) =>
        AssetDetailScreen(id: state.pathParameters['id']!),
  ),
  GoRoute(
    path: '/assets/:id/edit',
    builder: (context, state) =>
        AssetFormScreen(assetId: state.pathParameters['id']!),
  ),
  // Eski `/vehicle` rotası — geriye dönük uyumluluk için yönlendirme.
  GoRoute(path: '/vehicle', redirect: (_, _) => '/assets'),

  // v2 L-021 triyajı — SİLİNDİ. `/z-raporu` → `ZRaporuScreen`, ama ÇALIŞAN
  // Z-Rapor ayrı bir sınıf: `ZReportScreen` @ `/brain/z-report` (Ayarlar +
  // NowCard'dan ulaşılıyor). Bu, eski bir paralel implementasyondu.

  // ── Cross-Domain Insights ───────────────────────────
  GoRoute(
      path: '/insights/cross-domain',
      builder: (_, _) => const BrainInsightsScreen(asTab: true)),

  // ── Breathing ────────────────────────────────────────
  GoRoute(
      path: '/life/breathing',
      builder: (_, _) => const BreathingScreen()),

  // ── Universal template / library browser ────────────
  GoRoute(
      path: '/templates',
      builder: (_, _) => const UniversalTemplateScreen()),

  // ── Habit programs (8 programs, 30/60/90 day) ──────
  GoRoute(
      path: '/life/habits',
      builder: (_, _) => const HabitsScreen()),

  // ── Lifestyle activities ───────────────────────────
  GoRoute(
      path: '/life/lifestyle',
      builder: (_, _) => const LifestyleActivitiesScreen()),

  // ── Quarterly plan ─────────────────────────────────
  GoRoute(
      path: '/life/quarterly-plan',
      builder: (_, _) => const QuarterlyPlanScreen()),

  // ── Gratitude Journal (full screen) ───────────────
  GoRoute(
      path: '/life/gratitude',
      builder: (_, _) => const GratitudeJournalScreen()),

  // ── Meditation Programs (6 programs) ──────────────
  GoRoute(
      path: '/life/meditation',
      builder: (_, _) => const MeditationProgramsScreen()),

  // ── Character ────────────────────────────────────
  GoRoute(
    path: '/life/character',
    builder: (_, _) => CharacterDetailScreen(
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
    builder: (_, _) => LifeVision(
      id: 'default-10yr',
      timeframe: VisionTimeframe.year10,
    ).let((v) => VisionDetailScreen(vision: v)),
  ),

  // ── Freedom Simulator ────────────────────────────
  GoRoute(
    path: '/life/freedom',
    builder: (_, _) => FreedomSimulatorScreen(
      freedomScore: LifeMetric(label: 'Özgürlük Skoru', value: 64, trend: 2.4),
      currentRunway: 18,
    ),
  ),

  // ── Project detail ───────────────────────────────
  // No real project data source yet (deep-link only, no UI navigation).
  // Build an empty project so the screen shows honest EmptyStates instead
  // of fabricated financial milestones (st-03). progress 0 + empty
  // milestones → EmptyState path in ProjectDetailScreen.
  GoRoute(
    path: '/life/project',
    builder: (context, _) => ProjectDetailScreen(
      project: LifeProject(
        id: 'default',
        title: AppLocalizations.of(context)!.lifeHubProjects,
        category: ProjectCategory.other,
      ),
    ),
  ),

  // ── Lifestyle journal ────────────────────────────
  GoRoute(
      path: '/life/lifestyle-journal',
      builder: (_, _) => const LifestyleJournalScreen()),
];

/// Tiny helper to inline-build screens that need a constructed model.
extension _Let<T> on T {
  R let<R>(R Function(T) f) => f(this);
}

