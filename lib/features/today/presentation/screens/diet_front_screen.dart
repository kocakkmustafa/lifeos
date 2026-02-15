import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/daily_entry.dart';
import '../../data/models/plan_models.dart';
import '../../domain/providers/health_entry_providers.dart';
import '../../domain/providers/plan_providers.dart';
import '../widgets/glass_screen_scaffold.dart';

class DietFrontScreen extends ConsumerStatefulWidget {
  const DietFrontScreen({super.key});

  @override
  ConsumerState<DietFrontScreen> createState() => _DietFrontScreenState();
}

class _DietFrontScreenState extends ConsumerState<DietFrontScreen> {
  final _customNameCtrl = TextEditingController();
  final _customKcalCtrl = TextEditingController();

  @override
  void dispose() {
    _customNameCtrl.dispose();
    _customKcalCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final date = ref.watch(todayDateProvider);
    final plan = ref.watch(dietPlanProvider);
    final entries = ref.watch(healthEntriesProvider(date));

    // Which items have been eaten?
    final eatenIds = entries
        .where((e) => e.trackerType == TrackerTypes.dietKcal)
        .map((e) => e.meta?['itemId'] as String?)
        .whereType<String>()
        .toSet();

    // Total consumed
    final consumed = entries
        .where((e) =>
            e.trackerType == TrackerTypes.dietKcal &&
            e.source != EntrySources.aiEstimated)
        .fold(0.0, (sum, e) => sum + e.value)
        .toInt();

    final progress = plan.targetKcal > 0
        ? (consumed / plan.targetKcal).clamp(0.0, 1.5)
        : 0.0;

    return GlassScreenScaffold(
      title: 'Diet',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Overview bar
          GlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('$consumed / ${plan.targetKcal} kcal',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold)),
                    Text('${(progress * 100).toInt()}%',
                        style: const TextStyle(
                            color: Colors.greenAccent, fontSize: 14)),
                  ],
                ),
                const SizedBox(height: 12),
                _progressBar(progress),
                const SizedBox(height: 8),
                Text(
                  '${plan.targetKcal - consumed} kcal remaining',
                  style: const TextStyle(color: Colors.white38, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Meals grouped
          ...plan.mealOrder.map((mealName) {
            final items =
                plan.items.where((i) => i.mealName == mealName).toList();
            if (items.isEmpty) return const SizedBox.shrink();
            return _MealGroup(
              mealName: mealName,
              items: items,
              eatenIds: eatenIds,
              date: date,
            );
          }),

          const SizedBox(height: 16),
          // Custom food add
          GlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Add Custom Food',
                    style: TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.bold,
                        fontSize: 14)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _customNameCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Food name',
                          hintStyle: TextStyle(
                              color: Colors.white.withValues(alpha: 0.3)),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _customKcalCtrl,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'kcal',
                          hintStyle: TextStyle(
                              color: Colors.white.withValues(alpha: 0.3)),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.greenAccent,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _addCustomFood,
                      child: const Text('Add'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _progressBar(double progress) {
    return Stack(
      children: [
        Container(
          height: 10,
          decoration: BoxDecoration(
            color: Colors.white10,
            borderRadius: BorderRadius.circular(5),
          ),
        ),
        FractionallySizedBox(
          widthFactor: progress.clamp(0.0, 1.0),
          child: Container(
            height: 10,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Colors.greenAccent, Colors.tealAccent],
              ),
              borderRadius: BorderRadius.circular(5),
              boxShadow: [
                BoxShadow(
                    color: Colors.greenAccent.withValues(alpha: 0.4),
                    blurRadius: 8),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _addCustomFood() async {
    final name = _customNameCtrl.text.trim();
    final kcal = int.tryParse(_customKcalCtrl.text) ?? 0;
    if (name.isEmpty || kcal <= 0) return;

    final date = ref.read(todayDateProvider);
    await ref.read(healthEntriesProvider(date).notifier).addEntry(
          DailyEntry(
            date: date,
            trackerType: TrackerTypes.dietKcal,
            value: kcal.toDouble(),
            unit: 'kcal',
            source: EntrySources.manual,
            meta: {
              'itemId': 'custom_${DateTime.now().millisecondsSinceEpoch}',
              'foodName': name,
              'mealName': 'Custom',
            },
          ),
        );
    _customNameCtrl.clear();
    _customKcalCtrl.clear();
  }
}

class _MealGroup extends ConsumerWidget {
  final String mealName;
  final List<DietPlanItem> items;
  final Set<String> eatenIds;
  final DateTime date;

  const _MealGroup({
    required this.mealName,
    required this.items,
    required this.eatenIds,
    required this.date,
  });

  IconData get _icon {
    switch (mealName.toLowerCase()) {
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalKcal = items.fold(0, (s, i) => s + i.kcal);
    final eatenKcal =
        items.where((i) => eatenIds.contains(i.id)).fold(0, (s, i) => s + i.kcal);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassSection(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(_icon, color: Colors.greenAccent, size: 20),
                const SizedBox(width: 8),
                Text(mealName,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15)),
                const Spacer(),
                Text('$eatenKcal / $totalKcal kcal',
                    style:
                        const TextStyle(color: Colors.white38, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 10),
            ...items.map((item) {
              final isEaten = eatenIds.contains(item.id);
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: GestureDetector(
                  onTap: () => _toggleItem(ref, item, isEaten),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: isEaten
                          ? Colors.greenAccent.withValues(alpha: 0.08)
                          : Colors.white.withValues(alpha: 0.03),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isEaten
                            ? Colors.greenAccent.withValues(alpha: 0.3)
                            : Colors.transparent,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isEaten
                              ? Icons.check_box
                              : Icons.check_box_outline_blank,
                          color: isEaten
                              ? Colors.greenAccent
                              : Colors.white38,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(item.foodName,
                              style: TextStyle(
                                color:
                                    isEaten ? Colors.white54 : Colors.white,
                                decoration: isEaten
                                    ? TextDecoration.lineThrough
                                    : null,
                              )),
                        ),
                        Text('${item.kcal} kcal',
                            style: const TextStyle(
                                color: Colors.white38, fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleItem(
      WidgetRef ref, DietPlanItem item, bool isEaten) async {
    if (isEaten) {
      // Un-eat: delete the entry
      final entries = ref.read(healthEntriesProvider(date));
      final match = entries.where((e) =>
          e.trackerType == TrackerTypes.dietKcal &&
          e.meta?['itemId'] == item.id);
      if (match.isNotEmpty) {
        await ref
            .read(healthEntriesProvider(date).notifier)
            .deleteEntry(match.first.id);
      }
    } else {
      await ref.read(healthEntriesProvider(date).notifier).addEntry(
            DailyEntry(
              date: date,
              trackerType: TrackerTypes.dietKcal,
              value: item.kcal.toDouble(),
              unit: 'kcal',
              source: EntrySources.manual,
              meta: {
                'itemId': item.id,
                'foodName': item.foodName,
                'mealName': item.mealName,
              },
            ),
          );
    }
  }
}
