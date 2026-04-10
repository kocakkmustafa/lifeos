import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../../../analytics/presentation/screens/weekly_review_screen.dart';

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
                'LifeOS v1.0.0',
                style: AppTextStyles.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
