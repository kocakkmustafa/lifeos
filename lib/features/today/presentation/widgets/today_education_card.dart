import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../education/domain/providers/education_today_providers.dart';
import '../../../home/presentation/widgets/glass_container.dart';

/// Today > Education card — dynamic daily task engine.
///
/// Layout:
///   Header + Summary (focused hours, tasks count, progress bar)
///   Active Tasks List (all, no limit)
///   Completed Tasks (collapsible)
///   Daily Goals Completed badge
class TodayEducationCard extends ConsumerWidget {
  const TodayEducationCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(educationTodayDateProvider);
    final summary = ref.watch(educationSummaryProvider(date));

    return GlassContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ──────────────────────────────────────────
          _buildHeader(summary),
          const SizedBox(height: 16),

          // ── Summary Section ─────────────────────────────────
          _buildSummary(summary),
          const SizedBox(height: 20),

          // ── Active Tasks Label ──────────────────────────────
          const Text(
            'TODAY\'S TASKS',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11,
              letterSpacing: 1.2,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          // ── Active Tasks List ──────────────────────────────
          if (summary.activeTasks.isEmpty && summary.completedTasksList.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'No tasks scheduled for today.',
                style: TextStyle(
                    color: Colors.white38, fontStyle: FontStyle.italic),
              ),
            )
          else if (summary.activeTasks.isEmpty && summary.completedTasksList.isNotEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: Text(
                'All tasks moved to completed!',
                style: TextStyle(
                    color: Colors.white38,
                    fontStyle: FontStyle.italic,
                    fontSize: 12),
              ),
            )
          else
            ...summary.activeTasks.map((twp) => _buildTaskRow(
                  context,
                  twp,
                  isCompleted: false,
                )),

          // ── All Completed Badge ─────────────────────────────
          if (summary.allCompleted && summary.totalTasks > 0) ...[
            const SizedBox(height: 16),
            _buildAllCompletedBadge(),
          ],

          // ── Completed Section (Collapsible) ─────────────────
          if (summary.completedTasksList.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(color: Colors.white10),
            _CompletedSection(
              completedTasks: summary.completedTasksList,
            ),
          ],
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  //  Header
  // ═══════════════════════════════════════════════════════════════════

