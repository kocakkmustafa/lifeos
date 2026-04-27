import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/life/domain/models/habit_models.dart';
import 'package:lifeos/features/life/providers/habit_provider.dart';
import 'package:lifeos/features/today/presentation/widgets/marble_background.dart';
import 'package:lifeos/shared/widgets/glass_card.dart';

class HabitsScreen extends ConsumerWidget {
  const HabitsScreen({super.key});

  static const _accent = Color(0xFF6EE7B7); // emerald green

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(habitProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: MarbleBackground(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              backgroundColor: Colors.transparent,
              floating: true,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios, color: Colors.white70),
                tooltip: 'Geri',
                onPressed: () => Navigator.of(context).pop(),
              ),
              title: const Text(
                'Habits',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh, color: Colors.white54),
                  tooltip: 'Yenile',
                  onPressed: () =>
                      ref.read(habitProvider.notifier).refresh(),
                ),
              ],
            ),

            // ── Today Progress ─────────────────────────────────
            SliverToBoxAdapter(
              child: _TodayProgress(state: state),
            ),

            // ── Habit List ─────────────────────────────────────
            if (state.isLoading)
              const SliverFillRemaining(
                child: Center(
                  child: CircularProgressIndicator(color: _accent),
                ),
              )
            else if (state.habits.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.track_changes,
                        size: 64,
                        color: Colors.white.withValues(alpha: 0.2),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Henuz aliskanlik eklenmedi',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Asagidaki + butonuna dokunarak baslayabilirsin',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.3),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final habit = state.habits[index];
                      final isDone = state.todayStatus[habit.id] ?? false;
                      final stats = state.stats[habit.id];
                      return _HabitTile(
                        habit: habit,
                        isDone: isDone,
                        stats: stats,
                        onToggle: () => ref
                            .read(habitProvider.notifier)
                            .toggleHabit(habit.id),
                        onDelete: () => ref
                            .read(habitProvider.notifier)
                            .deleteHabit(habit.id),
                      );
                    },
                    childCount: state.habits.length,
                  ),
                ),
              ),

            // Bottom padding for FAB
            const SliverToBoxAdapter(
              child: SizedBox(height: 100),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: _accent,
        foregroundColor: Colors.black87,
        onPressed: () => _showAddHabitSheet(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddHabitSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _AddHabitSheet(
        onAdd: (habit) {
          ref.read(habitProvider.notifier).addHabit(habit);
          Navigator.of(ctx).pop();
        },
      ),
    );
  }
}

// ─── Today Progress Header ──────────────────────────────────────

class _TodayProgress extends StatelessWidget {
  final HabitState state;

  const _TodayProgress({required this.state});

