import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/domain/entities/education_plan.dart';
import 'package:lifeos/features/education/domain/entities/education_task_entity.dart';
import 'package:lifeos/features/education/domain/providers/education_dashboard_providers.dart';
import 'package:lifeos/features/education/domain/services/plan_suggestion_service.dart';
import 'package:lifeos/features/education/data/models/education_plan_model.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// Plan Generator: time budget, focus mode, include routine → suggested items → edit → save.
class PlanGeneratorSheet extends ConsumerStatefulWidget {
  const PlanGeneratorSheet({super.key});

  @override
  ConsumerState<PlanGeneratorSheet> createState() => _PlanGeneratorSheetState();
}

class _PlanGeneratorSheetState extends ConsumerState<PlanGeneratorSheet> {
  int _timeBudgetMinutes = 60;
  PlanFocusMode _focusMode = PlanFocusMode.balanced;
  bool _includeRoutine = true;
  List<PlanItem> _items = [];
  bool _generated = false;

  List<String> _lastReasons = [];

  Future<void> _generate(WidgetRef ref) async {
    final trackers =
        await ref.read(educationTrackersWithProgressProvider.future);
    final tasks = await ref.read(educationTaskEntitiesProvider.future);
    final template = await ref.read(activeRoutineTemplateProvider.future);
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final weekday = tomorrow.weekday;
    final blocks = template?.blocksForDay(weekday) ?? [];

    final incomplete =
        tasks.where((t) => t.status != EducationTaskStatus.done).toList();
    final result = PlanSuggestionService.suggestWithReasons(
      trackersWithProgress: trackers,
      incompleteTasks: incomplete,
      timeBudgetMinutes: _timeBudgetMinutes,
      focusMode: _focusMode,
      routineBlocksTomorrow: blocks,
      includeRoutineBlocks: _includeRoutine,
    );
    setState(() {
      _items = result.items;
      _lastReasons = result.reasons;
      _generated = true;
    });
  }

