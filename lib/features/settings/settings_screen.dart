import 'package:lifeos/features/settings/domain/mcp_connect_service.dart';
import 'package:lifeos/features/settings/language_controls.dart';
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
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/features/paywall/entitlement_repair_banner.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';
import 'package:lifeos/features/settings/appearance_preferences.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/app_lock_providers.dart';
import 'package:lifeos/core/security/app_lock.dart';

/// `/settings` — Claude Design V2.
///
/// Flat list of settings sections. Three-tier ink, hairline dividers,
/// no cards, no glassmorphism. Every row is a tap-target to a
/// dedicated screen.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    // Oturum durumuna duyarlı hesap satırı: girişliyse "Oturumu kapat",
    // değilse "Giriş yap". authUserProvider stream'i auth değişiminde satırı
    // canlı günceller; stream henüz değer yaymadıysa currentUser'a düşülür.
    final authUserAsync = ref.watch(authUserProvider);
    final currentUser =
        authUserAsync.value ?? ref.watch(authServiceProvider).currentUser;
    final signedIn = currentUser != null;
    final userEmail = currentUser?.email;
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: l10n.settingsTopBarTitle,
        sync: SyncStatus.synced,
      ),
      bottomBar: const LifeMainTabs(activeId: 'me'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(
            l10n.settingsHeroTitle,
            style: LifeType.h1(context).copyWith(fontSize: 24),
          ),
          const SizedBox(height: 10),
          Text(l10n.v6AppearanceTitle, style: LifeType.sectionLabel(context)),
          const SizedBox(height: 10),
          const LanguageControls(),
          const SizedBox(height: 16),
          const AppearanceControls(),
          const SizedBox(height: 16),
          // LIFEOS-P0-05: the production consumer of isEntitlementVerified.
          // Renders nothing unless a paid entitlement has gone unconfirmed
          // past the grace window; it never gates anything.
          const EntitlementRepairBanner(),
          // NOT: Tema seçici kaldırıldı — tasarım dili bilinçli light-only
          // (5 Claude Design brief'i de böyle). Gerçek dark mode, LifeTokens'ın
          // tüm sabit renklerini brightness-aware'e taşıyan ayrı bir ark olur.
          // Ölü buton bırakmamak için (vizyon) segment kaldırıldı.

          // ── Profil ───────────────────────────────────────
          const SizedBox(height: LifeTokens.space5),
          Text(
            l10n.settingsSectionProfile,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: LifeTokens.space2),
          _Row(
            title: l10n.settingsRowIdentityTitle,
            sub: l10n.settingsRowIdentitySub,
            onTap: () => context.push('/settings/profile'),
          ),
          // AI yokken (bayrak kapalı ya da gateway erişilemez) "AI" demeyen
          // nötr adlar: hafıza yerel, onaylı içgörülerden türer.
          _Row(
            title: watchAiAvailable(ref)
                ? l10n.settingsRowMentorPersonaTitle
                : l10n.settingsRowCoachingTitle,
            sub: watchAiAvailable(ref)
                ? l10n.settingsRowMentorPersonaSub
                : l10n.settingsRowCoachingSub,
            onTap: () => context.push('/settings/mentor-persona'),
          ),
          _Row(
            title: watchAiAvailable(ref)
                ? l10n.settingsRowAiMemoryTitle
                : l10n.settingsRowMemoryTitle,
            sub: watchAiAvailable(ref)
                ? l10n.settingsRowAiMemorySub
                : l10n.settingsRowMemorySub,
            onTap: () => context.push('/settings/ai-memory'),
          ),
          // FK3: kişi kartları yalnız cihazda; K3 kapalıysa ekran açıklar.
          _Row(
            title: l10n.peopleTitle,
            sub: l10n.peopleSettingsSub,
            onTap: () => context.push('/settings/people'),
          ),
          // K6-A: sunucu canlı ve kurucu onaylı olana kadar bayrakla gizli.
          if (McpConfig.enabled)
            _Row(
              title: l10n.mcpSettingsTitle,
              sub: l10n.mcpSettingsSub,
              onTap: () => context.push('/settings/mcp'),
            ),
          _Row(
            title: l10n.settingsRowRoutinesTitle,
            sub: l10n.settingsRowRoutinesSub,
            onTap: () => context.push('/routines'),
          ),
          _Row(
            title: l10n.settingsRowInsightsTitle,
            sub: l10n.settingsRowInsightsSub,
            onTap: () => context.push('/routines/insights'),
          ),
          _Row(
            title: l10n.settingsRowBrainSetupTitle,
            sub: l10n.settingsRowBrainSetupSub,
            onTap: () => context.push('/brain/setup'),
          ),
          _Row(
            title: l10n.settingsRowBrainInsightsTitle,
            sub: l10n.settingsRowBrainInsightsSub,
            onTap: () => context.push('/brain/insights'),
          ),
          // Z-Report processing needs online AI; hidden until it is live.
          if (watchAiAvailable(ref))
            _Row(
              title: l10n.settingsRowZReportTitle,
              sub: l10n.settingsRowZReportSub,
              onTap: () => context.push('/brain/z-report'),
            ),
          _Row(
            title: l10n.settingsRowBrainSettingsTitle,
            sub: l10n.settingsRowBrainSettingsSub,
            onTap: () => context.push('/brain/settings'),
          ),
          _Row(
            title: l10n.settingsRowProgramsTitle,
            sub: l10n.settingsRowProgramsSub,
            onTap: () => context.push('/programs'),
          ),
          // v2 C dalgası (2026-07-29): Hane satırı söküldü — sunucu tarafı
          // üretime hiç uygulanmadı (L-041: tablolar yok), kullanıcı ham hata
          // görüyordu. Tasarım workspace'te (L-026) duruyor; sunucu şeması
          // kurulursa git tarihinden geri getirilebilir.

          // ── Finans ───────────────────────────────────────
          const SizedBox(height: LifeTokens.space5),
          Text(
            l10n.settingsSectionFinance,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: LifeTokens.space2),
          _Row(
            title: l10n.settingsRowCategoryRulesTitle,
            sub: l10n.settingsRowCategoryRulesSub,
            onTap: () => context.push('/settings/finance-rules'),
          ),
          _Row(
            title: l10n.settingsRowSubscriptionsTitle,
            sub: l10n.settingsRowSubscriptionsSub,
            onTap: () => context.push('/finance/subscriptions'),
          ),

          // ── Hesap ────────────────────────────────────────
          const SizedBox(height: LifeTokens.space5),
          Text(
            l10n.settingsSectionAccount,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: LifeTokens.space2),
          if (signedIn)
            _Row(
              title: l10n.settingsRowSignOutTitle,
              sub: (userEmail != null && userEmail.isNotEmpty)
                  ? userEmail
                  : l10n.settingsRowSignOutSub,
              onTap: () => _confirmSignOut(context, ref),
              isLast: false,
            )
          else
            _Row(
              title: l10n.settingsRowSignInTitle,
              sub: l10n.settingsRowSignInSub,
              onTap: () => context.push('/auth'),
              isLast: false,
            ),
          _Row(
            title: l10n.settingsRowPlansTitle,
            sub: l10n.settingsRowPlansSub,
            onTap: () => context.push('/paywall'),
          ),
          _Row(
            title: l10n.providerKeysTitle,
            sub: l10n.providerKeysSubtitle,
            onTap: () => _showProviderList(context, ref),
          ),

          // ── Veri ─────────────────────────────────────────
          const SizedBox(height: LifeTokens.space5),
          Text(l10n.settingsSectionData, style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          _Row(
            title: l10n.settingsRowCategoriesTitle,
            sub: l10n.settingsRowCategoriesSub,
            onTap: () => context.push('/categories'),
          ),
          // v2 L-021 triyajı — BAĞLANDI. `/categories/archived` yazılmıştı
          // ama hiçbir UI kaynağı yoktu; arşivlenmiş kategorileri görmenin
          // tek yolu buydu.
          _Row(
            title: l10n.settingsRowArchivedCategoriesTitle,
            sub: l10n.settingsRowArchivedCategoriesSub,
            onTap: () => context.push('/categories/archived'),
          ),
          _Row(
            title: l10n.settingsRowTrackersTitle,
            sub: l10n.settingsRowTrackersSub,
            onTap: () => context.push('/trackers'),
          ),
          _Row(
            title: l10n.settingsRowTemplateLibraryTitle,
            sub: l10n.settingsRowTemplateLibrarySub,
            onTap: () => context.push('/templates/library'),
          ),
          // LOS-03 pre-fix: no UI can enable sync yet, so syncNow() returned
          // early and the snack reported "Sync complete" for a sync that never
          // ran. The row exists only while sync is actually enabled.
          if (SyncService.isEnabled)
            _Row(
              title: l10n.settingsRowSyncNowTitle,
              sub: l10n.settingsRowSyncNowSub,
              onTap: () async {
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
                // v2 B3 (denetim 2026-07-29): eskiden sonuç ne olursa olsun
                // "senkron başlatıldı" gösteriliyordu; gerçek hata yalnız
                // tanılama dökümünde yaşıyordu. Sonuç artık gerçek durumdan
                // okunur ve dürüstçe raporlanır.
                final messenger = ScaffoldMessenger.of(context);
                await SyncService.syncNow();
                final meta = HiveService.readScopedMeta();
                final failed = meta['syncStatus'] == 'error';
                final err = (meta['lastSyncError'] as String?) ?? '';
                if (context.mounted) {
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(
                        failed
                            ? l10n.settingsSyncFailedSnack(
                                err.length > 80
                                    ? '${err.substring(0, 80)}…'
                                    : err,
                              )
                            : l10n.settingsSyncDoneSnack,
                      ),
                      duration: const Duration(seconds: 4),
                    ),
                  );
                }
              },
            ),
          _Row(
            title: l10n.settingsRowExportTitle,
            sub: l10n.settingsRowExportSub,
            // Pro gate: data export (PDF/CSV) — PremiumFeature.exportPdf.
            onTap: () async {
              if (!ref
                  .read(premiumServiceProvider)
                  .hasAccess(PremiumFeature.exportPdf)) {
                await showPaywall(
                  context,
                  contextLabel: l10n.settingsRowExportTitle,
                );
                return;
              }
              if (context.mounted) context.push('/settings/export');
            },
          ),
          _Row(
            title: l10n.settingsRowImportTitle,
            sub: l10n.settingsRowImportSub,
            onTap: () => context.push('/settings/import'),
          ),
          // Faz 2.2: doktor/terapist PDF raporu (Pro — PremiumFeature.exportPdf).
          _Row(
            title: l10n.settingsRowDoctorReportTitle,
            sub: l10n.settingsRowDoctorReportSub,
            onTap: () => _showDoctorReportSheet(context, ref),
          ),
          // LIFE-142 PR3: telefon değiştirirken verileri şifreli dosyayla taşıma.
          _Row(
            title: l10n.xferFeatureName,
            sub: l10n.xferSettingsSub,
            onTap: () => context.push('/settings/transfer'),
          ),
          _Row(
            title: l10n.settingsRowBackupTitle,
            sub: l10n.settingsRowBackupSub,
            onTap: () => context.push('/settings/backup'),
          ),
          _Row(
            title: l10n.settingsRowArchiveTitle,
            sub: l10n.settingsRowArchiveSub,
            onTap: () => context.push('/settings/archive-center'),
          ),

          // ── Geliştirici / Tanılama ───────────────────────
          const SizedBox(height: LifeTokens.space5),
          Text(
            l10n.settingsSectionDiagnostics,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: LifeTokens.space2),
          _Row(
            title: l10n.settingsRowDiagnosticsTitle,
            sub: l10n.settingsRowDiagnosticsSub,
            onTap: () => context.push('/settings/diagnostics'),
          ),
          _Row(
            title: l10n.settingsRowHealthLogsTitle,
            sub: l10n.settingsRowHealthLogsSub,
            onTap: () => context.push('/settings/health-logs'),
          ),
          _Row(
            title: l10n.settingsRowYourDataTitle,
            sub: l10n.settingsRowYourDataSub,
            onTap: () => context.push('/settings/your-data'),
          ),
