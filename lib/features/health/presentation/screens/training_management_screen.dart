import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/app/di/exports/health_models.dart';
import 'package:lifeos/features/health/providers/health_management_providers.dart';
import 'package:lifeos/features/health/presentation/widgets/shared/glass_health_card.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Dashboard management screen: workout programs, cardio, stretch, sport.
/// No progress tracking; structure only.
class TrainingManagementScreen extends ConsumerWidget {
  const TrainingManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(trainingManagementProvider);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: LifeTokens.bgPrimary,
      appBar: AppBar(
        title: Text(
          l10n.healthTrainingManagementTitle,
          style: const TextStyle(
              color: LifeTokens.inkPrimary, fontWeight: FontWeight.w600),
        ),
        backgroundColor: LifeTokens.bgPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: LifeTokens.inkPrimary),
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
                        style: const TextStyle(color: LifeTokens.danger),
                      ),
                    ),
                  if (state.isLoading)
                    const Center(
                        child: Padding(
                      padding: EdgeInsets.all(24),
                      child:
                          CircularProgressIndicator(color: LifeTokens.accent),
                    ))
                  else if (state.programs.isEmpty)
                    EmptyState(
                      message: l10n.healthTrainingEmpty,
                      icon: Icons.fitness_center,
                    )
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
                    icon: const Icon(Icons.add, color: LifeTokens.accent),
                    label: Text(
                      l10n.healthAddProgram,
                      style: const TextStyle(color: LifeTokens.accent),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: LifeTokens.accent),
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
    final l10n = AppLocalizations.of(context)!;
    final nameC = TextEditingController(text: existing?.name ?? '');
    final notesC = TextEditingController(text: existing?.notes ?? '');
    var type = existing?.type ?? 'strength';
    var frequency = existing?.weeklyFrequency ?? 3;
    var duration = existing?.durationMinutes ?? 45;
    var intensity = existing?.intensityLevel ?? 'moderate';
    var active = existing?.isActive ?? true;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: LifeTokens.bgElevated,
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
                      ? l10n.healthTrainingNewProgram
                      : l10n.healthTrainingEditProgram,
                  style: const TextStyle(
                    color: LifeTokens.inkPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nameC,
                  decoration: InputDecoration(
                    labelText: l10n.healthTrainingProgramName,
                    labelStyle: const TextStyle(color: LifeTokens.inkTertiary),
                  ),
                  style: const TextStyle(color: LifeTokens.inkPrimary),
                ),
                const SizedBox(height: 12),
                DropdownButton<String>(
                  value: type,
                  dropdownColor: LifeTokens.bgElevated,
                  style: const TextStyle(color: LifeTokens.inkPrimary),
                  items: [
                    DropdownMenuItem(
                        value: 'strength',
                        child: Text(l10n.healthTrainingTypeStrength)),
                    DropdownMenuItem(
                        value: 'cardio',
                        child: Text(l10n.healthTrainingTypeCardio)),
                    DropdownMenuItem(
                        value: 'stretch',
                        child: Text(l10n.healthTrainingTypeStretch)),
                    DropdownMenuItem(
                        value: 'sport',
                        child: Text(l10n.healthTrainingTypeSport)),
                  ],
                  onChanged: (v) => setState(() => type = v ?? type),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(l10n.healthTrainingWeeklyFrequency,
                        style: const TextStyle(color: LifeTokens.inkSecondary)),
                    const SizedBox(width: 8),
                    DropdownButton<int>(
                      value: frequency.clamp(1, 7),
                      dropdownColor: LifeTokens.bgElevated,
                      style: const TextStyle(color: LifeTokens.inkPrimary),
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
                    Text(l10n.healthTrainingDurationMin,
                        style: const TextStyle(color: LifeTokens.inkSecondary)),
                    const SizedBox(width: 8),
                    DropdownButton<int>(
                      value: duration >= 15 && duration <= 180 ? duration : 45,
                      dropdownColor: LifeTokens.bgElevated,
                      style: const TextStyle(color: LifeTokens.inkPrimary),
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
                  dropdownColor: LifeTokens.bgElevated,
                  style: const TextStyle(color: LifeTokens.inkPrimary),
                  items: [
                    DropdownMenuItem(
                        value: 'low',
                        child: Text(l10n.healthTrainingIntensityLow)),
                    DropdownMenuItem(
                        value: 'moderate',
                        child: Text(l10n.healthTrainingIntensityModerate)),
                    DropdownMenuItem(
                        value: 'high',
                        child: Text(l10n.healthTrainingIntensityHigh)),
                  ],
                  onChanged: (v) => setState(() => intensity = v ?? intensity),
                ),
                TextField(
                  controller: notesC,
                  decoration: InputDecoration(
                    labelText: l10n.healthTrainingNotes,
                    labelStyle: const TextStyle(color: LifeTokens.inkTertiary),
                  ),
                  style: const TextStyle(color: LifeTokens.inkPrimary),
                  maxLines: 2,
                ),
                Row(
                  children: [
                    Checkbox(
                      value: active,
                      onChanged: (v) => setState(() => active = v ?? true),
                      activeColor: LifeTokens.accent,
                    ),
                    Text(l10n.healthTrainingActive,
                        style: const TextStyle(color: LifeTokens.inkSecondary)),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: Text(l10n.healthTrainingCancel)),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () {
                        final now = DateTime.now();
                        final model = TrainingProgramModel(
                          id: existing?.id ?? '',
                          name: nameC.text.trim().isEmpty
                              ? l10n.healthTrainingUnnamed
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
                      child: Text(l10n.healthTrainingSave),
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
                  program.name,
                  style: const TextStyle(
                    color: LifeTokens.inkPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline,
                    color: LifeTokens.danger, size: 20),
                onPressed: onDelete,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${program.type} · ${program.weeklyFrequency}${l10n.healthTrainingPerWeekShort} · ${program.durationMinutes} ${l10n.healthTrainingMinutesShort}',
            style: const TextStyle(
                color: LifeTokens.inkSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