  Future<void> _save(WidgetRef ref) async {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final plan = createPlan(
      date: tomorrow,
      items: _items,
      focusMode: _focusMode,
      timeBudgetMinutes: _timeBudgetMinutes,
    );
    final repo = ref.read(educationPlanRepoProvider);
    await repo.ensureBoxOpen();
    await repo.save(plan);
    ref.invalidate(educationPlanForDateProvider(tomorrow));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: LifeTokens.bgPrimary,
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(LifeTokens.radiusSheet)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppLocalizations.of(context)!.educationPlanGenLabel,
                style: LifeType.sectionLabel(context)),
            const SizedBox(height: 6),
            Text(AppLocalizations.of(context)!.educationPlanGenTitle,
                style: LifeType.h1(context).copyWith(fontSize: 20)),
            const SizedBox(height: 16),
            Text(AppLocalizations.of(context)!.educationPlanGenTimeBudget,
                style:
                    LifeType.caption(context).copyWith(fontSize: 12)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [30, 60, 90].map((m) {
                final selected = _timeBudgetMinutes == m;
                return FilterChip(
                  label: Text('$m dk'),
                  selected: selected,
                  onSelected: (_) =>
                      setState(() => _timeBudgetMinutes = m),
                  backgroundColor: LifeTokens.bgInset,
                  selectedColor:
                      LifeTokens.accent.withValues(alpha: 0.18),
                  checkmarkColor: LifeTokens.accent,
                  side: BorderSide(
                      color: selected
                          ? LifeTokens.accent
                          : LifeTokens.line),
                  labelStyle: LifeType.body(context).copyWith(
                      fontSize: 13,
                      color: selected
                          ? LifeTokens.accent
                          : LifeTokens.inkSecondary),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            Text(AppLocalizations.of(context)!.educationPlanGenFocus,
                style:
                    LifeType.caption(context).copyWith(fontSize: 12)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: PlanFocusMode.values.map((m) {
                final selected = _focusMode == m;
                return FilterChip(
                  label: Text(_focusLabel(m)),
                  selected: selected,
                  onSelected: (_) => setState(() => _focusMode = m),
                  backgroundColor: LifeTokens.bgInset,
                  selectedColor:
                      LifeTokens.accent.withValues(alpha: 0.18),
                  checkmarkColor: LifeTokens.accent,
                  side: BorderSide(
                      color: selected
                          ? LifeTokens.accent
                          : LifeTokens.line),
                  labelStyle: LifeType.body(context).copyWith(
                      fontSize: 13,
                      color: selected
                          ? LifeTokens.accent
                          : LifeTokens.inkSecondary),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(AppLocalizations.of(context)!.educationPlanGenIncludeRoutineBlocks,
                  style: LifeType.body(context).copyWith(fontSize: 14)),
              value: _includeRoutine,
              onChanged: (v) => setState(() => _includeRoutine = v),
              activeThumbColor: LifeTokens.accent,
            ),
            const SizedBox(height: 12),
            LifeButton.accent(
              label: AppLocalizations.of(context)!.educationPlanGenGenerate,
              icon: Icons.auto_awesome,
              onPressed: () => _generate(ref),
            ),
            if (_generated) ...[
              const SizedBox(height: 16),
              if (_lastReasons.isNotEmpty) ...[
                Theme(
                  data: Theme.of(context).copyWith(
                      dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    title: Text(
                      AppLocalizations.of(context)!.educationPlanGenWhyThisPlan,
                      style: LifeType.caption(context).copyWith(
                          color: LifeTokens.success,
                          fontWeight: FontWeight.w600),
                    ),
                    children: _lastReasons
                        .map((r) => Padding(
                              padding: const EdgeInsets.only(
                                  left: 16, bottom: 4),
                              child: Row(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text('• ',
                                      style: LifeType.caption(context)
                                          .copyWith(
                                              color: LifeTokens.success)),
                                  Expanded(
                                      child: Text(r,
                                          style: LifeType.caption(context))),
                                ],
                              ),
                            ))
                        .toList(),
                  ),
                ),
                const SizedBox(height: 6),
              ],
              Text(
                AppLocalizations.of(context)!.educationPlanGenTotalMinutes(_items.fold<int>(0, (s, i) => s + i.plannedMinutes)),
                style: LifeType.numCaption(context),
              ),
              const SizedBox(height: 8),
              ..._items.asMap().entries.map((e) {
                final i = e.value;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: LifeTokens.bgInset,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(i.title,
                                  style: LifeType.body(context).copyWith(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600)),
                              Text('${i.plannedMinutes} dk',
                                  style: LifeType.numCaption(context)),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            if (i.plannedMinutes > 15) {
                              setState(() => _items[e.key] = i.copyWith(
                                  plannedMinutes:
                                      i.plannedMinutes - 15));
                            }
                          },
                          child: const Padding(
                            padding: EdgeInsets.all(6),
                            child: Icon(Icons.remove,
                                color: LifeTokens.inkSecondary,
                                size: 18),
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            setState(() => _items[e.key] = i.copyWith(
                                plannedMinutes: i.plannedMinutes + 15));
                          },
                          child: const Padding(
                            padding: EdgeInsets.all(6),
                            child: Icon(Icons.add,
                                color: LifeTokens.inkSecondary,
                                size: 18),
                          ),
                        ),
                        InkWell(
                          onTap: () =>
                              setState(() => _items.removeAt(e.key)),
                          child: const Padding(
                            padding: EdgeInsets.all(6),
                            child: Icon(Icons.delete_outline,
                                color: LifeTokens.danger, size: 18),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 16),
              LifeButton.accent(
                label: AppLocalizations.of(context)!.educationPlanGenSaveTomorrowPlan,
                onPressed: _items.isEmpty ? null : () => _save(ref),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _focusLabel(PlanFocusMode m) {
    switch (m) {
      case PlanFocusMode.balanced:
        return AppLocalizations.of(context)!.educationPlanFocusBalanced;
      case PlanFocusMode.deadlineFirst:
        return AppLocalizations.of(context)!.educationPlanFocusDeadlineFirst;
      case PlanFocusMode.goalFirst:
        return AppLocalizations.of(context)!.educationPlanFocusGoalFirst;
    }
  }
}
