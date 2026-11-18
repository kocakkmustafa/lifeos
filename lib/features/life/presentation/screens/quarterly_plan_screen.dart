import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/features/life/domain/models/quarterly_plan_models.dart';
import 'package:lifeos/features/life/providers/quarterly_plan_provider.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

const _uuid = Uuid();

class QuarterlyPlanScreen extends ConsumerStatefulWidget {
  const QuarterlyPlanScreen({super.key});

  @override
  ConsumerState<QuarterlyPlanScreen> createState() =>
      _QuarterlyPlanScreenState();
}

class _QuarterlyPlanScreenState extends ConsumerState<QuarterlyPlanScreen> {
  Map<String, Color> get _moduleColors => {
    'health': LifePalette.of(context).domainHealth,
    'education': LifePalette.of(context).domainEducation,
    'finance': LifePalette.of(context).domainFinance,
    'life': LifePalette.of(context).domainLife,
  };

  static const _moduleIcons = {
    'health': Icons.favorite,
    'education': Icons.school,
    'finance': Icons.account_balance_wallet,
    'life': Icons.auto_awesome,
  };

  @override
  Widget build(BuildContext context) {
    final planState = ref.watch(quarterlyPlanProvider);
    final plan = planState.activePlan;

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.lifeTopBarQuarterlyPlan,
        trailing: plan != null
            ? [
                InkWell(
                  onTap: () => _confirmDeletePlan(plan.id),
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 6,
                    ),
                    child: Icon(
                      Icons.delete_outline,
                      color: LifePalette.of(context).inkTertiary,
                      size: 18,
                    ),
                  ),
                ),
              ]
            : null,
      ),
      floatingAction: plan != null && plan.goals.length < 4
          ? FloatingActionButton(
              backgroundColor: LifePalette.of(context).accent,
              foregroundColor: LifePalette.of(context).bgPrimary,
              elevation: 0,
              onPressed: () => _showAddGoalSheet(plan.id),
              child: const Icon(Icons.add),
            )
          : null,
      child: planState.isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: LifePalette.of(context).accent,
              ),
            )
          : plan == null
          ? _buildEmptyState()
          : _buildPlanContent(plan),
    );
  }

  // ── Boş Durum ────────────────────────────────────────────────────────

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.calendar_month,
              size: 56,
              color: LifePalette.of(context).inkTertiary,
            ),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)!.lifeQpEmptyTitle,
              style: LifeType.h2(context),
            ),
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(context)!.lifeQpEmptyBody,
              textAlign: TextAlign.center,
              style: LifeType.caption(context),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: LifePalette.of(context).accent,
                foregroundColor: LifePalette.of(context).bgPrimary,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: _createDefaultPlan,
              icon: const Icon(Icons.add, size: 18),
              label: Text(AppLocalizations.of(context)!.lifeQpCreateButton),
            ),
          ],
        ),
      ),
    );
  }

  // ── Plan İçeriği ─────────────────────────────────────────────────────

  Widget _buildPlanContent(QuarterlyPlan plan) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        Text(plan.title, style: LifeType.h1(context).copyWith(fontSize: 24)),
        const SizedBox(height: LifeTokens.space4),

        _buildWeekHeader(plan),
        const SizedBox(height: 20),

        _buildVisionCard(plan),
        const SizedBox(height: 20),

        if (plan.goals.isEmpty)
          _flatCard(
            child: Center(
              child: Text(
                AppLocalizations.of(context)!.lifeQpAddFirstGoal,
                style: LifeType.caption(context),
              ),
            ),
          )
        else
          ...plan.goals.map(
            (goal) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildGoalCard(plan.id, goal, plan.currentWeek),
            ),
          ),
        const SizedBox(height: 20),

        _buildTimeline(plan),
        const SizedBox(height: 40),
      ],
    );
  }

  // ── Hafta Başlığı ────────────────────────────────────────────────────

  Widget _buildWeekHeader(QuarterlyPlan plan) {
    final week = plan.currentWeek;
    final progress = week / 12;

    return _flatCard(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hafta $week / 12',
                    style: LifeType.numLarge(context).copyWith(fontSize: 24),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    week == 0
                        ? AppLocalizations.of(context)!.lifeQpNotStarted
                        : week > 12
                        ? AppLocalizations.of(context)!.lifeQpCompleted
                        : AppLocalizations.of(
                            context,
                          )!.lifeQpWeeksLeft(12 - week),
                    style: LifeType.caption(context),
                  ),
                ],
              ),
              SizedBox(
                width: 56,
                height: 56,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: progress.clamp(0.0, 1.0),
                      backgroundColor: LifePalette.of(context).bgPrimary,
                      color: LifePalette.of(context).accent,
                      strokeWidth: 4,
                    ),
                    Center(
                      child: Text(
                        '${(progress * 100).toInt()}%',
                        style: LifeType.numInline(
                          context,
                        ).copyWith(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Hafta noktaları
          Row(
            children: List.generate(12, (i) {
              final weekNum = i + 1;
              final isCurrent = weekNum == week;
              final isPast = weekNum < week;
              return Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 1),
                  height: 6,
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? LifePalette.of(context).accent
                        : isPast
                        ? LifePalette.of(context).accent.withValues(alpha: 0.4)
                        : LifePalette.of(context).bgPrimary,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ── Vizyon Kartı ─────────────────────────────────────────────────────

  Widget _buildVisionCard(QuarterlyPlan plan) {
    return GestureDetector(
      onTap: () => _editVision(plan),
      child: _flatCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.lightbulb_outline,
                  color: LifePalette.of(context).accent,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  AppLocalizations.of(context)!.lifeQpVision,
                  style: LifeType.h2(context).copyWith(fontSize: 16),
                ),
                const Spacer(),
                Icon(
                  Icons.edit_outlined,
                  color: LifePalette.of(context).inkTertiary,
                  size: 16,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              plan.vision?.isNotEmpty == true
                  ? plan.vision!
                  : AppLocalizations.of(context)!.lifeQpVisionPlaceholder,
              style: plan.vision?.isNotEmpty == true
                  ? LifeType.body(context).copyWith(fontSize: 14)
                  : LifeType.body(context).copyWith(
                      color: LifePalette.of(context).inkTertiary,
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Hedef Kartı ──────────────────────────────────────────────────────

  Widget _buildGoalCard(String planId, QuarterlyGoal goal, int currentWeek) {
    final color = _moduleColors[goal.module] ?? LifePalette.of(context).accent;
    final icon = _moduleIcons[goal.module] ?? Icons.flag;
    final progress = goal.progressFraction;

    return GestureDetector(
      onTap: () => _showEditGoalSheet(planId, goal),
      onLongPress: () => _confirmDeleteGoal(planId, goal.id, goal.title),
      child: _flatCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        goal.title,
                        style: LifeType.body(context).copyWith(
                          color: LifePalette.of(context).inkPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (goal.description != null &&
                          goal.description!.isNotEmpty)
                        Text(
                          goal.description!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: LifeType.caption(
                            context,
                          ).copyWith(fontSize: 12),
                        ),
                    ],
                  ),
                ),
                Text(
                  '${goal.currentValue.toStringAsFixed(0)}/${goal.targetValue.toStringAsFixed(0)}',
                  style: LifeType.numInline(context).copyWith(
                    color: color,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (goal.unit.isNotEmpty)
                  Text(
                    ' ${goal.unit}',
                    style: LifeType.numCaption(context).copyWith(fontSize: 11),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: LifePalette.of(context).bgPrimary,
                color: color,
                minHeight: 4,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${(progress * 100).toInt()}%',
                  style: LifeType.caption(context).copyWith(fontSize: 11),
                ),
                Text(
                  AppLocalizations.of(context)!.lifeQpPriority(goal.priority),
                  style: LifeType.caption(context).copyWith(
                    color: LifePalette.of(context).inkTertiary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            // Bu hedef için kilometre taşları
            if (goal.weeklyMilestones.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: goal.weeklyMilestones
                    .where(
                      (m) =>
                          m.weekNumber >= currentWeek - 1 &&
                          m.weekNumber <= currentWeek + 2,
                    )
                    .map(
                      (m) => _buildMilestoneChip(
                        planId,
                        goal.id,
                        m,
                        m.weekNumber == currentWeek,
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMilestoneChip(
    String planId,
    String goalId,
    WeeklyMilestone m,
    bool isCurrent,
  ) {
    return GestureDetector(
      onTap: () {
        ref
            .read(quarterlyPlanProvider.notifier)
            .toggleMilestone(planId, goalId, m.weekNumber);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: m.isCompleted
              ? LifePalette.of(context).success.withValues(alpha: 0.15)
              : isCurrent
              ? LifePalette.of(context).accent.withValues(alpha: 0.15)
              : LifePalette.of(context).bgPrimary,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isCurrent && !m.isCompleted
                ? LifePalette.of(context).accent.withValues(alpha: 0.4)
                : LifePalette.of(context).line,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              m.isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
              size: 12,
              color: m.isCompleted
                  ? LifePalette.of(context).success
                  : LifePalette.of(context).inkTertiary,
            ),
            const SizedBox(width: 4),
            Text(
              'H${m.weekNumber}: ${m.task}',
              style: LifeType.caption(context).copyWith(
                color: m.isCompleted
                    ? LifePalette.of(context).success
                    : LifePalette.of(context).inkSecondary,
                fontSize: 11,
                decoration: m.isCompleted ? TextDecoration.lineThrough : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── 12 Haftalık Zaman Çizelgesi ──────────────────────────────────────

  Widget _buildTimeline(QuarterlyPlan plan) {
    return _flatCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)!.lifeQpTimelineTitle,
            style: LifeType.h2(context).copyWith(fontSize: 16),
          ),
          const SizedBox(height: 16),
          ...List.generate(12, (i) {
            final weekNum = i + 1;
            final isCurrent = weekNum == plan.currentWeek;
            final isPast = weekNum < plan.currentWeek;

            // Bu haftanın kilometre taşları
            final weekMilestones = <_TimelineMilestone>[];
            for (final goal in plan.goals) {
              for (final m in goal.weeklyMilestones) {
                if (m.weekNumber == weekNum) {
                  weekMilestones.add(
                    _TimelineMilestone(
                      goalTitle: goal.title,
                      module: goal.module,
                      task: m.task,
                      isCompleted: m.isCompleted,
                    ),
                  );
                }
              }
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Hafta noktası
                  SizedBox(
                    width: 40,
                    child: Column(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isCurrent
                                ? LifePalette.of(context).accent
                                : isPast
                                ? LifePalette.of(
                                    context,
                                  ).accent.withValues(alpha: 0.3)
                                : LifePalette.of(context).bgPrimary,
                            border: Border.all(
                              color: isCurrent
                                  ? LifePalette.of(context).accent
                                  : LifePalette.of(context).line,
                              width: 1,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              '$weekNum',
                              style: LifeType.numCaption(context).copyWith(
                                color: isCurrent || isPast
                                    ? LifePalette.of(context).bgPrimary
                                    : LifePalette.of(context).inkTertiary,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        if (i < 11)
                          Container(
                            width: 2,
                            height: weekMilestones.isEmpty ? 12 : 24,
                            color: isPast
                                ? LifePalette.of(
                                    context,
                                  ).accent.withValues(alpha: 0.2)
                                : LifePalette.of(context).line,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Kilometre taşı içeriği
                  Expanded(
                    child: weekMilestones.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Text(
                              'Hafta $weekNum',
                              style: LifeType.caption(context).copyWith(
                                color: isCurrent
                                    ? LifePalette.of(context).inkPrimary
                                    : LifePalette.of(context).inkTertiary,
                                fontSize: 12,
                              ),
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: weekMilestones.map((tm) {
                              final color =
                                  _moduleColors[tm.module] ??
                                  LifePalette.of(context).accent;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Row(
                                  children: [
                                    Icon(
                                      tm.isCompleted
                                          ? Icons.check_circle
                                          : Icons.circle_outlined,
                                      size: 14,
                                      color: tm.isCompleted
                                          ? LifePalette.of(context).success
                                          : color.withValues(alpha: 0.6),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        tm.task,
                                        style: LifeType.body(context).copyWith(
                                          color: tm.isCompleted
                                              ? LifePalette.of(
                                                  context,
                                                ).inkTertiary
                                              : LifePalette.of(
                                                  context,
                                                ).inkSecondary,
                                          fontSize: 12,
                                          decoration: tm.isCompleted
                                              ? TextDecoration.lineThrough
                                              : null,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // ── İşlemler ─────────────────────────────────────────────────────────

  void _createDefaultPlan() {
    final now = DateTime.now();
    final quarter = ((now.month - 1) ~/ 3) + 1;
    final qStart = DateTime(now.year, (quarter - 1) * 3 + 1, 1);
    final qEnd = DateTime(now.year, quarter * 3 + 1, 0);

    ref
        .read(quarterlyPlanProvider.notifier)
        .createPlan(
          title: '${now.year} Q$quarter',
          startDate: qStart,
          endDate: qEnd,
        );
  }

  void _editVision(QuarterlyPlan plan) {
    final controller = TextEditingController(text: plan.vision ?? '');
    showModalBottomSheet(
      context: context,
      backgroundColor: LifePalette.of(context).bgPrimary,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.lifeQpVisionStatementTitle,
              style: LifeType.h2(context).copyWith(fontSize: 18),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              maxLines: 4,
              autofocus: true,
              style: LifeType.body(context),
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context)!.lifeQpVisionHint,
                hintStyle: LifeType.body(
                  context,
                ).copyWith(color: LifePalette.of(context).inkTertiary),
                filled: true,
                fillColor: LifePalette.of(context).bgInset,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: LifePalette.of(context).line),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: LifePalette.of(context).line),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: LifePalette.of(context).accent,
                    width: 1.5,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: LifePalette.of(context).accent,
                  foregroundColor: LifePalette.of(context).bgPrimary,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () {
                  ref
                      .read(quarterlyPlanProvider.notifier)
                      .updateVision(plan.id, controller.text);
                  Navigator.pop(ctx);
                },
                child: Text(AppLocalizations.of(context)!.lifeSave),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddGoalSheet(String planId) {
    _showGoalSheet(planId: planId);
  }

  void _showEditGoalSheet(String planId, QuarterlyGoal goal) {
    _showGoalSheet(planId: planId, existingGoal: goal);
  }

  void _showGoalSheet({required String planId, QuarterlyGoal? existingGoal}) {
    final titleCtrl = TextEditingController(text: existingGoal?.title ?? '');
    final descCtrl = TextEditingController(
      text: existingGoal?.description ?? '',
    );
    final targetCtrl = TextEditingController(
      text: existingGoal?.targetValue.toStringAsFixed(0) ?? '',
    );
    final unitCtrl = TextEditingController(text: existingGoal?.unit ?? '');
    final currentCtrl = TextEditingController(
      text: existingGoal?.currentValue.toStringAsFixed(0) ?? '0',
    );
    String selectedModule = existingGoal?.module ?? 'life';
    int selectedPriority = existingGoal?.priority ?? 1;

    showModalBottomSheet(
      context: context,
      backgroundColor: LifePalette.of(context).bgPrimary,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  existingGoal == null
                      ? AppLocalizations.of(context)!.lifeNewGoalTitle
                      : AppLocalizations.of(context)!.lifeEditGoalTitle,
                  style: LifeType.h2(context).copyWith(fontSize: 18),
                ),
                const SizedBox(height: 16),
                _sheetTextField(
                  titleCtrl,
                  AppLocalizations.of(context)!.lifeGoalName,
                ),
                const SizedBox(height: 10),
                _sheetTextField(
                  descCtrl,
                  AppLocalizations.of(context)!.lifeDescriptionOptional,
                ),
                const SizedBox(height: 10),
                Text(
                  AppLocalizations.of(context)!.lifeModule,
                  style: LifeType.caption(context).copyWith(fontSize: 12),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: ['health', 'education', 'finance', 'life'].map((m) {
                    final isSelected = m == selectedModule;
                    final color =
                        _moduleColors[m] ?? LifePalette.of(context).accent;
                    return ChoiceChip(
                      label: Text(
                        _moduleLabel(m),
                        style: LifeType.body(context).copyWith(
                          color: isSelected
                              ? LifePalette.of(context).inkPrimary
                              : LifePalette.of(context).inkSecondary,
                          fontSize: 12,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: color.withValues(alpha: 0.18),
                      backgroundColor: LifePalette.of(context).bgInset,
                      side: BorderSide(
                        color: isSelected
                            ? color
                            : LifePalette.of(context).line,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      onSelected: (_) =>
                          setSheetState(() => selectedModule = m),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _sheetTextField(
                        targetCtrl,
                        AppLocalizations.of(context)!.lifeTargetValue,
                        isNumber: true,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _sheetTextField(
                        unitCtrl,
                        AppLocalizations.of(context)!.lifeUnit,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _sheetTextField(
                  currentCtrl,
                  AppLocalizations.of(context)!.lifeCurrentValue,
                  isNumber: true,
                ),
                const SizedBox(height: 10),
                Text(
                  AppLocalizations.of(context)!.lifePriorityRange,
                  style: LifeType.caption(context).copyWith(fontSize: 12),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: [1, 2, 3, 4].map((p) {
                    final isSelected = p == selectedPriority;
                    return ChoiceChip(
                      label: Text(
                        '$p',
                        style: LifeType.body(context).copyWith(
                          color: isSelected
                              ? LifePalette.of(context).inkPrimary
                              : LifePalette.of(context).inkSecondary,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: LifePalette.of(
                        context,
                      ).accent.withValues(alpha: 0.18),
                      backgroundColor: LifePalette.of(context).bgInset,
                      side: BorderSide(
                        color: isSelected
                            ? LifePalette.of(context).accent
                            : LifePalette.of(context).line,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      onSelected: (_) =>
                          setSheetState(() => selectedPriority = p),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: LifePalette.of(context).accent,
                      foregroundColor: LifePalette.of(context).bgPrimary,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () {
                      final title = titleCtrl.text.trim();
                      if (title.isEmpty) return;
                      final target =
                          double.tryParse(targetCtrl.text.trim()) ?? 100;
                      final current =
                          double.tryParse(currentCtrl.text.trim()) ?? 0;

                      final goal = QuarterlyGoal(
                        id: existingGoal?.id ?? _uuid.v4(),
                        title: title,
                        description: descCtrl.text.trim().isNotEmpty
                            ? descCtrl.text.trim()
                            : null,
                        module: selectedModule,
                        targetValue: target,
                        unit: unitCtrl.text.trim(),
                        currentValue: current,
                        priority: selectedPriority,
                        weeklyMilestones: existingGoal?.weeklyMilestones ?? [],
                      );

                      if (existingGoal == null) {
                        ref
                            .read(quarterlyPlanProvider.notifier)
                            .addGoal(planId, goal);
                      } else {
                        ref
                            .read(quarterlyPlanProvider.notifier)
                            .updateGoal(planId, goal);
                      }
                      Navigator.pop(ctx);
                    },
                    child: Text(
                      existingGoal == null
                          ? AppLocalizations.of(context)!.lifeAdd
                          : AppLocalizations.of(context)!.lifeUpdate,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sheetTextField(
    TextEditingController controller,
    String hint, {
    bool isNumber = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: LifeType.body(
        context,
      ).copyWith(color: LifePalette.of(context).inkPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: LifeType.body(
          context,
        ).copyWith(color: LifePalette.of(context).inkTertiary),
        filled: true,
        fillColor: LifePalette.of(context).bgInset,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: LifePalette.of(context).line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: LifePalette.of(context).line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: LifePalette.of(context).accent,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  String _moduleLabel(String m) => switch (m) {
    'health' => AppLocalizations.of(context)!.lifeModuleHealth,
    'education' => AppLocalizations.of(context)!.lifeModuleEducation,
    'finance' => AppLocalizations.of(context)!.lifeModuleFinance,
    'life' => AppLocalizations.of(context)!.lifeModuleLife,
    _ => m,
  };

  void _confirmDeleteGoal(String planId, String goalId, String title) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: LifePalette.of(context).bgPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: LifePalette.of(context).line),
        ),
        title: Text(
          AppLocalizations.of(context)!.lifeDeleteGoalTitle,
          style: LifeType.h2(context).copyWith(fontSize: 16),
        ),
        content: Text(
          AppLocalizations.of(context)!.lifeQpDeleteGoalConfirm(title),
          style: LifeType.body(context).copyWith(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              AppLocalizations.of(context)!.lifeCancel,
              style: LifeType.body(
                context,
              ).copyWith(color: LifePalette.of(context).inkSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              ref
                  .read(quarterlyPlanProvider.notifier)
                  .removeGoal(planId, goalId);
              Navigator.pop(ctx);
            },
            child: Text(
              AppLocalizations.of(context)!.lifeDelete,
              style: LifeType.body(
                context,
              ).copyWith(color: LifePalette.of(context).danger),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDeletePlan(String planId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: LifePalette.of(context).bgPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: LifePalette.of(context).line),
        ),
        title: Text(
          AppLocalizations.of(context)!.lifeDeletePlanTitle,
          style: LifeType.h2(context).copyWith(fontSize: 16),
        ),
        content: Text(
          AppLocalizations.of(context)!.lifeDeletePlanConfirm,
          style: LifeType.body(context).copyWith(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              AppLocalizations.of(context)!.lifeCancel,
              style: LifeType.body(
                context,
              ).copyWith(color: LifePalette.of(context).inkSecondary),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await ref
                    .read(quarterlyPlanProvider.notifier)
                    .deletePlan(planId);
              } catch (_) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(AppLocalizations.of(context)!.genericError),
                  ),
                );
              }
            },
            child: Text(
              AppLocalizations.of(context)!.lifeDelete,
              style: LifeType.body(
                context,
              ).copyWith(color: LifePalette.of(context).danger),
            ),
          ),
        ],
      ),
    );
  }

  Widget _flatCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LifePalette.of(context).bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifePalette.of(context).line),
      ),
      child: child,
    );
  }
}

// Zaman çizelgesi yardımcı sınıfı
class _TimelineMilestone {
  final String goalTitle;
  final String module;
  final String task;
  final bool isCompleted;
  const _TimelineMilestone({
    required this.goalTitle,
    required this.module,
    required this.task,
    required this.isCompleted,
  });
}
