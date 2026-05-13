import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/exports/today_models.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/providers/plan_providers.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_screen_scaffold.dart';

class WorkoutProgramScreen extends ConsumerWidget {
  const WorkoutProgramScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(todayDateProvider);
    final plan = ref.watch(workoutPlanProvider);
    final entries = ref.watch(healthEntriesProvider(date));

    // Completed set IDs: meta['exerciseId'] + meta['setIndex']
    final completedKeys = <String>{};
    for (final e in entries) {
      if (e.trackerType == TrackerTypes.workoutSetDone) {
        final eid = e.meta?['exerciseId'] as String? ?? '';
        final si = e.meta?['setIndex']?.toString() ?? '';
        completedKeys.add('$eid:$si');
      }
    }

    return GlassScreenScaffold(
      title: 'Workout Program',
      child: plan.exercises.isEmpty
          ? const Center(
              child: Text('Rest Day — No workout scheduled.',
                  style: TextStyle(color: Color(0xFF8A887F), fontSize: 16)))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Program header
                GlassSection(
                  child: Row(
                    children: [
                      const Icon(Icons.fitness_center,
                          color: Colors.orangeAccent, size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(plan.programName,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text(
                              '${completedKeys.length}/${plan.totalSets} sets completed',
                              style: const TextStyle(
                                  color: Colors.orangeAccent, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      _buildRing(completedKeys.length, plan.totalSets),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Exercises
                ...plan.exercises.map((exercise) => _ExerciseCard(
                      exercise: exercise,
                      completedKeys: completedKeys,
                      date: date,
                    )),
              ],
            ),
    );
  }

  Widget _buildRing(int done, int total) {
    final progress = total > 0 ? done / total : 0.0;
    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: progress,
            backgroundColor: Colors.white10,
            color: Colors.orangeAccent,
            strokeWidth: 4,
          ),
          Text('${(progress * 100).toInt()}%',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _ExerciseCard extends ConsumerStatefulWidget {
  final PlanExercise exercise;
  final Set<String> completedKeys;
  final DateTime date;

  const _ExerciseCard({
    required this.exercise,
    required this.completedKeys,
    required this.date,
  });

  @override
  ConsumerState<_ExerciseCard> createState() => _ExerciseCardState();
}

class _ExerciseCardState extends ConsumerState<_ExerciseCard> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final ex = widget.exercise;
    final allDone = List.generate(
            ex.targetSets, (i) => widget.completedKeys.contains('${ex.id}:$i'))
        .every((v) => v);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassSection(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => setState(() => _expanded = !_expanded),
              child: Row(
                children: [
                  Icon(
                    allDone ? Icons.check_circle : Icons.radio_button_unchecked,
                    color: allDone ? Colors.orangeAccent : Color(0xFF8A887F),
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(ex.name,
                            style: TextStyle(
                              color: allDone ? Color(0xFF8A887F) : Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                              decoration:
                                  allDone ? TextDecoration.lineThrough : null,
                            )),
                        Text(
                          '${ex.targetSets}×${ex.targetReps}${ex.targetWeight != null ? ' @ ${ex.targetWeight}kg' : ''}',
                          style: const TextStyle(
                              color: Color(0xFF8A887F), fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    color: Color(0xFF8A887F),
                  ),
                ],
              ),
            ),
            if (_expanded) ...[
              const SizedBox(height: 12),
              ...List.generate(ex.targetSets, (setIndex) {
                final key = '${ex.id}:$setIndex';
                final isDone = widget.completedKeys.contains(key);
                return _SetRow(
                  setIndex: setIndex,
                  targetReps: ex.targetReps,
                  targetWeight: ex.targetWeight,
                  isDone: isDone,
                  onToggle: () => _toggleSet(ex, setIndex, isDone),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _toggleSet(PlanExercise ex, int setIndex, bool isDone) async {
    if (isDone) {
      // Find and delete the entry
      final entries = ref.read(healthEntriesProvider(widget.date));
      final match = entries.where((e) =>
          e.trackerType == TrackerTypes.workoutSetDone &&
          e.meta?['exerciseId'] == ex.id &&
          e.meta?['setIndex'] == setIndex);
      if (match.isNotEmpty) {
        await ref
            .read(healthEntriesProvider(widget.date).notifier)
            .deleteEntry(match.first.id);
      }
    } else {
      await ref
          .read(healthEntriesProvider(widget.date).notifier)
          .addEntry(DailyEntry(
            date: widget.date,
            trackerType: TrackerTypes.workoutSetDone,
            value: 1,
            unit: 'count',
            source: EntrySources.manual,
            meta: {
              'exerciseId': ex.id,
              'exerciseName': ex.name,
              'setIndex': setIndex,
              'targetReps': ex.targetReps,
              'targetWeight': ex.targetWeight,
            },
          ));
    }
  }
}

class _SetRow extends StatelessWidget {
  final int setIndex;
  final int targetReps;
  final double? targetWeight;
  final bool isDone;
  final VoidCallback onToggle;

  const _SetRow({
    required this.setIndex,
    required this.targetReps,
    this.targetWeight,
    required this.isDone,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: GestureDetector(
        onTap: onToggle,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isDone
                ? Colors.orangeAccent.withValues(alpha: 0.1)
                : Colors.white.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDone
                  ? Colors.orangeAccent.withValues(alpha: 0.3)
                  : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              Icon(
                isDone ? Icons.check_box : Icons.check_box_outline_blank,
                color: isDone ? Colors.orangeAccent : Color(0xFF8A887F),
                size: 20,
              ),
              const SizedBox(width: 12),
              Text(
                'Set ${setIndex + 1}',
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w500),
              ),
              const Spacer(),
              Text(
                '$targetReps reps${targetWeight != null ? ' × ${targetWeight}kg' : ''}',
                style: TextStyle(
                  color: isDone ? Color(0xFF8A887F) : Color(0xFF8A887F),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
