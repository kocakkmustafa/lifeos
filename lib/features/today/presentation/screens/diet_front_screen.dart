import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/exports/today_models.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/providers/today_viewmodels_provider.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_screen_scaffold.dart';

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
    final vm = ref.watch(dietFrontVMProvider(date));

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
                    Text('${vm.consumedKcal} / ${vm.targetKcal} kcal',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold)),
                    Text('${(vm.progress * 100).toInt()}%',
                        style: const TextStyle(
                            color: Colors.greenAccent, fontSize: 14)),
                  ],
                ),
                const SizedBox(height: 12),
                _progressBar(vm.progress),
                const SizedBox(height: 8),
                Text(
                  '${vm.remainingKcal} kcal remaining',
                  style: const TextStyle(color: Color(0xFF8A887F), fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Meals grouped
          ...vm.mealGroups.map((group) {
            return _MealGroup(
              mealGroup: group,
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
                        color: Color(0xFF5C5A53),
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
                colors: [Colors.greenAccent, Color(0xFF6B8E5A)],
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
  final DietMealGroupVM mealGroup;
  final DateTime date;

  const _MealGroup({
    required this.mealGroup,
    required this.date,
  });

  IconData get _icon {
    switch (mealGroup.mealName.toLowerCase()) {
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
                Text(mealGroup.mealName,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15)),
                const Spacer(),
                Text('${mealGroup.eatenKcal} / ${mealGroup.totalKcal} kcal',
                    style:
                        const TextStyle(color: Color(0xFF8A887F), fontSize: 12)),
              ],
            ),
            const SizedBox(height: 10),
            ...mealGroup.items.map((item) {
              final isEaten = item.isEaten;
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: GestureDetector(
                  onTap: () => _toggleItem(ref, item),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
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
                          color: isEaten ? Colors.greenAccent : Color(0xFF8A887F),
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(item.foodName,
                              style: TextStyle(
                                color: isEaten ? Color(0xFF8A887F) : Colors.white,
                                decoration:
                                    isEaten ? TextDecoration.lineThrough : null,
                              )),
                        ),
                        Text('${item.kcal} kcal',
                            style: const TextStyle(
                                color: Color(0xFF8A887F), fontSize: 12)),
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

  Future<void> _toggleItem(WidgetRef ref, DietMealItemVM item) async {
    if (item.isEaten) {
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
