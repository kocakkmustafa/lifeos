import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/data/models/education_task_entity_model.dart';
import 'package:lifeos/features/education/domain/entities/education_tracker.dart';
import 'package:lifeos/features/education/domain/providers/education_dashboard_providers.dart';


/// Add task/assignment: title, due (optional), priority, tracker (optional), estimated minutes.
class AddTaskSheet extends ConsumerStatefulWidget {
  const AddTaskSheet({super.key});

  @override
  ConsumerState<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends ConsumerState<AddTaskSheet> {
  final _titleController = TextEditingController();
  DateTime? _due;
  EducationPriority _priority = EducationPriority.medium;
  String? _trackerId;
  final _estimatedController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _estimatedController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Title is required'), backgroundColor: Colors.orange),
      );
      return;
    }
    final estimated = int.tryParse(_estimatedController.text.trim());
    final task = createTaskEntity(
      title: title,
      trackerId: (_trackerId?.isEmpty ?? true) ? null : _trackerId,
      dueDateTime: _due,
      priority: _priority,
      estimatedMinutes: estimated,
    );
    final repo = ref.read(educationTaskEntityRepoProvider);
    await repo.add(task);
    ref.invalidate(educationTaskEntitiesProvider);
    ref.invalidate(educationRangeAnalyticsProvider);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final trackersAsync = ref.watch(educationTrackersProvider);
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
            const Text('Add Task',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'Title',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                fillColor: Colors.white.withValues(alpha: 0.06),
                filled: true,
                labelStyle:
                    TextStyle(color: Colors.white.withValues(alpha: 0.7)),
              ),
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Due date',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 12)),
              subtitle: Text(
                _due != null
                    ? '${_due!.day}/${_due!.month}/${_due!.year}'
                    : 'Optional',
                style: const TextStyle(color: Colors.white),
              ),
              trailing: TextButton(
                onPressed: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate:
                        _due ?? DateTime.now().add(const Duration(days: 1)),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                    builder: (c, child) => Theme(
                      data: ThemeData.dark().copyWith(
                          colorScheme: const ColorScheme.dark(
                              primary: Color(0xFF6B8E5A))),
                      child: child!,
                    ),
                  );
                  if (d != null) setState(() => _due = d);
                },
                child: const Text('Pick',
                    style: TextStyle(color: Color(0xFF6B8E5A))),
              ),
            ),
            const SizedBox(height: 8),
            Text('Priority',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7), fontSize: 12)),
            Row(
              children: EducationPriority.values.map((p) {
                final selected = _priority == p;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(p.name),
                    selected: selected,
                    onSelected: (_) => setState(() => _priority = p),
                    selectedColor: Colors.orangeAccent.withValues(alpha: 0.3),
                    checkmarkColor: Colors.orangeAccent,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _estimatedController,
              decoration: InputDecoration(
                labelText: 'Estimated minutes (optional)',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                fillColor: Colors.white.withValues(alpha: 0.06),
                filled: true,
                labelStyle:
                    TextStyle(color: Colors.white.withValues(alpha: 0.7)),
              ),
              style: const TextStyle(color: Colors.white),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            trackersAsync.when(
              data: (trackers) {
                if (trackers.isEmpty) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tracker (optional)',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: 12)),
                    const SizedBox(height: 4),
                    DropdownButtonFormField<String>(
                      initialValue: _trackerId,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                        fillColor: Colors.white.withValues(alpha: 0.06),
                        filled: true,
                      ),
                      dropdownColor: const Color(0xFF2A2A30),
                      items: [
                        const DropdownMenuItem(
                            value: null,
                            child: Text('None',
                                style: TextStyle(color: Colors.white))),
                        ...trackers.map((t) => DropdownMenuItem(
                            value: t.id,
                            child: Text(t.title,
                                style: const TextStyle(color: Colors.white)))),
                      ],
                      onChanged: (v) => setState(() => _trackerId = v),
                    ),
                  ],
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orangeAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Add Task'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
