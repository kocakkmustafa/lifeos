import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/app/di/exports/health_models.dart';
import 'package:lifeos/features/health/providers/health_management_providers.dart';
import 'package:lifeos/features/health/presentation/widgets/shared/glass_health_card.dart';

/// Dashboard management screen: workout programs, cardio, stretch, sport.
/// No progress tracking; structure only.
class TrainingManagementScreen extends ConsumerWidget {
  const TrainingManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(trainingManagementProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F6),
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.healthTrainingManagementTitle,
          style: const TextStyle(
              color: Color(0xFF1F1E1B), fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFFFAF9F6),
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1F1E1B)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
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
                      child: CircularProgressIndicator(color: Color(0xFFA84A3A)),
                    ))
                  else
                    ...state.programs.map((p) => _ProgramTile(
                          program: p,
                          onEdit: () => _showProgramForm(context, ref, p),
                          onDelete: () => ref
                              .read(trainingManagementProvider.notifier)
                              .delete(p.id),
                        )),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => _showProgramForm(context, ref, null),
                    icon: const Icon(Icons.add, color: Color(0xFFA84A3A)),
                    label: Text(
                      AppLocalizations.of(context)!.healthAddProgram,
                      style: const TextStyle(color: Color(0xFFC86B3C)),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFA84A3A)),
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

  void _showProgramForm(
      BuildContext context, WidgetRef ref, TrainingProgramModel? existing) {
    final nameC = TextEditingController(text: existing?.name ?? '');
    final notesC = TextEditingController(text: existing?.notes ?? '');
    var type = existing?.type ?? 'strength';
    var frequency = existing?.weeklyFrequency ?? 3;
    var duration = existing?.durationMinutes ?? 45;
    var intensity = existing?.intensityLevel ?? 'moderate';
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
                  existing == null ? 'New program' : 'Edit program',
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
                    labelText: 'Program name',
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
                    DropdownMenuItem(
                        value: 'strength', child: Text('Strength')),
                    DropdownMenuItem(value: 'cardio', child: Text('Cardio')),
                    DropdownMenuItem(value: 'stretch', child: Text('Stretch')),
                    DropdownMenuItem(value: 'sport', child: Text('Sport')),
                  ],
                  onChanged: (v) => setState(() => type = v ?? type),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text('Weekly frequency',
                        style: TextStyle(color: Color(0xFF5C5A53))),
                    const SizedBox(width: 8),
                    DropdownButton<int>(
                      value: frequency.clamp(1, 7),
                      dropdownColor: const Color(0xFF1E1E24),
                      style: const TextStyle(color: Colors.white),
                      items: List.generate(7, (i) => i + 1)
                          .map((i) =>
                              DropdownMenuItem(value: i, child: Text('$i')))
                          .toList(),
                      onChanged: (v) =>
                          setState(() => frequency = v ?? frequency),
                    ),
                  ],
                ),
                Row(
                  children: [
                    const Text('Duration (min)',
                        style: TextStyle(color: Color(0xFF5C5A53))),
                    const SizedBox(width: 8),
                    DropdownButton<int>(
                      value: duration >= 15 && duration <= 180 ? duration : 45,
                      dropdownColor: const Color(0xFF1E1E24),
                      style: const TextStyle(color: Colors.white),
                      items: [15, 30, 45, 60, 90, 120]
                          .map((i) =>
                              DropdownMenuItem(value: i, child: Text('$i')))
                          .toList(),
                      onChanged: (v) =>
                          setState(() => duration = v ?? duration),
                    ),
                  ],
                ),
                DropdownButton<String>(
                  value: intensity,
                  dropdownColor: const Color(0xFF1E1E24),
                  style: const TextStyle(color: Colors.white),
                  items: const [
                    DropdownMenuItem(value: 'low', child: Text('Low')),
                    DropdownMenuItem(
                        value: 'moderate', child: Text('Moderate')),
                    DropdownMenuItem(value: 'high', child: Text('High')),
                  ],
                  onChanged: (v) => setState(() => intensity = v ?? intensity),
                ),
                TextField(
                  controller: notesC,
                  decoration: const InputDecoration(
                    labelText: 'Notes',
                    labelStyle: TextStyle(color: Color(0xFF8A887F)),
                  ),
                  style: const TextStyle(color: Colors.white),
                  maxLines: 2,
                ),
                Row(
                  children: [
                    Checkbox(
                      value: active,
                      onChanged: (v) => setState(() => active = v ?? true),
                      activeColor: const Color(0xFFA84A3A),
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
                        final model = TrainingProgramModel(
                          id: existing?.id ?? '',
                          name: nameC.text.trim().isEmpty
                              ? 'Unnamed'
                              : nameC.text.trim(),
                          type: type,
                          weeklyFrequency: frequency,
                          durationMinutes: duration,
                          intensityLevel: intensity,
                          notes: notesC.text.trim(),
                          isActive: active,
                          createdAt: existing?.createdAt ?? now,
                          updatedAt: now,
                        );
                        if (existing != null) {
                          ref
                              .read(trainingManagementProvider.notifier)
                              .update(model.copyWith(id: existing.id));
                        } else {
                          ref
                              .read(trainingManagementProvider.notifier)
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

class _ProgramTile extends StatelessWidget {
  final TrainingProgramModel program;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ProgramTile({
    required this.program,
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
                  program.name,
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
            '${program.type} · ${program.weeklyFrequency}x/week · ${program.durationMinutes} min',
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5), fontSize: 12),
          ),
        ],
      ),
    );
  }
}
