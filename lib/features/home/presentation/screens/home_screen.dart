import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/atoms/app_card.dart';
import '../../../../core/widgets/atoms/app_progress_bar.dart';
import '../../../../core/widgets/molecules/section_header.dart';
import '../../../../core/widgets/organisms/dashboard_card.dart';
import '../../../../core/widgets/organisms/widget_grid.dart';
import '../providers/dashboard_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final greeting = ref.watch(greetingProvider);
    final scoresAsync = ref.watch(dashboardScoresProvider);
    final checklistAsync = ref.watch(todayChecklistProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: AppSpacing.screenPadding,
          children: [
            // ── Greeting ──
            const SizedBox(height: AppSpacing.sm),
            Text(greeting, style: AppTypography.headlineSmall),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              _formattedDate(),
              style: AppTypography.bodyMedium
                  .copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.xl),

            // ── Life Score Banner ──
            scoresAsync.when(
              data: (scores) => _LifeScoreBanner(score: scores.lifeScore),
              loading: () => const _LifeScoreBanner(score: 0),
              error: (_, _) => const _LifeScoreBanner(score: 0),
            ),
            const SizedBox(height: AppSpacing.xl),

            // ── Dashboard Grid ──
            const SectionHeader(title: 'Dashboardlarim'),
            scoresAsync.when(
              data: (scores) => WidgetGrid(
                children: [
                  DashboardCard(
                    title: 'Saglik',
                    icon: Icons.favorite,
                    score: scores.healthScore,
                    color: AppColors.error,
                  ),
                  DashboardCard(
                    title: 'Finans',
                    icon: Icons.account_balance_wallet,
                    score: scores.financeScore,
                    color: AppColors.secondary,
                  ),
                  DashboardCard(
                    title: 'Aliskanliklar',
                    icon: Icons.repeat,
                    score: scores.habitsScore,
                    color: AppColors.tertiary,
                  ),
                  DashboardCard(
                    title: 'Yasam',
                    icon: Icons.eco,
                    score: scores.lifeScore,
                    color: AppColors.primary,
                  ),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => const SizedBox.shrink(),
            ),
            const SizedBox(height: AppSpacing.xl),

            // ── Today Preview ──
            const SectionHeader(title: 'Bugunun Rutinleri'),
            checklistAsync.when(
              data: (items) {
                if (items.isEmpty) {
                  return AppCard(
                    child: Text(
                      'Henuz rutin eklenmemis',
                      style: AppTypography.bodyMedium
                          .copyWith(color: AppColors.textSecondary),
                    ),
                  );
                }
                final done = items.where((e) => e.isCompleted).length;
                return AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('$done/${items.length}',
                              style: AppTypography.titleMedium),
                          Text('tamamlandi',
                              style: AppTypography.bodySmall),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      AppProgressBar(
                        value: items.isEmpty ? 0 : done / items.length,
                        height: 6,
                      ),
                    ],
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => const SizedBox.shrink(),
            ),
            const SizedBox(height: AppSpacing.xl),

            // ── AI Suggestion ──
            AppCard(
              elevation: CardElevation.medium,
              gradient: AppColors.primaryGradient,
              child: Row(
                children: [
                  const Icon(Icons.smart_toy, color: Colors.white, size: 28),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('AI Onerisi',
                            style: AppTypography.labelLarge
                                .copyWith(color: Colors.white)),
                        const SizedBox(height: 2),
                        Text(
                          'Bugun 30 dk yuruyus yapmak enerji seviyeni artirabilir.',
                          style: AppTypography.bodySmall
                              .copyWith(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }

  String _formattedDate() {
    final now = DateTime.now();
    const days = ['Pazartesi', 'Sali', 'Carsamba', 'Persembe', 'Cuma', 'Cumartesi', 'Pazar'];
    const months = ['Ocak', 'Subat', 'Mart', 'Nisan', 'Mayis', 'Haziran', 'Temmuz', 'Agustos', 'Eylul', 'Ekim', 'Kasim', 'Aralik'];
    return '${now.day} ${months[now.month - 1]}, ${days[now.weekday - 1]}';
  }
}

class _LifeScoreBanner extends StatelessWidget {
  const _LifeScoreBanner({required this.score});
  final double score;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      elevation: CardElevation.high,
      child: Row(
        children: [
          AppCircularProgress(
            value: score / 100,
            size: 72,
            strokeWidth: 8,
            child: Text(
              '${score.round()}',
              style: AppTypography.monoLarge.copyWith(fontSize: 22),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Life Score\u2122', style: AppTypography.titleMedium),
                const SizedBox(height: 2),
                Text(
                  score > 0 ? 'Harika gidiyorsun!' : 'Veri bekleniyor...',
                  style: AppTypography.bodySmall
                      .copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
