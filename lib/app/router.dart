import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

import 'package:lifeos/features/auth/auth_screen.dart';
import 'package:lifeos/features/auth/reset_password_screen.dart';
import 'package:lifeos/features/today/today_screen.dart';
import 'package:lifeos/features/weekly/weekly_screen.dart';
import 'package:lifeos/features/monthly/monthly_screen.dart';
import 'package:lifeos/features/log_edit/log_edit_screen.dart';
import 'package:lifeos/features/categories/archived_categories_screen.dart';
import 'package:lifeos/features/categories/categories_screen.dart';
import 'package:lifeos/features/categories/category_detail_screen.dart';
import 'package:lifeos/features/quick_add/quick_add_screen.dart';
import 'package:lifeos/features/search/search_screen.dart';
import 'package:lifeos/features/onboarding/onboarding_v2_screen.dart';
import 'package:lifeos/features/onboarding/recommendation_screen.dart';
import 'package:lifeos/features/routines/routine_insights_screen.dart';
import 'package:lifeos/features/templates/screens/template_player_screen.dart';
import 'package:lifeos/features/onboarding/presentation/screens/education_onboarding_flow.dart';
import 'package:lifeos/features/onboarding/presentation/screens/finance_onboarding_flow.dart';
import 'package:lifeos/features/onboarding/presentation/screens/life_onboarding_flow.dart';
import 'package:lifeos/features/onboarding/presentation/screens/health_onboarding_flow.dart';
import 'package:lifeos/core/storage/hive_service.dart';

import 'package:lifeos/features/trackers/trackers_screen.dart';
import 'package:lifeos/features/trackers/tracker_detail_screen.dart';
import 'package:lifeos/app/shell/app_shell.dart';
import 'package:lifeos/features/home/home_screen.dart';
// Legacy journal_screen.dart removed; /journal now redirects to /today.
import 'package:lifeos/features/calendar/calendar_page.dart';
import 'package:lifeos/features/lifecenter/presentation/screens/lifecenter_screen.dart';
import 'package:lifeos/features/today/presentation/screens/ai_journal_entry_screen.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/features/paywall/premium_feature_gate.dart';
import 'package:lifeos/features/today/presentation/screens/mood_tracker_screen.dart';
import 'package:lifeos/features/templates/screens/template_library_screen.dart';
import 'package:lifeos/features/templates/screens/template_preview_screen.dart';
import 'package:lifeos/features/templates/models/preset_template.dart';
import 'package:lifeos/features/legal/legal_screen.dart';
// Legacy analytics_screen.dart removed; /analytics now redirects to /weekly.
import 'package:lifeos/features/onboarding/screens/persona_selection_screen.dart';
import 'package:lifeos/features/onboarding/screens/medical_disclaimer_screen.dart';

// Import route groups
import 'package:lifeos/app/routes/health_routes.dart';
import 'package:lifeos/app/routes/finance_routes.dart';
import 'package:lifeos/app/routes/education_routes.dart';
import 'package:lifeos/app/routes/life_routes.dart';
import 'package:lifeos/app/routes/settings_routes.dart';
import 'package:lifeos/features/routines/smart_routine_builder_screen.dart';
import 'package:lifeos/features/routines/routines_list_screen.dart';
import 'package:lifeos/features/routines/routine_detail_screen.dart';
import 'package:lifeos/features/programs/programs_list_screen.dart';
import 'package:lifeos/features/programs/program_detail_screen.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/features/brain/presentation/brain_settings_screen.dart';
import 'package:lifeos/features/brain/presentation/brain_setup_screen.dart';
import 'package:lifeos/features/brain/presentation/mood_checkin.dart';
import 'package:lifeos/features/brain/presentation/z_report_screen.dart';

