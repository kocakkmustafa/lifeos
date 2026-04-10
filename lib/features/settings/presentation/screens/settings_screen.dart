import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../../../analytics/presentation/screens/weekly_review_screen.dart';
import '../../../analytics/presentation/screens/analytics_dashboard_screen.dart';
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

            // Theme
            GlassCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.palette, color: AppColors.tertiary),
                title: Text('Tema', style: AppTextStyles.bodyLarge),
                subtitle: Text('Dark Glassmorphism (sabit)',
                    style: AppTextStyles.bodySmall),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Notifications
            GlassCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading:
                    const Icon(Icons.notifications, color: AppColors.secondary),
                title: Text('Bildirimler', style: AppTextStyles.bodyLarge),
                subtitle: Text('Günlük hatırlatıcılar',
                    style: AppTextStyles.bodySmall),
                trailing: Switch(
                  value: true,
                  onChanged: (_) {},
                  activeThumbColor: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Weekly Review
            GlassCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading:
                    const Icon(Icons.bar_chart, color: AppColors.primary),
                title:
                    Text('Haftalık Özet', style: AppTextStyles.bodyLarge),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) => const WeeklyReviewScreen()),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // AI Coach
            GlassCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading:
                    const Icon(Icons.smart_toy, color: AppColors.primary),
                title:
                    Text('AI Koç', style: AppTextStyles.bodyLarge),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) => const ChatScreen()),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Life Score
            GlassCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading:
                    const Icon(Icons.speed, color: AppColors.secondary),
                title:
                    Text('Life Score™', style: AppTextStyles.bodyLarge),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) => const LifeScoreScreen()),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Analytics Dashboard
            GlassCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading:
                    const Icon(Icons.analytics, color: AppColors.tertiary),
                title:
                    Text('Analytics', style: AppTextStyles.bodyLarge),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) => const AnalyticsDashboardScreen()),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Insights
            GlassCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading:
                    const Icon(Icons.insights, color: AppColors.info),
                title:
                    Text('Insights', style: AppTextStyles.bodyLarge),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) => const InsightsScreen()),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Locations
            GlassCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.location_on,
                    color: AppColors.primary),
                title:
                    Text('Konumlar', style: AppTextStyles.bodyLarge),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) => const LocationSetupScreen()),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Alter Ego
            GlassCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.face, color: AppColors.tertiary),
                title: Text('Alter Ego', style: AppTextStyles.bodyLarge),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) => const AlterEgoScreen()),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Shadow Tracking
            GlassCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.track_changes,
                    color: AppColors.secondary),
                title: Text('Taahhüt Takibi', style: AppTextStyles.bodyLarge),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) => const ShadowScreen()),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Energy Budget
            GlassCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.battery_charging_full,
                    color: AppColors.primary),
                title: Text('Enerji Bütçesi', style: AppTextStyles.bodyLarge),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) => const EnergyBudgetScreen()),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Decisions
            GlassCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.gavel, color: AppColors.info),
                title: Text('Karar Arşivi', style: AppTextStyles.bodyLarge),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) => const DecisionsScreen()),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Journal
            GlassCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.auto_stories,
                    color: AppColors.tertiary),
                title: Text('Life Journal', style: AppTextStyles.bodyLarge),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) => const JournalScreen()),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Persona
            GlassCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.psychology,
                    color: AppColors.secondary),
                title: Text('Kişilik Analizi', style: AppTextStyles.bodyLarge),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) => const PersonaScreen()),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Predictive
            GlassCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.warning_amber,
                    color: AppColors.tertiary),
                title: Text('Tahminler', style: AppTextStyles.bodyLarge),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) => const PredictiveScreen()),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Premium
            GlassCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.workspace_premium,
                    color: Color(0xFFFBBF24)),
                title: Text('Premium', style: AppTextStyles.bodyLarge),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) => const PaywallScreen()),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Export
            GlassCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.download, color: AppColors.info),
                title: Text('Veri Export (JSON)',
                    style: AppTextStyles.bodyLarge),
                subtitle:
                    Text('Yakında', style: AppTextStyles.bodySmall),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            Center(
              child: Text(
                'LifeOS v3.0.0',
                style: AppTextStyles.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
