import 'package:go_router/go_router.dart';
import 'package:lifeos/features/settings/settings_screen.dart';
import 'package:lifeos/features/settings/user_profile_screen.dart';
import 'package:lifeos/features/finance/screens/finance_rules_screen.dart';
import 'package:lifeos/features/settings/household_screen.dart';
import 'package:lifeos/features/settings/memory_facts_screen.dart';
import 'package:lifeos/features/settings/mentor_persona_screen.dart';
import 'package:lifeos/features/onboarding/onboarding_screen.dart';
import 'package:lifeos/features/health_logs/health_logs_screen.dart';
import 'package:lifeos/features/backup_restore/backup_restore_screen.dart';
import 'package:lifeos/features/export/export_screen.dart';
import 'package:lifeos/features/archive_center/archive_center_screen.dart';
import 'package:lifeos/features/privacy/privacy_data_screen.dart';
import 'package:lifeos/features/diagnostics/diagnostics_screen.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';

final List<RouteBase> settingsRoutes = [
  GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
  GoRoute(path: '/paywall', builder: (_, __) => const PaywallScreen()),

  // ── Settings sub-routes ────────────────────────────────
  GoRoute(
      path: '/settings/profile',
      builder: (_, __) => const UserProfileScreen()),
  GoRoute(
      path: '/settings/identity',
      builder: (_, __) => const OnboardingScreen()),
  GoRoute(
      path: '/settings/mentor-persona',
      builder: (_, __) => const MentorPersonaScreen()),
  GoRoute(
      path: '/settings/ai-memory',
      builder: (_, __) => const MemoryFactsScreen()),
  GoRoute(
      path: '/settings/finance-rules',
      builder: (_, __) => const FinanceRulesScreen()),
  GoRoute(
      path: '/settings/household',
      builder: (_, __) => const HouseholdScreen()),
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
];