const _AppLockRow(),
          _Row(
            title: l10n.settingsRowPrivacyTitle,
            sub: l10n.settingsRowPrivacySub,
            onTap: () => context.push('/settings/privacy'),
          ),
          _Row(
            title: l10n.settingsRowPrivacyPolicyTitle,
            sub: l10n.settingsRowPrivacyPolicySub,
            onTap: () => context.push('/legal/privacy'),
          ),
          _Row(
            title: l10n.settingsRowTermsTitle,
            sub: l10n.settingsRowTermsSub,
            onTap: () => context.push('/legal/terms'),
          ),

          // ── Hesap işlemleri ──────────────────────────────
          const SizedBox(height: LifeTokens.space5),
          Text(
            l10n.settingsSectionAccountActions,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: LifeTokens.space2),
          _Row(
            title: l10n.settingsRowDeleteAccountTitle,
            sub: l10n.settingsRowDeleteAccountSub,
            onTap: () => _showDeleteAccountDialog(context, ref),
            isLast: true,
          ),

          const SizedBox(height: LifeTokens.space5),
          Container(
            padding: const EdgeInsets.only(top: 18),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: LifePalette.of(context).line),
              ),
            ),
            child: Text(
              l10n.settingsAppFooter,
              style: LifeType.caption(context).copyWith(fontSize: 11),
            ),
          ),
        ],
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
              await service.importUnverified(provider, controller.text);
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            },
            child: Text(l10n.providerSaveUnverified),
          ),
          ElevatedButton(
            onPressed: () async {
              await service.replaceAndVerify(provider, controller.text);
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
    void showFailure({bool ownerPurgeUnavailable = false}) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ownerPurgeUnavailable
                ? l10n.settingsAccountOwnerDeletionUnavailable
                : l10n.settingsAccountDeleteFailedSnack(l10n.genericError),
          ),
        ),
      );
    }

    try {
      // Account-only erasure (lifeos-02): remote deletion first, then only
      // this account's on-device records; the device stays usable as guest.
      final receipt = await ref
          .read(accountDeletionServiceProvider)
          .deleteAccountAndWipe();
      if (!context.mounted) return;
      if (receipt.remoteSucceeded) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.settingsAccountDeletedSnack)),
        );
        await Future.delayed(const Duration(seconds: 1));
        if (context.mounted) context.go('/');
        return;
      }
      showFailure();
    } on AccountOwnerPurgeUnavailable {
      // Preflight guarantees that no remote/local deletion was started. Only
      // this typed rejection may promise that the account/records were retained.
      showFailure(ownerPurgeUnavailable: true);
    } on AccountRemoteDeletionFailed {
      // Remote deletion unconfirmed: nothing local was erased; retry later.
      showFailure();
    } catch (_) {
      showFailure();
    }
  }
}

