import 'package:lifeos/features/settings/account_deletion_flow.dart';
import 'package:lifeos/features/settings/domain/mcp_connect_service.dart';
import 'package:lifeos/features/settings/language_controls.dart';
import 'package:lifeos/features/settings/streak_controls.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:printing/printing.dart';

import 'package:lifeos/core/export/doctor_report_service.dart';
import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/auth_failure.dart';
import 'package:lifeos/features/auth/auth_failure_message.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/provider_credential_service.dart';
import 'package:lifeos/core/services/provider_credential_store.dart';
import 'package:lifeos/app/di/provider_credential_providers.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/sync/resync_backup_restore.dart';
import 'package:lifeos/core/sync/service_pause.dart';
import 'package:lifeos/core/sync/sync_quota.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/paywall/entitlement_repair_banner.dart';
import 'package:lifeos/core/error/app_failure.dart';
import 'package:lifeos/core/error/app_failure_from.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/failure_detail.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_ben_a.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/features/settings/appearance_preferences.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/app_lock_providers.dart';
import 'package:lifeos/core/security/app_lock.dart';

/// `/settings` — Ben hub'ı, Gümüş Erik (tuval Ben / Ben1).
///
/// Dok sekmesidir (geri yok). 5 grup: HESAP, VERİLERİM, GİZLİLİK VE RIZA,
/// GÖRÜNÜM VE DİL, ABONELİK. Her bölüm tek [LifeCard]; satırlar [LifeRow]
/// (>=56 dp).
/// Mevcut hiçbir rota kaldırılmadı; koşullu satırlar aynı koşulla durur.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key, this.openSignInForAccountDeletion});

  /// LIFE-181 test seam: replaces opening the existing sign-in screen
  /// (`/auth`) during account deletion. Resolves true when the user signed in.
  @visibleForTesting
  final Future<bool> Function(BuildContext context)?
  openSignInForAccountDeletion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Hive değişim sinyali: ilk yedek yazılınca yedek satırı yeniden değerlendirilir.
    ref.watch(appRefreshProvider);
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    final aiOn = watchAiAvailable(ref);
    // Oturum durumuna duyarlı hesap satırı: girişliyse "Oturumu kapat",
    // değilse "Giriş yap". authUserProvider stream'i auth değişiminde satırı
    // canlı günceller; stream henüz değer yaymadıysa currentUser'a düşülür.
    final authUserAsync = ref.watch(authUserProvider);
    final currentUser =
        authUserAsync.value ?? ref.watch(authServiceProvider).currentUser;
    final signedIn = currentUser != null;
    final userEmail = currentUser?.email;
    return LifeScreenScaffold(
      title: s.aSettingsTitle,
      showBack: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          // LIFEOS-P0-05: the production consumer of isEntitlementVerified.
          // Renders nothing unless a paid entitlement has gone unconfirmed
          // past the grace window; it never gates anything. Kept at the very
          // top (YENİ-20a) so the repair path is visible without scrolling.
          const EntitlementRepairBanner(),
          // ── 1 · Hesap ────────────────────────────────────
          _SectionLabel(l10n.settingsGroupAccount),
          _Section([
            _r(
              l10n.settingsRowIdentityTitle,
              l10n.settingsRowIdentitySub,
              () => context.push('/settings/profile'),
            ),
            if (signedIn)
              _r(
                l10n.settingsRowSignOutTitle,
                (userEmail != null && userEmail.isNotEmpty)
                    ? userEmail
                    : l10n.settingsRowSignOutSub,
                () => _confirmSignOut(context, ref),
              )
            else
              _r(
                l10n.settingsRowSignInTitle,
                l10n.settingsRowSignInSub,
                () => context.push('/auth'),
              ),
            _r(
              l10n.providerKeysTitle,
              l10n.providerKeysSubtitle,
              () => _showProviderList(context, ref),
            ),
            // v2 C dalgası (2026-07-29): Hane satırı söküldü — sunucu tarafı
            // üretime hiç uygulanmadı (L-041); kodda yok, eklenmez.
            _r(
              l10n.settingsRowDeleteAccountTitle,
              l10n.settingsRowDeleteAccountSub,
              () => _showDeleteAccountDialog(context, ref),
            ),
          ]),

          // ── 2 · Verilerim (eski Veri + AI/Koçluk'tan hafıza/beyin) ──
          _SectionLabel(l10n.settingsGroupMyData),
          _Section([
            _r(
              l10n.settingsRowRoutinesTitle,
              l10n.settingsRowRoutinesSub,
              () => context.push('/routines'),
            ),
            _r(
              l10n.settingsRowInsightsTitle,
              l10n.settingsRowInsightsSub,
              () => context.push('/routines/insights'),
            ),
            _r(
              l10n.settingsRowProgramsTitle,
              l10n.settingsRowProgramsSub,
              () => context.push('/programs'),
            ),
            _r(
              l10n.settingsRowCategoryRulesTitle,
              l10n.settingsRowCategoryRulesSub,
              () => context.push('/settings/finance-rules'),
            ),
            _r(
              l10n.settingsRowSubscriptionsTitle,
              l10n.settingsRowSubscriptionsSub,
              () => context.push('/finance/subscriptions'),
            ),
            _r(
              l10n.settingsRowCategoriesTitle,
              l10n.settingsRowCategoriesSub,
              () => context.push('/categories'),
            ),
            // v2 L-021 triyajı — BAĞLANDI. `/categories/archived`
            // arşivlenmiş kategorileri görmenin tek yolu.
            _r(
              l10n.settingsRowArchivedCategoriesTitle,
              l10n.settingsRowArchivedCategoriesSub,
              () => context.push('/categories/archived'),
            ),
            _r(
              l10n.settingsRowTrackersTitle,
              l10n.settingsRowTrackersSub,
              () => context.push('/trackers'),
            ),
            _r(
              l10n.settingsRowTemplateLibraryTitle,
              l10n.settingsRowTemplateLibrarySub,
              () => context.push('/templates/library'),
            ),
            // LOS-03 pre-fix: no UI can enable sync yet, so syncNow() returned
            // early and the snack reported "Sync complete" for a sync that
            // never ran. The row exists only while sync is actually enabled.
            if (SyncService.isEnabled)
              _r(
                l10n.settingsRowSyncNowTitle,
                // Diriltme korumasında tutulan kayıt varsa satır nedenini söyler;
                // yoksa bulut alanı doluysa (otomatik senkron duraklatılmıştır,
                // yerel veri güvende).
                SyncService.heldResurrectionCount > 0
                    ? l10n.settingsSyncHeldSub
                    : SyncService.isQuotaBlocked
                    ? l10n.settingsSyncQuotaRowSub
                    : servicePauseActive()
                    ? l10n.settingsSyncPausedSub
                    : l10n.settingsRowSyncNowSub,
                () async {
                  // Pro gate: multi-device cloud sync. Local-only storage is free.
                  if (!ref
                      .read(premiumServiceProvider)
                      .hasAccess(PremiumFeature.cloudSync)) {
                    await showPaywall(
                      context,
                      contextLabel: l10n.settingsRowSyncNowTitle,
                    );
                    return;
                  }
                  // v2 B3 (denetim 2026-07-29): sonuç gerçek durumdan okunur ve
                  // dürüstçe raporlanır.
                  final messenger = ScaffoldMessenger.of(context);
                  if (SyncService.heldResurrectionCount > 0) {
                    await _offerResync(context, messenger);
                    // Resync yedek yazmış olabilir: yedek satırı hemen görünsün.
                    ref.read(appRefreshProvider.notifier).bump();
                    return;
                  }
                  await SyncService.syncNow(manual: true);
                  final meta = HiveService.readScopedMeta();
                  final quotaFull =
                      meta['syncStatus'] == kSyncStatusQuotaExceeded;
                  final paused = meta['syncStatus'] == kSyncStatusServicePaused;
                  final failed = meta['syncStatus'] == 'error';
                  final err = (meta['lastSyncError'] as String?) ?? '';
                  if (context.mounted) {
                    messenger.showSnackBar(
                      paused
                          ? SnackBar(
                              content: Text(l10n.settingsSyncPausedSnack),
                              duration: const Duration(seconds: 6),
                            )
                          : failed && !quotaFull
                          ? failureSnackBar(
                              context,
                              UnknownFailure(cause: err.isEmpty ? null : err),
                            )
                          : SnackBar(
                              content: Text(
                                quotaFull
                                    ? l10n.settingsSyncQuotaSnack
                                    : l10n.settingsSyncDoneSnack,
                              ),
                              duration: const Duration(seconds: 4),
                            ),
                    );
                  }
                },
              ),
            // LIFE-P1-05k-D: yeniden eşitleme yedeklerine kullanıcı erişimi.
            if (SyncService.isEnabled && hasResyncBackups())
              _r(
                l10n.settingsSyncBackupsRowTitle,
                l10n.settingsSyncBackupsRowSub,
                () => context.push('/settings/sync-backups'),
              ),
            _r(
              l10n.settingsRowExportTitle,
              l10n.settingsRowExportSub,
              // L2-180: exporting one's own records is free; no gate, no
              // paywall on any way to it (see also your_data_screen.dart).
              () => context.push('/settings/export'),
            ),
            _r(
              l10n.settingsRowImportTitle,
              l10n.settingsRowImportSub,
              () => context.push('/settings/import'),
            ),
            // Faz 2.2: doktor/terapist PDF raporu (Premium — doctorReport).
            _r(
              l10n.settingsRowDoctorReportTitle,
              l10n.settingsRowDoctorReportSub,
              () => _showDoctorReportSheet(context, ref),
            ),
            // LIFE-142 PR3: telefon değiştirirken verileri şifreli dosyayla taşıma.
            _r(
              l10n.xferFeatureName,
              l10n.xferSettingsSub,
              () => context.push('/settings/transfer'),
            ),
            _r(
              l10n.settingsRowBackupTitle,
              l10n.settingsRowBackupSub,
              () => context.push('/settings/backup'),
            ),
            _r(
              l10n.settingsRowArchiveTitle,
              l10n.settingsRowArchiveSub,
              () => context.push('/settings/archive-center'),
            ),
            // AI yokken (bayrak kapalı ya da gateway erişilemez) "AI" demeyen
            // nötr adlar: hafıza yerel, onaylı içgörülerden türer.
            _r(
              watchAiAvailable(ref)
                  ? l10n.settingsRowAiMemoryTitle
                  : l10n.settingsRowMemoryTitle,
              watchAiAvailable(ref)
                  ? l10n.settingsRowAiMemorySub
                  : l10n.settingsRowMemorySub,
              () => context.push('/settings/ai-memory'),
            ),
            // FK3: kişi kartları yalnız cihazda; K3 kapalıysa ekran açıklar.
            _r(
              l10n.peopleTitle,
              l10n.peopleSettingsSub,
              () => context.push('/settings/people'),
            ),
            _r(
              l10n.settingsRowBrainSetupTitle,
              l10n.settingsRowBrainSetupSub,
              () => context.push('/brain/setup'),
            ),
            _r(
              l10n.settingsRowBrainInsightsTitle,
              l10n.settingsRowBrainInsightsSub,
              () => context.push('/brain/insights'),
            ),
            // Z-Report processing needs online AI; hidden until it is live.
            if (aiOn)
              _r(
                l10n.settingsRowZReportTitle,
                l10n.settingsRowZReportSub,
                () => context.push('/brain/z-report'),
              ),
            _r(
              l10n.settingsRowBrainSettingsTitle,
              l10n.settingsRowBrainSettingsSub,
              () => context.push('/brain/settings'),
            ),
          ]),

          // ── 3 · Gizlilik ve rıza ─────────────────────────
          _SectionLabel(l10n.settingsGroupPrivacyConsent),
          _Section([
            _r(
              l10n.settingsRowYourDataTitle,
              l10n.settingsRowYourDataSub,
              () => context.push('/settings/your-data'),
            ),
            (d) => _AppLockRow(divider: d),
            _r(
              l10n.settingsRowPrivacyTitle,
              l10n.settingsRowPrivacySub,
              () => context.push('/settings/privacy'),
            ),
            // K6-A: sunucu canlı ve kurucu onaylı olana kadar bayrakla gizli.
            if (McpConfig.enabled)
              _r(
                l10n.mcpSettingsTitle,
                l10n.mcpSettingsSub,
                () => context.push('/settings/mcp'),
              ),
            _r(
              l10n.settingsRowDiagnosticsTitle,
              l10n.settingsRowDiagnosticsSub,
              () => context.push('/settings/diagnostics'),
            ),
            _r(
              l10n.settingsRowHealthLogsTitle,
              l10n.settingsRowHealthLogsSub,
              () => context.push('/settings/health-logs'),
            ),
            _r(
              l10n.settingsRowPrivacyPolicyTitle,
              l10n.settingsRowPrivacyPolicySub,
              () => context.push('/legal/privacy'),
            ),
            _r(
              l10n.settingsRowTermsTitle,
              l10n.settingsRowTermsSub,
              () => context.push('/legal/terms'),
            ),
          ]),

          // ── 4 · Görünüm ve dil ───────────────────────────
          _SectionLabel(l10n.settingsGroupAppearanceLanguage),
          const LanguageControls(),
          const SizedBox(height: 12),
          const AppearanceControls(),
          // NOT: Tema seçimi AppearanceControls içinde (Sistem/Açık/Koyu).
          const SizedBox(height: 12),
          _Section([
            _r(
              watchAiAvailable(ref)
                  ? l10n.settingsRowMentorPersonaTitle
                  : l10n.settingsRowCoachingTitle,
              watchAiAvailable(ref)
                  ? l10n.settingsRowMentorPersonaSub
                  : l10n.settingsRowCoachingSub,
              () => context.push('/settings/mentor-persona'),
            ),
            _r(
              l10n.todayFocusTitle,
              l10n.todayFocusSub,
              () => context.push('/settings/today-focus'),
            ),
            (d) => StreakControls(divider: d),
          ]),

          // ── 5 · Abonelik ─────────────────────────────────
          _SectionLabel(l10n.settingsGroupSubscription),
          _Section([
            _r(
              l10n.settingsRowPlansTitle,
              l10n.settingsRowPlansSub,
              () => context.push('/paywall'),
            ),
          ]),

          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              l10n.settingsAppFooter,
              style: LifeType.caption(context),
            ),
          ),
        ],
      ),
    );
  }

  /// Diriltme korumasında tutulan kayıtlar: bilgi + "Yeniden eşitle" (yedek →
  /// sunucudan tam çekim, sunucu otorite → gönderilmemiş değişiklikler yeniden).
  Future<void> _offerResync(
    BuildContext context,
    ScaffoldMessengerState messenger,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final go = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: LifePalette.of(context).bgPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        scrollable: true,
        title: Text(l10n.settingsSyncHeldDialogTitle, style: LifeType.h2(ctx)),
        content: Text(
          l10n.settingsSyncHeldDialogBody,
          style: LifeType.body(ctx).copyWith(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              l10n.settingsCancelButton,
              style: LifeType.body(
                ctx,
              ).copyWith(color: LifePalette.of(context).inkTertiary),
            ),
          ),
          ElevatedButton(
            key: const Key('settingsResyncConfirm'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.settingsSyncResyncAction),
          ),
        ],
      ),
    );
    if (go != true) return;
    final result = await SyncService.resync();
    if (!context.mounted) return;
    if (result == null) {
      // Başka bir senkron sürüyorsa sessiz; hata varsa dürüstçe göster.
      final meta = HiveService.readScopedMeta();
      if (meta['syncStatus'] == kSyncStatusServicePaused) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(l10n.settingsSyncPausedSnack),
            duration: const Duration(seconds: 6),
          ),
        );
      } else if (meta['syncStatus'] == 'error') {
        final err = (meta['lastSyncError'] as String?) ?? '';
        messenger.showSnackBar(
          failureSnackBar(
            context,
            UnknownFailure(cause: err.isEmpty ? null : err),
          ),
        );
      }
      return;
    }
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          l10n.settingsSyncResyncDone(
            result.discardedTombstoned,
            result.requeued,
          ),
        ),
        duration: const Duration(seconds: 6),
      ),
    );
  }

  /// Oturum kapatma onayı + signOut. Yerel veri cihazda KALIR (offline-first);
  /// yalnız bulut senkronizasyonu durur.
  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: LifePalette.of(context).bgPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(l10n.settingsSignOutDialogTitle, style: LifeType.h2(ctx)),
        content: Text(
          l10n.settingsSignOutDialogBody,
          style: LifeType.body(ctx).copyWith(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              l10n.settingsCancelButton,
              style: LifeType.body(
                ctx,
              ).copyWith(color: LifePalette.of(context).inkTertiary),
            ),
          ),
          ElevatedButton(
            key: const Key('settingsSignOutConfirm'),
            style: ElevatedButton.styleFrom(
              backgroundColor: LifePalette.of(context).danger,
              foregroundColor: LifePalette.of(context).bgPrimary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.settingsRowSignOutTitle),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      final signOutService = ref.read(providerSignOutServiceProvider);
      final receipt = await signOutService.signOutPreservingLocalData();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            receipt.remoteRevocationConfirmed
                ? l10n.settingsSignedOutSnack
                : l10n.settingsSignedOutRemoteUnconfirmedSnack,
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e is ProviderSignOutBlocked
                ? l10n.settingsSignOutProviderBlockedSnack
                : authFailureMessage(l10n, classifyAuthFailure(e)),
          ),
        ),
      );
    }
  }

  Future<void> _showProviderList(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.providerKeysTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final provider in ProviderId.values)
              ListTile(
                key: Key('provider-${provider.name}'),
                title: Text(_providerName(provider)),
                onTap: () {
                  Navigator.pop(dialogContext);
                  _showProviderEditor(context, ref, provider);
                },
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.settingsCancelButton),
          ),
        ],
      ),
    );
  }

  String _providerName(ProviderId provider) => switch (provider) {
    ProviderId.huggingFace => 'Hugging Face',
    ProviderId.coinGecko => 'CoinGecko',
    ProviderId.finnhub => 'Finnhub',
  };

  String _providerState(
    AppLocalizations l10n,
    ProviderCredentialStateKind kind,
  ) => switch (kind) {
    ProviderCredentialStateKind.notConfigured =>
      l10n.providerStateNotConfigured,
    ProviderCredentialStateKind.storedUnverified =>
      l10n.providerStateStoredUnverified,
    ProviderCredentialStateKind.activeVerified =>
      l10n.providerStateActiveVerified,
    ProviderCredentialStateKind.revokedLocally =>
      l10n.providerStateAccessDisabled,
    ProviderCredentialStateKind.storageUnavailable =>
      l10n.providerStateStorageUnavailable,
  };

  Future<void> _showProviderEditor(
    BuildContext context,
    WidgetRef ref,
    ProviderId provider,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final service = ref.read(providerCredentialServiceProvider);
    final controller = TextEditingController();
    final state = await service.readState(provider);
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_providerName(provider)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_providerState(l10n, state.kind)),
            const SizedBox(height: 12),
            TextField(
              key: const Key('providerKeyInput'),
              controller: controller,
              obscureText: true,
              enableSuggestions: false,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: l10n.providerKeyFieldLabel,
              ),
            ),
          ],
        ),
        actions: [
          if (state.kind != ProviderCredentialStateKind.notConfigured)
            TextButton(
              key: const Key('providerKeyRemove'),
              onPressed: () async {
                final receipt = await service.delete(provider);
                if (!dialogContext.mounted) return;
                Navigator.pop(dialogContext);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      receipt.complete
                          ? l10n.providerKeyRemoved
                          : l10n.providerKeyRemovalIncomplete,
                    ),
                  ),
                );
              },
              child: Text(l10n.providerRemoveKey),
            ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.settingsCancelButton),
          ),
          TextButton(
            onPressed: () async {
              try {
                await service.importUnverified(provider, controller.text);
              } catch (_) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.providerStateStorageUnavailable),
                    ),
                  );
                }
              }
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            },
            child: Text(l10n.providerSaveUnverified),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await service.replaceAndVerify(provider, controller.text);
              } catch (_) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.providerStateStorageUnavailable),
                    ),
                  );
                }
              }
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            },
            child: Text(l10n.providerVerify),
          ),
        ],
      ),
    );
    await Future<void>.delayed(kThemeAnimationDuration);
    controller.dispose();
  }

  Future<void> _showDeleteAccountDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmWord = l10n.settingsDeleteConfirmWord;
    final confirmCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: LifePalette.of(context).bgPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: LifePalette.of(context).danger,
              size: 22,
            ),
            const SizedBox(width: 8),
            Text(l10n.settingsDeleteDialogTitle, style: LifeType.h2(ctx)),
          ],
        ),
        content: StatefulBuilder(
          builder: (ctx, setState) {
            final canDelete =
                confirmCtrl.text.trim().toUpperCase() ==
                confirmWord.toUpperCase();
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.settingsDeleteDialogIntro,
                  style: LifeType.body(ctx).copyWith(fontSize: 14),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.settingsDeleteDialogBulletData,
                  style: LifeType.caption(ctx).copyWith(fontSize: 12),
                ),
                Text(
                  l10n.settingsDeleteDialogBulletSubscription,
                  style: LifeType.caption(ctx).copyWith(fontSize: 12),
                ),
                Text(
                  l10n.settingsDeleteDialogBulletIrreversible,
                  style: LifeType.caption(ctx).copyWith(
                    fontSize: 12,
                    color: LifePalette.of(context).danger,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.settingsDeleteConfirmPrompt,
                  style: LifeType.caption(ctx).copyWith(fontSize: 12),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: confirmCtrl,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    hintText: confirmWord,
                    filled: true,
                    fillColor: LifePalette.of(context).bgInset,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: Text(
                        l10n.settingsCancelButton,
                        style: LifeType.body(
                          ctx,
                        ).copyWith(color: LifePalette.of(context).inkTertiary),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: canDelete
                            ? LifePalette.of(context).danger
                            : LifePalette.of(context).line,
                        foregroundColor: LifePalette.of(context).bgPrimary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: canDelete
                          ? () => Navigator.pop(ctx, true)
                          : null,
                      child: Text(l10n.settingsDeleteAccountButton),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );

    if (confirmed != true) return;
    void showMessage(String text) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Semantics(liveRegion: true, child: Text(text))),
      );
    }

    // LIFE-DEL-02: remote deletion first, then ALL local data of this device
    // (guest area and other accounts included; single-user device). The app
    // restarts from onboarding. The dialog copy (ARB, 17 languages) still
    // says "kapsam içi veriler"; it is vaguer than the behaviour, not false.
    // LIFE-181: a stale sign-in asks for ONE fresh sign-in, then retries once.
    final outcome = await runAccountDeletionFlow(
      auth: ref.read(authServiceProvider),
      delete: ({required afterFreshSignIn}) => ref
          .read(accountDeletionServiceProvider)
          .deleteAccountAndWipe(afterFreshSignIn: afterFreshSignIn),
      reauthenticate: () => _reauthenticateForDeletion(context),
    );
    if (!context.mounted) return;
    switch (outcome) {
      case AccountDeletionFlowOutcome.deleted:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.settingsAccountDeletedSnack)),
        );
        await Future.delayed(const Duration(seconds: 1));
        if (context.mounted) context.go('/');
      case AccountDeletionFlowOutcome.ownerUnavailable:
        // Preflight guarantees that no remote/local deletion was started. Only
        // this typed rejection may promise that the account/records were
        // retained.
        showMessage(l10n.settingsAccountOwnerDeletionUnavailable);
      case AccountDeletionFlowOutcome.reauthenticationCancelled:
        showMessage(l10n.settingsReauthCancelled);
      case AccountDeletionFlowOutcome.reauthenticatedAsOtherAccount:
        showMessage(l10n.settingsReauthOtherAccount);
      case AccountDeletionFlowOutcome.reauthenticationStillRequired:
        showMessage(l10n.settingsReauthStillRequired);
      case AccountDeletionFlowOutcome.failed:
        // Remote deletion unconfirmed: no local record was erased (provider
        // credentials were removed first); retry later.
        showMessage(l10n.settingsAccountDeleteFailedSnack(l10n.genericError));
    }
  }

  /// LIFE-181: explains why, then opens the EXISTING sign-in screen. True
  /// only when the user went through it and signed in.
  Future<bool> _reauthenticateForDeletion(BuildContext context) async {
    if (!context.mounted) return false;
    final l10n = AppLocalizations.of(context)!;
    final palette = LifePalette.of(context);
    final proceed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: palette.bgPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Semantics(
          header: true,
          child: Text(l10n.settingsReauthTitle, style: LifeType.h2(ctx)),
        ),
        content: Text(
          l10n.settingsReauthBody,
          style: LifeType.body(ctx).copyWith(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              l10n.settingsCancelButton,
              style: LifeType.body(ctx).copyWith(color: palette.inkTertiary),
            ),
          ),
          Semantics(
            button: true,
            label: l10n.settingsReauthButtonSemantics,
            excludeSemantics: true,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: palette.accent,
                foregroundColor: palette.bgPrimary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.settingsReauthButton),
            ),
          ),
        ],
      ),
    );
    if (proceed != true || !context.mounted) return false;
    final open = openSignInForAccountDeletion;
    if (open != null) return open(context);
    return await context.push<bool>('/auth') == true;
  }
}

