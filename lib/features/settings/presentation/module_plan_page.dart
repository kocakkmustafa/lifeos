import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/domain/models/models.dart';
import 'package:lifeos/data/db/app_database.dart';
import 'package:lifeos/domain/models/global/tracker_definition.dart';
import 'package:lifeos/features/settings/presentation/module_plan_provider.dart';

class ModulePlanPage extends ConsumerWidget {
  final String moduleName;

  const ModulePlanPage({super.key, required this.moduleName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppModule module = AppModule.values.firstWhere(
      (m) => m.name == moduleName,
      orElse: () => AppModule.life,
    );

    final state = ref.watch(modulePlanProvider(module));
    final notifier = ref.read(modulePlanProvider(module).notifier);

    if (state.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: Text('${moduleName.toUpperCase()} Plans')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Active Routines',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...state.templates.map((template) {
            final schedule = state.schedules
                .where((s) => s.routineId == template.id)
                .firstOrNull;
            final isEnabled = schedule?.isEnabled ?? false;

            return Card(
              child: ExpansionTile(
                title: Text(template.title),
                leading: Checkbox(
                  value: isEnabled,
                  onChanged: (val) {
                    if (val != null) notifier.toggleRoutine(template.id, val);
                  },
                ),
                children: [
                  if (isEnabled && schedule != null) ...[
                    _WeekPicker(
                      mask: schedule.weekMask,
                      onChanged: (newMask) =>
                          notifier.updateWeekMask(schedule.id, newMask),
                    ),
                    const Divider(),
                    ...state.links
                        .where((l) => l.routineId == template.id)
                        .map((link) {
                      final def = state.definitions
                          .where((d) => d.id == link.trackerDefinitionId)
                          .firstOrNull;
                      if (def == null) return const SizedBox.shrink();
                      return ListTile(
                        title: Text(def.key),
                        subtitle: Text(
                            'Target: ${link.targetValue ?? "None"} ${def.unit ?? ""}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.edit),
                          tooltip: 'Hedefi düzenle',
                          onPressed: () => _editTarget(context, notifier,
                              link.id, link.targetValue, def.unit),
                        ),
                      );
                    }),
                  ]
                ],
              ),
            );
          }),
          const SizedBox(height: 24),
          const Text('Goals',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...state.goals.where((g) => g.deletedAt == null).map((g) {
            return Card(
              child: ListTile(
                title: Text(g.title),
                subtitle: Text('Target: ${g.targetValue ?? "None"}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      tooltip: 'Düzenle',
                      onPressed: () => _editGoal(context, notifier, g),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      tooltip: 'Sil',
                      onPressed: () => notifier.deleteGoal(g),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Add Goal'),
            onPressed: () => _editGoal(context, notifier, null),
          ),
        ],
      ),
    );
  }

  Future<void> _editTarget(BuildContext context, ModulePlanNotifier notifier,
      String linkId, double? currentTarget, String? unit) async {
    final ctrl = TextEditingController(text: currentTarget?.toString() ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Edit Target ($unit)'),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          autofocus: true,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save')),
        ],
      ),
    );
    if (ok == true) {
      final val = double.tryParse(ctrl.text);
      if (val != null) {
        notifier.updateTarget(linkId, val);
      }
    }
  }

  Future<void> _editGoal(BuildContext context, ModulePlanNotifier notifier,
      GoalRow? existing) async {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final targetCtrl =
        TextEditingController(text: existing?.targetValue?.toString() ?? '');

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Add Goal' : 'Edit Goal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Title')),
            TextField(
                controller: targetCtrl,
                decoration: const InputDecoration(labelText: 'Target Value'),
                keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save')),
        ],
      ),
    );

    if (ok == true && titleCtrl.text.isNotEmpty) {
      final val = double.tryParse(targetCtrl.text);
      if (existing == null) {
        notifier.addGoal(titleCtrl.text, 'default', val);
      } else {
        notifier.updateGoal(existing, titleCtrl.text, val);
      }
    }
  }
}

class _WeekPicker extends StatelessWidget {
  final int mask;
  final ValueChanged<int> onChanged;

  const _WeekPicker({required this.mask, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(7, (i) {
          final isSelected = (mask & (1 << i)) != 0;
          return InkWell(
            onTap: () {
              final newMask =
                  isSelected ? (mask & ~(1 << i)) : (mask | (1 << i));
              onChanged(newMask);
            },
            child: CircleAvatar(
              radius: 16,
              backgroundColor: isSelected
                  ? Theme.of(context).primaryColor
                  : Colors.grey.shade300,
              child: Text(days[i],
                  style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black,
                      fontSize: 12)),
            ),
          );
        }),
      ),
    );
  }
}
