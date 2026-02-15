import 'package:flutter/material.dart';
import '../widgets/shared/radial_progress_widget.dart';

class HealthDietTab extends StatelessWidget {
  const HealthDietTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Calorie Overview
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const RadialProgressWidget(
                    value: 0.65,
                    color: Colors.greenAccent,
                    label: '',
                    subLabel: '',
                    icon: Icons.local_fire_department,
                    size: 100,
                  ),
                  const SizedBox(width: 24),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Calories', style: TextStyle(color: Colors.white70)),
                      const Text('1,450 / 2,200', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _macro('P', '120g'),
                          const SizedBox(width: 12),
                          _macro('C', '150g'),
                           const SizedBox(width: 12),
                          _macro('F', '45g'),
                        ],
                      )
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // 2. Meals
            const Text('Meals', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildMealCard('Breakfast', '450 kcal', ['Oatmeal', 'Blueberries']),
            _buildMealCard('Lunch', '650 kcal', ['Chicken Breast', 'Rice', 'Broccoli']),
            _buildMealCard('Dinner', 'Not logged', []),
            _buildMealCard('Snacks', '350 kcal', ['Protein Shake']),
          ],
        ),
      ),
    );
  }

  Widget _macro(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white12,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text('$label: $value', style: const TextStyle(color: Colors.white, fontSize: 12)),
    );
  }

  Widget _buildMealCard(String title, String kcal, List<String> items) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ExpansionTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(kcal, style: const TextStyle(color: Colors.grey)),
        trailing: const Icon(Icons.add_circle_outline),
        children: items.map((i) => ListTile(title: Text(i), leading: const Icon(Icons.circle, size: 8))).toList(),
      ),
    );
  }
}
