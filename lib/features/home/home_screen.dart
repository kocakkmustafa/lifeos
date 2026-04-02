import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/home/domain/aggregators/strategic_aggregator.dart';
import 'package:lifeos/features/home/presentation/widgets/animated_launchpad_card.dart';
import 'package:lifeos/features/home/presentation/widgets/daily_focus_widget.dart';
import 'package:lifeos/features/home/presentation/widgets/life_score_widget.dart';
import 'package:lifeos/features/home/presentation/widgets/quick_actions_row.dart';
import 'package:lifeos/features/home/presentation/widgets/recent_activity_widget.dart';
import 'package:lifeos/features/home/presentation/widgets/weekly_overview_widget.dart';
import 'package:lifeos/features/today/presentation/widgets/marble_background.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/shared/widgets/ai_micro_tip.dart';
import 'package:lifeos/shared/widgets/module_empty_state.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(strategicSummaryProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      body: MarbleBackground(
        child: SafeArea(
          child: summaryAsync.when(
            loading: () => const Center(
              child: CircularProgressIndicator(
                color: GlassTheme.primary,
                strokeWidth: 2,
              ),
            ),
            error: (_, __) => ModuleEmptyState(
              icon: Icons.dashboard_outlined,
              title: 'Panel y\u00fcklenemedi',
              subtitle: 'Veriler y\u00fcklenirken bir sorun olu\u015ftu. L\u00fctfen tekrar deneyin.',
              ctaLabel: 'Tekrar Dene',
              accentColor: GlassTheme.primary,
              onCtaTap: () => ref.invalidate(strategicSummaryProvider),
            ),
            data: (summary) => CustomScrollView(
              slivers: [
                // 1. Header
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'LifeOS',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: GlassTheme.textPrimary,
                            letterSpacing: -0.8,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => context.push('/settings'),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: GlassTheme.cardGlass,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: GlassTheme.cardBorder,
                                width: 1,
                              ),
                            ),
                            child: const Icon(
                              Icons.tune_rounded,
                              color: GlassTheme.textSecondary,
                              size: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 1b. AI Micro Tip
                const SliverPadding(
                  padding: EdgeInsets.fromLTRB(24, 16, 24, 0),
                  sliver: SliverToBoxAdapter(
                    child: AiMicroTip(
                      message: 'G\u00fcnayd\u0131n! Bug\u00fcn 5 g\u00f6rev bekliyor. \u00d6ncelikli olarak sa\u011fl\u0131k rutinini tamamla.',
                      module: 'life',
                    ),
                  ),
                ),

                // 2. Overall Life Score
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                  sliver: SliverToBoxAdapter(
                    child: LifeScoreWidget(
                      score: summary.lifeScore.currentScore,
                      weeklyTrend: summary.lifeScore.weeklyTrend,
                      monthlyTrend: summary.lifeScore.monthlyTrend,
                    ),
                  ),
                ),

                // 3. Daily Focus
                const SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  sliver: SliverToBoxAdapter(
                    child: DailyFocusWidget(),
                  ),
                ),

                // 4. Domain Summary Cards — 2x2 grid
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverGrid.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.0,
                    children: [
                      AnimatedLaunchpadCard(
                        index: 0,
                        title: 'Health',
                        microStatus:
                            'Adherence ${summary.health.totalAdherenceScore}/35\n'
                            'Streak: ${summary.health.fitnessStreak}d',
                        icon: Icons.monitor_heart_outlined,
                        baseColor: GlassTheme.healthColor,
                        onTap: () => context.push('/health'),
                      ),
                      AnimatedLaunchpadCard(
                        index: 1,
                        title: 'Finance',
                        microStatus:
                            '${_formatCurrency(summary.finance.netWorth)}\n'
                            '${summary.finance.todayChange >= 0 ? '+' : ''}${summary.finance.todayChange.toStringAsFixed(1)}% today',
                        icon: Icons.account_balance_wallet_outlined,
                        baseColor: GlassTheme.financeColor,
                        onTap: () => context.push('/finance'),
                      ),
                      AnimatedLaunchpadCard(
                        index: 2,
                        title: 'Education',
                        microStatus:
                            '${summary.education.weeklyHours.toStringAsFixed(1)}h this week\n'
                            '${summary.education.consistencyStreak}d streak',
                        icon: Icons.school_outlined,
                        baseColor: GlassTheme.educationColor,
                        onTap: () => context.push('/education'),
                      ),
                      AnimatedLaunchpadCard(
                        index: 3,
                        title: 'Life',
                        microStatus:
                            'Alignment: ${summary.life.alignmentScore.toStringAsFixed(0)}/10\n'
                            'Goal: ${(summary.life.shortTermGoalProgress * 100).toInt()}%',
                        icon: Icons.spa_outlined,
                        baseColor: GlassTheme.lifeColor,
                        onTap: () => context.push('/life-dashboard'),
                      ),
                    ],
                  ),
                ),

                // 4b. Vehicle — full-width card below the grid
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                  sliver: SliverToBoxAdapter(
                    child: AnimatedLaunchpadCard(
                      index: 4,
                      title: 'Vehicle',
                      microStatus: 'Track your vehicles',
                      icon: Icons.directions_car_outlined,
                      baseColor: const Color(0xFFFCC419),
                      onTap: () => context.push('/vehicle'),
                    ),
                  ),
                ),

                // 5. Quick Actions
                const SliverPadding(
                  padding: EdgeInsets.fromLTRB(24, 20, 24, 8),
                  sliver: SliverToBoxAdapter(
                    child: QuickActionsRow(),
                  ),
                ),

                // 6. Weekly Overview
                SliverPadding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  sliver: SliverToBoxAdapter(
                    child: WeeklyOverviewWidget(
                      dailyScores:
                          summary.education.weeklyStudyHoursGraph.map((h) {
                        // Normalize study hours to 0-100 scale
                        return (h / 5.0 * 100).clamp(0.0, 100.0);
                      }).toList(),
                    ),
                  ),
                ),

                // 7. Recent Activity
                SliverPadding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  sliver: SliverToBoxAdapter(
                    child: RecentActivityWidget(
                      activities: _buildRecentActivities(summary),
                    ),
                  ),
                ),

                // Bottom spacing
                const SliverPadding(
                  padding: EdgeInsets.only(bottom: 32),
                  sliver: SliverToBoxAdapter(child: SizedBox.shrink()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatCurrency(double value) {
    if (value >= 1000000) {
      return '\$${(value / 1000000).toStringAsFixed(1)}M';
    } else if (value >= 1000) {
      return '\$${(value / 1000).toStringAsFixed(1)}K';
    }
    return '\$${value.toStringAsFixed(0)}';
  }

  List<RecentActivityItem> _buildRecentActivities(dynamic summary) {
    final items = <RecentActivityItem>[];

    // Health activity
    items.add(RecentActivityItem(
      title: 'Health check-in logged',
      subtitle: 'Adherence: ${summary.health.totalAdherenceScore}/35',
      timeAgo: '2h ago',
      icon: Icons.favorite_rounded,
      color: GlassTheme.healthColor,
    ));

    // Finance activity
    if (summary.finance.topHoldings.isNotEmpty) {
      items.add(RecentActivityItem(
        title: 'Portfolio updated',
        subtitle: '${summary.finance.topHoldings.length} holdings tracked',
        timeAgo: '4h ago',
        icon: Icons.trending_up_rounded,
        color: GlassTheme.financeColor,
      ));
    }

    // Education activity
    if (summary.education.topTasks.isNotEmpty) {
      final task = summary.education.topTasks.first;
      items.add(RecentActivityItem(
        title: task.title,
        subtitle: '${(task.progress * 100).toInt()}% complete',
        timeAgo: '6h ago',
        icon: Icons.menu_book_rounded,
        color: GlassTheme.educationColor,
      ));
    }

    // Life activity
    items.add(RecentActivityItem(
      title: summary.life.shortTermGoalTitle,
      subtitle: '${(summary.life.shortTermGoalProgress * 100).toInt()}% done',
      timeAgo: '1d ago',
      icon: Icons.flag_rounded,
      color: GlassTheme.lifeColor,
    ));

    return items;
  }
}