/// F5.1 — uygulama kilidi anahtarı. Açmak da kapatmak da başarılı bir sistem
/// doğrulaması ister; cihazda doğrulama yoksa anahtar devre dışı görünür.
class _AppLockRow extends ConsumerStatefulWidget {
  const _AppLockRow({this.divider = true});

  final bool divider;

  @override
  ConsumerState<_AppLockRow> createState() => _AppLockRowState();
}

class _AppLockRowState extends ConsumerState<_AppLockRow> {
  bool? _available;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    ref.read(appLockAuthenticatorProvider).canAuthenticate().then((ok) {
      if (mounted) setState(() => _available = ok);
    });
  }

  Future<void> _toggle(bool next) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final outcome = await ref
          .read(appLockAuthenticatorProvider)
          .authenticate(l10n.appLockReason);
      if (outcome == AppLockOutcome.unavailable) {
        // Cihazda doğrulama kalmadıysa kapı zaten açık kalır; kapatmaya
        // izin ver ki ayar takılı kalmasın. Açmaya izin verme.
        if (!next) {
          await ref.read(appLockEnabledProvider.notifier).setEnabled(false);
        } else {
          messenger.showSnackBar(
            SnackBar(content: Text(l10n.appLockUnavailable)),
          );
        }
        if (mounted) setState(() => _available = false);
        return;
      }
      if (outcome != AppLockOutcome.success) return;
      await ref.read(appLockEnabledProvider.notifier).setEnabled(next);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final enabled = ref.watch(appLockEnabledProvider).value ?? false;
    final available = _available ?? false;
    final p = LifePalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: widget.divider
            ? Border(bottom: BorderSide(color: p.line))
            : null,
      ),
      child: Theme(
        data: Theme.of(context).copyWith(switchTheme: lifeSwitchTheme(p)),
        child: SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.appLockSettingTitle, style: LifeType.body(context)),
          subtitle: Text(
            available || enabled
                ? l10n.appLockSettingSub
                : l10n.appLockUnavailable,
            style: LifeType.caption(context),
          ),
          value: enabled,
          onChanged: (_busy || !(available || enabled)) ? null : _toggle,
        ),
      ),
    );
  }
}

