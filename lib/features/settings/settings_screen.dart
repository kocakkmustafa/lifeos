import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:printing/printing.dart';

import 'package:lifeos/core/export/doctor_report_service.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/services/theme_mode_provider.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/settings` — Claude Design V2.
///
/// Flat list of settings sections. Three-tier ink, hairline dividers,
/// no cards, no glassmorphism. Every row is a tap-target to a
/// dedicated screen.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final l10n = AppLocalizations.of(context)!;
    // Oturum durumuna duyarlı hesap satırı: girişliyse "Oturumu kapat",
    // değilse "Giriş yap". authUserProvider stream'i auth değişiminde satırı
    // canlı günceller; stream henüz değer yaymadıysa currentUser'a düşülür.
    final authUserAsync = ref.watch(authUserProvider);
    final currentUser =
        authUserAsync.valueOrNull ?? ref.watch(authServiceProvider).currentUser;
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
          Text(l10n.settingsHeroTitle,
              style: LifeType.h1(context).copyWith(fontSize: 24)),
          const SizedBox(height: 10),

          // ── Görünüm ──────────────────────────────────────
          Text(l10n.settingsSectionAppearance,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          _ThemeSegment(
            mode: themeMode,
            onChanged: (m) =>
                ref.read(themeModeProvider.notifier).setThemeMode(m),
          ),

          // ── Profil ───────────────────────────────────────
          const SizedBox(height: LifeTokens.space5),
          Text(l10n.settingsSectionProfile,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          _Row(
            title: l10n.settingsRowIdentityTitle,
            sub: l10n.settingsRowIdentitySub,
            onTap: () => context.push('/settings/profile'),
          ),
          _Row(
            title: l10n.settingsRowMentorPersonaTitle,
            sub: l10n.settingsRowMentorPersonaSub,
            onTap: () => context.push('/settings/mentor-persona'),
          ),
          _Row(
            title: l10n.settingsRowAiMemoryTitle,
            sub: l10n.settingsRowAiMemorySub,
            onTap: () => context.push('/settings/ai-memory'),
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
          _Row(
            title: l10n.settingsRowHouseholdTitle,
            sub: l10n.settingsRowHouseholdSub,
            onTap: () => context.push('/settings/household'),
          ),

          // ── Finans ───────────────────────────────────────
          const SizedBox(height: LifeTokens.space5),
          Text(l10n.settingsSectionFinance,
              style: LifeType.sectionLabel(context)),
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
          Text(l10n.settingsSectionAccount,
              style: LifeType.sectionLabel(context)),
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

          // ── Veri ─────────────────────────────────────────
          const SizedBox(height: LifeTokens.space5),
          Text(l10n.settingsSectionData,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          _Row(
            title: l10n.settingsRowCategoriesTitle,
            sub: l10n.settingsRowCategoriesSub,
            onTap: () => context.push('/categories'),
          ),
          _Row(
            title: l10n.settingsRowTemplateLibraryTitle,
            sub: l10n.settingsRowTemplateLibrarySub,
            onTap: () => context.push('/templates/library'),
          ),
          _Row(
            title: l10n.settingsRowSyncNowTitle,
            sub: l10n.settingsRowSyncNowSub,
            onTap: () async {
              await SyncService.syncNow();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text(l10n.settingsSyncStartedSnack)),
                );
              }
            },
          ),
          _Row(
            title: l10n.settingsRowExportTitle,
            sub: l10n.settingsRowExportSub,
            onTap: () => context.push('/settings/export'),
          ),
          // Faz 2.2: doktor/terapist PDF raporu (Pro — PremiumFeature.exportPdf).
          _Row(
            title: l10n.settingsRowDoctorReportTitle,
            sub: l10n.settingsRowDoctorReportSub,
            onTap: () => _showDoctorReportSheet(context, ref),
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
          Text(l10n.settingsSectionDiagnostics,
              style: LifeType.sectionLabel(context)),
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
          Text(l10n.settingsSectionAccountActions,
              style: LifeType.sectionLabel(context)),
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
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: LifeTokens.line)),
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
        backgroundColor: LifeTokens.bgPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        title: Text(l10n.settingsSignOutDialogTitle, style: LifeType.h2(ctx)),
        content: Text(
          l10n.settingsSignOutDialogBody,
          style: LifeType.body(ctx).copyWith(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.settingsCancelButton,
                style: LifeType.body(ctx)
                    .copyWith(color: LifeTokens.inkTertiary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: LifeTokens.danger,
              foregroundColor: LifeTokens.bgPrimary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.settingsRowSignOutTitle),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(authServiceProvider).signOut();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.settingsSignedOutSnack)),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.settingsSignOutFailedSnack(e))),
      );
    }
  }

  Future<void> _showDeleteAccountDialog(
      BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmWord = l10n.settingsDeleteConfirmWord;
    final confirmCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: LifeTokens.bgPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded,
                color: LifeTokens.danger, size: 22),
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
                Text(l10n.settingsDeleteDialogBulletData,
                    style: LifeType.caption(ctx).copyWith(fontSize: 12)),
                Text(
                    l10n.settingsDeleteDialogBulletSubscription,
                    style: LifeType.caption(ctx).copyWith(fontSize: 12)),
                Text(l10n.settingsDeleteDialogBulletIrreversible,
                    style: LifeType.caption(ctx).copyWith(
                        fontSize: 12, color: LifeTokens.danger)),
                const SizedBox(height: 14),
                Text(l10n.settingsDeleteConfirmPrompt,
                    style: LifeType.caption(ctx).copyWith(fontSize: 12)),
                const SizedBox(height: 8),
                TextField(
                  controller: confirmCtrl,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    hintText: confirmWord,
                    filled: true,
                    fillColor: LifeTokens.bgInset,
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
                      child: Text(l10n.settingsCancelButton,
                          style: LifeType.body(ctx).copyWith(
                              color: LifeTokens.inkTertiary)),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: canDelete
                            ? LifeTokens.danger
                            : LifeTokens.line,
                        foregroundColor: LifeTokens.bgPrimary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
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
    final userId = ref.read(authServiceProvider).currentUser?.id;
    try {
      await ref.read(authServiceProvider).deleteAccount();
      // Yerel izleri de sil — hesap silme cihazda kişisel veri BIRAKMAMALI
      // (Apple 5.1.1(v) hesap silme beklentisi). deleteAccount() sonunda
      // signOut tetiklediği için scope 'guest'e dönmüş olabilir; sahibin
      // scope'unu geri sabitleyip onun verisini, ardından guest scope'taki
      // (giriş öncesi) veriyi temizliyoruz. Onboarding bayrağı da sıfırlanır
      // → uygulama ilk-kurulum durumuna döner.
      if (userId != null) {
        ScopeService.setCurrentUserId(userId);
        await HiveService.clearAllUserData();
      }
      ScopeService.setCurrentUserId(null);
      await HiveService.clearAllUserData();
      await HiveService.writeOnboardingCompleted(false);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(l10n.settingsAccountDeletedSnack)),
      );
      await Future.delayed(const Duration(seconds: 1));
      if (context.mounted) {
        context.go('/onboarding');
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.settingsAccountDeleteFailedSnack(e))),
      );
    }
  }
}