/// F5.1 — uygulama kilidi anahtarı. Açmak da kapatmak da başarılı bir sistem
/// doğrulaması ister; cihazda doğrulama yoksa anahtar devre dışı görünür.
class _AppLockRow extends ConsumerStatefulWidget {
  const _AppLockRow();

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
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: LifeGlass(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.appLockSettingTitle,
                    style: LifeType.h2(context).copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    available || enabled
                        ? l10n.appLockSettingSub
                        : l10n.appLockUnavailable,
                    style: LifeType.caption(context).copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            Switch.adaptive(
              value: enabled,
              onChanged: (_busy || !(available || enabled)) ? null : _toggle,
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String title;
  final String sub;
  final VoidCallback onTap;
  final bool isLast;
  const _Row({
    required this.title,
    required this.sub,
    required this.onTap,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: LifeGlass(
        onTap: onTap,
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: LifeType.h2(context).copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    sub,
                    style: LifeType.caption(context).copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              size: 18,
              color: LifePalette.of(context).inkTertiary,
            ),
          ],
        ),
      ),
    );
  }
}

/// Faz 2.2 — doktor/terapist PDF raporu akışı.
///
/// Pro gate: [PremiumFeature.exportPdf]; free kullanıcıyı paywall'a taşır.
/// PDF üretimi tamamen cihazda; sistem paylaşım sayfası kullanıcı onayıdır.
Future<void> _showDoctorReportSheet(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;

  final premium = ref.read(premiumServiceProvider);
  if (!premium.hasAccess(PremiumFeature.exportPdf)) {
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
            Text(
              l10n.doctorReportPeriodTitle,
              style: LifeType.sectionLabel(ctx),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                for (final (d, label) in [
                  (7, l10n.doctorReportPeriod7),
                  (30, l10n.doctorReportPeriod30),
                  (90, l10n.doctorReportPeriod90),
                ])
                  ChoiceChip(
                    label: Text(label),
                    selected: days == d,
                    selectedColor: LifePalette.of(context).accentSoft,
                    onSelected: (_) => setSheet(() => days = d),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              l10n.doctorReportNote,
              style: LifeType.caption(ctx).copyWith(
                fontSize: 11.5,
                color: LifePalette.of(context).inkTertiary,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 44,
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
                        } catch (e) {
                          if (!ctx.mounted) return;
                          setSheet(() => generating = false);
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            SnackBar(
                              content: Text(l10n.doctorReportFailed('$e')),
                            ),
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