final router = GoRouter(
  initialLocation: '/home',
  errorBuilder: (context, state) =>
      _RouteNotFoundScreen(location: state.uri.toString()),
  redirect: (context, state) {
    final path = state.uri.path;

    // 0. If Hive is not yet initialized, skip redirect — BootScreen blocks UI
    if (!HiveService.isInitialized) return null;

    // 1. ALLOW-LIST: never redirect these paths
    if (path == '/auth') return null;
    if (path == '/medical-disclaimer') return null;
    // Password-recovery deep link must always reach its screen — even on a
    // fresh install where disclaimer/onboarding gates would otherwise fire.
    if (path == '/reset-password') return null;

    // 2. Onboarding V2 (Brief A): medical disclaimer ayrı kapı DEĞİL —
    //    V2 ekran 1'e yedirildi; compliance kaydı yine
    //    medicalDisclaimerAccepted flag'iyle tutulur. Kabul edilmediyse
    //    tek akışa yönlendir.
    final disclaimerAccepted = HiveService.readMedicalDisclaimerAccepted();
    final completed = HiveService.readOnboardingCompleted();
    final isOnboarding =
        path == '/onboarding' || path.startsWith('/onboarding/');
    if (!disclaimerAccepted && !isOnboarding) return '/onboarding';

    // 4. If completed → block auto-open of /onboarding root
    //    BUT allow /onboarding/* sub-routes for "Update Setup" (edit mode)
    if (completed && path == '/onboarding') return '/home';

    // 5. If NOT completed → check exit mode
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

    // 6. Default: no redirect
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
      path: '/reset-password',
      builder: (_, __) => const ResetPasswordScreen(),
    ),
    GoRoute(
      path: '/medical-disclaimer',
      builder: (_, __) => const MedicalDisclaimerScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (_, __) => const OnboardingV2Screen(),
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
        GoRoute(path: '/journal', redirect: (_, __) => '/today'),

        // ── Imported route groups ──────────────────────────────
        ...healthRoutes,
        ...financeRoutes,
        ...educationRoutes,
        ...lifeRoutes,
        ...settingsRoutes,

        // ── Today > Life Center ────────────────────────────────
        GoRoute(
            path: '/today/lifecenter',
            builder: (_, __) => const LifeCenterScreen()),

        // ── Archive ────────────────────────────────────────────
        GoRoute(path: '/archive', builder: (_, __) => const CalendarPage()),
        GoRoute(path: '/weekly', builder: (_, __) => const WeeklyScreen()),
        GoRoute(
            path: '/monthly',
            builder: (_, __) => const PremiumFeatureGate(
                feature: PremiumFeature.monthlyDigest,
                label: 'Aylık Özet',
                child: MonthlyScreen())),

        // ── Quick add & Search ─────────────────────────────────
        GoRoute(path: '/quick-add', builder: (_, __) => const QuickAddScreen()),
        GoRoute(path: '/search', builder: (_, __) => const SearchScreen()),
        GoRoute(
            path: '/recommend',
            builder: (_, __) => const RecommendationScreen()),
        GoRoute(
            path: '/routines/insights',
            builder: (_, __) => const RoutineInsightsScreen()),

        // ── Brain (v2) — kişiye özel içgörü + "beyne sor" ──────────
        GoRoute(
            path: '/brain/insights',
            builder: (_, __) => const BrainInsightsScreen()),

        // ── Brain (v2) — Z-Rapor (akşam günlük yakalama) ───────────
        GoRoute(
            path: '/brain/z-report',
            builder: (_, __) => const ZReportScreen()),

        // ── Brain (v2) — Beyin Kurulumu (ilk açılış anketi) ────────
        GoRoute(
            path: '/brain/setup',
            builder: (_, __) => const BrainSetupScreen()),

        // ── Brain (v2) — Beyin Ayarları (model durumu + gizlilik + sıfırla) ──
        GoRoute(
            path: '/brain/settings',
            builder: (_, __) => const BrainSettingsScreen()),
        GoRoute(
            path: '/mood', builder: (_, __) => const MoodHistoryScreen()),

        // NOT: '/paywall' YALNIZCA settingsRoutes'taki GERÇEK IAP paywall'ında
        // kayıtlı. Buradaki brain stub-paywall route'u kaldırıldı (çift kayıttı;
        // ileride sıralama değişirse satın-almasız paywall'ı sessizce devreye
        // sokabilirdi). Brain PaywallScreen widget'ı duruyor (ileride kullanılır).
        GoRoute(
            path: '/templates/play/:id',
            builder: (_, state) => TemplatePlayerScreen(
                templateId: state.pathParameters['id'] ?? '')),

        // ── Categories ─────────────────────────────────────────
        GoRoute(
            path: '/categories',
            builder: (_, __) => const CategoriesScreen()),
        GoRoute(
            path: '/categories/archived',
            builder: (_, __) => const ArchivedCategoriesScreen()),
        GoRoute(
          path: '/categories/:id',
          builder: (ctx, state) => CategoryDetailScreen(
            categoryId: state.pathParameters['id'] ?? '',
          ),
        ),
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

        // ── Trackers ───────────────────────────────────────────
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

        // ── Mood tracker ────────────────────────────────────
        GoRoute(
            path: '/today/mood',
            builder: (_, __) => const MoodTrackerScreen()),

        // ── Legacy redirect: /routines/templates → unified library ──
        GoRoute(
            path: '/routines/templates',
            redirect: (_, __) => '/templates/library'),

        // ── Smart Routine Builder (custom routine create) ─────────
        GoRoute(
            path: '/routines/new',
            builder: (_, __) => const SmartRoutineBuilderScreen()),

        // ── Smart Routine Builder (edit) ──────────────────────────
        GoRoute(
            path: '/routines/:id/edit',
            builder: (ctx, state) => SmartRoutineBuilderScreen(
                  editingRoutineId: state.pathParameters['id'],
                )),

        // ── Active routines list ──────────────────────────────────
        GoRoute(
            path: '/routines',
            builder: (_, __) => const RoutinesListScreen()),

        // ── Routine detail (heatmap + stats) ──────────────────────
        GoRoute(
            path: '/routines/:id',
            builder: (ctx, state) => RoutineDetailScreen(
                  routineId: state.pathParameters['id'] ?? '',
                )),

        // ── Programs (Faz 2 — Fabulous Journeys) ──────────────────
        GoRoute(
            path: '/programs',
            builder: (_, __) => const ProgramsListScreen()),
        GoRoute(
            path: '/programs/:id',
            builder: (ctx, state) => ProgramDetailScreen(
                  programId: state.pathParameters['id'] ?? '',
                )),

        // ── Preset Şablon Kütüphanesi ──────────────────────
        GoRoute(
          path: '/templates/library',
          builder: (_, __) => const TemplateLibraryScreen(),
        ),
        GoRoute(
          path: '/templates/library/:domain',
          builder: (ctx, state) {
            final domainName = state.pathParameters['domain'] ?? '';
            TemplateDomain? domain;
            try {
              domain = TemplateDomain.values
                  .firstWhere((d) => d.name == domainName);
            } catch (_) {
              domain = null;
            }
            return TemplateLibraryScreen(initialDomain: domain);
          },
        ),
        GoRoute(
          path: '/templates/preview/:id',
          builder: (ctx, state) => TemplatePreviewScreen(
            templateId: state.pathParameters['id'] ?? '',
          ),
        ),

        // ── Legal: Gizlilik politikası + Kullanım koşulları ──
        GoRoute(
          path: '/legal/privacy',
          builder: (_, __) => const LegalScreen(doc: privacyPolicyDoc),
        ),
        GoRoute(
          path: '/legal/terms',
          builder: (_, __) => const LegalScreen(doc: termsOfServiceDoc),
        ),

        // ── Analytics (legacy) → redirects to Weekly Summary
        GoRoute(path: '/analytics', redirect: (_, __) => '/weekly'),

        // ── Persona Selection (7-archetype onboarding extension) ──
        GoRoute(
            path: '/persona',
            builder: (_, __) => const PersonaSelectionScreen()),
      ],
    ),
  ],
);

/// Friendly fallback shown by [GoRouter.errorBuilder] for any unmatched route
/// (instead of GoRouter's raw red error screen). Uses the app's design system
/// and offers a one-tap return to home.
class _RouteNotFoundScreen extends StatelessWidget {
  final String location;
  const _RouteNotFoundScreen({required this.location});

  @override
  Widget build(BuildContext context) {
    return LifePageScaffold(
      topBar: const LifeTopBar(showBack: true),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: LifeTokens.space6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.explore_off_outlined,
                size: 56,
                color: LifeTokens.inkTertiary,
              ),
              const SizedBox(height: LifeTokens.space4),
              Text(
                'Page not found',
                style: LifeType.h2(context),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: LifeTokens.space2),
              Text(
                "We couldn't find what you were looking for.\n$location",
                style: LifeType.body(context)
                    .copyWith(color: LifeTokens.inkSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: LifeTokens.space6),
              LifeButton(
                label: 'Go home',
                icon: Icons.home_outlined,
                onPressed: () => context.go('/'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
