import 'package:go_router/go_router.dart';
import 'package:lifeos/app/routes/consent_route_path.dart';
import 'package:lifeos/features/privacy/consent/consent_center_screen.dart';
import 'package:lifeos/features/brain/presentation/people_screen.dart';
import 'package:lifeos/features/settings/domain/mcp_connect_service.dart';
import 'package:lifeos/features/settings/mcp_authorize_screen.dart';
import 'package:lifeos/features/settings/mcp_connect_screen.dart';
import 'package:lifeos/features/settings/settings_screen.dart';
import 'package:lifeos/features/settings/today_focus_screen.dart';
import 'package:lifeos/features/settings/user_profile_screen.dart';
import 'package:lifeos/features/finance/screens/finance_rules_screen.dart';
import 'package:lifeos/features/settings/memory_facts_screen.dart';
import 'package:lifeos/features/settings/mentor_persona_screen.dart';
import 'package:lifeos/features/health_logs/health_logs_screen.dart';
import 'package:lifeos/features/backup_restore/backup_restore_screen.dart';
import 'package:lifeos/features/transfer/presentation/transfer_export_screen.dart';
import 'package:lifeos/features/export/export_screen.dart';
import 'package:lifeos/features/export/presentation/full_export_screen.dart';
import 'package:lifeos/features/import/presentation/import_screen.dart';
import 'package:lifeos/features/archive_center/archive_center_screen.dart';
import 'package:lifeos/features/privacy/privacy_data_screen.dart';
import 'package:lifeos/features/settings/sync_backups_screen.dart';
import 'package:lifeos/features/settings/sync_keys/sync_keys_screen.dart';
import 'package:lifeos/features/settings/sync_review_screen.dart';
import 'package:lifeos/features/settings/your_data_screen.dart';
import 'package:lifeos/features/diagnostics/diagnostics_screen.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';

final List<RouteBase> settingsRoutes = buildSettingsRoutes();

/// [mcpEnabled] kapalıyken (varsayılan) `/settings/mcp` tanımsızdır; bağlantı
/// ya da adresle de açılamaz. Testte anahtar parametreyle verilir.
List<RouteBase> buildSettingsRoutes({bool mcpEnabled = McpConfig.enabled}) => [
  GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
  GoRoute(path: '/paywall', builder: (_, _) => const PaywallScreen()),

  // ── Settings sub-routes ────────────────────────────────
  GoRoute(
    path: '/settings/profile',
    builder: (_, _) => const UserProfileScreen(),
  ),
  // v2 L-021 triyajı — SİLİNDİ (kendi önerimin düzeltmesi).
  // Başta "BAĞLA" önermiştim; sonra kanıt aksini gösterdi:
  //  * `/settings/identity` ESKİ v1 `OnboardingScreen`'e bakıyor, canlı akış
  //    `OnboardingV2Screen` (`router.dart:121`);
  //  * kimlik düzenleme zaten `/settings/profile` satırında var;
  //  * o ekran, gizlilik politikasıyla ÇELİŞEN ölü bir "AI sorguları Google
  //    Gemini'ya gönderilir" onay kutusu taşıyor (L12.2 denetimi) — bağlamak
  //    kullanıcıya yanlış bir beyan göstermek olurdu.
  GoRoute(
    path: '/settings/today-focus',
    builder: (_, _) => const TodayFocusScreen(),
  ),
  GoRoute(
    path: '/settings/mentor-persona',
    builder: (_, _) => const MentorPersonaScreen(),
  ),
  GoRoute(
    path: '/settings/ai-memory',
    builder: (_, _) => const MemoryFactsScreen(),
  ),
  GoRoute(
    path: '/settings/sync-backups',
    builder: (_, _) => const SyncBackupsScreen(),
  ),
  // L2-125: its row in Settings shows only while the encrypted sync is on;
  // the screen itself says so and offers nothing while it is off.
  GoRoute(path: kSyncKeysPath, builder: (_, _) => const SyncKeysScreen()),
  // L2-132: versions that lost and rows that were not applied.
  GoRoute(path: kSyncReviewPath, builder: (_, _) => const SyncReviewScreen()),
  GoRoute(path: '/settings/people', builder: (_, _) => const PeopleScreen()),
  if (mcpEnabled)
    GoRoute(path: '/settings/mcp', builder: (_, _) => const McpConnectScreen()),
  // L2-167: the approval of a client's request, reached through the link.
  if (mcpEnabled)
    GoRoute(
      path: kMcpAuthorizePath,
      builder: (_, _) => const McpAuthorizeScreen(),
    ),
  GoRoute(
    path: '/settings/finance-rules',
    builder: (_, _) => const FinanceRulesScreen(),
  ),
  GoRoute(
    path: '/settings/health-logs',
    builder: (_, _) => const HealthLogsScreen(),
  ),
  GoRoute(
    path: '/settings/backup',
    builder: (_, _) => const BackupRestoreScreen(),
  ),
  GoRoute(path: '/settings/export', builder: (_, _) => const ExportScreen()),
  // YENİ-59: okunabilir tam dışa aktarım (Pro kapısı yok).
  GoRoute(
    path: '/settings/export-all',
    builder: (_, _) => const FullExportScreen(),
  ),
  GoRoute(path: '/settings/import', builder: (_, _) => const ImportScreen()),
  // LIFE-142 PR3: "Telefon değiştiriyorum" (eski telefonda taşıma dosyası).
  GoRoute(
    path: '/settings/transfer',
    builder: (_, _) => const TransferExportScreen(),
  ),
  GoRoute(
    path: '/settings/archive-center',
    builder: (_, _) => const ArchiveCenterScreen(),
  ),
  GoRoute(
    path: '/settings/privacy',
    builder: (_, _) => const PrivacyDataScreen(),
  ),
  GoRoute(
    path: consentCenterPath,
    builder: (_, state) => ConsentCenterScreen(
      missing: parseMissingClasses(state.uri.queryParameters['missing']),
    ),
  ),
  GoRoute(
    path: '/settings/your-data',
    builder: (_, _) => const YourDataScreen(),
  ),
  GoRoute(
    path: '/settings/diagnostics',
    builder: (_, _) => const DiagnosticsScreen(),
  ),
];
