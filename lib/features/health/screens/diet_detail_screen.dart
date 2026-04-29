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
              // The full meal-list UI ships with the v1.1 redesign — until then,
              // surface the macro summary above and route deep entry through the
              // DietFrontScreen / Quick Add flow.
              Card(
                child: ListTile(
                  leading: const Icon(Icons.restaurant_outlined),
                  title: const Text('Bugünün öğünlerini ekle'),
                  subtitle: const Text(
                      'Quick Add ile öğün, içecek ve aperatifler kaydedilebilir'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                  onTap: () => Navigator.of(context).pushNamed('/quick-add'),
                ),
              ),

              if (data.proteinConsumed > 0 &&
                  data.proteinConsumed < (data.proteinTarget * 0.6)) ...[
                const SizedBox(height: 24),
                const Text('Analysis',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Card(
                  color: Colors.orangeAccent,
                  child: Padding(
                    padding: EdgeInsets.all(12.0),
                    child: Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, color: Colors.white),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                              'Protein hedefinin %60 altındasın. Akşam öğününe protein eklemeyi düşün.',
                              style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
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
              color: Colors.green,
              backgroundColor: Colors.green.withValues(alpha: 0.1),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMacroItem('Protein', data.proteinConsumed,
                    data.proteinTarget, Colors.redAccent),
                _buildMacroItem('Carbs', data.carbsConsumed, data.carbsTarget,
                    Colors.amber),
                _buildMacroItem(
                    'Fats', data.fatConsumed, data.fatTarget, Colors.blue),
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
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}
