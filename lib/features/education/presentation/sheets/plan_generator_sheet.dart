import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/domain/entities/education_plan.dart';
import 'package:lifeos/features/education/domain/entities/education_task_entity.dart';
import 'package:lifeos/features/education/domain/providers/education_dashboard_providers.dart';
import 'package:lifeos/features/education/domain/services/plan_suggestion_service.dart';
import 'package:lifeos/features/education/data/models/education_plan_model.dart';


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
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Color(0xFF1E1E24),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Plan Generator',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Text('Time budget',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7), fontSize: 12)),
            Row(
              children: [30, 60, 90].map((m) {
                final selected = _timeBudgetMinutes == m;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text('$m min'),
                    selected: selected,
                    onSelected: (_) => setState(() => _timeBudgetMinutes = m),
                    selectedColor: Colors.indigoAccent.withValues(alpha: 0.3),
                    checkmarkColor: Colors.indigoAccent,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            Text('Focus',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7), fontSize: 12)),
            Row(
              children: PlanFocusMode.values.map((m) {
                final selected = _focusMode == m;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(_focusLabel(m)),
                    selected: selected,
                    onSelected: (_) => setState(() => _focusMode = m),
                    selectedColor: Colors.indigoAccent.withValues(alpha: 0.3),
                    checkmarkColor: Colors.indigoAccent,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              title: Text('Include routine blocks',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.9))),
              value: _includeRoutine,
              onChanged: (v) => setState(() => _includeRoutine = v),
              activeThumbColor: Colors.indigoAccent,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _generate(ref),
                    icon: const Icon(Icons.auto_awesome, size: 18),
                    label: const Text('Generate'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigoAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
            if (_generated) ...[
              const SizedBox(height: 16),
              if (_lastReasons.isNotEmpty) ...[
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: Text(
                    'Why this plan?',
                    style: TextStyle(
                        color: Colors.cyanAccent.withValues(alpha: 0.9),
                        fontSize: 13,
                        fontWeight: FontWeight.w600),
                  ),
                  children: _lastReasons
                      .map((r) => Padding(
                            padding: const EdgeInsets.only(left: 16, bottom: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('• ',
                                    style: TextStyle(
                                        color: Colors.cyanAccent
                                            .withValues(alpha: 0.7))),
                                Expanded(
                                    child: Text(r,
                                        style: TextStyle(
                                            color: Colors.white
                                                .withValues(alpha: 0.8),
                                            fontSize: 12))),
                              ],
                            ),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 8),
              ],
              Text(
                'Total: ${_items.fold<int>(0, (s, i) => s + i.plannedMinutes)} min',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7), fontSize: 12),
              ),
              const SizedBox(height: 8),
              ..._items.asMap().entries.map((e) {
                final i = e.value;
                return Card(
                  color: Colors.white.withValues(alpha: 0.06),
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(i.title,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 13)),
                    subtitle: Text('${i.plannedMinutes} min',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.5),
                            fontSize: 11)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Çıkar',
                          icon: const Icon(Icons.remove,
                              color: Colors.white54, size: 20),
                          onPressed: () {
                            if (i.plannedMinutes > 15) {
                              setState(() => _items[e.key] = i.copyWith(
                                  plannedMinutes: i.plannedMinutes - 15));
                            }
                          },
                        ),
                        IconButton(
                          tooltip: 'Ekle',
                          icon: const Icon(Icons.add,
                              color: Colors.white54, size: 20),
                          onPressed: () {
                            setState(() => _items[e.key] = i.copyWith(
                                plannedMinutes: i.plannedMinutes + 15));
                          },
                        ),
                        IconButton(
                          tooltip: 'Sil',
                          icon: const Icon(Icons.delete_outline,
                              color: Colors.redAccent, size: 20),
                          onPressed: () =>
                              setState(() => _items.removeAt(e.key)),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _items.isEmpty ? null : () => _save(ref),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Save plan for tomorrow'),
                ),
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
        return 'Balanced';
      case PlanFocusMode.deadlineFirst:
        return 'Deadline first';
      case PlanFocusMode.goalFirst:
        return 'Goal first';
    }
  }
}
