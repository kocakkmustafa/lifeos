import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/health/domain/services/nutrition_analytics_service.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/presentation/widgets/shared/glass_health_card.dart';

/// Metabolic & Nutrition Lab dashboard widget.
class NutritionLabWidget extends ConsumerWidget {
  const NutritionLabWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aggAsync = ref.watch(dailyNutritionAggregateProvider);
    final alertsAsync = ref.watch(nutrientAlertsProvider);
    return GlassHealthCard(
      onTap: () => context.push('/health/nutrition'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const GlassCardHeader(
            title: 'Metabolic & Nutrition Lab',
            icon: Icons.restaurant_rounded,
            accentColor: Color(0xFF6B8E5A),
            trailing:
                Icon(Icons.chevron_right, color: Colors.white24, size: 20),
          ),
          const SizedBox(height: 12),

          // Daily aggregate
          aggAsync.when(
            data: (agg) => _DailyNutritionView(agg: agg),
            loading: () =>
                const LinearProgressIndicator(color: Color(0xFF6B8E5A)),
            error: (_, __) =>
                const Text('Error', style: TextStyle(color: Color(0xFFA84A3A))),
          ),
          const SizedBox(height: 12),

          // Nutrient alerts
          alertsAsync.when(
            data: (alerts) {
              if (alerts.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6B8E5A).withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.check_circle,
                          color: Color(0xFF6B8E5A), size: 14),
                      SizedBox(width: 6),
                      Text('No nutrient deficiencies detected',
                          style: TextStyle(
                              color: Color(0xFF6B8E5A), fontSize: 11)),
                    ],
                  ),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Alerts',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: 11,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  ...alerts.map((a) => _AlertRow(alert: a)),
                ],
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _DailyNutritionView extends StatelessWidget {
  final DailyNutritionAggregate agg;
  const _DailyNutritionView({required this.agg});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Macro row
        Row(
          children: [
            Expanded(
                child: _MacroTile('Calories', agg.totalCalories.toString(),
                    'kcal', const Color(0xFFC86B3C))),
            const SizedBox(width: 6),
            Expanded(
                child: _MacroTile(
                    'Protein',
                    agg.totalProteinG.toStringAsFixed(0),
                    'g',
                    const Color(0xFFA84A3A))),
            const SizedBox(width: 6),
            Expanded(
                child: _MacroTile('Carbs', agg.totalCarbsG.toStringAsFixed(0),
                    'g', const Color(0xFF5A6B8E))),
            const SizedBox(width: 6),
            Expanded(
                child: _MacroTile('Fat', agg.totalFatG.toStringAsFixed(0), 'g',
                    const Color(0xFF8E6BA0))),
          ],
        ),
        const SizedBox(height: 8),
        // Secondary metrics
        Row(
          children: [
            Expanded(
                child: _MacroTile('Fiber', agg.totalFiberG.toStringAsFixed(0),
                    'g', const Color(0xFF6B8E5A))),
            const SizedBox(width: 6),
            Expanded(
                child: _MacroTile(
                    'Water',
                    (agg.totalWaterMl / 1000).toStringAsFixed(1),
                    'L',
                    const Color(0xFF6B8E5A))),
            const SizedBox(width: 6),
            Expanded(
                child: _MacroTile(
                    'Meals', agg.mealCount.toString(), '', const Color(0xFFB88A3E))),
            const SizedBox(width: 6),
            Expanded(
              child: _MacroTile(
                'Quality',
                agg.foodQualityScore.toStringAsFixed(0),
                '/100',
                agg.foodQualityScore >= 70
                    ? const Color(0xFF6B8E5A)
                    : const Color(0xFFC86B3C),
              ),
            ),
          ],
        ),
        if (agg.fastingWindowHours != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFC86B3C).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.timer_outlined,
                    color: Color(0xFFC86B3C), size: 14),
                const SizedBox(width: 6),
                Text(
                  'Fasting Window: ${agg.fastingWindowHours!.toStringAsFixed(1)}h',
                  style: const TextStyle(
                      color: Color(0xFFC86B3C), fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _MacroTile extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final Color color;
  const _MacroTile(this.label, this.value, this.unit, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  color: color, fontSize: 14, fontWeight: FontWeight.bold)),
          Text(unit,
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.3), fontSize: 9)),
          const SizedBox(height: 2),
          Text(label,
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4), fontSize: 9)),
        ],
      ),
    );
  }
}

class _AlertRow extends StatelessWidget {
  final NutrientAlert alert;
  const _AlertRow({required this.alert});

  @override
  Widget build(BuildContext context) {
    final color =
        alert.severity == 'critical' ? const Color(0xFFA84A3A) : const Color(0xFFB88A3E);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(Icons.warning_rounded, color: color, size: 13),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              '${alert.nutrient}: ${alert.currentIntake.toStringAsFixed(0)} / ${alert.recommendedIntake.toStringAsFixed(0)} ${alert.unit}',
              style: TextStyle(color: color, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}
