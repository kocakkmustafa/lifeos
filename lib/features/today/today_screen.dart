import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/domain/today/entities/card_completion_status.dart';
import 'package:lifeos/domain/today/entities/today_view_model.dart';
import 'package:lifeos/app/di/today_providers.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

import 'package:lifeos/features/today/presentation/widgets/today_glass_header.dart';
import 'package:lifeos/features/today/presentation/widgets/today_glass_health_summary.dart';
import 'package:lifeos/features/today/presentation/widgets/today_glass_meals_list.dart';
import 'package:lifeos/features/today/presentation/widgets/today_education_card.dart';
import 'package:lifeos/features/today/presentation/widgets/today_finance_card.dart';
import 'package:lifeos/features/today/presentation/widgets/today_life_card.dart';
import 'package:lifeos/features/today/presentation/widgets/marble_background.dart';
import 'package:lifeos/features/today/presentation/widgets/quick_stats_row.dart';
import 'package:lifeos/features/today/presentation/widgets/daily_focus_card.dart';
import 'package:lifeos/features/today/presentation/widgets/today_tasks_card.dart';
import 'package:lifeos/features/today/presentation/widgets/cross_domain_insight_card.dart';
import 'package:lifeos/features/today/presentation/widgets/z_raporu_card.dart';
import 'package:lifeos/shared/widgets/ai_micro_tip.dart';

