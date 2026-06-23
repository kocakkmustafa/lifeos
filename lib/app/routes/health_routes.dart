import 'package:go_router/go_router.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/features/paywall/premium_feature_gate.dart';
import 'package:lifeos/features/health/health_screen.dart';
import 'package:lifeos/features/health/screens/fitness_detail_screen.dart';
import 'package:lifeos/features/health/screens/diet_detail_screen.dart';
import 'package:lifeos/features/health/screens/biology_detail_screen.dart';
import 'package:lifeos/features/health/screens/medication_detail_screen.dart';
import 'package:lifeos/features/health/models/health_score_models.dart';
import 'package:lifeos/features/health/screens/health_score_detail_screen.dart';
import 'package:lifeos/features/health/screens/body_measurements_screen.dart';
import 'package:lifeos/features/health/screens/vitals_entry_screen.dart';
import 'package:lifeos/features/today/presentation/screens/workout_program_screen.dart';
import 'package:lifeos/features/today/presentation/screens/cardio_program_screen.dart';
import 'package:lifeos/features/today/presentation/screens/stretch_program_screen.dart';
import 'package:lifeos/features/today/presentation/screens/diet_front_screen.dart';
import 'package:lifeos/features/today/presentation/screens/hydration_front_screen.dart';
import 'package:lifeos/features/today/presentation/screens/sleep_front_screen.dart';
import 'package:lifeos/features/today/presentation/screens/stress_front_screen.dart';
import 'package:lifeos/features/today/presentation/screens/meds_front_screen.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_screen.dart';
import 'package:lifeos/features/health/screens/bloodwork/marker_detail_screen.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_entry_screen.dart';
import 'package:lifeos/features/health/presentation/screens/health_analytics_screen.dart';
import 'package:lifeos/features/health/presentation/screens/training_management_screen.dart';
import 'package:lifeos/features/health/presentation/screens/meds_management_screen.dart';
import 'package:lifeos/features/health/presentation/screens/nutrition_management_screen.dart';
import 'package:lifeos/features/health/presentation/screens/health_timeline_screen.dart';
import 'package:lifeos/features/health/presentation/screens/health_connect_screen.dart';
import 'package:lifeos/features/health/presentation/screens/recovery_detail_screen.dart';
import 'package:lifeos/features/health/presentation/screens/routine_management_screen.dart';
import 'package:lifeos/features/health/presentation/screens/stress_mind_screen.dart';
import 'package:lifeos/features/health/presentation/screens/pss10_screen.dart';

final List<RouteBase> healthRoutes = [
  // ── Domain dashboards ──────────────────────────────────
  GoRoute(path: '/health', builder: (_, _) => const HealthScreen()),
  GoRoute(path: '/health-dashboard', redirect: (_, _) => '/health'),
  GoRoute(
      path: '/health/workout',
      builder: (_, _) => const FitnessDetailScreen()),
  GoRoute(
      path: '/health/nutrition',
      builder: (_, _) => const DietDetailScreen()),
  GoRoute(
      path: '/health/biology',
      builder: (_, _) => const BiologyDetailScreen()),
  GoRoute(
      path: '/health/medications',
      builder: (_, _) => const MedicationDetailScreen()),
  GoRoute(
    path: '/health/score-detail',
    builder: (context, state) {
      final result = state.extra as HealthScoreResult?;
      return HealthScoreDetailScreen(scoreResult: result);
    },
  ),

  // ── Health data entry ───────────────────────────────
  GoRoute(
      path: '/health/body-measurements',
      builder: (_, _) => const BodyMeasurementsScreen()),
  GoRoute(
      path: '/health/vitals',
      builder: (_, _) => const VitalsEntryScreen()),

  // ── Bloodwork ───────────────────────────────────────
  GoRoute(
      path: '/health/bloodwork',
      builder: (_, _) => const BloodworkScreen()),
  GoRoute(
      path: '/health/bloodwork/panel/:id',
      builder: (ctx, state) =>
          BloodworkPanelScreen(panelId: state.pathParameters['id'] ?? '')),
  GoRoute(
      path: '/health/bloodwork/marker/:id',
      builder: (ctx, state) =>
          MarkerDetailScreen(markerId: state.pathParameters['id'] ?? '')),
  GoRoute(
      path: '/health/bloodwork/entry',
      builder: (ctx, state) => BloodworkEntryScreen(
            markerId: state.uri.queryParameters['marker'],
          )),

  // ── Health Analytics ───────────────────────────────
  GoRoute(
      path: '/health/analytics',
      builder: (context, _) => PremiumFeatureGate(
          feature: PremiumFeature.advancedAnalytics,
          label: AppLocalizations.of(context)!.paywallLabelHealthAnalytics,
          child: const HealthAnalyticsScreen())),

  // ── Health management screens (deep settings/management) ─
  GoRoute(
      path: '/health/training/manage',
      builder: (_, _) => const TrainingManagementScreen()),
  GoRoute(
      path: '/health/meds/manage',
      builder: (_, _) => const MedsManagementScreen()),
  GoRoute(
      path: '/health/nutrition/manage',
      builder: (_, _) => const NutritionManagementScreen()),
  GoRoute(
      path: '/health/routines/manage',
      builder: (_, _) => const RoutineManagementScreen()),
  GoRoute(
      path: '/health/timeline',
      builder: (_, _) => const HealthTimelineScreen()),
  GoRoute(
      path: '/health/connect',
      builder: (_, _) => const HealthConnectScreen()),
  GoRoute(
      path: '/health/recovery',
      builder: (_, _) => const RecoveryDetailScreen()),
  GoRoute(
      path: '/health/stress-analytics',
      builder: (_, _) => const StressMindScreen()),
  GoRoute(
      path: '/health/pss10',
      builder: (_, _) => const PSS10Screen()),

  // ── Today > Health front screens ───────────────────────
  GoRoute(
      path: '/today/health/program/workout',
      builder: (_, _) => const WorkoutProgramScreen()),
  GoRoute(
      path: '/today/health/program/cardio',
      builder: (_, _) => const CardioProgramScreen()),
  GoRoute(
      path: '/today/health/program/stretch',
      builder: (_, _) => const StretchProgramScreen()),
  GoRoute(
      path: '/today/health/diet',
      builder: (_, _) => const DietFrontScreen()),
  GoRoute(
      path: '/today/health/hydration',
      builder: (_, _) => const HydrationFrontScreen()),
  GoRoute(
      path: '/today/health/sleep',
      builder: (_, _) => const SleepFrontScreen()),
  GoRoute(
      path: '/today/health/stress',
      builder: (_, _) => const StressFrontScreen()),
  GoRoute(
      path: '/today/health/meds',
      builder: (_, _) => const MedsFrontScreen()),
];
