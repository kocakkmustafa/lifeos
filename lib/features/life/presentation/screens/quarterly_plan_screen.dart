import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:lifeos/features/today/presentation/widgets/marble_background.dart';
import 'package:lifeos/features/life/domain/models/quarterly_plan_models.dart';
import 'package:lifeos/features/life/providers/quarterly_plan_provider.dart';

const _uuid = Uuid();

class QuarterlyPlanScreen extends ConsumerStatefulWidget {
  const QuarterlyPlanScreen({super.key});

  @override
  ConsumerState<QuarterlyPlanScreen> createState() =>
      _QuarterlyPlanScreenState();
}

class _QuarterlyPlanScreenState extends ConsumerState<QuarterlyPlanScreen> {
  static const _accent = Color(0xFFA159D7);
  static const _surfaceColor = Color(0xFF1A1D24);

  static const _moduleColors = {
    'health': Colors.redAccent,
    'education': Colors.blueAccent,
    'finance': Colors.greenAccent,
    'life': Color(0xFFA159D7),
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

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: MarbleBackground(
        child: planState.isLoading
            ? const Center(child: CircularProgressIndicator(color: _accent))
            : plan == null
                ? _buildEmptyState()
                : _buildPlanContent(plan),
      ),
      floatingActionButton: plan != null && plan.goals.length < 4
          ? FloatingActionButton(
              backgroundColor: _accent,
              onPressed: () => _showAddGoalSheet(plan.id),
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }

  // ── Empty State ──────────────────────────────────────────────────────

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.calendar_month,
                size: 64, color: _accent.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            const Text(
              'No Active Quarterly Plan',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Create a 12-week plan to focus your energy\non what matters most.',
              textAlign: TextAlign.center,
              style:
                  TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 14),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: _accent,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _createDefaultPlan,
              icon: const Icon(Icons.add),
              label: const Text('Create Quarterly Plan'),
            ),
          ],
        ),
      ),
    );
  }

  // ── Plan Content ─────────────────────────────────────────────────────

  Widget _buildPlanContent(QuarterlyPlan plan) {
    return CustomScrollView(
      slivers: [
        // App Bar
        SliverAppBar(
          backgroundColor: Colors.transparent,
          floating: true,
          title: Text(plan.title,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold)),
          actions: [
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Color(0xFF8A887F)),
              onPressed: () => _confirmDeletePlan(plan.id),
            ),
          ],
        ),

        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // ── Header: week indicator ──────────────────────────────
              _buildWeekHeader(plan),
              const SizedBox(height: 20),

              // ── Vision statement ────────────────────────────────────
              _buildVisionCard(plan),
              const SizedBox(height: 20),

              // ── Goal cards ──────────────────────────────────────────
              if (plan.goals.isEmpty)
                _GlassCard(
                  child: Center(
                    child: Text(
                      'Tap + to add your first goal (max 4)',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5), fontSize: 14),
                    ),
                  ),
                )
              else
                ...plan.goals.map((goal) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildGoalCard(plan.id, goal, plan.currentWeek),
                    )),
              const SizedBox(height: 20),

              // ── 12-week timeline ────────────────────────────────────
              _buildTimeline(plan),
              const SizedBox(height: 40),
            ]),
          ),
        ),
      ],
    );
  }

  // ── Week Header ──────────────────────────────────────────────────────

  Widget _buildWeekHeader(QuarterlyPlan plan) {
    final week = plan.currentWeek;
    final progress = week / 12;

    return _GlassCard(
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
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    week == 0
                        ? 'Plan henuz baslamadi'
                        : week > 12
                            ? 'Plan tamamlandi'
                            : '${12 - week} hafta kaldi',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5), fontSize: 13),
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
                      backgroundColor: _surfaceColor,
                      color: _accent,
                      strokeWidth: 4,
                    ),
                    Center(
                      child: Text(
                        '${(progress * 100).toInt()}%',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Week dots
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
                        ? _accent
                        : isPast
                            ? _accent.withValues(alpha: 0.4)
                            : const Color(0xFF2A2D35),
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

  // ── Vision Card ──────────────────────────────────────────────────────

  Widget _buildVisionCard(QuarterlyPlan plan) {
    return GestureDetector(
      onTap: () => _editVision(plan),
      child: _GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lightbulb_outline,
                    color: _accent.withValues(alpha: 0.7), size: 18),
                const SizedBox(width: 8),
                const Text('Vision',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
                const Spacer(),
                Icon(Icons.edit_outlined,
                    color: Colors.white.withValues(alpha: 0.3), size: 16),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              plan.vision?.isNotEmpty == true
                  ? plan.vision!
                  : 'Tap to set your quarterly vision...',
              style: TextStyle(
                color: plan.vision?.isNotEmpty == true
                    ? Color(0xFF5C5A53)
                    : Colors.white30,
                fontSize: 14,
                fontStyle: plan.vision?.isNotEmpty == true
                    ? FontStyle.normal
                    : FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Goal Card ────────────────────────────────────────────────────────

  Widget _buildGoalCard(String planId, QuarterlyGoal goal, int currentWeek) {
    final color = _moduleColors[goal.module] ?? _accent;
    final icon = _moduleIcons[goal.module] ?? Icons.flag;
    final progress = goal.progressFraction;

    return GestureDetector(
      onTap: () => _showEditGoalSheet(planId, goal),
      onLongPress: () => _confirmDeleteGoal(planId, goal.id, goal.title),
      child: _GlassCard(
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
                      Text(goal.title,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600)),
                      if (goal.description != null &&
                          goal.description!.isNotEmpty)
                        Text(goal.description!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Color(0xFF8A887F), fontSize: 12)),
                    ],
                  ),
                ),
                Text(
                  '${goal.currentValue.toStringAsFixed(0)}/${goal.targetValue.toStringAsFixed(0)}',
                  style: TextStyle(
                      color: color,
                      fontSize: 13,
                      fontWeight: FontWeight.bold),
                ),
                if (goal.unit.isNotEmpty)
                  Text(' ${goal.unit}',
                      style:
                          const TextStyle(color: Color(0xFF8A887F), fontSize: 11)),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: _surfaceColor,
                color: color,
                minHeight: 6,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${(progress * 100).toInt()}%',
                    style:
                        const TextStyle(color: Color(0xFF8A887F), fontSize: 11)),
                Text('Oncelik ${goal.priority}',
                    style:
                        const TextStyle(color: Colors.white24, fontSize: 11)),
              ],
            ),
            // Milestone chips for this goal
            if (goal.weeklyMilestones.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: goal.weeklyMilestones
                    .where(
                        (m) => m.weekNumber >= currentWeek - 1 &&
                            m.weekNumber <= currentWeek + 2)
                    .map((m) => _buildMilestoneChip(
                        planId, goal.id, m, m.weekNumber == currentWeek))
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMilestoneChip(
      String planId, String goalId, WeeklyMilestone m, bool isCurrent) {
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
              ? Colors.greenAccent.withValues(alpha: 0.15)
              : isCurrent
                  ? _accent.withValues(alpha: 0.15)
                  : const Color(0xFF2A2D35),
          borderRadius: BorderRadius.circular(8),
          border: isCurrent && !m.isCompleted
              ? Border.all(color: _accent.withValues(alpha: 0.4))
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              m.isCompleted
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              size: 12,
              color: m.isCompleted ? Colors.greenAccent : Color(0xFF8A887F),
            ),
            const SizedBox(width: 4),
            Text(
              'H${m.weekNumber}: ${m.task}',
              style: TextStyle(
                color: m.isCompleted ? Colors.greenAccent : Color(0xFF8A887F),
                fontSize: 11,
                decoration:
                    m.isCompleted ? TextDecoration.lineThrough : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── 12-Week Timeline ─────────────────────────────────────────────────

  Widget _buildTimeline(QuarterlyPlan plan) {
    return _GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('12-Hafta Zaman Cizelgesi',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 16),
          ...List.generate(12, (i) {
            final weekNum = i + 1;
            final isCurrent = weekNum == plan.currentWeek;
            final isPast = weekNum < plan.currentWeek;

            // Collect milestones for this week across all goals
            final weekMilestones = <_TimelineMilestone>[];
            for (final goal in plan.goals) {
              for (final m in goal.weeklyMilestones) {
                if (m.weekNumber == weekNum) {
                  weekMilestones.add(_TimelineMilestone(
                    goalTitle: goal.title,
                    module: goal.module,
                    task: m.task,
                    isCompleted: m.isCompleted,
                  ));
                }
              }
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Week indicator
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
                                ? _accent
                                : isPast
                                    ? _accent.withValues(alpha: 0.3)
                                    : const Color(0xFF2A2D35),
                            border: isCurrent
                                ? Border.all(color: Colors.white24, width: 2)
                                : null,
                          ),
                          child: Center(
                            child: Text(
                              '$weekNum',
                              style: TextStyle(
                                color: isCurrent || isPast
                                    ? Colors.white
                                    : Color(0xFF8A887F),
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        if (i < 11)
                          Container(
                            width: 2,
                            height: weekMilestones.isEmpty ? 12 : 24,
                            color: isPast
                                ? _accent.withValues(alpha: 0.2)
                                : const Color(0xFF2A2D35),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Milestone content
                  Expanded(
                    child: weekMilestones.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Text(
                              'Hafta $weekNum',
                              style: TextStyle(
                                color: isCurrent
                                    ? Colors.white
                                    : Colors.white24,
                                fontSize: 12,
                              ),
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: weekMilestones.map((tm) {
                              final color =
                                  _moduleColors[tm.module] ?? _accent;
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
                                          ? Colors.greenAccent
                                          : color.withValues(alpha: 0.6),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        tm.task,
                                        style: TextStyle(
                                          color: tm.isCompleted
                                              ? Color(0xFF8A887F)
                                              : Color(0xFF5C5A53),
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

  // ── Actions ──────────────────────────────────────────────────────────

  void _createDefaultPlan() {
    final now = DateTime.now();
    final quarter = ((now.month - 1) ~/ 3) + 1;
    final qStart = DateTime(now.year, (quarter - 1) * 3 + 1, 1);
    final qEnd = DateTime(now.year, quarter * 3 + 1, 0); // last day of Q

    ref.read(quarterlyPlanProvider.notifier).createPlan(
          title: '${now.year} Q$quarter',
          startDate: qStart,
          endDate: qEnd,
        );
  }

  void _editVision(QuarterlyPlan plan) {
    final controller = TextEditingController(text: plan.vision ?? '');
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1D24),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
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
            const Text('Vision Statement',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              maxLines: 4,
              autofocus: true,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'What do you want this quarter to be about?',
                hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
                filled: true,
                fillColor: const Color(0xFF2A2D35),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _accent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  ref
                      .read(quarterlyPlanProvider.notifier)
                      .updateVision(plan.id, controller.text);
                  Navigator.pop(ctx);
                },
                child: const Text('Kaydet'),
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
    final titleCtrl =
        TextEditingController(text: existingGoal?.title ?? '');
    final descCtrl =
        TextEditingController(text: existingGoal?.description ?? '');
    final targetCtrl = TextEditingController(
        text: existingGoal?.targetValue.toStringAsFixed(0) ?? '');
    final unitCtrl =
        TextEditingController(text: existingGoal?.unit ?? '');
    final currentCtrl = TextEditingController(
        text: existingGoal?.currentValue.toStringAsFixed(0) ?? '0');
    String selectedModule = existingGoal?.module ?? 'life';
    int selectedPriority = existingGoal?.priority ?? 1;

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1D24),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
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
                  existingGoal == null ? 'Yeni Hedef' : 'Hedefi Duzenle',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                // Title
                _sheetTextField(titleCtrl, 'Hedef Adi'),
                const SizedBox(height: 10),
                // Description
                _sheetTextField(descCtrl, 'Aciklama (opsiyonel)'),
                const SizedBox(height: 10),
                // Module selector
                const Text('Modul',
                    style: TextStyle(color: Color(0xFF8A887F), fontSize: 12)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children:
                      ['health', 'education', 'finance', 'life'].map((m) {
                    final isSelected = m == selectedModule;
                    final color = _moduleColors[m] ?? _accent;
                    return ChoiceChip(
                      label: Text(m,
                          style: TextStyle(
                              color:
                                  isSelected ? Colors.white : Color(0xFF8A887F),
                              fontSize: 12)),
                      selected: isSelected,
                      selectedColor: color.withValues(alpha: 0.3),
                      backgroundColor: const Color(0xFF2A2D35),
                      side: BorderSide(
                          color: isSelected
                              ? color
                              : Colors.transparent),
                      onSelected: (_) =>
                          setSheetState(() => selectedModule = m),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                // Target and Unit
                Row(
                  children: [
                    Expanded(
                        child: _sheetTextField(targetCtrl, 'Hedef Deger',
                            isNumber: true)),
                    const SizedBox(width: 10),
                    Expanded(child: _sheetTextField(unitCtrl, 'Birim')),
                  ],
                ),
                const SizedBox(height: 10),
                // Current value
                _sheetTextField(currentCtrl, 'Mevcut Deger', isNumber: true),
                const SizedBox(height: 10),
                // Priority
                const Text('Oncelik (1-4)',
                    style: TextStyle(color: Color(0xFF8A887F), fontSize: 12)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: [1, 2, 3, 4].map((p) {
                    final isSelected = p == selectedPriority;
                    return ChoiceChip(
                      label: Text('$p',
                          style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : Color(0xFF8A887F))),
                      selected: isSelected,
                      selectedColor: _accent.withValues(alpha: 0.3),
                      backgroundColor: const Color(0xFF2A2D35),
                      side: BorderSide(
                          color: isSelected
                              ? _accent
                              : Colors.transparent),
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
                      backgroundColor: _accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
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
                        weeklyMilestones:
                            existingGoal?.weeklyMilestones ?? [],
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
                    child: Text(existingGoal == null ? 'Ekle' : 'Guncelle'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sheetTextField(TextEditingController controller, String hint,
      {bool isNumber = false}) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
        filled: true,
        fillColor: const Color(0xFF2A2D35),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none),
      ),
    );
  }

  void _confirmDeleteGoal(String planId, String goalId, String title) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1D24),
        title: const Text('Hedefi Sil', style: TextStyle(color: Colors.white)),
        content: Text('"$title" hedefini silmek istediginize emin misiniz?',
            style: const TextStyle(color: Color(0xFF5C5A53))),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Iptal')),
          TextButton(
              onPressed: () {
                ref
                    .read(quarterlyPlanProvider.notifier)
                    .removeGoal(planId, goalId);
                Navigator.pop(ctx);
              },
              child:
                  const Text('Sil', style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
  }

  void _confirmDeletePlan(String planId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1D24),
        title: const Text('Plani Sil', style: TextStyle(color: Colors.white)),
        content: const Text(
            'Bu ceyreklik plani silmek istediginize emin misiniz?',
            style: TextStyle(color: Color(0xFF5C5A53))),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Iptal')),
          TextButton(
              onPressed: () {
                ref
                    .read(quarterlyPlanProvider.notifier)
                    .deletePlan(planId);
                Navigator.pop(ctx);
              },
              child:
                  const Text('Sil', style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
  }
}

// ── Glass Card ───────────────────────────────────────────────────────────

class _GlassCard extends StatelessWidget {
  final Widget child;
  const _GlassCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D24).withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: child,
          ),
        ),
      ),
    );
  }
}

// Helper for timeline milestones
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