/// Today screen — daily command center.
///
/// Layout order:
/// 1. QuickStatsRow (energy, streak, tasks, mood)
/// 2. DailyFocusCard (AI priority)
/// 3. TodayGlassHealthSummary (calories, water, sleep)
/// 4. TodayGlassMealsList (meals)
/// 5. TodayTasksCard (tasks from all modules)
/// 6. TodayEducationCard
/// 7. TodayFinanceCard
/// 8. TodayLifeCard
/// 9. CrossDomainInsightCard
/// 10. ZRaporuCard (daily debrief)
/// 11. Routine cards
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vmAsync = ref.watch(todayViewModelProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      body: MarbleBackground(
        child: SafeArea(
          child: Column(
            children: [
              const TodayGlassHeader(),
              Expanded(
                child: vmAsync.when(
                  loading: () => Center(
                    child: CircularProgressIndicator(
                      color: GlassTheme.primary.withValues(alpha: 0.5),
                      strokeWidth: 2,
                    ),
                  ),
                  error: (err, stack) => Center(
                    child: Text(
                      'Error: $err',
                      style: GlassTheme.bodyMedium.copyWith(
                        color: GlassTheme.secondary,
                      ),
                    ),
                  ),
                  data: (vm) {
                    if (vm.cards.isEmpty && vm.routineCards.isEmpty) {
                      return _buildEmptyState(context);
                    }
                    return _buildCardList(vm);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCardList(TodayViewModel vm) {
    final widgets = <Widget>[];

    // 0. AI Micro Tip — contextual daily insight derived from vm
    final totalTasks = vm.cards.length + vm.routineCards.length;
    final doneTasks = vm.completedCount;
    final remaining = totalTasks - doneTasks;
    final tipMessage = remaining > 0
        ? 'You have $remaining task${remaining > 1 ? 's' : ''} remaining today. Keep going!'
        : totalTasks > 0
            ? 'All $totalTasks tasks completed! Great discipline today.'
            : 'Add routines to build your daily flow.';
    widgets.add(AiMicroTip(
      message: tipMessage,
      module: vm.hasAnyHealth ? 'health' : 'life',
    ));
    widgets.add(const SizedBox(height: 12));

    // 1. Quick Stats Row — always shown
    widgets.add(const QuickStatsRow());
    widgets.add(const SizedBox(height: 16));

    // 2. Daily Focus Card — AI priority
    widgets.add(const DailyFocusCard());
    widgets.add(const SizedBox(height: 16));

    // 3. Health Summary (calories ring, water, sleep, steps)
    if (vm.hasAnyHealth) {
      widgets.add(const TodayGlassHealthSummary());
      widgets.add(const SizedBox(height: 16));

      // 4. Meals
      widgets.add(const TodayGlassMealsList());
      widgets.add(const SizedBox(height: 16));
    }

    // 5. Today's Tasks — aggregated checklist
    widgets.add(const TodayTasksCard());
    widgets.add(const SizedBox(height: 16));

    // 6. Education
    if (vm.hasEducation) {
      widgets.add(const TodayEducationCard());
      widgets.add(const SizedBox(height: 16));
    }

    // 7. Finance
    if (vm.hasFinance) {
      widgets.add(const TodayFinanceCard());
      widgets.add(const SizedBox(height: 16));
    }

    // 8. Life / Alignment
    if (vm.hasLife) {
      widgets.add(const TodayLifeCard());
      widgets.add(const SizedBox(height: 16));
    }

    // 9. Cross-Domain Insight
    widgets.add(const CrossDomainInsightCard());
    widgets.add(const SizedBox(height: 16));

    // 10. Z-Raporu
    widgets.add(const ZRaporuCard());
    widgets.add(const SizedBox(height: 16));

    // 11. Routine cards
    for (final card in vm.routineCards) {
      widgets.add(_RoutineCard(card: card));
      widgets.add(const SizedBox(height: 10));
    }

    // Footer
    widgets.add(const SizedBox(height: 8));
    widgets.add(
      Text(
        'Focus on execution. Tomorrow is a new day.',
        style: GlassTheme.bodySmall.copyWith(
          color: GlassTheme.textTertiary.withValues(alpha: 0.5),
          fontStyle: FontStyle.italic,
        ),
        textAlign: TextAlign.center,
      ),
    );
    widgets.add(const SizedBox(height: 24));

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: widgets.length,
      itemBuilder: (context, index) => widgets[index],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.self_improvement_rounded,
                size: 56, color: GlassTheme.textTertiary.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            Text(
              'Nothing scheduled today.',
              style: GlassTheme.headingSmall.copyWith(
                color: GlassTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Create routines and trackers to populate your day.',
              style: GlassTheme.bodyMedium.copyWith(
                fontStyle: FontStyle.italic,
                color: GlassTheme.textTertiary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: () => context.push('/trackers'),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: GlassTheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: GlassTheme.primary.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.add_rounded,
                        color: GlassTheme.primary, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'Create your first routine',
                      style: GlassTheme.bodyMedium.copyWith(
                        color: GlassTheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Routine Card Widget ──────────────────────────────────────────────

class _RoutineCard extends StatelessWidget {
  final TodayCardViewModel card;

  const _RoutineCard({required this.card});

  @override
  Widget build(BuildContext context) {
    final isDone = card.status == CardCompletionStatus.done;
    final isMissed = card.missedYesterday;

    final statusColor = isDone
        ? GlassTheme.success
        : isMissed
            ? GlassTheme.warning
            : GlassTheme.textTertiary;

    return Container(
      decoration: GlassTheme.cardDecoration(radius: 14),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: statusColor.withValues(alpha: 0.12),
          ),
          child: Icon(
            isDone ? Icons.check_rounded : Icons.radio_button_unchecked_rounded,
            color: statusColor,
            size: 18,
          ),
        ),
        title: Text(
          card.title,
          style: GlassTheme.bodyMedium.copyWith(
            color: GlassTheme.textPrimary,
            fontWeight: FontWeight.w600,
            decoration: isDone ? TextDecoration.lineThrough : null,
            decorationColor: GlassTheme.textTertiary,
          ),
        ),
        subtitle: card.subtitle != null
            ? Text(card.subtitle!, style: GlassTheme.bodySmall)
            : null,
        trailing: card.streak > 0
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: GlassTheme.warning.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${card.streak}d',
                  style: GlassTheme.label.copyWith(
                    color: GlassTheme.warning,
                    fontSize: 12,
                  ),
                ),
              )
            : null,
      ),
    );
  }
}