typedef _RowBuilder = Widget Function(bool divider);

/// Bir [LifeRow] kurucusu; son satırda çizgi çizilmez.
_RowBuilder _r(String title, String sub, VoidCallback onTap) =>
    (divider) =>
        LifeRow(title: title, subtitle: sub, onTap: onTap, divider: divider);

/// Bölüm kartı: tek [LifeCard], içinde satırlar (en az 56 dp).
class _Section extends StatelessWidget {
  final List<_RowBuilder> rows;
  const _Section(this.rows);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: LifeCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) rows[i](i < rows.length - 1),
        ],
      ),
    ),
  );
}

/// Bölüm etiketi: 12/600 büyük harf, başlık anlamı taşır.
class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
    child: Semantics(
      header: true,
      child: Text(
        LifeType.upperOf(context, text),
        style: LifeType.label(context),
      ),
    ),
  );
}

/// Faz 2.2 — doktor/terapist PDF raporu akışı.
///
/// Premium gate: [PremiumFeature.doctorReport]; free kullanıcıyı paywall'a taşır.
/// PDF üretimi tamamen cihazda; sistem paylaşım sayfası kullanıcı onayıdır.
Future<void> _showDoctorReportSheet(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;

  final premium = ref.read(premiumServiceProvider);
  if (!premium.hasAccess(PremiumFeature.doctorReport)) {
    await showPaywall(context, contextLabel: l10n.settingsRowDoctorReportTitle);
    return;
  }
  if (!context.mounted) return;

  var days = 30;
  var generating = false;
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: LifePalette.of(context).bgPrimary,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheet) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          20 + MediaQuery.of(ctx).viewPadding.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.doctorReportPeriodTitle, style: LifeType.label(ctx)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                for (final (d, label) in [
                  (7, l10n.doctorReportPeriod7),
                  (30, l10n.doctorReportPeriod30),
                  (90, l10n.doctorReportPeriod90),
                ])
                  LifeChip(
                    label: label,
                    selected: days == d,
                    onTap: () => setSheet(() => days = d),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              l10n.doctorReportNote,
              style: LifeType.caption(
                ctx,
              ).copyWith(color: LifePalette.of(context).inkSecondary),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: LifePalette.of(context).accent,
                  foregroundColor: LifePalette.of(context).bgPrimary,
                  shape: const StadiumBorder(),
                ),
                onPressed: generating
                    ? null
                    : () async {
                        setSheet(() => generating = true);
                        try {
                          final bytes = await const DoctorReportService()
                              .buildHealthReport(days: days);
                          await Printing.sharePdf(
                            bytes: bytes,
                            filename: 'lifeos-health-report.pdf',
                          );
                          if (ctx.mounted) Navigator.of(ctx).pop();
                        } catch (e, st) {
                          if (!ctx.mounted) return;
                          setSheet(() => generating = false);
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            failureSnackBar(ctx, appFailureFrom(e, st)),
                          );
                        }
                      },
                child: generating
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.doctorReportGenerate),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