class _ThemeSegment extends StatelessWidget {
  final ThemeMode mode;
  final ValueChanged<ThemeMode> onChanged;
  const _ThemeSegment({required this.mode, required this.onChanged});

  Widget _btn(BuildContext c, ThemeMode m, String label) {
    final on = mode == m;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(m),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: on ? LifeTokens.bgPrimary : Colors.transparent,
            borderRadius: BorderRadius.circular(7),
            boxShadow: on
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    )
                  ]
                : null,
          ),
          child: Text(
            label,
            style: LifeType.body(c).copyWith(
              fontSize: 14,
              color: on ? LifeTokens.inkPrimary : LifeTokens.inkSecondary,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: LifeTokens.bgElevated,
        border: Border.all(color: LifeTokens.line),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          _btn(context, ThemeMode.system, l10n.settingsThemeSystem),
          _btn(context, ThemeMode.light, l10n.settingsThemeLight),
          _btn(context, ThemeMode.dark, l10n.settingsThemeDark),
        ],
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
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: Border(
            top: const BorderSide(color: LifeTokens.line),
            bottom: isLast
                ? const BorderSide(color: LifeTokens.line)
                : BorderSide.none,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: LifeType.h2(context).copyWith(fontSize: 15)),
                  const SizedBox(height: 2),
                  Text(sub,
                      style: LifeType.caption(context).copyWith(fontSize: 12)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right,
                size: 18, color: LifeTokens.inkTertiary),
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
    await showPaywall(context,
        contextLabel: l10n.settingsRowDoctorReportTitle);
    return;
  }
  if (!context.mounted) return;

  var days = 30;
  var generating = false;
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: LifeTokens.bgPrimary,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheet) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, 20 + MediaQuery.of(ctx).viewPadding.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.doctorReportPeriodTitle,
                style: LifeType.sectionLabel(ctx)),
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
                    selectedColor: LifeTokens.accentSoft,
                    onSelected: (_) => setSheet(() => days = d),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              l10n.doctorReportNote,
              style: LifeType.caption(ctx)
                  .copyWith(fontSize: 11.5, color: LifeTokens.inkTertiary),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: LifeTokens.accent,
                  foregroundColor: LifeTokens.bgPrimary,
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
                          ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                            content: Text(l10n.doctorReportFailed('$e')),
                          ));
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
