import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/shared/widgets/glass_card.dart';

class TodayGlassMealsList extends ConsumerWidget {
  const TodayGlassMealsList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // In a real implementation, we would fetch the specific diet plan items.
    // Here we'll map the current meals or show placeholders matching the design.
    final meals = [
      {
        'name': 'Breakfast',
        'desc': 'Oatmeal & Berries',
        'kcal': 350,
        'icon': Icons.breakfast_dining
      },
      {
        'name': 'Lunch',
        'desc': 'Grilled Chicken Salad',
        'kcal': 450,
        'icon': Icons.lunch_dining
      },
      {
        'name': 'Dinner',
        'desc': 'Salmon & Asparagus',
        'kcal': 600,
        'icon': Icons.dinner_dining
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Today's Activity",
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold),
              ),
              GestureDetector(
                onTap: () => context.push('/today/health/diet'),
                child: const Text('View All',
                    style: TextStyle(
                        color: GlassTheme.accentOrange, fontSize: 12)),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: meals.length,
            clipBehavior: Clip.none,
            itemBuilder: (context, index) {
              final meal = meals[index];
              return Container(
                width: 200,
                margin: const EdgeInsets.only(right: 16.0),
                child: GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: GlassTheme.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(meal['icon'] as IconData,
                            color: GlassTheme.accentOrange, size: 28),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              meal['name'] as String,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              meal['desc'] as String,
                              style: const TextStyle(
                                  color: Colors.white54, fontSize: 10),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${meal['kcal']} kcal',
                              style: const TextStyle(
                                  color: GlassTheme.accentGreen,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
