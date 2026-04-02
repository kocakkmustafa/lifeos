import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/health/models/health_models.dart';
import 'package:lifeos/features/health/providers/health_provider.dart';
import 'package:lifeos/features/health/widgets/base_health_widget.dart';
import 'package:lifeos/features/health/screens/diet_detail_screen.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

class DietWidget extends ConsumerWidget {
  const DietWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(selectedDateProvider);
    final nutritionAsync = ref.watch(nutritionProgressProvider(date));

    return BaseHealthWidget(
      title: 'Diet',
      icon: Icons.restaurant,
      color: GlassTheme.success,
      collapsedContent: nutritionAsync.when(
        data: (data) => _buildCollapsed(context, data),
        loading: () => const LinearProgressIndicator(),
        error: (e, _) => const Text('Error loading diet data',
            style: TextStyle(color: GlassTheme.textPrimary)),
      ),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const DietDetailScreen()),
        );
      },
    );
  }

  Widget _buildCollapsed(BuildContext context, NutritionProgressModel data) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${data.caloriesConsumed} / ${data.calorieTarget} kcal',
                  style: GlassTheme.bodyLarge.copyWith(
                      fontWeight: FontWeight.bold),
                ),
                Text(
                  '${data.caloriesConsumed < data.calorieTarget ? data.calorieTarget - data.caloriesConsumed : 0} remaining',
                  style: GlassTheme.bodySmall,
                ),
              ],
            ),
            // Mini Macro Pie Chart Placeholder or similar visual
            SizedBox(
              width: 60,
              height: 60,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: (data.caloriesConsumed / data.calorieTarget)
                        .clamp(0.0, 1.0),
                    color: GlassTheme.success,
                    backgroundColor: GlassTheme.success.withValues(alpha: 0.2),
                  ),
                  const Icon(Icons.local_dining, size: 16, color: GlassTheme.success),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildMacroPill(
                'Protein', '${data.proteinConsumed}g', GlassTheme.healthColor),
            _buildMacroPill('Carbs', '${data.carbsConsumed}g', GlassTheme.warning),
            _buildMacroPill('Fats', '${data.fatConsumed}g', GlassTheme.info),
          ],
        )
      ],
    );
  }

  Widget _buildMacroPill(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '$label: $value',
        style:
            TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}
