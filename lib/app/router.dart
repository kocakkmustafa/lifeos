import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

import 'package:lifeos/features/auth/auth_link_screen.dart';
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
import 'package:lifeos/core/search/search_switch.dart';
import 'package:lifeos/features/search/records/record_search_views.dart';
import 'package:lifeos/features/onboarding/age_gate_screen.dart';
import 'package:lifeos/features/onboarding/onboarding_v2_screen.dart';
import 'package:lifeos/features/transfer/presentation/transfer_restore_view.dart';
import 'package:lifeos/features/onboarding/recommendation_screen.dart';
import 'package:lifeos/features/routines/routine_insights_screen.dart';
import 'package:lifeos/features/templates/screens/template_player_screen.dart';
import 'package:lifeos/core/auth/auth_link.dart';
import 'package:lifeos/core/auth/auth_link_inbox.dart';
import 'package:lifeos/core/storage/hive_service.dart';

import 'package:lifeos/features/trackers/trackers_screen.dart';
import 'package:lifeos/features/trackers/tracker_detail_screen.dart';
import 'package:lifeos/app/shell/app_shell.dart';
import 'package:lifeos/features/home/home_screen.dart';
import 'package:lifeos/features/home/start_screen_choice.dart'
    show kProgressiveStart;
// Legacy journal_screen.dart removed; /journal now redirects to /today.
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

// Import route groups
import 'package:lifeos/app/routes/health_routes.dart';
import 'package:lifeos/app/routes/finance_routes.dart';
import 'package:lifeos/app/routes/education_routes.dart';
import 'package:lifeos/app/routes/life_routes.dart';
import 'package:lifeos/app/routes/nehir_routes.dart';
import 'package:lifeos/app/routes/ritual_routes.dart';
import 'package:lifeos/core/config/runtime_flags.dart';
import 'package:lifeos/features/settings/domain/mcp_connect_service.dart';
import 'package:lifeos/app/routes/settings_routes.dart';
import 'package:lifeos/features/routines/routines_list_screen.dart';
import 'package:lifeos/features/routines/routine_detail_screen.dart';
import 'package:lifeos/features/programs/programs_list_screen.dart';
import 'package:lifeos/features/programs/program_detail_screen.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/features/brain/presentation/brain_settings_screen.dart';
import 'package:lifeos/features/brain/presentation/brain_setup_screen.dart';
import 'package:lifeos/features/brain/presentation/z_report_screen.dart';
import 'package:lifeos/features/chat/chat_entry.dart';
import 'package:lifeos/features/chat/chat_entry_bar.dart';
import 'package:lifeos/features/chat/chat_page.dart';
import 'package:lifeos/features/ritual/ritual_providers.dart' show ritualOn;
import 'package:lifeos/features/ritual/ritual_today_card.dart';
import 'package:lifeos/shared/design/motion.dart';

final router = buildAppRouter();

/// Where the app opens: the river on its own route only while no start screen
/// can be chosen (L2-224 c).
String _startPath(bool river, bool startChoice) =>
    river && !startChoice ? '/nehir' : '/home';

