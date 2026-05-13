import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_screen_scaffold.dart';
import 'package:lifeos/domain/models/education/daily_task_progress.dart';
import 'package:lifeos/application/providers/clock_provider.dart';
import 'package:lifeos/features/education/domain/providers/education_today_providers.dart';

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
        title: 'Task',
        child: Center(
          child: Text('Task not found.',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.5))),
        ),
      );
    }

    // Aggregate progress for this task today
    final taskEntries = progressEntries
        .where((e) => e.taskId == widget.taskId)
        .toList()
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
        padding: const EdgeInsets.all(16),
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
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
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
                            ? '${task.estimatedDurationMin} min est.'
                            : 'No estimate',
                        Colors.blueAccent,
                      ),
                      const SizedBox(width: 12),
                      _infoChip(
                        Icons.check_circle_outline,
                        isCompleted ? 'Completed' : 'In Progress',
                        isCompleted ? Colors.greenAccent : Colors.orangeAccent,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _infoChip(
                        Icons.access_time,
                        '$totalMinutes min worked today',
                        Color(0xFF6B8E5A),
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
                      const Text(
                        'Progress',
                        style: TextStyle(
                          color: Color(0xFF5C5A53),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${_sliderValue.toInt()}%',
                        style: TextStyle(
                          color: _sliderValue >= 100
                              ? Colors.greenAccent
                              : Colors.blueAccent,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SliderTheme(
                    data: SliderThemeData(
                      activeTrackColor: _sliderValue >= 100
                          ? Colors.greenAccent
                          : Colors.blueAccent,
                      inactiveTrackColor: Colors.white10,
                      thumbColor: _sliderValue >= 100
                          ? Colors.greenAccent
                          : Colors.blueAccent,
                      overlayColor: Colors.blueAccent.withValues(alpha: 0.15),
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
                  const Text(
                    'Log Work Session',
                    style: TextStyle(
                      color: Color(0xFF5C5A53),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _minutesController,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 16),
                          decoration: InputDecoration(
                            hintText: 'Minutes worked',
                            hintStyle: TextStyle(
                                color: Colors.white.withValues(alpha: 0.3)),
                            prefixIcon: const Icon(Icons.timer,
                                color: Colors.blueAccent, size: 20),
                            filled: true,
                            fillColor: Colors.white.withValues(alpha: 0.05),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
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
                      label: const Text('Add Work Session'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            Colors.blueAccent.withValues(alpha: 0.2),
                        foregroundColor: Colors.blueAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(
                          color: Colors.blueAccent.withValues(alpha: 0.3),
                        ),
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
                  label: const Text('Mark Completed',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.greenAccent.withValues(alpha: 0.15),
                    foregroundColor: Colors.greenAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: BorderSide(
                      color: Colors.greenAccent.withValues(alpha: 0.3),
                    ),
                  ),
                ),
              ),
            if (isCompleted)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.greenAccent.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: Colors.greenAccent.withValues(alpha: 0.2)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle,
                        color: Colors.greenAccent.withValues(alpha: 0.8),
                        size: 20),
                    const SizedBox(width: 8),
                    const Text(
                      'Task Completed',
                      style: TextStyle(
                        color: Colors.greenAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 20),

            // ── Today's History ──────────────────────────────
            if (taskEntries.isNotEmpty) ...[
              const Text(
                'TODAY\'S ACTIVITY',
                style: TextStyle(
                  color: Color(0xFF8A887F),
                  fontSize: 11,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w600,
                ),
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
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(label,
              style: TextStyle(
                  color: color, fontSize: 11, fontWeight: FontWeight.w500)),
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
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: Text(
          '${minutes}m',
          style: const TextStyle(
              color: Color(0xFF8A887F), fontSize: 12, fontWeight: FontWeight.w600),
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
              color: entry.completed ? Colors.greenAccent : Colors.blueAccent,
              size: 16,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.completed
                        ? 'Marked complete'
                        : '${entry.progressPercent.toInt()}% · ${entry.minutesWorked} min worked',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  Text(time,
                      style:
                          const TextStyle(color: Color(0xFF8A887F), fontSize: 10)),
                ],
              ),
            ),
            Text(
              entry.source,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.25),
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
          'Logged ${minutes}min at ${_sliderValue.toInt()}%',
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.blueAccent.withValues(alpha: 0.8),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
        content: const Text('Task completed!',
            style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.greenAccent.withValues(alpha: 0.8),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
