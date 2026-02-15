import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/providers.dart';


class DietSheet extends ConsumerWidget {
  final String dayId;
  const DietSheet({super.key, required this.dayId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshotAsync = ref.watch(dayControllerProvider);
    final health = snapshotAsync.value?.health;
    final currentCalories = health?.diet.effective['calories'] ?? 0;
    const int goal = 2500;
    final double progress = (currentCalories / goal).clamp(0.0, 1.0);
    
    // Default meal names if not present in effective
    final meals = (health?.diet.effective['meals'] as Map<String, dynamic>?) ?? {
      'Breakfast': {'completed': false, 'calories': 600, 'items': []},
      'Lunch': {'completed': false, 'calories': 800, 'items': []},
      'Dinner': {'completed': false, 'calories': 800, 'items': []},
      'Snack': {'completed': false, 'calories': 300, 'items': []},
    };

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
          color: Color(0xFF111111),
          borderRadius: BorderRadius.vertical(top: Radius.circular(32))
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Nutrition", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text("$currentCalories / $goal kcal", style: const TextStyle(color: Colors.greenAccent, fontSize: 16)),
                  ],
                ),
                _buildCalorieRing(progress),
              ],
            ),
            const SizedBox(height: 24),
            const Text("Checklist", style: TextStyle(color: Colors.white54, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            const SizedBox(height: 12),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                children: meals.entries.map((e) => _MealItem(
                  name: e.key,
                  data: Map<String, dynamic>.from(e.value),
                  onToggle: (val) => _toggleMeal(ref, e.key, val),
                )).toList(),
              ),
            ),
            const SizedBox(height: 24),
            Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                    _QuickCalorieButton(amount: 100, onTap: (v) => _addCalories(ref, v)),
                    _QuickCalorieButton(amount: 250, onTap: (v) => _addCalories(ref, v)),
                    _QuickCalorieButton(amount: 500, onTap: (v) => _addCalories(ref, v)),
                ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Done", style: TextStyle(color: Colors.white54)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCalorieRing(double progress) {
    return SizedBox(
      height: 54,
      width: 54,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: progress,
            backgroundColor: Colors.white10,
            color: Colors.greenAccent,
            strokeWidth: 6,
          ),
          Text("${(progress * 100).toInt()}%", style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _addCalories(WidgetRef ref, int amount) {
    ref.read(dayControllerProvider.notifier).logCalories(amount);
  }

  void _toggleMeal(WidgetRef ref, String mealKey, bool completed) {
    ref.read(dayControllerProvider.notifier).logMeal(mealKey, {'completed': completed});
  }
}

class _MealItem extends StatelessWidget {
  final String name;
  final Map<String, dynamic> data;
  final Function(bool) onToggle;

  const _MealItem({required this.name, required this.data, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final bool completed = data['completed'] ?? false;
    final int calories = data['calories'] ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(_getMealIcon(name), color: completed ? Colors.greenAccent : Colors.white38, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: TextStyle(color: completed ? Colors.white54 : Colors.white, fontWeight: FontWeight.bold, decoration: completed ? TextDecoration.lineThrough : null)),
                Text("$calories kcal", style: const TextStyle(color: Colors.white24, fontSize: 12)),
              ],
            ),
          ),
          Checkbox(
            value: completed,
            onChanged: (val) => onToggle(val ?? false),
            activeColor: Colors.greenAccent,
            checkColor: Colors.black,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          ),
        ],
      ),
    );
  }

  IconData _getMealIcon(String name) {
    switch (name.toLowerCase()) {
      case 'breakfast': return Icons.wb_sunny_outlined;
      case 'lunch': return Icons.restaurant;
      case 'dinner': return Icons.nights_stay_outlined;
      case 'snack': return Icons.cookie_outlined;
      default: return Icons.food_bank;
    }
  }
}

class _QuickCalorieButton extends StatelessWidget {
    final int amount;
    final Function(int) onTap;
    const _QuickCalorieButton({required this.amount, required this.onTap});

    @override
    Widget build(BuildContext context) {
        return GestureDetector(
            onTap: () => onTap(amount),
            child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                    color: Colors.greenAccent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.3)),
                ),
                child: Text("+$amount", style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
            ),
        );
    }
}
