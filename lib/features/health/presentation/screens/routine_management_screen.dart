import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/app/di/exports/health_models.dart';
import 'package:lifeos/features/health/providers/health_management_providers.dart';
import 'package:lifeos/features/health/presentation/widgets/shared/glass_health_card.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Dashboard management screen: create/edit daily & weekly routines.
/// Progress/completion stays on Today screen only.
class RoutineManagementScreen extends ConsumerWidget {
  const RoutineManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(routineManagementProvider);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: LifePalette.of(context).bgPrimary,
      appBar: AppBar(
        title: Text(
          l10n.healthRoutinesManagementTitle,
          style: TextStyle(
            color: LifePalette.of(context).inkPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: LifePalette.of(context).bgPrimary,
        scrolledUnderElevation: 0,
        elevation: 0,
        iconTheme: IconThemeData(
          color: LifePalette.of(context).inkPrimary,
          size: 18,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/health'),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final maxW = constraints.maxWidth.isFinite && constraints.maxWidth > 0
              ? constraints.maxWidth
              : MediaQuery.sizeOf(context).width;
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxW),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (state.error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        state.error!,
                        style: TextStyle(color: LifePalette.of(context).danger),
                      ),
                    ),
                  if (state.isLoading)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: CircularProgressIndicator(
                          color: LifePalette.of(context).success,
                        ),
                      ),
                    )
                  else if (state.routines.isEmpty)
                    EmptyState(
                      message: l10n.healthRoutineEmpty,
                      icon: Icons.event_repeat,
                    )
                  else
                    ...state.routines.map(
                      (r) => _RoutineTile(
                        routine: r,
                        onEdit: () => _showRoutineForm(context, ref, r),
                        onDelete: () => ref
                            .read(routineManagementProvider.notifier)
                            .delete(r.id),
                      ),
                    ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => _showRoutineForm(context, ref, null),
                    icon: Icon(
                      Icons.add,
                      color: LifePalette.of(context).success,
                    ),
                    label: Text(
                      l10n.healthRoutineAddRoutine,
                      style: TextStyle(color: LifePalette.of(context).success),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: LifePalette.of(context).success),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showRoutineForm(
    BuildContext context,
    WidgetRef ref,
    RoutineModel? existing,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final nameC = TextEditingController(text: existing?.name ?? '');
    final notesC = TextEditingController(text: existing?.notes ?? '');
    var type = existing?.type ?? 'daily';
    var category = existing?.category ?? 'health';
    var reminder = existing?.reminderEnabled ?? false;
    var active = existing?.isActive ?? true;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: LifePalette.of(context).bgElevated,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  existing == null
                      ? l10n.healthRoutineNewRoutine
                      : l10n.healthRoutineEditRoutine,
                  style: TextStyle(
                    color: LifePalette.of(context).inkPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nameC,
                  decoration: InputDecoration(
                    labelText: l10n.healthRoutineName,
                    labelStyle: TextStyle(
                      color: LifePalette.of(context).inkTertiary,
                    ),
                  ),
                  style: TextStyle(color: LifePalette.of(context).inkPrimary),
                ),
                const SizedBox(height: 12),
                DropdownButton<String>(
                  value: type,
                  dropdownColor: LifePalette.of(context).bgElevated,
                  style: TextStyle(color: LifePalette.of(context).inkPrimary),
                  items: [
                    DropdownMenuItem(
                      value: 'daily',
                      child: Text(l10n.healthRoutineTypeDaily),
                    ),
                    DropdownMenuItem(
                      value: 'weekly',
                      child: Text(l10n.healthRoutineTypeWeekly),
                    ),
                  ],
                  onChanged: (v) => setState(() => type = v ?? type),
                ),
                const SizedBox(height: 12),
                DropdownButton<String>(
                  value: category,
                  dropdownColor: LifePalette.of(context).bgElevated,
                  style: TextStyle(color: LifePalette.of(context).inkPrimary),
                  items: [
                    DropdownMenuItem(
                      value: 'health',
                      child: Text(l10n.healthRoutineCategoryHealth),
                    ),
                    DropdownMenuItem(
                      value: 'mindset',
                      child: Text(l10n.healthRoutineCategoryMindset),
                    ),
                    DropdownMenuItem(
                      value: 'mobility',
                      child: Text(l10n.healthRoutineCategoryMobility),
                    ),
                    DropdownMenuItem(
                      value: 'recovery',
                      child: Text(l10n.healthRoutineCategoryRecovery),
                    ),
                  ],
                  onChanged: (v) => setState(() => category = v ?? category),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: notesC,
                  decoration: InputDecoration(
                    labelText: l10n.healthRoutineNotes,
                    labelStyle: TextStyle(
                      color: LifePalette.of(context).inkTertiary,
                    ),
                  ),
                  style: TextStyle(color: LifePalette.of(context).inkPrimary),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Checkbox(
                      value: reminder,
                      onChanged: (v) => setState(() => reminder = v ?? false),
                      activeColor: LifePalette.of(context).success,
                    ),
                    Text(
                      l10n.healthRoutineReminder,
                      style: TextStyle(
                        color: LifePalette.of(context).inkSecondary,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Checkbox(
                      value: active,
                      onChanged: (v) => setState(() => active = v ?? true),
                      activeColor: LifePalette.of(context).success,
                    ),
                    Text(
                      l10n.healthRoutineActive,
                      style: TextStyle(
                        color: LifePalette.of(context).inkSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: Text(l10n.healthRoutineCancel),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () {
                        final now = DateTime.now();
                        final model = RoutineModel(
                          id: existing?.id ?? '',
                          name: nameC.text.trim().isEmpty
                              ? l10n.healthRoutineUnnamed
                              : nameC.text.trim(),
                          type: type,
                          category: category,
                          notes: notesC.text.trim(),
                          reminderEnabled: reminder,
                          isActive: active,
                          createdAt: existing?.createdAt ?? now,
                          updatedAt: now,
                        );
                        if (existing != null) {
                          ref
                              .read(routineManagementProvider.notifier)
                              .update(model.copyWith(id: existing.id));
                        } else {
                          ref
                              .read(routineManagementProvider.notifier)
                              .add(model);
                        }
                        Navigator.pop(ctx);
                      },
                      child: Text(l10n.healthRoutineSave),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoutineTile extends StatelessWidget {
  final RoutineModel routine;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _RoutineTile({
    required this.routine,
    required this.onEdit,
    required this.onDelete,
  });

  String _typeLabel(AppLocalizations l10n) => routine.type == 'weekly'
      ? l10n.healthRoutineTypeWeekly
      : l10n.healthRoutineTypeDaily;

  String _categoryLabel(AppLocalizations l10n) {
    switch (routine.category) {
      case 'mindset':
        return l10n.healthRoutineCategoryMindset;
      case 'mobility':
        return l10n.healthRoutineCategoryMobility;
      case 'recovery':
        return l10n.healthRoutineCategoryRecovery;
      case 'health':
      default:
        return l10n.healthRoutineCategoryHealth;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return GlassHealthCard(
      margin: const EdgeInsets.only(bottom: 8),
      onTap: onEdit,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                child: Text(
                  routine.name,
                  style: TextStyle(
                    color: LifePalette.of(context).inkPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.delete_outline,
                  color: LifePalette.of(context).danger,
                  size: 20,
                ),
                onPressed: onDelete,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${_typeLabel(l10n)} · ${_categoryLabel(l10n)}',
            style: TextStyle(
              color: LifePalette.of(context).inkSecondary,
              fontSize: 12,
            ),
          ),
          if (routine.notes.isNotEmpty)
            Text(
              routine.notes,
              style: TextStyle(
                color: LifePalette.of(context).inkTertiary,
                fontSize: 11,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    );
  }
}
