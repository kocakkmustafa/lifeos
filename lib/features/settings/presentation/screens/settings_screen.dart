import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/atoms/app_card.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';

/// Privacy Policy URL — replace with actual GitHub Pages URL after publishing.
const _kPrivacyPolicyUrl = 'https://kocakkmustafa.github.io/lifeos/privacy';
const _kTermsOfServiceUrl = 'https://kocakkmustafa.github.io/lifeos/terms';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarCustom(title: 'Ayarlar'),
      body: ListView(padding: AppSpacing.screenPadding, children: [
        // ── Profile ──
        AppCard(child: Row(children: [
          CircleAvatar(radius: 28, backgroundColor: AppColors.primary,
            child: const Icon(Icons.person, color: Colors.white, size: 28)),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Profil', style: AppTypography.titleMedium),
            Text('Hesap ayarlari', style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
          ])),
          Icon(Icons.chevron_right, color: AppColors.textTertiary),
        ])),

        const SizedBox(height: AppSpacing.xl),

        // ── Modules ──
        _SectionTitle('Moduller'),
        _SettingsTile(icon: Icons.favorite, label: 'Saglik', color: AppColors.error,
          onTap: () => context.push('/health')),
        _SettingsTile(icon: Icons.account_balance_wallet, label: 'Finans', color: AppColors.secondary,
          onTap: () => context.push('/finance')),
        _SettingsTile(icon: Icons.school, label: 'Egitim', color: AppColors.tertiary,
          onTap: () => context.push('/education')),
        _SettingsTile(icon: Icons.self_improvement, label: 'Yasam', color: AppColors.warning,
          onTap: () => context.push('/life')),
        _SettingsTile(icon: Icons.repeat, label: 'Aliskanliklar', color: AppColors.primary,
          onTap: () => context.push('/habits')),
        _SettingsTile(icon: Icons.flag, label: 'Hedefler', color: AppColors.info,
          onTap: () => context.push('/goals')),
        _SettingsTile(icon: Icons.checklist, label: 'Rutinler', color: AppColors.primary,
          onTap: () => context.push('/routines')),

        const SizedBox(height: AppSpacing.lg),

        // ── AI & Analytics ──
        _SectionTitle('AI & Analiz'),
        _SettingsTile(icon: Icons.smart_toy, label: 'AI Koc', color: AppColors.tertiary,
          onTap: () => context.push('/ai-coach')),
        _SettingsTile(icon: Icons.score, label: 'Life Score', color: AppColors.primary,
          onTap: () => context.push('/life-score')),
        _SettingsTile(icon: Icons.insights, label: 'Insights', color: AppColors.secondary,
          onTap: () => context.push('/insights')),
        _SettingsTile(icon: Icons.auto_graph, label: 'Predictive', color: AppColors.info,
          onTap: () => context.push('/predictive')),

        const SizedBox(height: AppSpacing.lg),

        // ── Tools ──
        _SectionTitle('Araclar'),
        _SettingsTile(icon: Icons.lock, label: 'Vault', color: AppColors.warning,
          onTap: () => context.push('/vault')),
        _SettingsTile(icon: Icons.dashboard_customize, label: 'Ozel Metrikler', color: AppColors.tertiary,
          onTap: () => context.push('/custom-metrics')),
        _SettingsTile(icon: Icons.location_on, label: 'Konum Ayarlari', color: AppColors.error,
          onTap: () => context.push('/location-setup')),
        _SettingsTile(icon: Icons.bolt, label: 'Enerji Butcesi', color: AppColors.warning,
          onTap: () => context.push('/energy-budget')),
        _SettingsTile(icon: Icons.psychology, label: 'Alter Ego', color: AppColors.tertiary,
          onTap: () => context.push('/alter-ego')),
        _SettingsTile(icon: Icons.compare_arrows, label: 'Kararlar', color: AppColors.secondary,
          onTap: () => context.push('/decisions')),
        _SettingsTile(icon: Icons.dark_mode, label: 'Shadow Work', color: AppColors.textSecondary,
          onTap: () => context.push('/shadow')),
        _SettingsTile(icon: Icons.theater_comedy, label: 'Persona', color: AppColors.info,
          onTap: () => context.push('/persona')),

        const SizedBox(height: AppSpacing.lg),

        // ── App Settings ──
        _SectionTitle('Uygulama'),
        _SettingsTile(icon: Icons.language, label: 'Dil', color: AppColors.primary, onTap: () {}),
        _SettingsTile(icon: Icons.notifications_outlined, label: 'Bildirimler', color: AppColors.secondary, onTap: () {}),
        _SettingsTile(icon: Icons.download, label: 'Veriyi Indir (JSON)', color: AppColors.warning, onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('JSON export hazirlaniyor...')),
          );
        }),
        _SettingsTile(icon: Icons.restore, label: 'Satin Alimalari Geri Yukle', color: AppColors.info, onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Satin alimlar kontrol ediliyor...')),
          );
        }),

        const SizedBox(height: AppSpacing.lg),

        // ── Legal ──
        _SectionTitle('Yasal'),
        _SettingsTile(icon: Icons.privacy_tip, label: 'Gizlilik Politikasi', color: AppColors.primary,
          onTap: () => launchUrl(Uri.parse(_kPrivacyPolicyUrl))),
        _SettingsTile(icon: Icons.description, label: 'Kullanim Sartlari', color: AppColors.secondary,
          onTap: () => launchUrl(Uri.parse(_kTermsOfServiceUrl))),
        _SettingsTile(icon: Icons.delete_forever, label: 'Hesabi Sil', color: AppColors.error,
          onTap: () => _showDeleteAccountDialog(context, ref)),

        const SizedBox(height: AppSpacing.lg),

        // ── Premium ──
        AppCard(gradient: AppColors.primaryGradient, child: InkWell(
          onTap: () => context.push('/premium'),
          child: Row(children: [
            const Icon(Icons.workspace_premium, color: Colors.white, size: 32),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Premium', style: AppTypography.titleMedium.copyWith(color: Colors.white)),
              Text('Tum ozellikleri ac', style: AppTypography.bodySmall.copyWith(color: Colors.white70)),
            ])),
            const Icon(Icons.chevron_right, color: Colors.white),
          ]),
        )),

        const SizedBox(height: AppSpacing.lg),

        // ── About ──
        Center(child: Text('LifeOS v1.0.0', style: AppTypography.labelSmall.copyWith(color: AppColors.textTertiary))),
        const SizedBox(height: AppSpacing.xxl),
      ]),
    );
  }

  void _showDeleteAccountDialog(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Hesabi Sil'),
        content: const Text(
          'Tum verileriniz kalici olarak silinecektir. Bu islem geri alinamaz.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Vazgec'),
          ),
          TextButton(
            onPressed: () async {
              final db = ref.read(databaseProvider);
              // Delete all user data from all tables
              await db.customStatement('DELETE FROM today_entries');
              await db.customStatement('DELETE FROM sleep_logs');
              await db.customStatement('DELETE FROM workout_logs');
              await db.customStatement('DELETE FROM nutrition_logs');
              await db.customStatement('DELETE FROM finance_entries');
              await db.customStatement('DELETE FROM budgets');
              await db.customStatement('DELETE FROM habits');
              await db.customStatement('DELETE FROM habit_logs');
              await db.customStatement('DELETE FROM goals');
              await db.customStatement('DELETE FROM journal_entries');
              await db.customStatement('DELETE FROM chat_messages');
              await db.customStatement('DELETE FROM vault_items');
              await db.customStatement('DELETE FROM custom_metrics');
              await db.customStatement('DELETE FROM custom_metric_logs');
              await db.customStatement('DELETE FROM life_scores');
              await db.customStatement('DELETE FROM correlations');
              await db.customStatement('DELETE FROM insights');
              await db.customStatement('DELETE FROM routines');
              await db.customStatement('DELETE FROM today_checklist');
              await db.customStatement('DELETE FROM decisions');
              await db.customStatement('DELETE FROM commitments');
              await db.customStatement('DELETE FROM alter_egos');
              await db.customStatement('DELETE FROM study_sessions');
              await db.customStatement('DELETE FROM books');
              await db.customStatement('DELETE FROM courses');
              await db.customStatement('DELETE FROM flashcards');
              await db.customStatement('DELETE FROM flashcard_reviews');
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Tum veriler silindi.')),
                );
                context.go('/onboarding');
              }
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);
  final String title;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm, left: AppSpacing.xxs),
      child: Text(title, style: AppTypography.labelLarge.copyWith(color: AppColors.textSecondary)),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({required this.icon, required this.label, required this.color, required this.onTap});
  final IconData icon; final String label; final Color color; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
      child: AppCard(child: InkWell(onTap: onTap, child: Row(children: [
        Container(width: 36, height: 36,
          decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: AppSpacing.borderRadiusSm),
          child: Icon(icon, color: color, size: 20)),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(label, style: AppTypography.bodyLarge)),
        Icon(Icons.chevron_right, color: AppColors.textTertiary, size: 20),
      ]))),
    );
  }
}
