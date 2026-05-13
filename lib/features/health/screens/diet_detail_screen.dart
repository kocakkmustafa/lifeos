import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/health/models/health_models.dart';
import 'package:lifeos/features/health/providers/health_provider.dart';

class DietDetailScreen extends ConsumerWidget {
  const DietDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(selectedDateProvider);
    final nutritionAsync = ref.watch(nutritionProgressProvider(date));

    return Scaffold(
      appBar: AppBar(title: const Text('Nutrition')),
      body: nutritionAsync.when(
        data: (data) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildMacroSummary(data),
              const SizedBox(height: 24),
              const Text('Meal Timeline',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              // Placeholder for meals
              const Card(
                  child: ListTile(
                      title: Text('Breakfast'),
                      subtitle: Text('Oatmeal & Eggs'))),
              const Card(
                  child: ListTile(
                      title: Text('Lunch'), subtitle: Text('Chicken Salad'))),
              const SizedBox(height: 24),
              const Text('AI Nutrition Advisor',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Card(
                color: Color(0xFF5A6B8E),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.auto_awesome, color: Color(0xFF5A6B8E)),
                          SizedBox(width: 8),
                          Text('Coach Insight',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF5A6B8E))),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Based on your high activity level today (Fitness: Good), consider increasing your carbohydrate intake at dinner to replenish glycogen stores. A serving of quinoa or sweet potato would be optimal.',
                        style: TextStyle(color: Color(0xFF5A6B8E)),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),
              const Text('Analysis',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const Card(
                color: Color(0xFFC86B3C),
                child: Padding(
                  padding: EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      Icon(Icons.warning_amber_rounded, color: Colors.white),
                      SizedBox(width: 8),
                      Expanded(
                          child: Text(
                              'Low protein intake detected. Consider a protein shake.',
                              style: TextStyle(color: Colors.white))),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildMacroSummary(NutritionProgressModel data) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Calories', style: TextStyle(fontSize: 16)),
                Text('${data.caloriesConsumed} / ${data.calorieTarget}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value:
                  (data.caloriesConsumed / data.calorieTarget).clamp(0.0, 1.0),
              color: Color(0xFF6B8E5A),
              backgroundColor: Color(0xFF6B8E5A).withValues(alpha: 0.1),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMacroItem('Protein', data.proteinConsumed,
                    data.proteinTarget, Color(0xFFA84A3A)),
                _buildMacroItem('Carbs', data.carbsConsumed, data.carbsTarget,
                    Color(0xFFB88A3E)),
                _buildMacroItem(
                    'Fats', data.fatConsumed, data.fatTarget, Color(0xFF5A6B8E)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMacroItem(String label, int current, int target, Color color) {
    return Column(
      children: [
        Text('$current/$target g',
            style: TextStyle(fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF8A887F))),
      ],
    );
  }
}
