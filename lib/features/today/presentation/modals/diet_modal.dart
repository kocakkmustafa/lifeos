import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/today/domain/aggregators/daily_aggregator.dart';
import 'package:lifeos/features/today/domain/models/daily_models.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_bottom_sheet.dart';

class DietModal extends ConsumerWidget {
  const DietModal({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(dailySummaryProvider);

    return GlassBottomSheet(
      child: summaryAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) =>
            Text("Error: $err", style: const TextStyle(color: Color(0xFFA84A3A))),
        data: (summary) {
          final health = summary.health;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Nutrition & Hydration",
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(
                          "${health.caloriesConsumed.effective(0)} / ${health.caloriesGoal} kcal",
                          style: const TextStyle(
                              color: Color(0xFF8A887F), fontSize: 13)),
                    ],
                  ),
                  _buildCalorieRing(health.dietProgress),
                ],
              ),
              const SizedBox(height: 24),

              // Water Section
              _buildWaterSection(ref, health),
              const SizedBox(height: 24),

              const Divider(color: Colors.white10),
              const SizedBox(height: 16),

              // Meal Checklist
              const Text("Meals",
                  style: TextStyle(
                      color: Color(0xFF5C5A53),
                      fontSize: 14,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),

              Flexible(
                // Use Flexible instead of Expanded to respect modal height
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  itemCount: health.meals.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final meal = health.meals[index];
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: meal.isCompleted
                                ? const Color(0xFF6B8E5A).withValues(alpha: 0.3)
                                : Colors.transparent),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _getMealIcon(meal.name),
                            color: meal.isCompleted
                                ? const Color(0xFF6B8E5A)
                                : const Color(0xFF8A887F),
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(meal.name,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold)),
                                Text(meal.foods.join(", "),
                                    style: const TextStyle(
                                        color: Color(0xFF8A887F), fontSize: 11),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
                              ],
                            ),
                          ),
                          Text("${meal.calories} kcal",
                              style: const TextStyle(
                                  color: Color(0xFF8A887F), fontSize: 12)),
                          const SizedBox(width: 8),
                          Checkbox(
                            value: meal.isCompleted,
                            activeColor: const Color(0xFF6B8E5A),
                            checkColor: Colors.black,
                            onChanged: (_) {
                              ref
                                  .read(dailySummaryProvider.notifier)
                                  .toggleMeal(meal.name);
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Done",
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }

  Widget _buildWaterSection(WidgetRef ref, DailyHealthData health) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text("Hydration",
                style: TextStyle(
                    color: Color(0xFF5C5A53),
                    fontSize: 14,
                    fontWeight: FontWeight.bold)),
            Text(
                "${health.waterIntakeMl.effective(0)} / ${health.waterGoalMl} ml",
                style: const TextStyle(
                    color: Color(0xFF5A6B8E),
                    fontSize: 13,
                    fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 12),
        LinearProgressIndicator(
          value: (health.waterIntakeMl.effective(0) / health.waterGoalMl)
              .clamp(0.0, 1.0),
          backgroundColor: Colors.white10,
          color: const Color(0xFF5A6B8E),
          borderRadius: BorderRadius.circular(4),
          minHeight: 8,
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildQuickAddButton(ref, 250, Icons.local_drink),
            _buildQuickAddButton(ref, 500, Icons.water_drop),
            _buildQuickAddButton(ref, 1000,
                Icons.local_cafe), // Maybe cafe is bad metaphor but fits size
          ],
        ),
      ],
    );
  }

  Widget _buildQuickAddButton(WidgetRef ref, int amount, IconData icon) {
    return InkWell(
      onTap: () => ref.read(dailySummaryProvider.notifier).updateWater(amount),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF5A6B8E).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF5A6B8E).withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF5A6B8E), size: 20),
            const SizedBox(height: 4),
            Text("+$amount ml",
                style: const TextStyle(
                    color: Color(0xFF5A6B8E),
                    fontSize: 11,
                    fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildCalorieRing(double progress) {
    return SizedBox(
      height: 48,
      width: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: progress,
            backgroundColor: Colors.white10,
            color: const Color(0xFF6B8E5A),
            strokeWidth: 4,
          ),
          Text("${(progress * 100).toInt()}%",
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  IconData _getMealIcon(String name) {
    switch (name.toLowerCase()) {
      case 'breakfast':
        return Icons.wb_sunny_outlined;
      case 'lunch':
        return Icons.restaurant;
      case 'dinner':
        return Icons.nights_stay_outlined;
      case 'snack':
        return Icons.cookie_outlined;
      default:
        return Icons.food_bank;
    }
  }
}
