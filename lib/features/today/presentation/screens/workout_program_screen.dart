import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/exports/today_models.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/providers/plan_providers.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_screen_scaffold.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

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
      title: AppLocalizations.of(context)!.todayWorkoutTitle,
      child: plan.exercises.isEmpty
          ? Center(
              child: Text(
                AppLocalizations.of(context)!.todayWorkoutRestDay,
                style: LifeType.body(context).copyWith(
                  color: LifePalette.of(context).inkTertiary,
                  fontSize: 16,
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                // Program header
                GlassSection(
                  child: Row(
                    children: [
                      Icon(
                        Icons.fitness_center,
                        color: LifePalette.of(context).accent,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              plan.programName,
                              style: LifeType.numInline(context).copyWith(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              AppLocalizations.of(
                                context,
                              )!.todayWorkoutSetsCompleted(
                                completedKeys.length,
                                plan.totalSets,
                              ),
                              style: LifeType.caption(context).copyWith(
                                color: LifePalette.of(context).accent,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _buildRing(context, completedKeys.length, plan.totalSets),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Exercises
                ...plan.exercises.map(
                  (exercise) => _ExerciseCard(
                    exercise: exercise,
                    completedKeys: completedKeys,
                    date: date,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildRing(BuildContext context, int done, int total) {
    final progress = total > 0 ? done / total : 0.0;
    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: progress,
            backgroundColor: LifePalette.of(context).line,
            color: LifePalette.of(context).accent,
            strokeWidth: 4,
          ),
          Text(
            '${(progress * 100).toInt()}%',
            style: LifeType.numCaption(
              context,
            ).copyWith(fontSize: 11, fontWeight: FontWeight.w600),
          ),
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
      ex.targetSets,
      (i) => widget.completedKeys.contains('${ex.id}:$i'),
    ).every((v) => v);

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
                    color: allDone
                        ? LifePalette.of(context).accent
                        : LifePalette.of(context).inkTertiary,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ex.name,
                          style: LifeType.body(context).copyWith(
                            color: allDone
                                ? LifePalette.of(context).inkTertiary
                                : LifePalette.of(context).inkPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                            decoration: allDone
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        Text(
                          '${ex.targetSets}×${ex.targetReps}${ex.targetWeight != null ? ' @ ${ex.targetWeight}kg' : ''}',
                          style: LifeType.numCaption(
                            context,
                          ).copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    color: LifePalette.of(context).inkTertiary,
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
      final match = entries.where(
        (e) =>
            e.trackerType == TrackerTypes.workoutSetDone &&
            e.meta?['exerciseId'] == ex.id &&
            e.meta?['setIndex'] == setIndex,
      );
      if (match.isNotEmpty) {
        await ref
            .read(healthEntriesProvider(widget.date).notifier)
            .deleteEntry(match.first.id);
      }
    } else {
      await ref
          .read(healthEntriesProvider(widget.date).notifier)
          .addEntry(
            DailyEntry(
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
            ),
          );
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
                ? LifePalette.of(context).accent.withValues(alpha: 0.10)
                : LifePalette.of(context).bgInset,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isDone
                  ? LifePalette.of(context).accent.withValues(alpha: 0.30)
                  : LifePalette.of(context).line,
            ),
          ),
          child: Row(
            children: [
              Icon(
                isDone ? Icons.check_box : Icons.check_box_outline_blank,
                color: isDone
                    ? LifePalette.of(context).accent
                    : LifePalette.of(context).inkTertiary,
                size: 20,
              ),
              const SizedBox(width: 12),
              Text(
                AppLocalizations.of(
                  context,
                )!.todayWorkoutSetLabel(setIndex + 1),
                style: LifeType.body(
                  context,
                ).copyWith(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              const Spacer(),
              Text(
                '${AppLocalizations.of(context)!.todayWorkoutRepsLabel(targetReps)}${targetWeight != null ? ' × ${targetWeight}kg' : ''}',
                style: LifeType.numCaption(context).copyWith(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
