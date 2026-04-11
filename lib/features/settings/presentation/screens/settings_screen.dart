import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/atoms/app_card.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';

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
        _SettingsTile(icon: Icons.storage, label: 'Veri Yonetimi', color: AppColors.warning, onTap: () {}),
        _SettingsTile(icon: Icons.shield_outlined, label: 'Gizlilik', color: AppColors.error, onTap: () {}),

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
        Center(child: Text('LifeOS v2.0.0', style: AppTypography.labelSmall.copyWith(color: AppColors.textTertiary))),
        const SizedBox(height: AppSpacing.xxl),
      ]),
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
