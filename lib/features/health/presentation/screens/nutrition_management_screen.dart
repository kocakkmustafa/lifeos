import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/app/di/exports/health_models.dart';
import 'package:lifeos/features/health/providers/health_management_providers.dart';
import 'package:lifeos/features/health/presentation/widgets/shared/glass_health_card.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Dashboard management screen: diet templates, macro/calorie targets.
/// No calorie logging here; logging remains Today-only.
class NutritionManagementScreen extends ConsumerWidget {
  const NutritionManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(nutritionManagementProvider);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: LifePalette.of(context).bgPrimary,
      appBar: AppBar(
        title: Text(
          l10n.healthNutritionLabTitle,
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
                  else if (state.plans.isEmpty)
                    EmptyState(
                      message: l10n.healthNutritionEmpty,
                      icon: Icons.restaurant_menu,
                    )
                  else
                    ...state.plans.map(
                      (p) => _PlanTile(
                        plan: p,
                        onEdit: () => _showPlanForm(context, ref, p),
                        onDelete: () => ref
                            .read(nutritionManagementProvider.notifier)
                            .delete(p.id),
                      ),
                    ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => _showPlanForm(context, ref, null),
                    icon: Icon(
                      Icons.add,
                      color: LifePalette.of(context).success,
                    ),
                    label: Text(
                      l10n.healthNutritionAddPlan,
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

  void _showPlanForm(
    BuildContext context,
    WidgetRef ref,
    NutritionPlanModel? existing,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final nameC = TextEditingController(text: existing?.name ?? '');
    final notesC = TextEditingController(text: existing?.notes ?? '');
    final caloriesC = TextEditingController(
      text: (existing?.targetCalories ?? 2000).toInt().toString(),
    );
    final proteinC = TextEditingController(
      text: (existing?.proteinG ?? 150).toInt().toString(),
    );
    final carbsC = TextEditingController(
      text: (existing?.carbsG ?? 250).toInt().toString(),
    );
    final fatsC = TextEditingController(
      text: (existing?.fatsG ?? 65).toInt().toString(),
    );
    var type = existing?.type ?? 'daily';
    var meals = existing?.mealCount ?? 4;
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
                      ? l10n.healthNutritionNewPlan
                      : l10n.healthNutritionEditPlan,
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
                    labelText: l10n.healthNutritionPlanName,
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
                      child: Text(l10n.healthNutritionTypeDaily),
                    ),
                    DropdownMenuItem(
                      value: 'weekly',
                      child: Text(l10n.healthNutritionTypeWeekly),
                    ),
                  ],
                  onChanged: (v) => setState(() => type = v ?? type),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: caloriesC,
                  decoration: InputDecoration(
                    labelText: l10n.healthNutritionTargetCalories,
                    labelStyle: TextStyle(
                      color: LifePalette.of(context).inkTertiary,
                    ),
                  ),
                  style: TextStyle(color: LifePalette.of(context).inkPrimary),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: proteinC,
                  decoration: InputDecoration(
                    labelText: l10n.healthNutritionProteinG,
                    labelStyle: TextStyle(
                      color: LifePalette.of(context).inkTertiary,
                    ),
                  ),
                  style: TextStyle(color: LifePalette.of(context).inkPrimary),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: carbsC,
                  decoration: InputDecoration(
                    labelText: l10n.healthNutritionCarbsG,
                    labelStyle: TextStyle(
                      color: LifePalette.of(context).inkTertiary,
                    ),
                  ),
                  style: TextStyle(color: LifePalette.of(context).inkPrimary),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: fatsC,
                  decoration: InputDecoration(
                    labelText: l10n.healthNutritionFatsG,
                    labelStyle: TextStyle(
                      color: LifePalette.of(context).inkTertiary,
                    ),
                  ),
                  style: TextStyle(color: LifePalette.of(context).inkPrimary),
                  keyboardType: TextInputType.number,
                ),
                DropdownButton<int>(
                  value: meals.clamp(1, 6),
                  dropdownColor: LifePalette.of(context).bgElevated,
                  style: TextStyle(color: LifePalette.of(context).inkPrimary),
                  hint: Text(l10n.healthNutritionMealsPerDay),
                  items: List.generate(6, (i) => i + 1)
                      .map(
                        (i) => DropdownMenuItem(
                          value: i,
                          child: Text(l10n.healthNutritionMealsCount(i)),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => meals = v ?? meals),
                ),
                TextField(
                  controller: notesC,
                  decoration: InputDecoration(
                    labelText: l10n.healthNutritionNotes,
                    labelStyle: TextStyle(
                      color: LifePalette.of(context).inkTertiary,
                    ),
                  ),
                  style: TextStyle(color: LifePalette.of(context).inkPrimary),
                  maxLines: 2,
                ),
                Row(
                  children: [
                    Checkbox(
                      value: active,
                      onChanged: (v) => setState(() => active = v ?? true),
                      activeColor: LifePalette.of(context).success,
                    ),
                    Text(
                      l10n.healthNutritionActive,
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
                      child: Text(l10n.healthNutritionCancel),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () {
                        final now = DateTime.now();
                        final calories =
                            double.tryParse(caloriesC.text) ?? 2000;
                        final protein = double.tryParse(proteinC.text) ?? 150;
                        final carbs = double.tryParse(carbsC.text) ?? 250;
                        final fats = double.tryParse(fatsC.text) ?? 65;
                        final model = NutritionPlanModel(
                          id: existing?.id ?? '',
                          name: nameC.text.trim().isEmpty
                              ? l10n.healthNutritionUnnamed
                              : nameC.text.trim(),
                          type: type,
                          targetCalories: calories,
                          proteinG: protein,
                          carbsG: carbs,
                          fatsG: fats,
                          mealCount: meals,
                          notes: notesC.text.trim(),
                          isActive: active,
                          createdAt: existing?.createdAt ?? now,
                          updatedAt: now,
                        );
                        if (existing != null) {
                          ref
                              .read(nutritionManagementProvider.notifier)
                              .update(model.copyWith(id: existing.id));
                        } else {
                          ref
                              .read(nutritionManagementProvider.notifier)
                              .add(model);
                        }
                        Navigator.pop(ctx);
                      },
                      child: Text(l10n.healthNutritionSave),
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

class _PlanTile extends StatelessWidget {
  final NutritionPlanModel plan;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _PlanTile({
    required this.plan,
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
                  plan.name,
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
            '${plan.targetCalories.toInt()} ${l10n.healthNutritionKcalShort} · P ${plan.proteinG.toInt()}g C ${plan.carbsG.toInt()}g F ${plan.fatsG.toInt()}g',
            style: TextStyle(
              color: LifePalette.of(context).inkSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
