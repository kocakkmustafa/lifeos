import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_screen_scaffold.dart';
import 'package:lifeos/domain/models/education/daily_task_progress.dart';
import 'package:lifeos/application/providers/clock_provider.dart';
import 'package:lifeos/features/education/domain/providers/education_today_providers.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// Front screen for an individual education task.
/// Shows task info, progress slider, minutes input, history, mark completed.
class TaskDetailScreen extends ConsumerStatefulWidget {
  final String taskId;

  const TaskDetailScreen({super.key, required this.taskId});

  @override
  ConsumerState<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends ConsumerState<TaskDetailScreen> {
  double _sliderValue = 0;
  final _minutesController = TextEditingController();
  bool _hasInitSlider = false;

  @override
  void dispose() {
    _minutesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final date = ref.watch(educationTodayDateProvider);
    final tasks = ref.watch(educationTasksProvider(date));
    final progressEntries = ref.watch(educationDailyProgressProvider(date));
    // Watch summary to trigger rebuild when progress changes
    ref.watch(educationSummaryProvider(date));

    // Find this task
    final task = tasks.where((t) => t.id == widget.taskId).firstOrNull;
    if (task == null) {
      return GlassScreenScaffold(
        title: AppLocalizations.of(context)!.educationTaskDetailTitleFallback,
        child: Center(
          child: Text(
            AppLocalizations.of(context)!.educationTaskDetailNotFound,
            style: LifeType.body(
              context,
            ).copyWith(color: LifePalette.of(context).inkTertiary),
          ),
        ),
      );
    }

    // Aggregate progress for this task today
    final taskEntries =
        progressEntries.where((e) => e.taskId == widget.taskId).toList()
          ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    double maxProgress = 0;
    int totalMinutes = 0;
    bool isCompleted = false;
    for (final e in taskEntries) {
      if (e.progressPercent > maxProgress) maxProgress = e.progressPercent;
      totalMinutes += e.minutesWorked;
      if (e.completed || e.progressPercent >= 100) isCompleted = true;
    }

    // Init slider on first build
    if (!_hasInitSlider) {
      _sliderValue = maxProgress;
      _hasInitSlider = true;
    }

    return GlassScreenScaffold(
      title: task.title,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Task Info ──────────────────────────────────────
            GlassSection(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (task.description != null &&
                      task.description!.isNotEmpty) ...[
                    Text(
                      task.description!,
                      style: LifeType.body(context).copyWith(
                        color: LifePalette.of(context).inkSecondary,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Row(
                    children: [
                      _infoChip(
                        Icons.timer_outlined,
                        task.estimatedDurationMin != null
                            ? AppLocalizations.of(context)!.unitMinutesShort(
                                '~${task.estimatedDurationMin}',
                              )
                            : AppLocalizations.of(
                                context,
                              )!.educationTaskDetailNoEstimate,
                        LifePalette.of(context).accent,
                      ),
                      const SizedBox(width: 12),
                      _infoChip(
                        Icons.check_circle_outline,
                        isCompleted
                            ? AppLocalizations.of(
                                context,
                              )!.educationTaskDetailCompleted
                            : AppLocalizations.of(
                                context,
                              )!.educationTaskDetailInProgress,
                        isCompleted
                            ? LifePalette.of(context).success
                            : LifePalette.of(context).warning,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _infoChip(
                        Icons.access_time,
                        AppLocalizations.of(
                          context,
                        )!.educationTaskDetailMinutesWorkedToday(totalMinutes),
                        LifePalette.of(context).success,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Progress Slider ──────────────────────────────
            GlassSection(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppLocalizations.of(
                          context,
                        )!.educationTaskDetailProgress,
                        style: LifeType.sectionLabel(context),
                      ),
                      Text(
                        '${_sliderValue.toInt()}%',
                        style: LifeType.numInline(context).copyWith(
                          color: _sliderValue >= 100
                              ? LifePalette.of(context).success
                              : LifePalette.of(context).accent,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SliderTheme(
                    data: SliderThemeData(
                      activeTrackColor: _sliderValue >= 100
                          ? LifePalette.of(context).success
                          : LifePalette.of(context).accent,
                      inactiveTrackColor: LifePalette.of(context).line,
                      thumbColor: _sliderValue >= 100
                          ? LifePalette.of(context).success
                          : LifePalette.of(context).accent,
                      overlayColor: LifePalette.of(
                        context,
                      ).accent.withValues(alpha: 0.15),
                      trackHeight: 6,
                    ),
                    child: Slider(
                      value: _sliderValue.clamp(0, 100),
                      min: 0,
                      max: 100,
                      divisions: 20,
                      onChanged: isCompleted
                          ? null
                          : (v) => setState(() => _sliderValue = v),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Minutes Worked Input ─────────────────────────
            GlassSection(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context)!.educationTaskDetailAddSession,
                    style: LifeType.sectionLabel(context),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _minutesController,
                          keyboardType: TextInputType.number,
                          style: LifeType.numInline(
                            context,
                          ).copyWith(fontSize: 16),
                          decoration: InputDecoration(
                            hintText: AppLocalizations.of(
                              context,
                            )!.educationTaskDetailMinutesHint,
                            hintStyle: LifeType.body(context).copyWith(
                              color: LifePalette.of(context).inkTertiary,
                            ),
                            prefixIcon: Icon(
                              Icons.timer,
                              color: LifePalette.of(context).accent,
                              size: 20,
                            ),
                            filled: true,
                            fillColor: LifePalette.of(context).bgInset,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(
                                color: LifePalette.of(context).line,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(
                                color: LifePalette.of(context).line,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Quick add buttons
                      _quickMinButton(15),
                      const SizedBox(width: 6),
                      _quickMinButton(30),
                      const SizedBox(width: 6),
                      _quickMinButton(60),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: isCompleted ? null : _logWorkSession,
                      icon: const Icon(Icons.add, size: 18),
                      label: Text(
                        AppLocalizations.of(
                          context,
                        )!.educationTaskDetailAddSessionButton,
                        style: LifeType.body(
                          context,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: LifePalette.of(context).accent,
                        foregroundColor: LifePalette.of(context).bgPrimary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Mark Completed Button ────────────────────────
            if (!isCompleted)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _markCompleted(),
                  icon: const Icon(Icons.check_circle, size: 20),
                  label: Text(
                    AppLocalizations.of(
                      context,
                    )!.educationTaskDetailMarkCompleted,
                    style: LifeType.body(
                      context,
                    ).copyWith(fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: LifePalette.of(context).success,
                    foregroundColor: LifePalette.of(context).bgPrimary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            if (isCompleted)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: LifePalette.of(
                    context,
                  ).success.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: LifePalette.of(
                      context,
                    ).success.withValues(alpha: 0.30),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: LifePalette.of(context).success,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      AppLocalizations.of(
                        context,
                      )!.educationTaskDetailTaskCompleted,
                      style: LifeType.body(context).copyWith(
                        color: LifePalette.of(context).success,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 20),

            // ── Today's History ──────────────────────────────
            if (taskEntries.isNotEmpty) ...[
              Text(
                AppLocalizations.of(context)!.educationTaskDetailTodayActivity,
                style: LifeType.sectionLabel(context),
              ),
              const SizedBox(height: 12),
              ...taskEntries.map((e) => _buildHistoryRow(e)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.30)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: LifeType.caption(
              context,
            ).copyWith(color: color, fontSize: 11, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _quickMinButton(int minutes) {
    return GestureDetector(
      onTap: () {
        _minutesController.text = minutes.toString();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: LifePalette.of(context).bgInset,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: LifePalette.of(context).line),
        ),
        child: Text(
          '${minutes}d',
          style: LifeType.numCaption(context).copyWith(
            color: LifePalette.of(context).inkSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryRow(DailyTaskProgress entry) {
    final time =
        '${entry.updatedAt.hour.toString().padLeft(2, '0')}:${entry.updatedAt.minute.toString().padLeft(2, '0')}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassSection(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Icon(
              entry.completed ? Icons.check_circle : Icons.edit_note,
              color: entry.completed
                  ? LifePalette.of(context).success
                  : LifePalette.of(context).accent,
              size: 16,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.completed
                        ? AppLocalizations.of(
                            context,
                          )!.educationTaskDetailCompleted
                        : AppLocalizations.of(
                            context,
                          )!.educationTaskDetailHistoryProgress(
                            entry.progressPercent.toInt(),
                            entry.minutesWorked,
                          ),
                    style: LifeType.body(context).copyWith(fontSize: 12),
                  ),
                  Text(
                    time,
                    style: LifeType.numCaption(context).copyWith(fontSize: 10),
                  ),
                ],
              ),
            ),
            Text(
              entry.source,
              style: LifeType.caption(context).copyWith(
                color: LifePalette.of(context).inkTertiary,
                fontSize: 9,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _logWorkSession() {
    final date = ref.read(educationTodayDateProvider);
    final minutes = int.tryParse(_minutesController.text) ?? 0;

    final entry = DailyTaskProgress(
      taskId: widget.taskId,
      date: date,
      progressPercent: _sliderValue,
      minutesWorked: minutes,
      completed: _sliderValue >= 100,
      source: 'manual',
      updatedAt: ref.read(clockProvider).now(),
    );

    ref.read(educationDailyProgressProvider(date).notifier).addProgress(entry);

    _minutesController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(
            context,
          )!.educationTaskDetailSnackSaved(minutes, _sliderValue.toInt()),
          style: LifeType.body(
            context,
          ).copyWith(color: LifePalette.of(context).bgPrimary),
        ),
        backgroundColor: LifePalette.of(context).accent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _markCompleted() {
    final date = ref.read(educationTodayDateProvider);
    final minutes = int.tryParse(_minutesController.text) ?? 0;

    final entry = DailyTaskProgress(
      taskId: widget.taskId,
      date: date,
      progressPercent: 100,
      minutesWorked: minutes,
      completed: true,
      source: 'manual',
      updatedAt: ref.read(clockProvider).now(),
    );

    ref.read(educationDailyProgressProvider(date).notifier).addProgress(entry);

    setState(() {
      _sliderValue = 100;
    });
    _minutesController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context)!.educationTaskDetailTaskCompleted,
          style: LifeType.body(
            context,
          ).copyWith(color: LifePalette.of(context).bgPrimary),
        ),
        backgroundColor: LifePalette.of(context).success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