/// [nehirEnabled] LIFE-UX-04: bayrak kapalıyken (varsayılan) rota tablosu ve
/// açılış hedefi eskisiyle birebir aynıdır; açıkken yalnız `/nehir` eklenir ve
/// üç `/home` açılış hedefi `/nehir`'e gider. Testte bayrak parametreyle verilir.
GoRouter buildAppRouter({
  bool nehirEnabled = kNehirPrototype,
  // L2-224 c: with the start screen choice built in, the app opens at `/home`,
  // which shows what the person chose; the river is one of the choices.
  bool startChoice = kProgressiveStart,
  bool cashflowForecastEnabled = kCashflowForecast,
  bool mcpEnabled = McpConfig.enabled,
  bool unlinkedScreens = kUnlinkedScreens,
  bool oldLinksClosed = kOldAuthLinksClosed,
  bool? ritualEnabled,
  AuthLinkInbox? linkInbox,
  McpAuthorizeInbox? mcpInbox,
}) => GoRouter(
  initialLocation: _startPath(nehirEnabled, startChoice),
  errorBuilder: (context, state) =>
      // Yalnız yol: sorgu ve parça bir oturum jetonu taşıyabilir.
      _RouteNotFoundScreen(location: state.uri.path),
  redirect: (context, state) {
    // L2-086: every way into the chat goes through one action. Bound here
    // because every navigation, the first one included, passes this point
    // before any link can be tapped; binding again is harmless.
    ChatEntryPort.bind(openChatEntryFrom);
    final path = state.uri.path;

    // LIFE-239: işletim sisteminden gelen https bağlantısı TAM adresiyle buraya
    // düşer. Kendi `/lifeos/auth/...` bağlantımız gelen kutusuna bırakılır ve
    // sorgusuz bağlantı ekranına gidilir (L2-118); yabancı alan adı ve yol
    // hilesi reddedilir. İki durumda da `token_hash` hedefte, ekranda ya da
    // günlükte kalmaz. Hive kapısından ÖNCE denetlenir.
    // L2-167: a client's request for external access goes to the approval
    // screen, held in memory; with the release switch off it is refused like
    // any foreign link. Before the gates below, which keep their order: the
    // screen is reached after them.
    if (isMcpAuthorizeLink(state.uri)) {
      if (!mcpEnabled) return kAuthLinkRefusedPath;
      (mcpInbox ?? mcpAuthorizeInbox).offer(state.uri);
      return kMcpAuthorizePath;
    }
    final linkTarget = authLinkRedirect(
      state.uri,
      oldLinksClosed: oldLinksClosed,
    );
    if (linkTarget == kAuthLinkOpenPath) {
      (linkInbox ?? authLinkInbox).offer(state.uri);
    }
    if (linkTarget != null) return linkTarget;

    // 0. If Hive is not yet initialized, skip redirect — BootScreen blocks UI
    if (!HiveService.isInitialized) return null;

    // 1. ALLOW-LIST: never redirect these paths
    if (path == '/auth') return null;
    // Password-recovery deep link must always reach its screen — even on a
    // fresh install where disclaimer/onboarding gates would otherwise fire.
    if (path == '/reset-password') return null;
    // Aynı gerekçe: e-posta bağlantısının sonucu ilk kurulumda da görünür.
    if (path == kAuthLinkOpenPath || path == kAuthLinkRefusedPath) return null;

    // 1b. LIFE-036 18+ kapısı: beyan yoksa her yol → /age-gate; 18 altı
    //     beyanda yalnız /age-gate ve veri dışa aktarma serbest; yetişkin
    //     beyanında /age-gate kökte biter, gerisi eski akış.
    final ageDeclaration = HiveService.readAgeDeclaration();
    if (ageDeclaration == null) {
      if (path != '/age-gate') return '/age-gate';
    } else if (ageDeclaration == 'under18') {
      if (path != '/age-gate' && path != '/settings/export-all') {
        return '/age-gate';
      }
      return null;
    } else if (path == '/age-gate') {
      return _startPath(nehirEnabled, startChoice);
    }
    if (ageDeclaration == null) return null;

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
    if (completed && path == '/onboarding') {
      return _startPath(nehirEnabled, startChoice);
    }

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
      redirect: (_, _) => _startPath(nehirEnabled, startChoice),
    ),
    GoRoute(path: '/auth', builder: (_, _) => const AuthScreen()),
    GoRoute(
      path: '/reset-password',
      builder: (_, _) => const ResetPasswordScreen(),
    ),
    GoRoute(
      path: kAuthLinkOpenPath,
      builder: (_, _) => AuthLinkScreen(inbox: linkInbox ?? authLinkInbox),
    ),
    GoRoute(
      path: kAuthLinkRefusedPath,
      builder: (_, _) => const AuthLinkScreen.refused(),
    ),
    GoRoute(path: '/age-gate', builder: (_, _) => const AgeGateScreen()),
    GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingV2Screen()),
    // LIFE-142 PR3: yeni telefonda "eski telefonumdan yedeğim var". `/onboarding/`
    // altında olduğu için ilk kurulum kapıları bu yolu yönlendirmez.
    GoRoute(
      path: '/onboarding/transfer',
      builder: (_, _) => const TransferRestoreScreen(),
    ),

    // LIFE-UX-04: Gün Nehri kendi iskelesiyle ShellRoute dışındadır (çift alt
    // çubuk olmaz); yalnız bayrak açıkken vardır.
    if (nehirEnabled) ...nehirRoutes,
    // L2-102: the ritual's screen, only while its switch is on.
    if (ritualEnabled ?? ritualOn) ...ritualRoutes,

    // LIFE-UI-01: LifeOS sohbeti TAM sayfa, kabuğun (dok) dışında; açıkken dok
    // yoktur. 500 ms yaylı yükseliş; hareketi azalt: 150 ms solma.
    GoRoute(
      path: '/chat',
      pageBuilder: (context, state) {
        final still = LifeMotion.reduced(context);
        return CustomTransitionPage<void>(
          key: state.pageKey,
          child: const ChatEntryFrame(child: ChatPage()),
          transitionDuration: still ? LifeMotion.tab : LifeMotion.sheet,
          reverseTransitionDuration: still ? LifeMotion.tab : LifeMotion.sheet,
          transitionsBuilder: (context, animation, _, child) {
            if (still) {
              return FadeTransition(opacity: animation, child: child);
            }
            return SlideTransition(
              position: Tween(begin: const Offset(0, 1), end: Offset.zero)
                  .animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: const Cubic(.34, 1.2, .64, 1),
                      reverseCurve: Curves.easeInCubic,
                    ),
                  ),
              child: child,
            );
          },
        );
      },
    ),

    // ── Shell Route: persistent bottom bar on all screens ──────
    ShellRoute(
      builder: (context, state, child) =>
          AppShell(location: state.uri.path, child: child),
      routes: [
        // ── Main tabs ──────────────────────────────────────────
        GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
        GoRoute(
          path: '/today',
          builder: (_, _) => TodayScreen(
            ritualCard: (ritualEnabled ?? ritualOn)
                ? const RitualTodayCard()
                : null,
          ),
        ),
        GoRoute(path: '/journal', redirect: (_, _) => '/today'),

        // ── Imported route groups ──────────────────────────────
        ...buildHealthRoutes(unlinkedScreens: unlinkedScreens),
        ...buildFinanceRoutes(cashflowForecastEnabled: cashflowForecastEnabled),
        ...educationRoutes,
        ...lifeRoutes,
        ...buildSettingsRoutes(mcpEnabled: mcpEnabled),

        // ── Today > Life Center ────────────────────────────────
        GoRoute(
          path: '/today/lifecenter',
          builder: (_, _) => const LifeCenterScreen(),
        ),

        // ── Archive ────────────────────────────────────────────
        // v2 L-021 triyajı — SİLİNDİ. `/archive` → `CalendarPage`, hiçbir
        // provider okumayan 137 satırlık iskelet ve öksüz rota.
        GoRoute(path: '/weekly', builder: (_, _) => const WeeklyScreen()),
        GoRoute(
          path: '/monthly',
          builder: (context, _) => PremiumFeatureGate(
            feature: PremiumFeature.monthlyDigest,
            label: AppLocalizations.of(context)!.paywallLabelMonthlySummary,
            child: const MonthlyScreen(),
          ),
        ),

        // ── Quick add & Search ─────────────────────────────────
        if (unlinkedScreens)
          GoRoute(
            path: '/quick-add',
            builder: (_, _) => const QuickAddScreen(),
          ),
        GoRoute(path: '/search', builder: (_, _) => const SearchScreen()),
        if (kRecordSearch)
          GoRoute(
            path: '/search/record/:id',
            builder: (_, state) =>
                RecordSearchView(id: state.pathParameters['id'] ?? ''),
          ),
        GoRoute(
          path: '/recommend',
          builder: (_, _) => const RecommendationScreen(),
        ),
        GoRoute(
          path: '/routines/insights',
          builder: (_, _) => const RoutineInsightsScreen(),
        ),

        // ── Brain (v2) — kişiye özel içgörü + "beyne sor" ──────────
        GoRoute(
          path: '/brain/insights',
          builder: (_, _) => const BrainInsightsScreen(),
        ),

        // ── Brain (v2) — Z-Rapor (akşam günlük yakalama) ───────────
        GoRoute(
          path: '/brain/z-report',
          builder: (_, _) => const ZReportScreen(),
        ),

        // ── Brain (v2) — Beyin Kurulumu (ilk açılış anketi) ────────
        GoRoute(
          path: '/brain/setup',
          builder: (_, _) => const BrainSetupScreen(),
        ),

        // ── Brain (v2) — Beyin Ayarları (model durumu + gizlilik + sıfırla) ──
        GoRoute(
          path: '/brain/settings',
          builder: (_, _) => const BrainSettingsScreen(),
        ),
        // NOT: '/paywall' YALNIZCA settingsRoutes'taki GERÇEK IAP paywall'ında
        // kayıtlı. Buradaki brain stub-paywall route'u kaldırıldı (çift kayıttı;
        // ileride sıralama değişirse satın-almasız paywall'ı sessizce devreye
        // sokabilirdi). Brain PaywallScreen widget'ı duruyor (ileride kullanılır).
        GoRoute(
          path: '/templates/play/:id',
          builder: (_, state) => TemplatePlayerScreen(
            templateId: state.pathParameters['id'] ?? '',
          ),
        ),

        // ── Categories ─────────────────────────────────────────
        GoRoute(
          path: '/categories',
          builder: (_, _) => const CategoriesScreen(),
        ),
        GoRoute(
          path: '/categories/archived',
          builder: (_, _) => const ArchivedCategoriesScreen(),
        ),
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
              return Scaffold(
                body: Center(
                  child: Text(
                    AppLocalizations.of(context)!.routerMissingDateParam,
                  ),
                ),
              );
            }
            return LogEditScreen(dateKey: date);
          },
        ),

        // ── Trackers ───────────────────────────────────────────
        GoRoute(path: '/trackers', builder: (_, _) => const TrackersScreen()),
        GoRoute(
          path: '/trackers/:id',
          builder: (context, state) {
            final id = state.pathParameters['id'];
            if (id == null || id.isEmpty) {
              return Scaffold(
                body: Center(
                  child: Text(
                    AppLocalizations.of(context)!.routerMissingTrackerId,
                  ),
                ),
              );
            }
            return TrackerDetailScreen(trackerId: id);
          },
        ),

        // ── AI Journal entry ──────────────────────────────────
        GoRoute(
          path: '/ai-journal',
          builder: (_, _) => const AiJournalEntryScreen(),
        ),

        // ── Mood tracker ────────────────────────────────────
        GoRoute(
          path: '/today/mood',
          builder: (_, _) => const MoodTrackerScreen(),
        ),

        // ── Legacy redirect: /routines/templates → unified library ──
        GoRoute(
          path: '/routines/templates',
          redirect: (_, _) => '/templates/library',
        ),

        // ── Rutin kurma/düzenleme formu ekrandan kalktı (LIFE-UI-06):
        // eski bağlantılar listeye / ayrıntıya yönlenir.
        GoRoute(path: '/routines/new', redirect: (_, _) => '/routines'),
        GoRoute(
          path: '/routines/:id/edit',
          redirect: (_, state) => '/routines/${state.pathParameters['id']}',
        ),

        // ── Active routines list ──────────────────────────────────
        GoRoute(
          path: '/routines',
          builder: (_, _) => const RoutinesListScreen(),
        ),

        // ── Routine detail (heatmap + stats) ──────────────────────
        GoRoute(
          path: '/routines/:id',
          builder: (ctx, state) =>
              RoutineDetailScreen(routineId: state.pathParameters['id'] ?? ''),
        ),

        // ── Programs (Faz 2 — Fabulous Journeys) ──────────────────
        GoRoute(
          path: '/programs',
          builder: (_, _) => const ProgramsListScreen(),
        ),
        GoRoute(
          path: '/programs/:id',
          builder: (ctx, state) =>
              ProgramDetailScreen(programId: state.pathParameters['id'] ?? ''),
        ),

        // ── Preset Şablon Kütüphanesi ──────────────────────
        GoRoute(
          path: '/templates/library',
          builder: (_, _) => const TemplateLibraryScreen(),
        ),
        GoRoute(
          path: '/templates/library/:domain',
          builder: (ctx, state) {
            final domainName = state.pathParameters['domain'] ?? '';
            TemplateDomain? domain;
            try {
              domain = TemplateDomain.values.firstWhere(
                (d) => d.name == domainName,
              );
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
          builder: (_, _) => const LegalScreen(docType: LegalDocType.privacy),
        ),
        GoRoute(
          path: '/legal/terms',
          builder: (_, _) => const LegalScreen(docType: LegalDocType.terms),
        ),

        // ── Analytics (legacy) → redirects to Weekly Summary
        GoRoute(path: '/analytics', redirect: (_, _) => '/weekly'),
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
      // Geri oku yalnız dönülecek sayfa varken çizilir (LifeTopBar bakar).
      topBar: const LifeTopBar(),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: LifeTokens.space6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.explore_off_outlined,
                size: 56,
                color: LifePalette.of(context).inkTertiary,
              ),
              const SizedBox(height: LifeTokens.space4),
              Text(
                AppLocalizations.of(context)!.routerNotFoundTitle,
                style: LifeType.h2(context),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: LifeTokens.space2),
              Text(
                AppLocalizations.of(
                  context,
                )!.routerNotFoundMessage(location).trim(),
                style: LifeType.body(
                  context,
                ).copyWith(color: LifePalette.of(context).inkSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: LifeTokens.space6),
              LifeButton(
                label: AppLocalizations.of(context)!.routerNotFoundGoHomeButton,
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
