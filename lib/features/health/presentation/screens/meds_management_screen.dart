import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/app/di/exports/health_models.dart';
import 'package:lifeos/features/health/providers/health_management_providers.dart';
import 'package:lifeos/features/health/presentation/widgets/shared/glass_health_card.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Dashboard management screen: medications & supplements stack.
/// Intake marking remains Today-only.
class MedsManagementScreen extends ConsumerWidget {
  const MedsManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(medsManagementProvider);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: LifeTokens.bgPrimary,
      appBar: AppBar(
        title: Text(
          l10n.healthMedsManagementTitle,
          style: const TextStyle(
            color: LifeTokens.inkPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: LifeTokens.bgPrimary,
        scrolledUnderElevation: 0,
        elevation: 0,
        iconTheme: const IconThemeData(color: LifeTokens.inkPrimary, size: 18),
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
                        style: const TextStyle(color: LifeTokens.danger),
                      ),
                    ),
                  if (state.isLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(
                          color: LifeTokens.accent,
                        ),
                      ),
                    )
                  else if (state.items.isEmpty)
                    EmptyState(
                      message: l10n.healthMedsEmpty,
                      icon: Icons.medication,
                    )
                  else
                    ...state.items.map(
                      (m) => _MedTile(
                        med: m,
                        onEdit: () => _showMedForm(context, ref, m),
                        onDelete: () => ref
                            .read(medsManagementProvider.notifier)
                            .delete(m.id),
                      ),
                    ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => _showMedForm(context, ref, null),
                    icon: const Icon(Icons.add, color: LifeTokens.accent),
                    label: Text(
                      l10n.healthMedsAddItem,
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

  void _showMedForm(
    BuildContext context,
    WidgetRef ref,
    MedManagementModel? existing,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final nameC = TextEditingController(text: existing?.name ?? '');
    final doseC = TextEditingController(text: existing?.dose ?? '');
    final notesC = TextEditingController(text: existing?.notes ?? '');
    var type = existing?.type ?? 'med';
    var frequency = existing?.frequency ?? 'daily';
    var active = existing?.isActive ?? true;
    // v2 P2 (adversarial tur 2026-07-29): çift-dokunuş kilidi.
    var saving = false;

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
                      ? l10n.healthMedsNewItem
                      : l10n.healthMedsEditItem,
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
                    labelText: l10n.healthMedsName,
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
                      value: 'med',
                      child: Text(l10n.healthMedsTypeMedication),
                    ),
                    DropdownMenuItem(
                      value: 'supplement',
                      child: Text(l10n.healthMedsTypeSupplement),
                    ),
                  ],
                  onChanged: (v) => setState(() => type = v ?? type),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: doseC,
                  decoration: InputDecoration(
                    labelText: l10n.healthMedsDose,
                    labelStyle: const TextStyle(color: LifeTokens.inkTertiary),
                  ),
                  style: const TextStyle(color: LifeTokens.inkPrimary),
                ),
                const SizedBox(height: 12),
                DropdownButton<String>(
                  value: frequency,
                  dropdownColor: LifeTokens.bgElevated,
                  style: const TextStyle(color: LifeTokens.inkPrimary),
                  items: [
                    DropdownMenuItem(
                      value: 'daily',
                      child: Text(l10n.healthMedsFrequencyDaily),
                    ),
                    DropdownMenuItem(
                      value: 'weekly',
                      child: Text(l10n.healthMedsFrequencyWeekly),
                    ),
                  ],
                  onChanged: (v) => setState(() => frequency = v ?? frequency),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: notesC,
                  decoration: InputDecoration(
                    labelText: l10n.healthMedsNotes,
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
                    Text(
                      l10n.healthMedsActive,
                      style: const TextStyle(color: LifeTokens.inkSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: Text(l10n.healthMedsCancel),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      // v2 P2 (adversarial tur 2026-07-29): çift-dokunuş
                      // guard'ı. Yazma artık state'ten ÖNCE koştuğu için,
                      // await sürerken başlayan ikinci kayıt listeyi ESKİ
                      // state'ten kurar ve `saveAll` tam-liste değiştirme
                      // olduğundan biri kaybolur.
                      onPressed: saving
                          ? null
                          : () async {
                              setState(() => saving = true);
                              final now = DateTime.now();
                              final model = MedManagementModel(
                                id: existing?.id ?? '',
                                name: nameC.text.trim().isEmpty
                                    ? l10n.healthMedsUnnamed
                                    : nameC.text.trim(),
                                type: type,
                                dose: doseC.text.trim().isEmpty
                                    ? '—'
                                    : doseC.text.trim(),
                                frequency: frequency,
                                notes: notesC.text.trim(),
                                isActive: active,
                                createdAt: existing?.createdAt ?? now,
                                updatedAt: now,
                              );
                              // v2 P0: yazma await edilmeden pop ediliyordu —
                              // başarısız kayıt sessizce kayboluyordu (denetim
                              // 2026-07-29). Şimdi sonuç beklenir; başarısızsa
                              // sheet AÇIK kalır ve hata gösterilir.
                              final messenger = ScaffoldMessenger.of(context);
                              try {
                                if (existing != null) {
                                  await ref
                                      .read(medsManagementProvider.notifier)
                                      .update(model.copyWith(id: existing.id));
                                } else {
                                  await ref
                                      .read(medsManagementProvider.notifier)
                                      .add(model);
                                }
                              } catch (_) {
                                if (!ctx.mounted) return;
                                setState(() => saving = false);
                                messenger.showSnackBar(
                                  SnackBar(
                                    content: Text(l10n.commonNotSavedSnack),
                                  ),
                                );
                                return;
                              }
                              if (!ctx.mounted) return;
                              Navigator.pop(ctx);
                            },
                      child: Text(l10n.healthMedsSave),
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

class _MedTile extends StatelessWidget {
  final MedManagementModel med;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _MedTile({
    required this.med,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isSupplement = med.type == 'supplement';
    final color = isSupplement ? LifeTokens.success : LifeTokens.accent;
    final frequencyLabel = med.frequency == 'weekly'
        ? l10n.healthMedsFrequencyWeekly
        : l10n.healthMedsFrequencyDaily;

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
              Icon(
                isSupplement ? Icons.spa : Icons.medication,
                color: color,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  med.name,
                  style: const TextStyle(
                    color: LifeTokens.inkPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.delete_outline,
                  color: LifeTokens.danger,
                  size: 20,
                ),
                onPressed: onDelete,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${med.dose} · $frequencyLabel',
            style: const TextStyle(
              color: LifeTokens.inkSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
