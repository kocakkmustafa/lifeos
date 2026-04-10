import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../../../analytics/presentation/screens/weekly_review_screen.dart';
import '../../../analytics/presentation/screens/analytics_dashboard_screen.dart';
import '../../../analytics/presentation/screens/analytics_tabs_screen.dart';
import '../../../analytics/presentation/screens/correlation_matrix_screen.dart';
import '../../../analytics/presentation/screens/summary_history_screen.dart';
import '../../../ai_coach/presentation/screens/chat_screen.dart';
import '../../../life_score/presentation/screens/life_score_screen.dart';
import '../../../correlation/presentation/screens/insights_screen.dart';
import '../../../location/presentation/screens/location_setup_screen.dart';
import '../../../alter_ego/presentation/screens/alter_ego_screen.dart';
import '../../../shadow/presentation/screens/shadow_screen.dart';
import '../../../energy/presentation/screens/energy_budget_screen.dart';
import '../../../decisions/presentation/screens/decisions_screen.dart';
import '../../../journal/presentation/screens/journal_screen.dart';
import '../../../persona/presentation/screens/persona_screen.dart';
import '../../../predictive/presentation/screens/predictive_screen.dart';
import '../../../premium/presentation/screens/paywall_screen.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../routines/presentation/screens/routine_list_screen.dart';
import '../../../vault/presentation/screens/vault_screen.dart';
import '../../../custom_metrics/presentation/screens/custom_metric_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userIdAsync = ref.watch(currentUserIdProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Ayarlar')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            // Profile
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Profil', style: AppTextStyles.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  userIdAsync.when(
                    data: (id) => Text('Kullanıcı ID: $id',
                        style: AppTextStyles.bodyMedium),
                    loading: () => const CircularProgressIndicator(),
                    error: (_, _) => const Text('Hata'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // ── Genel ──
            _SectionHeader(title: 'Genel'),
            _NavTile(
              icon: Icons.palette,
              color: AppColors.tertiary,
              title: 'Tema',
              subtitle: 'Dark Glassmorphism (sabit)',
            ),
            _NavTile(
              icon: Icons.notifications,
              color: AppColors.secondary,
              title: 'Bildirimler',
              subtitle: 'Günlük hatırlatıcılar',
              trailing: Switch(
                value: true,
                onChanged: (_) {},
                activeThumbColor: AppColors.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // ── Günlük ──
            _SectionHeader(title: 'Günlük'),
            _NavTile(
              icon: Icons.dashboard,
              color: AppColors.primary,
              title: 'Dashboard',
              onTap: () => _push(context, const HomeScreen()),
            ),
            _NavTile(
              icon: Icons.checklist,
              color: AppColors.secondary,
              title: 'Rutinler',
              onTap: () => _push(context, const RoutineListScreen()),
            ),
            _NavTile(
              icon: Icons.auto_stories,
              color: AppColors.tertiary,
              title: 'Life Journal',
              onTap: () => _push(context, const JournalScreen()),
            ),
            _NavTile(
              icon: Icons.lock,
              color: AppColors.info,
              title: 'Vault',
              onTap: () => _push(context, const VaultScreen()),
            ),
            const SizedBox(height: AppSpacing.lg),

            // ── AI & Analiz ──
            _SectionHeader(title: 'AI & Analiz'),
            _NavTile(
              icon: Icons.smart_toy,
              color: AppColors.primary,
              title: 'AI Koç',
              onTap: () => _push(context, const ChatScreen()),
            ),
            _NavTile(
              icon: Icons.speed,
              color: AppColors.secondary,
              title: 'Life Score\u2122',
              onTap: () => _push(context, const LifeScoreScreen()),
            ),
            _NavTile(
              icon: Icons.analytics,
              color: AppColors.tertiary,
              title: 'Analytics',
              onTap: () => _push(context, const AnalyticsTabsScreen()),
            ),
            _NavTile(
              icon: Icons.bar_chart,
              color: AppColors.primary,
              title: 'Analytics Dashboard',
              onTap: () => _push(context, const AnalyticsDashboardScreen()),
            ),
            _NavTile(
              icon: Icons.grid_on,
              color: AppColors.secondary,
              title: 'Korelasyon Matrisi',
              onTap: () => _push(context, const CorrelationMatrixScreen()),
            ),
            _NavTile(
              icon: Icons.insights,
              color: AppColors.info,
              title: 'Insights',
              onTap: () => _push(context, const InsightsScreen()),
            ),
            _NavTile(
              icon: Icons.history,
              color: AppColors.tertiary,
              title: 'Özet Geçmişi',
              onTap: () => _push(context, const SummaryHistoryScreen()),
            ),
            _NavTile(
              icon: Icons.bar_chart,
              color: AppColors.primary,
              title: 'Haftalık Özet',
              onTap: () => _push(context, const WeeklyReviewScreen()),
            ),
            const SizedBox(height: AppSpacing.lg),

            // ── Kişisel Gelişim ──
            _SectionHeader(title: 'Kişisel Gelişim'),
            _NavTile(
              icon: Icons.face,
              color: AppColors.tertiary,
              title: 'Alter Ego',
              onTap: () => _push(context, const AlterEgoScreen()),
            ),
            _NavTile(
              icon: Icons.track_changes,
              color: AppColors.secondary,
              title: 'Taahhüt Takibi',
              onTap: () => _push(context, const ShadowScreen()),
            ),
            _NavTile(
              icon: Icons.battery_charging_full,
              color: AppColors.primary,
              title: 'Enerji Bütçesi',
              onTap: () => _push(context, const EnergyBudgetScreen()),
            ),
            _NavTile(
              icon: Icons.gavel,
              color: AppColors.info,
              title: 'Karar Arşivi',
              onTap: () => _push(context, const DecisionsScreen()),
            ),
            _NavTile(
              icon: Icons.psychology,
              color: AppColors.secondary,
              title: 'Kişilik Analizi',
              onTap: () => _push(context, const PersonaScreen()),
            ),
            _NavTile(
              icon: Icons.warning_amber,
              color: AppColors.tertiary,
              title: 'Tahminler',
              onTap: () => _push(context, const PredictiveScreen()),
            ),
            const SizedBox(height: AppSpacing.lg),

            // ── Veri & Metrik ──
            _SectionHeader(title: 'Veri & Metrik'),
            _NavTile(
              icon: Icons.location_on,
              color: AppColors.primary,
              title: 'Konumlar',
              onTap: () => _push(context, const LocationSetupScreen()),
            ),
            _NavTile(
              icon: Icons.dashboard_customize,
              color: AppColors.secondary,
              title: 'Özel Metrikler',
              onTap: () => _push(context, const CustomMetricScreen()),
            ),
            _NavTile(
              icon: Icons.download,
              color: AppColors.info,
              title: 'Veri Export (JSON)',
              subtitle: 'Yakında',
            ),
            const SizedBox(height: AppSpacing.lg),

            // ── Premium ──
            _NavTile(
              icon: Icons.workspace_premium,
              color: const Color(0xFFFBBF24),
              title: 'Premium',
              onTap: () => _push(context, const PaywallScreen()),
            ),

            const SizedBox(height: AppSpacing.xl),
            Center(
              child: Text(
                'LifeOS v4.0.0',
                style: AppTextStyles.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _push(BuildContext context, Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(title, style: AppTextStyles.titleSmall),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.icon,
    required this.color,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: GlassCard(
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(icon, color: color),
          title: Text(title, style: AppTextStyles.bodyLarge),
          subtitle: subtitle != null
              ? Text(subtitle!, style: AppTextStyles.bodySmall)
              : null,
          trailing: trailing ??
              (onTap != null
                  ? Icon(Icons.chevron_right,
                      color: AppColors.textSecondary)
                  : null),
          onTap: onTap,
        ),
      ),
    );
  }
}
