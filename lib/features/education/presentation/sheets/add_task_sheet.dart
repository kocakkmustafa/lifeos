import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/data/models/education_task_entity_model.dart';
import 'package:lifeos/features/education/domain/entities/education_tracker.dart';
import 'package:lifeos/features/education/domain/providers/education_dashboard_providers.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/l10n/app_localizations.dart';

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
        SnackBar(
            content: Text(
                AppLocalizations.of(context)!.educationTaskTitleRequiredSnack),
            backgroundColor: LifeTokens.danger),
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

  InputDecoration _inputDecoration(BuildContext context, String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: LifeType.caption(context),
      filled: true,
      fillColor: LifeTokens.bgInset,
      border: OutlineInputBorder(
        borderSide: const BorderSide(color: LifeTokens.line),
        borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: LifeTokens.line),
        borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trackersAsync = ref.watch(educationTrackersProvider);
    return Container(
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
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
            Text(AppLocalizations.of(context)!.educationTaskSheetNewTask, style: LifeType.sectionLabel(context)),
            const SizedBox(height: 6),
            Text(AppLocalizations.of(context)!.educationTaskSheetAddTask,
                style: LifeType.h1(context).copyWith(fontSize: 20)),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleController,
              decoration: _inputDecoration(
                  context, AppLocalizations.of(context)!.educationTaskTitleLabel),
              style: LifeType.body(context),
            ),
            const SizedBox(height: 12),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: LifeTokens.bgInset,
                borderRadius:
                    BorderRadius.circular(LifeTokens.radiusInput),
                border: Border.all(color: LifeTokens.line),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppLocalizations.of(context)!.educationTaskSheetDeadline,
                            style: LifeType.caption(context)
                                .copyWith(fontSize: 12)),
                        Text(
                          _due != null
                              ? '${_due!.day}/${_due!.month}/${_due!.year}'
                              : AppLocalizations.of(context)!.educationTaskSheetOptional,
                          style: LifeType.body(context),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate: _due ??
                            DateTime.now().add(const Duration(days: 1)),
                        firstDate: DateTime.now(),
                        lastDate:
                            DateTime.now().add(const Duration(days: 365)),
                      );
                      if (d != null) setState(() => _due = d);
                    },
                    child: Text(
                        AppLocalizations.of(context)!.educationTaskPickDateButton,
                        style: LifeType.body(context)
                            .copyWith(color: LifeTokens.accent)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(AppLocalizations.of(context)!.educationTaskPriorityLabel,
                style: LifeType.caption(context).copyWith(fontSize: 12)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: EducationPriority.values.map((p) {
                final selected = _priority == p;
                return FilterChip(
                  label: Text(p.name),
                  selected: selected,
                  onSelected: (_) => setState(() => _priority = p),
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
            TextFormField(
              controller: _estimatedController,
              decoration:
                  _inputDecoration(context, AppLocalizations.of(context)!.educationTaskSheetEstimatedMinutesOptional),
              style: LifeType.body(context),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            trackersAsync.when(
              data: (trackers) {
                if (trackers.isEmpty) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppLocalizations.of(context)!.educationTaskSheetTrackerOptional,
                        style: LifeType.caption(context)
                            .copyWith(fontSize: 12)),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: _trackerId,
                      decoration: _inputDecoration(context, ''),
                      dropdownColor: LifeTokens.bgPrimary,
                      style: LifeType.body(context),
                      items: [
                        DropdownMenuItem(
                          value: null,
                          child: Text(
                              AppLocalizations.of(context)!.educationTaskTrackerNone,
                              style: LifeType.body(context)),
                        ),
                        ...trackers.map((t) => DropdownMenuItem(
                              value: t.id,
                              child: Text(t.title,
                                  style: LifeType.body(context)),
                            )),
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
            LifeButton.accent(
              label: AppLocalizations.of(context)!.educationTaskSheetAddTask,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
