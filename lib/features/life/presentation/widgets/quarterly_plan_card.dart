import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/life/domain/models/quarterly_plan_models.dart';
import 'package:lifeos/features/life/providers/quarterly_plan_provider.dart';
import 'package:lifeos/features/life/presentation/screens/quarterly_plan_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// Compact card for the Life dashboard showing quarterly plan summary.
/// Displays current week, mini progress bars for top 4 goals.
/// Tapping opens the full [QuarterlyPlanScreen].
class QuarterlyPlanCard extends ConsumerWidget {
  const QuarterlyPlanCard({super.key});

  static const _accent = Color(0xFFA159D7);
  static const _surfaceColor = Color(0xFF1A1D24);

  static const _moduleColors = {
    'health': Color(0xFFA84A3A),
    'education': Color(0xFF5A6B8E),
    'finance': Color(0xFF6B8E5A),
    'life': Color(0xFFA159D7),
  };

  static const _moduleIcons = {
    'health': Icons.favorite,
    'education': Icons.school,
    'finance': Icons.account_balance_wallet,
    'life': Icons.auto_awesome,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final planState = ref.watch(quarterlyPlanProvider);
    final plan = planState.activePlan;

    if (planState.isLoading || plan == null) {
      return const SizedBox.shrink();
    }

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const QuarterlyPlanScreen()),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: _surfaceColor.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 0, sigmaY: 0),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header row
                  Row(
                    children: [
                      Icon(Icons.calendar_month,
                          color: _accent.withValues(alpha: 0.7), size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${plan.title} \u2014 Hafta ${plan.currentWeek}/12',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Icon(Icons.chevron_right,
                          color: Colors.white.withValues(alpha: 0.3), size: 18),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Week progress bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: (plan.currentWeek / 12).clamp(0.0, 1.0),
                      backgroundColor: const Color(0xFF2A2D35),
                      color: _accent.withValues(alpha: 0.6),
                      minHeight: 4,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Goal mini bars (max 4)
                  if (plan.goals.isEmpty)
                    Text(
                      AppLocalizations.of(context)!.lifeQpCardNoGoals,
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.3),
                          fontSize: 12),
                    )
                  else
                    ...plan.goals.take(4).map((goal) => _buildMiniGoalRow(goal)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMiniGoalRow(QuarterlyGoal goal) {
    final color = _moduleColors[goal.module] ?? _accent;
    final icon = _moduleIcons[goal.module] ?? Icons.flag;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: Text(
              goal.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Color(0xFF5C5A53), fontSize: 12),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: goal.progressFraction,
                backgroundColor: _surfaceColor,
                color: color,
                minHeight: 4,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '${(goal.progressFraction * 100).toInt()}%',
            style: const TextStyle(color: Color(0xFF8A887F), fontSize: 10),
          ),
        ],
      ),
    );
  }
}
