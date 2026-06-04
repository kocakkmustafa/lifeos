import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/app/di/exports/health_models.dart';
import 'package:lifeos/features/health/providers/health_management_providers.dart';
import 'package:lifeos/features/health/presentation/widgets/shared/glass_health_card.dart';

/// Dashboard management screen: create/edit daily & weekly routines.
/// Progress/completion stays on Today screen only.
class RoutineManagementScreen extends ConsumerWidget {
  const RoutineManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(routineManagementProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F6),
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.healthRoutinesManagementTitle,
          style: const TextStyle(color: Color(0xFF1F1E1B), fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFFFAF9F6), scrolledUnderElevation: 0,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1F1E1B), size: 18),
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
                        style: const TextStyle(color: Color(0xFFA84A3A)),
                      ),
                    ),
                  if (state.isLoading)
                    const Center(
                        child: Padding(
                      padding: EdgeInsets.all(24),
                      child:
                          CircularProgressIndicator(color: Color(0xFF6B8E5A)),
                    ))
                  else
                    ...state.routines.map((r) => _RoutineTile(
                          routine: r,
                          onEdit: () => _showRoutineForm(context, ref, r),
                          onDelete: () => ref
                              .read(routineManagementProvider.notifier)
                              .delete(r.id),
                        )),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => _showRoutineForm(context, ref, null),
                    icon: const Icon(Icons.add, color: Color(0xFF6B8E5A)),
                    label: const Text(
                      'Add routine',
                      style: TextStyle(color: Color(0xFF6B8E5A)),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF6B8E5A)),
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
      BuildContext context, WidgetRef ref, RoutineModel? existing) {
    final nameC = TextEditingController(text: existing?.name ?? '');
    final notesC = TextEditingController(text: existing?.notes ?? '');
    var type = existing?.type ?? 'daily';
    var category = existing?.category ?? 'health';
    var reminder = existing?.reminderEnabled ?? false;
    var active = existing?.isActive ?? true;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1E1E24),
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
                  existing == null ? 'New routine' : 'Edit routine',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nameC,
                  decoration: const InputDecoration(
                    labelText: 'Routine name',
                    labelStyle: TextStyle(color: Color(0xFF8A887F)),
                  ),
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 12),
                DropdownButton<String>(
                  value: type,
                  dropdownColor: const Color(0xFF1E1E24),
                  style: const TextStyle(color: Colors.white),
                  items: const [
                    DropdownMenuItem(value: 'daily', child: Text('Daily')),
                    DropdownMenuItem(value: 'weekly', child: Text('Weekly')),
                  ],
                  onChanged: (v) => setState(() => type = v ?? type),
                ),
                const SizedBox(height: 12),
                DropdownButton<String>(
                  value: category,
                  dropdownColor: const Color(0xFF1E1E24),
                  style: const TextStyle(color: Colors.white),
                  items: const [
                    DropdownMenuItem(value: 'health', child: Text('Health')),
                    DropdownMenuItem(value: 'mindset', child: Text('Mindset')),
                    DropdownMenuItem(
                        value: 'mobility', child: Text('Mobility')),
                    DropdownMenuItem(
                        value: 'recovery', child: Text('Recovery')),
                  ],
                  onChanged: (v) => setState(() => category = v ?? category),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: notesC,
                  decoration: const InputDecoration(
                    labelText: 'Notes',
                    labelStyle: TextStyle(color: Color(0xFF8A887F)),
                  ),
                  style: const TextStyle(color: Colors.white),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Checkbox(
                      value: reminder,
                      onChanged: (v) => setState(() => reminder = v ?? false),
                      activeColor: const Color(0xFF6B8E5A),
                    ),
                    const Text('Reminder',
                        style: TextStyle(color: Color(0xFF5C5A53))),
                  ],
                ),
                Row(
                  children: [
                    Checkbox(
                      value: active,
                      onChanged: (v) => setState(() => active = v ?? true),
                      activeColor: const Color(0xFF6B8E5A),
                    ),
                    const Text('Active',
                        style: TextStyle(color: Color(0xFF5C5A53))),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Cancel')),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () {
                        final now = DateTime.now();
                        final model = RoutineModel(
                          id: existing?.id ?? '',
                          name: nameC.text.trim().isEmpty
                              ? 'Unnamed'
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
                      child: const Text('Save'),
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

  @override
  Widget build(BuildContext context) {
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
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline,
                    color: Color(0xFFA84A3A), size: 20),
                onPressed: onDelete,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${routine.type} · ${routine.category}',
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5), fontSize: 12),
          ),
          if (routine.notes.isNotEmpty)
            Text(
              routine.notes,
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4), fontSize: 11),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    );
  }
}
