import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/storage/saved_value_change.dart';
import 'package:lifeos/features/life/domain/models/quarterly_plan_models.dart';
import 'package:lifeos/features/life/providers/quarterly_plan_provider.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_format.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_yasam_ana.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/saved_record_actions.dart';

/// `/life/quarterly-plan` — Gümüş Erik Çeyrek planı. Ekran yalnız gösterir:
/// hafta kahramanı, vizyon, hedefler ve kilometre taşları. Plan kurma
/// sohbettedir; a goal opens to correct its target or delete it (L2-080).
class QuarterlyPlanScreen extends ConsumerWidget {
  const QuarterlyPlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final planState = ref.watch(quarterlyPlanProvider);
    final plan = planState.activePlan;
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);

    return LifeScreenScaffold(
      title: plan?.title ?? l10n.lifeTopBarQuarterlyPlan,
      showBack: true,
      child: planState.isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: LifePalette.of(context).accent,
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                if (plan == null)
                  LifeCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.lifeQpEmptyTitle,
                          style: LifeType.cardTitle(context),
                        ),
                        const SizedBox(height: 4),
                        Text(s.qpEmptyBody, style: LifeType.caption(context)),
                      ],
                    ),
                  )
                else
                  ..._planContent(context, plan),
                const SizedBox(height: LifeTokens.space5),
                LifeChatLink(label: s.chatAsk),
              ],
            ),
    );
  }

  List<Widget> _planContent(BuildContext context, QuarterlyPlan plan) {
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    final week = plan.currentWeek;
    final progress = (week / 12).clamp(0.0, 1.0);
    final weekCaption = week == 0
        ? l10n.lifeQpNotStarted
        : week > 12
        ? l10n.lifeQpCompleted
        : l10n.lifeQpWeeksLeft(12 - week);

    return [
      LifeHeroCard(
        label: plan.title,
        value: s.weekOf(week),
        caption: weekCaption,
        progress: progress,
      ),
      const SizedBox(height: LifeTokens.space4),
      LifeCard(
        title: l10n.lifeQpVision,
        child: Text(
          plan.vision?.isNotEmpty == true
              ? plan.vision!
              : l10n.lifeQpVisionPlaceholder,
          style: plan.vision?.isNotEmpty == true
              ? LifeType.body(context)
              : LifeType.caption(context),
        ),
      ),
      const SizedBox(height: LifeTokens.space4),
      Text(s.qpGoals, style: LifeType.label(context)),
      const SizedBox(height: LifeTokens.space2),
      if (plan.goals.isEmpty)
        LifeCard(
          child: Text(
            l10n.lifeQpAddFirstGoal,
            style: LifeType.caption(context),
          ),
        )
      else
        for (final goal in plan.goals) ...[
          _goalCard(context, plan.id, goal, week),
          const SizedBox(height: LifeTokens.space3),
        ],
      const SizedBox(height: LifeTokens.space2),
      Text(s.qpTimeline, style: LifeType.label(context)),
      const SizedBox(height: LifeTokens.space2),
      _timeline(context, plan),
    ];
  }

  /// The goal as this list opens it.
  static SavedRecordActions goalRecord(
    BuildContext context,
    String planId,
    QuarterlyGoal goal,
  ) {
    final slot = SavedValueSlot.quarterGoal(planId, goal.id);
    final container = ProviderScope.containerOf(context, listen: false);
    void changed() => container.invalidate(quarterlyPlanProvider);
    return SavedRecordActions(
      title: goal.title,
      value: goal.targetValue,
      unit: goal.unit,
      correct: (n) => slot.correct({'targetValue': n}, changed: changed),
      delete: () => slot.delete(changed: changed),
    );
  }

  Widget _goalCard(
    BuildContext context,
    String planId,
    QuarterlyGoal goal,
    int week,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final p = LifePalette.of(context);
    final progress = goal.progressFraction;
    final value =
        '${goal.currentValue.toStringAsFixed(0)}/'
        '${goal.targetValue.toStringAsFixed(0)}'
        '${goal.unit.isNotEmpty ? ' ${goal.unit}' : ''}';
    final near = goal.weeklyMilestones
        .where((m) => m.weekNumber >= week - 1 && m.weekNumber <= week + 2)
        .toList();

    return LifeCard(
      key: ValueKey('goal-${goal.id}'),
      onTap: () => openSavedRecord(context, goalRecord(context, planId, goal)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(goal.title, style: LifeType.cardTitle(context)),
                    if (goal.description != null &&
                        goal.description!.isNotEmpty)
                      Text(
                        goal.description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: LifeType.caption(context),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                value,
                style: LifeType.numInline(
                  context,
                ).copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LifeBar(value: progress, semanticLabel: goal.title),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              children: [
                Text(
                  lifePercent((progress * 100).round()),
                  style: LifeType.caption(context),
                ),
                Text(
                  l10n.lifeQpPriority(goal.priority),
                  style: LifeType.caption(context),
                ),
              ],
            ),
          ),
          for (final m in near)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Icon(
                    m.isCompleted
                        ? Icons.check_circle_rounded
                        : Icons.circle_outlined,
                    size: 20,
                    color: m.isCompleted ? p.success : p.inkSecondary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'H${m.weekNumber}: ${m.task}',
                      style: LifeType.caption(context).copyWith(
                        decoration: m.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// 12 haftalık kilometre taşı listesi: yalnız taşı olan haftalar satır olur.
  Widget _timeline(BuildContext context, QuarterlyPlan plan) {
    final s = LifeStrings.of(context);
    final rows = <Widget>[];
    for (var weekNum = 1; weekNum <= 12; weekNum++) {
      final tasks = <String>[];
      var allDone = true;
      for (final goal in plan.goals) {
        for (final m in goal.weeklyMilestones) {
          if (m.weekNumber == weekNum) {
            tasks.add(m.task);
            allDone = allDone && m.isCompleted;
          }
        }
      }
      if (tasks.isEmpty) continue;
      rows.add(
        LifeRow(
          title: tasks.join(' · '),
          subtitle: s.weekOf(weekNum),
          trailing: Icon(
            allDone ? Icons.check_circle_rounded : Icons.circle_outlined,
            size: 24,
            color: allDone
                ? LifePalette.of(context).success
                : LifePalette.of(context).inkSecondary,
          ),
          divider: true,
        ),
      );
    }
    if (rows.isEmpty) {
      return LifeCard(
        child: Text(s.qpNoMilestones, style: LifeType.caption(context)),
      );
    }
    return LifeCard(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(children: rows),
    );
  }
}
