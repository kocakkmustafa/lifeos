import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/core/services/story_writes.dart';
import 'package:lifeos/core/sync/record_arrivals.dart';
import 'package:lifeos/data/repositories/record_choice_service.dart';
import 'package:lifeos/domain/models/life/goal_progress.dart';
import 'package:lifeos/domain/models/life/long_term_goal.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_format.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/open_choice_of.dart';

String _locale(BuildContext context) =>
    Localizations.localeOf(context).toString();

String goalPercent(BuildContext context, GoalProgress p) => lifePercent(
  p.percent,
  locale: _locale(context),
  fractionDigits: p.percent == p.percent.roundToDouble() ? 0 : 1,
);

String goalDay(BuildContext context, GoalProgress p) =>
    DateFormat.yMMMd(_locale(context)).format(p.day);

/// L2-084 — one goal or plan with the progress steps the person said for it,
/// newest first. Read only: steps are said, corrected and deleted in the chat
/// and its history.
class GoalPlanScreen extends ConsumerStatefulWidget {
  const GoalPlanScreen({super.key, required this.goal});
  final LongTermGoal goal;

  @override
  ConsumerState<GoalPlanScreen> createState() => _GoalPlanScreenState();
}

class _GoalPlanScreenState extends ConsumerState<GoalPlanScreen> {
  /// Null until the first read ended.
  List<GoalProgress>? _steps;
  int _reads = 0;

  @override
  void initState() {
    super.initState();
    _load();
    storyWrites.addListener(_load);
    recordArrivals.addListener(_load);
  }

  @override
  void dispose() {
    storyWrites.removeListener(_load);
    recordArrivals.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final read = ++_reads;
    try {
      final all = await ref.read(lifeReadRepositoryProvider).getGoalProgress();
      if (!mounted || read != _reads) return;
      setState(
        () => _steps = [
          for (final p in all)
            if (p.goalId == widget.goal.id) p,
        ],
      );
    } catch (_) {
      // Not read: no step is shown and none is claimed to be missing.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final goal = widget.goal;
    final steps = _steps;
    final open = ref.watch(openChoicesProvider).value ?? OpenChoices.none;
    final about = [
      if (goal.measurableTarget case final t? when t.trim().isNotEmpty) t,
      if (goal.description.trim().isNotEmpty) goal.description,
    ];
    return LifeScreenScaffold(
      title: goal.title,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          if (about.isNotEmpty) ...[
            LifeCard(
              child: Text(about.join('\n'), style: LifeType.body(context)),
            ),
            const SizedBox(height: LifeTokens.space5),
          ],
          Text(l10n.stripFieldPercent, style: LifeType.label(context)),
          const SizedBox(height: LifeTokens.space2),
          if (steps != null && steps.isEmpty)
            LifeCard(
              child: Text(
                l10n.logEditNoRecordsYet,
                style: LifeType.caption(context),
              ),
            )
          else if (steps != null)
            LifeCard(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  for (var i = 0; i < steps.length; i++) ...[
                    LifeRow(
                      title: goalDay(context, steps[i]),
                      value: open.withoutCommon('goal_progress', steps[i].id)
                          ? null
                          : goalPercent(context, steps[i]),
                      divider: i < steps.length - 1,
                    ),
                    OpenChoiceOf(
                      form: 'goal_progress',
                      rowId: steps[i].id,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
