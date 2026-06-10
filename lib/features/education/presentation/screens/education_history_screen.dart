import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class EducationHistoryScreen extends ConsumerWidget {
  const EducationHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.educationHistoryAppBar,
        sync: SyncStatus.synced,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(AppLocalizations.of(context)!.educationHistoryStudyHistory,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: 6),
          Text(AppLocalizations.of(context)!.educationHistorySubtitle,
              style: LifeType.h1(context).copyWith(fontSize: 24)),
          const SizedBox(height: 16),
          _buildHeatmapSection(context),
          const SizedBox(height: LifeTokens.space5),
          Text(AppLocalizations.of(context)!.educationHistoryRecentWeeks,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: 10),
          _buildWeeklySummaryItem(context, AppLocalizations.of(context)!.educationHistoryThisWeek, '12s 30dk', true),
          _buildWeeklySummaryItem(context, AppLocalizations.of(context)!.educationHistoryLastWeek, '15s 10dk', true),
          _buildWeeklySummaryItem(context, AppLocalizations.of(context)!.educationHistoryTwoWeeksAgo, '8s 45dk', false),
          _buildWeeklySummaryItem(context, AppLocalizations.of(context)!.educationHistoryThreeWeeksAgo, '20s 00dk', true),
        ],
      ),
    );
  }

  Widget _buildHeatmapSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LifeTokens.bgInset,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: LifeTokens.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppLocalizations.of(context)!.educationHistoryConsistencyHeatmap,
                  style: LifeType.body(context)
                      .copyWith(fontWeight: FontWeight.w600)),
              Text(AppLocalizations.of(context)!.educationHistoryLast90Days, style: LifeType.numCaption(context)),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: List.generate(90, (index) {
              final intensity = (index % 7) / 6.0;
              return Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: LifeTokens.success
                      .withValues(alpha: 0.1 + (intensity * 0.9)),
                  borderRadius: BorderRadius.circular(2),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklySummaryItem(
      BuildContext context, String label, String duration, bool metGoal) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: LifeTokens.bgInset,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: LifeType.body(context)
                          .copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(duration, style: LifeType.caption(context)),
                ],
              ),
            ),
            Icon(
              metGoal ? Icons.check_circle : Icons.warning_amber_rounded,
              color: metGoal ? LifeTokens.success : LifeTokens.warning,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