  @override
  Widget build(BuildContext context) {
    final completed = state.completedToday;
    final total = state.totalActive;
    final progress = total > 0 ? completed / total : 0.0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Circular progress ring
                SizedBox(
                  width: 56,
                  height: 56,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 5,
                        backgroundColor: Colors.white.withValues(alpha: 0.1),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          progress >= 1.0
                              ? HabitsScreen._accent
                              : Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                      Text(
                        '${(progress * 100).round()}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bugun $completed/$total tamamlandi',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        progress >= 1.0
                            ? 'Harika! Tum aliskanliklar tamam!'
                            : 'Devam et, yaklasiyorsun!',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Habit Tile ─────────────────────────────────────────────────

class _HabitTile extends StatelessWidget {
  final Habit habit;
  final bool isDone;
  final HabitStats? stats;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const _HabitTile({
    required this.habit,
    required this.isDone,
    required this.stats,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final streak = stats?.currentStreak ?? 0;
    final completionRate = stats?.completionRate ?? 0.0;
    final habitColor = habit.color != null
        ? Color(int.parse(habit.color!.replaceFirst('#', '0xFF')))
        : HabitsScreen._accent;

    return Dismissible(
      key: ValueKey(habit.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.redAccent.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.redAccent),
      ),
      onDismissed: (_) => onDelete(),
      child: GlassCard(
        margin: const EdgeInsets.only(bottom: 10),
        onTap: onToggle,
        child: Row(
          children: [
            // Checkbox circle
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDone
                    ? habitColor.withValues(alpha: 0.3)
                    : Colors.white.withValues(alpha: 0.05),
                border: Border.all(
                  color: isDone
                      ? habitColor
                      : Colors.white.withValues(alpha: 0.2),
                  width: 2,
                ),
              ),
              child: isDone
                  ? Icon(Icons.check, color: habitColor, size: 20)
                  : null,
            ),
            const SizedBox(width: 14),

            // Emoji
            if (habit.icon != null) ...[
              Text(habit.icon!, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 10),
            ],

            // Name + streak
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    habit.name,
                    style: TextStyle(
                      color: isDone
                          ? Colors.white.withValues(alpha: 0.5)
                          : Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      decoration:
                          isDone ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  if (habit.stackedAfter != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Row(
                        children: [
                          Icon(
                            Icons.link,
                            size: 12,
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Stacked',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.3),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),

            // Streak fire
            if (streak > 0) ...[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('\u{1F525}', style: TextStyle(fontSize: 12)),
                    const SizedBox(width: 3),
                    Text(
                      '$streak',
                      style: const TextStyle(
                        color: Colors.orange,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
            ],

            // Mini completion ring
            SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                value: completionRate,
                strokeWidth: 3,
                backgroundColor: Colors.white.withValues(alpha: 0.08),
                valueColor: AlwaysStoppedAnimation<Color>(
                  habitColor.withValues(alpha: 0.7),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Add Habit Bottom Sheet ─────────────────────────────────────

class _AddHabitSheet extends StatefulWidget {
  final void Function(Habit habit) onAdd;

  const _AddHabitSheet({required this.onAdd});

  @override
  State<_AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<_AddHabitSheet> {
  final _nameController = TextEditingController();
  String _selectedEmoji = '\u{2705}'; // default checkmark
  HabitFrequency _frequency = HabitFrequency.daily;

  static const _emojiOptions = [
    '\u{2705}', // check
    '\u{1F4AA}', // muscle
    '\u{1F4D6}', // book
    '\u{1F3C3}', // runner
    '\u{1F9D8}', // meditation
    '\u{1F4A7}', // water
    '\u{1F34E}', // apple
    '\u{1F4BB}', // laptop
    '\u{1F3B5}', // music
    '\u{270D}\u{FE0F}', // writing
    '\u{1F6CC}', // sleep
    '\u{1F9F9}', // broom (cleaning)
    '\u{1F48A}', // pill (vitamins)
    '\u{1F332}', // tree (nature)
    '\u{1F4B0}', // money
  ];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(24, 20, 24, 20 + bottomPadding),
      decoration: const BoxDecoration(
        color: Color(0xFF1A1D24),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Title
          const Text(
            'Yeni Aliskanlik',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),

          // Name field
          TextField(
            controller: _nameController,
            autofocus: true,
            style: const TextStyle(color: Colors.white, fontSize: 16),
            decoration: InputDecoration(
              hintText: 'Aliskanlik adi...',
              hintStyle: TextStyle(
                color: Colors.white.withValues(alpha: 0.3),
              ),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.05),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: Colors.white.withValues(alpha: 0.1),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: Colors.white.withValues(alpha: 0.1),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: HabitsScreen._accent.withValues(alpha: 0.6),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Emoji picker
          Text(
            'Ikon sec',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _emojiOptions.map((emoji) {
              final isSelected = _selectedEmoji == emoji;
              return GestureDetector(
                onTap: () => setState(() => _selectedEmoji = emoji),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? HabitsScreen._accent.withValues(alpha: 0.2)
                        : Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? HabitsScreen._accent.withValues(alpha: 0.6)
                          : Colors.white.withValues(alpha: 0.1),
                      width: 1.5,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(emoji, style: const TextStyle(fontSize: 20)),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          // Frequency
          Text(
            'Siklik',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: HabitFrequency.values.map((freq) {
              final isSelected = _frequency == freq;
              final label = switch (freq) {
                HabitFrequency.daily => 'Her gun',
                HabitFrequency.weekdays => 'Hafta ici',
                HabitFrequency.weekends => 'Hafta sonu',
                HabitFrequency.custom => 'Ozel',
              };
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => setState(() => _frequency = freq),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? HabitsScreen._accent.withValues(alpha: 0.2)
                          : Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? HabitsScreen._accent.withValues(alpha: 0.6)
                            : Colors.white.withValues(alpha: 0.1),
                      ),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        color: isSelected
                            ? HabitsScreen._accent
                            : Colors.white.withValues(alpha: 0.5),
                        fontSize: 13,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),

          // Add button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: HabitsScreen._accent,
                foregroundColor: Colors.black87,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              onPressed: () {
                final name = _nameController.text.trim();
                if (name.isEmpty) return;
                widget.onAdd(
                  Habit(
                    name: name,
                    icon: _selectedEmoji,
                    frequency: _frequency,
                  ),
                );
              },
              child: const Text(
                'Aliskanlik Ekle',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
