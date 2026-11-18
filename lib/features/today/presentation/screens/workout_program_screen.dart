import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/exports/today_models.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/providers/plan_providers.dart';
import 'package:lifeos/features/today/presentation/widgets/health_front_page.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_saglik.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Bugün > Sağlık > Antrenman (LIFE-UI-04). Ekran yalnız gösterir: bugünün
/// programı ve tamamlanan set sayısı. Set işaretleme ve program kurma sohbette.
class WorkoutProgramScreen extends ConsumerWidget {
  const WorkoutProgramScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final date = ref.watch(todayDateProvider);
    final plan = ref.watch(workoutPlanProvider);
    final entries = ref.watch(healthEntriesProvider(date));

    final completedKeys = <String>{};
    for (final e in entries) {
      if (e.trackerType == TrackerTypes.workoutSetDone) {
        final eid = e.meta?['exerciseId'] as String? ?? '';
        final si = e.meta?['setIndex']?.toString() ?? '';
        completedKeys.add('$eid:$si');
      }
    }
    final done = completedKeys.length;
    final total = plan.totalSets;

    return HealthFrontPage(
      title: l10n.todayWorkoutTitle,
      children: [
        if (plan.exercises.isEmpty)
          LifeCard(child: Text(s.workoutRest, style: LifeType.body(context)))
        else ...[
          LifeHeroCard(
            label: s.programToday,
            value: plan.programName,
            caption: l10n.todayWorkoutSetsCompleted(done, total),
            progress: total > 0 ? (done / total).clamp(0.0, 1.0) : 0,
          ),
          LifeCard(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: Column(
              children: [
                for (final ex in plan.exercises)
                  HealthKvRow(
                    title: ex.name,
                    subtitle: l10n.todayWorkoutSetsCompleted(
                      List.generate(
                        ex.targetSets,
                        (i) => completedKeys.contains('${ex.id}:$i'),
                      ).where((v) => v).length,
                      ex.targetSets,
                    ),
                    value:
                        '${ex.targetSets}×${ex.targetReps}'
                        '${ex.targetWeight != null ? ' · ${ex.targetWeight}kg' : ''}',
                    divider: ex != plan.exercises.last,
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