  Widget _buildHeader(EducationSummary summary) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            const Icon(Icons.school, color: Colors.blueAccent, size: 20),
            const SizedBox(width: 8),
            const Text(
              'EDUCATION',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                letterSpacing: 1.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        Text(
          'Today',
          style: TextStyle(
              color: Colors.white.withValues(alpha: 0.5), fontSize: 12),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  //  Summary Section
  // ═══════════════════════════════════════════════════════════════════

  Widget _buildSummary(EducationSummary summary) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${summary.focusedHours.toStringAsFixed(1)}h Focused Today',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${summary.completedTasks} / ${summary.totalTasks} Tasks Completed',
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            ),
            // Circular progress indicator
            SizedBox(
              width: 44,
              height: 44,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: summary.overallProgress,
                    backgroundColor: Colors.white10,
                    color: summary.allCompleted
                        ? Colors.greenAccent
                        : Colors.blueAccent,
                    strokeWidth: 4,
                  ),
                  Text(
                    '${(summary.overallProgress * 100).toInt()}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Overall progress bar
        _progressBar(
          summary.overallProgress,
          summary.allCompleted
              ? const [Colors.greenAccent, Colors.tealAccent]
              : const [Colors.blueAccent, Colors.cyanAccent],
          summary.allCompleted ? Colors.greenAccent : Colors.blueAccent,
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  //  Active Task Row
  // ═══════════════════════════════════════════════════════════════════

  Widget _buildTaskRow(
    BuildContext context,
    TaskWithProgress twp, {
    required bool isCompleted,
  }) {
    final task = twp.task;
    final progress = twp.progressPercent;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: () =>
            context.push('/today/education/task/${task.id}'),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isCompleted
                ? Colors.greenAccent.withValues(alpha: 0.04)
                : Colors.white.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isCompleted
                  ? Colors.greenAccent.withValues(alpha: 0.15)
                  : Colors.white.withValues(alpha: 0.06),
            ),
          ),
          child: Row(
            children: [
              // Color indicator
              Container(
                width: 4,
                height: 40,
                decoration: BoxDecoration(
                  color: isCompleted
                      ? Colors.greenAccent
                      : Colors.blueAccent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              // Task info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        decoration: isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        decorationColor: Colors.white54,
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
                              backgroundColor: Colors.white10,
                              color: isCompleted
                                  ? Colors.greenAccent
                                      .withValues(alpha: 0.7)
                                  : Colors.blueAccent
                                      .withValues(alpha: 0.7),
                              minHeight: 3,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${progress.toInt()}%',
                          style: const TextStyle(
                              color: Colors.white38, fontSize: 10),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Log Progress button
              if (!isCompleted)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.blueAccent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: Colors.blueAccent.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.play_arrow,
                          color: Colors.blueAccent, size: 14),
                      const SizedBox(width: 4),
                      const Text(
                        'Log',
                        style: TextStyle(
                          color: Colors.blueAccent,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                )
              else
                const Icon(Icons.check_circle,
                    color: Colors.greenAccent, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  //  All Completed Badge
  // ═══════════════════════════════════════════════════════════════════

  Widget _buildAllCompletedBadge() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.greenAccent.withValues(alpha: 0.12),
            Colors.tealAccent.withValues(alpha: 0.06),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: Colors.greenAccent.withValues(alpha: 0.25)),
        boxShadow: [
          BoxShadow(
            color: Colors.greenAccent.withValues(alpha: 0.08),
            blurRadius: 16,
            spreadRadius: -4,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.greenAccent.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.emoji_events,
                color: Colors.greenAccent, size: 18),
          ),
          const SizedBox(width: 10),
          const Text(
            'All Daily Tasks Completed!',
            style: TextStyle(
              color: Colors.greenAccent,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ── Shared progress bar ────────────────────────────────────────

  Widget _progressBar(
      double progress, List<Color> gradientColors, Color glowColor) {
    return Stack(
      children: [
        Container(
          height: 6,
          decoration: BoxDecoration(
            color: Colors.white10,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        FractionallySizedBox(
          widthFactor: progress.clamp(0.0, 1.0),
          child: Container(
            height: 6,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: gradientColors,
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(3),
              boxShadow: [
                BoxShadow(
                    color: glowColor.withValues(alpha: 0.4),
                    blurRadius: 8),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
//  Completed Section (StatefulWidget for expand/collapse animation)
// ═══════════════════════════════════════════════════════════════════

class _CompletedSection extends StatefulWidget {
  final List<TaskWithProgress> completedTasks;

  const _CompletedSection({required this.completedTasks});

  @override
  State<_CompletedSection> createState() => _CompletedSectionState();
}

class _CompletedSectionState extends State<_CompletedSection>
    with SingleTickerProviderStateMixin {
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
                Icon(
                  Icons.check_circle,
                  color: Colors.greenAccent.withValues(alpha: 0.7),
                  size: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  'Completed (${widget.completedTasks.length})',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                AnimatedRotation(
                  turns: _expanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(
                    Icons.expand_more,
                    color: Colors.white54,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
        AnimatedCrossFade(
          firstChild: const SizedBox.shrink(),
          secondChild: Column(
            children: widget.completedTasks
                .map((twp) => _buildCompletedRow(context, twp))
                .toList(),
          ),
          crossFadeState:
              _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 250),
        ),
      ],
    );
  }

  Widget _buildCompletedRow(BuildContext context, TaskWithProgress twp) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        onTap: () =>
            context.push('/today/education/task/${twp.task.id}'),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.greenAccent.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: Colors.greenAccent.withValues(alpha: 0.1)),
          ),
          child: Row(
            children: [
              const Icon(Icons.check_circle,
                  color: Colors.greenAccent, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  twp.task.title,
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 13,
                    decoration: TextDecoration.lineThrough,
                    decorationColor: Colors.white38,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '${twp.minutesWorked}m',
                style: const TextStyle(color: Colors.white38, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
