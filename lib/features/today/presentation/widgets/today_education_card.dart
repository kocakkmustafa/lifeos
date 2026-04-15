import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/features/education/domain/providers/education_today_providers.dart';
import 'package:lifeos/domain/compute/education/education_compute_service.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

/// Today > Education card — dynamic daily task engine.
class TodayEducationCard extends ConsumerWidget {
  const TodayEducationCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(educationTodayDateProvider);
    final summary = ref.watch(educationSummaryProvider(date));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: GlassTheme.cardDecoration(radius: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          _buildHeader(summary),
          const SizedBox(height: 14),

          // Summary
          _buildSummary(summary),
          const SizedBox(height: 16),

          // Active Tasks
          Text(
            "TODAY'S TASKS",
            style: GlassTheme.label.copyWith(letterSpacing: 1.2),
          ),
          const SizedBox(height: 10),

          if (summary.activeTasks.isEmpty && summary.completedTasksList.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'No tasks scheduled for today.',
                style: GlassTheme.bodySmall.copyWith(fontStyle: FontStyle.italic),
              ),
            )
          else if (summary.activeTasks.isEmpty &&
              summary.completedTasksList.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                'All tasks moved to completed!',
                style: GlassTheme.bodySmall.copyWith(fontStyle: FontStyle.italic),
              ),
            )
          else
            ...summary.activeTasks.map((twp) => _buildTaskRow(context, twp, isCompleted: false)),

          // All Completed Badge
          if (summary.allCompleted && summary.totalTasks > 0) ...[
            const SizedBox(height: 12),
            _buildAllCompletedBadge(),
          ],

          // Completed Section
          if (summary.completedTasksList.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Divider(color: GlassTheme.cardBorder),
            _CompletedSection(completedTasks: summary.completedTasksList),
          ],
        ],
      ),
    );
  }

  Widget _buildHeader(EducationSummary summary) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: GlassTheme.educationColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'EDUCATION',
              style: GlassTheme.label.copyWith(letterSpacing: 1.5),
            ),
          ],
        ),
        const Text('Today', style: GlassTheme.bodySmall),
      ],
    );
  }

  Widget _buildSummary(EducationSummary summary) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${summary.focusedHours.toStringAsFixed(1)}h Focused',
              style: GlassTheme.headingSmall,
            ),
            const SizedBox(height: 4),
            Text(
              '${summary.completedTasks}/${summary.totalTasks} tasks done',
              style: GlassTheme.bodySmall,
            ),
          ],
        ),
        SizedBox(
          width: 42,
          height: 42,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: summary.overallProgress,
                backgroundColor: GlassTheme.cardGlass,
                color: summary.allCompleted
                    ? GlassTheme.success
                    : GlassTheme.educationColor,
                strokeWidth: 3.5,
                strokeCap: StrokeCap.round,
              ),
              Text(
                '${(summary.overallProgress * 100).toInt()}%',
                style: GlassTheme.label.copyWith(
                  color: GlassTheme.textPrimary,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTaskRow(BuildContext context, TaskWithProgress twp, {required bool isCompleted}) {
    final task = twp.task;
    final progress = twp.progressPercent;
    final color = isCompleted ? GlassTheme.success : GlassTheme.educationColor;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        onTap: () => context.push('/today/education/task/${task.id}'),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: isCompleted ? 0.04 : 0.03),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.10)),
          ),
          child: Row(
            children: [
              Container(
                width: 3,
                height: 36,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: GlassTheme.bodyMedium.copyWith(
                        color: GlassTheme.textPrimary,
                        fontWeight: FontWeight.w500,
                        decoration: isCompleted ? TextDecoration.lineThrough : null,
                        decorationColor: GlassTheme.textTertiary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(2),
                            child: LinearProgressIndicator(
                              value: (progress / 100).clamp(0.0, 1.0),
                              backgroundColor: GlassTheme.cardGlass,
                              color: color.withValues(alpha: 0.7),
                              minHeight: 3,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${progress.toInt()}%',
                          style: GlassTheme.bodySmall.copyWith(fontSize: 10),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (!isCompleted)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: GlassTheme.educationColor.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: GlassTheme.educationColor.withValues(alpha: 0.20)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.play_arrow_rounded, color: GlassTheme.educationColor, size: 14),
                      SizedBox(width: 4),
                      Text(
                        'Log',
                        style: TextStyle(
                          color: GlassTheme.educationColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                )
              else
                const Icon(Icons.check_circle_rounded, color: GlassTheme.success, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAllCompletedBadge() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      decoration: BoxDecoration(
        color: GlassTheme.success.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: GlassTheme.success.withValues(alpha: 0.20)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.emoji_events_rounded, color: GlassTheme.success, size: 18),
          const SizedBox(width: 8),
          Text(
            'All Daily Tasks Completed!',
            style: GlassTheme.bodyMedium.copyWith(
              color: GlassTheme.success,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _CompletedSection extends StatefulWidget {
  final List<TaskWithProgress> completedTasks;
  const _CompletedSection({required this.completedTasks});

  @override
  State<_CompletedSection> createState() => _CompletedSectionState();
}

class _CompletedSectionState extends State<_CompletedSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Icon(Icons.check_circle_rounded, color: GlassTheme.success.withValues(alpha: 0.7), size: 16),
                const SizedBox(width: 8),
                Text(
                  'Completed (${widget.completedTasks.length})',
                  style: GlassTheme.bodyMedium.copyWith(fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                AnimatedRotation(
                  turns: _expanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(Icons.expand_more_rounded, color: GlassTheme.textTertiary, size: 20),
                ),
              ],
            ),
          ),
        ),
        AnimatedCrossFade(
          firstChild: const SizedBox.shrink(),
          secondChild: Column(
            children: widget.completedTasks.map((twp) => _buildCompletedRow(context, twp)).toList(),
          ),
          crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 250),
        ),
      ],
    );
  }

  Widget _buildCompletedRow(BuildContext context, TaskWithProgress twp) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: GestureDetector(
        onTap: () => context.push('/today/education/task/${twp.task.id}'),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: GlassTheme.success.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: GlassTheme.success.withValues(alpha: 0.08)),
          ),
          child: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: GlassTheme.success, size: 16),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  twp.task.title,
                  style: GlassTheme.bodySmall.copyWith(
                    decoration: TextDecoration.lineThrough,
                    decorationColor: GlassTheme.textTertiary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text('${twp.minutesWorked}m', style: GlassTheme.bodySmall.copyWith(fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }
}
