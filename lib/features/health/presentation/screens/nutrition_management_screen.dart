import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/app/di/exports/health_models.dart';
import 'package:lifeos/features/health/providers/health_management_providers.dart';
import 'package:lifeos/features/health/presentation/widgets/shared/glass_health_card.dart';

/// Dashboard management screen: diet templates, macro/calorie targets.
/// No calorie logging here; logging remains Today-only.
class NutritionManagementScreen extends ConsumerWidget {
  const NutritionManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(nutritionManagementProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F6),
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.healthNutritionLabTitle,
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
                    ...state.plans.map((p) => _PlanTile(
                          plan: p,
                          onEdit: () => _showPlanForm(context, ref, p),
                          onDelete: () => ref
                              .read(nutritionManagementProvider.notifier)
                              .delete(p.id),
                        )),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => _showPlanForm(context, ref, null),
                    icon: const Icon(Icons.add, color: Color(0xFF6B8E5A)),
                    label: const Text(
                      'Add plan',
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

  void _showPlanForm(
      BuildContext context, WidgetRef ref, NutritionPlanModel? existing) {
    final nameC = TextEditingController(text: existing?.name ?? '');
    final notesC = TextEditingController(text: existing?.notes ?? '');
    final caloriesC = TextEditingController(
        text: (existing?.targetCalories ?? 2000).toInt().toString());
    final proteinC = TextEditingController(
        text: (existing?.proteinG ?? 150).toInt().toString());
    final carbsC = TextEditingController(
        text: (existing?.carbsG ?? 250).toInt().toString());
    final fatsC =
        TextEditingController(text: (existing?.fatsG ?? 65).toInt().toString());
    var type = existing?.type ?? 'daily';
    var meals = existing?.mealCount ?? 4;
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
                  existing == null ? 'New plan' : 'Edit plan',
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
                    labelText: 'Plan name',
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
                TextField(
                  controller: caloriesC,
                  decoration: const InputDecoration(
                    labelText: 'Target calories',
                    labelStyle: TextStyle(color: Color(0xFF8A887F)),
                  ),
                  style: const TextStyle(color: Colors.white),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: proteinC,
                  decoration: const InputDecoration(
                    labelText: 'Protein (g)',
                    labelStyle: TextStyle(color: Color(0xFF8A887F)),
                  ),
                  style: const TextStyle(color: Colors.white),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: carbsC,
                  decoration: const InputDecoration(
                    labelText: 'Carbs (g)',
                    labelStyle: TextStyle(color: Color(0xFF8A887F)),
                  ),
                  style: const TextStyle(color: Colors.white),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: fatsC,
                  decoration: const InputDecoration(
                    labelText: 'Fats (g)',
                    labelStyle: TextStyle(color: Color(0xFF8A887F)),
                  ),
                  style: const TextStyle(color: Colors.white),
                  keyboardType: TextInputType.number,
                ),
                DropdownButton<int>(
                  value: meals.clamp(1, 6),
                  dropdownColor: const Color(0xFF1E1E24),
                  style: const TextStyle(color: Colors.white),
                  hint: const Text('Meals per day'),
                  items: List.generate(6, (i) => i + 1)
                      .map((i) =>
                          DropdownMenuItem(value: i, child: Text('$i meals')))
                      .toList(),
                  onChanged: (v) => setState(() => meals = v ?? meals),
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
                        final calories =
                            double.tryParse(caloriesC.text) ?? 2000;
                        final protein = double.tryParse(proteinC.text) ?? 150;
                        final carbs = double.tryParse(carbsC.text) ?? 250;
                        final fats = double.tryParse(fatsC.text) ?? 65;
                        final model = NutritionPlanModel(
                          id: existing?.id ?? '',
                          name: nameC.text.trim().isEmpty
                              ? 'Unnamed'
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
            '${plan.targetCalories.toInt()} kcal · P ${plan.proteinG.toInt()}g C ${plan.carbsG.toInt()}g F ${plan.fatsG.toInt()}g',
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5), fontSize: 12),
          ),
        ],
      ),
    );
  }
}
