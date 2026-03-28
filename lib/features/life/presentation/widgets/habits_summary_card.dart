import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/life/providers/habit_provider.dart';
import 'package:lifeos/features/life/presentation/screens/habits_screen.dart';
import 'package:lifeos/shared/widgets/glass_card.dart';

/// Compact habit summary card for Today/Life dashboard.
///
/// Shows completion count and small dots for each habit.
class HabitsSummaryCard extends ConsumerWidget {
  const HabitsSummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(habitProvider);

    if (state.isLoading) {
      return const SizedBox.shrink();
    }

    final activeHabits = state.habits.where((h) => h.isActive).toList();
    if (activeHabits.isEmpty) return const SizedBox.shrink();

    final completed = state.completedToday;
    final total = state.totalActive;

    return GlassCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const HabitsScreen()),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            children: [
              const Text('\u{2705}', style: TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '$completed/$total aliskanlik tamamlandi',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: Colors.white.withValues(alpha: 0.3),
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Habit dots
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: activeHabits.map((habit) {
              final isDone = state.todayStatus[habit.id] ?? false;
              return _HabitDot(
                emoji: habit.icon,
                isDone: isDone,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _HabitDot extends StatelessWidget {
  final String? emoji;
  final bool isDone;

  const _HabitDot({this.emoji, required this.isDone});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: isDone
            ? const Color(0xFF6EE7B7).withValues(alpha: 0.25)
            : Colors.white.withValues(alpha: 0.05),
        shape: BoxShape.circle,
        border: Border.all(
          color: isDone
              ? const Color(0xFF6EE7B7).withValues(alpha: 0.6)
              : Colors.white.withValues(alpha: 0.12),
          width: 1.5,
        ),
      ),
      alignment: Alignment.center,
      child: emoji != null
          ? Text(
              emoji!,
              style: TextStyle(
                fontSize: 14,
                color: isDone ? null : Colors.white.withValues(alpha: 0.3),
              ),
            )
          : Icon(
              isDone ? Icons.check : Icons.circle,
              size: 14,
              color: isDone
                  ? const Color(0xFF6EE7B7)
                  : Colors.white.withValues(alpha: 0.2),
            ),
    );
  }
}
