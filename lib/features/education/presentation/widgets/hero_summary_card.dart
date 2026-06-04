import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/presentation/providers/education_providers.dart';
import 'package:lifeos/features/education/presentation/sheets/add_task_sheet.dart';
import 'package:lifeos/features/education/presentation/widgets/range_selector_sheet.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

class HeroSummaryCard extends ConsumerWidget {
  const HeroSummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final metricsAsync = ref.watch(educationMetricsProvider);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: LifeTokens.bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifeTokens.line),
      ),
      child: metricsAsync.when(
        loading: () => const Center(
            child: CircularProgressIndicator(color: LifeTokens.accent)),
        error: (err, _) => Text('Hata: $err',
            style: LifeType.body(context)
                .copyWith(color: LifeTokens.danger)),
        data: (metrics) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(metrics.totalHoursFormatted,
                          style: LifeType.numLarge(context)
                              .copyWith(fontSize: 32)),
                      const SizedBox(height: 4),
                      Text(metrics.rangeSubtitle,
                          style: LifeType.caption(context)),
                    ],
                  ),
                ),
                _buildRangeSelectorButton(context),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildMetricPill(
                  context,
                  metrics.formattedGoalCompletion,
                  Icons.flag,
                  LifeTokens.accent,
                ),
                const SizedBox(width: 8),
                _buildMetricPill(
                  context,
                  metrics.formattedTasksRatio,
                  Icons.check_circle_outline,
                  LifeTokens.success,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.trending_up,
                    color: Color(metrics.momentumColorValue), size: 16),
                const SizedBox(width: 6),
                Text(
                  metrics.momentumLabel,
                  style: LifeType.body(context).copyWith(
                      color: Color(metrics.momentumColorValue),
                      fontWeight: FontWeight.w600,
                      fontSize: 13),
                ),
                const Spacer(),
                LifeButton.accent(
                  label: l10n.educationHeroPlanButton,
                  icon: Icons.edit_calendar,
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      useRootNavigator: true,
                      builder: (_) => const AddTaskSheet(),
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRangeSelectorButton(BuildContext context) {
    return InkWell(
      onTap: () {
        showModalBottomSheet(
          context: context,
          useRootNavigator: true,
          builder: (_) => const RangeSelectorSheet(),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
                top: Radius.circular(LifeTokens.radiusSheet)),
          ),
        );
      },
      child: const Padding(
        padding: EdgeInsets.all(8),
        child: Icon(Icons.calendar_today,
            color: LifeTokens.inkSecondary, size: 18),
      ),
    );
  }

  Widget _buildMetricPill(
      BuildContext context, String text, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 6),
          Text(text,
              style: LifeType.body(context).copyWith(
                  fontSize: 13,
                  color: color,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
