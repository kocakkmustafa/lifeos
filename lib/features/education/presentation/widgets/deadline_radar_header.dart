import 'package:flutter/material.dart';
import 'package:lifeos/features/education/domain/entities/education_tracker.dart';
import 'package:lifeos/features/education/domain/entities/education_task_entity.dart';
import 'package:lifeos/features/education/domain/services/education_analytics_service.dart';
import 'package:lifeos/features/education/presentation/screens/task_detail_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Mini header showing next 3 deadlines with days left, risk color, and optional risk % (Pro).
class DeadlineRadarHeader extends StatelessWidget {
  final List<EducationTaskEntity> nextDeadlines;
  final List<EducationTracker>? trackersWithProgress;
  final double avgDailyMinutes;
  final bool showRiskPercent;

  const DeadlineRadarHeader({
    super.key,
    required this.nextDeadlines,
    this.trackersWithProgress,
    this.avgDailyMinutes = 0,
    this.showRiskPercent = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (nextDeadlines.isEmpty) return const SizedBox.shrink();
    final trackers = trackersWithProgress ?? [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.schedule,
                size: 14, color: LifeTokens.accent),
            const SizedBox(width: 6),
            Text(l10n.educationDeadlineRadarHeader,
                style: LifeType.sectionLabel(context)),
          ],
        ),
        const SizedBox(height: 8),
        ...nextDeadlines.take(3).map((t) {
          final due = t.dueDateTime!;
          final now = DateTime.now();
          final days = due
              .difference(DateTime(now.year, now.month, now.day))
              .inDays;
          final color = t.riskLevelComputed == TaskRiskLevel.red
              ? LifeTokens.danger
              : t.riskLevelComputed == TaskRiskLevel.yellow
                  ? LifeTokens.warning
                  : LifeTokens.success;

          final riskPct = showRiskPercent && trackers.isNotEmpty
              ? EducationAnalyticsService.taskRiskPercent(
                  t, trackers, avgDailyMinutes)
              : null;

          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: InkWell(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => TaskDetailScreen(taskId: t.id)),
                );
              },
              borderRadius: BorderRadius.circular(4),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                child: Row(
                  children: [
                    Container(
                      width: 3,
                      height: 28,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        t.title,
                        style: LifeType.body(context)
                            .copyWith(fontSize: 13),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (riskPct != null)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Text('$riskPct%',
                            style: LifeType.numCaption(context)
                                .copyWith(
                                    color: color,
                                    fontWeight: FontWeight.w600)),
                      ),
                    Text(
                      days < 0
                          ? l10n.educationDeadlineRadarOverdue
                          : l10n.educationDeadlineRadarDaysLeft(days),
                      style: LifeType.numCaption(context).copyWith(
                          color: color,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
