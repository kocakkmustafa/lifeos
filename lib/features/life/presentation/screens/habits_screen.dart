import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/life/domain/models/habit_models.dart';
import 'package:lifeos/features/life/providers/habit_provider.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

class HabitsScreen extends ConsumerWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(habitProvider);

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.lifeTopBarHabits,
        trailing: [
          InkWell(
            onTap: () => ref.read(habitProvider.notifier).refresh(),
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Icon(
                Icons.refresh,
                color: LifePalette.of(context).inkTertiary,
                size: 18,
              ),
            ),
          ),
        ],
      ),
      floatingAction: FloatingActionButton(
        backgroundColor: LifePalette.of(context).accent,
        foregroundColor: LifePalette.of(context).bgPrimary,
        elevation: 0,
        onPressed: () => _showAddHabitSheet(context, ref),
        child: const Icon(Icons.add),
      ),
      child: state.isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: LifePalette.of(context).accent,
              ),
            )
          : state.habits.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.track_changes,
                    size: 56,
                    color: LifePalette.of(context).inkTertiary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppLocalizations.of(context)!.lifeHabitsEmptyTitle,
                    style: LifeType.body(context),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppLocalizations.of(context)!.lifeHabitsEmptyHint,
                    style: LifeType.caption(context),
                  ),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
              children: [
                Text(
                  AppLocalizations.of(context)!.lifeHabitsTitle,
                  style: LifeType.h1(context).copyWith(fontSize: 24),
                ),
                const SizedBox(height: LifeTokens.space4),
                _TodayProgress(state: state),
                const SizedBox(height: LifeTokens.space4),
                ...state.habits.map((habit) {
                  final isDone = state.todayStatus[habit.id] ?? false;
                  final stats = state.stats[habit.id];
                  return _HabitTile(
                    habit: habit,
                    isDone: isDone,
                    stats: stats,
                    onToggle: () =>
                        ref.read(habitProvider.notifier).toggleHabit(habit.id),
                    onDelete: () =>
                        ref.read(habitProvider.notifier).deleteHabit(habit.id),
                  );
                }),
              ],
            ),
    );
  }

  void _showAddHabitSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _AddHabitSheet(
        // v2 P0: yazma await edilmeden pop ediliyordu — başarısız kayıt
        // sessizce kayboluyordu (denetim 2026-07-29). Şimdi sonuç beklenir;
        // başarısızsa sheet AÇIK kalır ve hata gösterilir.
        onAdd: (habit) async {
          final messenger = ScaffoldMessenger.of(context);
          try {
            await ref.read(habitProvider.notifier).addHabit(habit);
          } catch (_) {
            if (!ctx.mounted) return;
            messenger.showSnackBar(
              SnackBar(
                content: Text(
                  AppLocalizations.of(context)!.commonNotSavedSnack,
                ),
              ),
            );
            return;
          }
          if (!ctx.mounted) return;
          Navigator.of(ctx).pop();
        },
      ),
    );
  }
}

// ─── Bugünün İlerlemesi ────────────────────────────────────────

class _TodayProgress extends StatelessWidget {
  final HabitState state;

  const _TodayProgress({required this.state});

  @override
  Widget build(BuildContext context) {
    final completed = state.completedToday;
    final total = state.totalActive;
    final progress = total > 0 ? completed / total : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LifePalette.of(context).bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifePalette.of(context).line),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 52,
            height: 52,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 4,
                  backgroundColor: LifePalette.of(context).bgPrimary,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    progress >= 1.0
                        ? LifePalette.of(context).success
                        : LifePalette.of(context).accent,
                  ),
                ),
                Text(
                  '${(progress * 100).round()}%',
                  style: LifeType.numCaption(context).copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: LifePalette.of(context).inkPrimary,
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
                  AppLocalizations.of(
                    context,
                  )!.lifeHabitsTodayCompleted(completed, total),
                  style: LifeType.body(context).copyWith(
                    color: LifePalette.of(context).inkPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  progress >= 1.0
                      ? AppLocalizations.of(context)!.lifeHabitsAllDone
                      : AppLocalizations.of(context)!.lifeHabitsKeepGoing,
                  style: LifeType.caption(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Alışkanlık Satırı ─────────────────────────────────────────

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
    final isFlexible = habit.frequency == HabitFrequency.flexible;
    // v2 esnek hedef: esnek alışkanlıkta gösterilen sayı GÜN serisi değil,
    // hedefi tutturulan HAFTA serisidir — tek gün kaçırmak sıfırlamaz.
    final streak = isFlexible
        ? (stats?.weeklyStreak ?? 0)
        : (stats?.currentStreak ?? 0);
    final completionRate = stats?.completionRate ?? 0.0;
    final parsedColor = habit.color != null
        ? int.tryParse(habit.color!.replaceFirst('#', '0xFF'))
        : null;
    final habitColor = parsedColor != null
        ? Color(parsedColor)
        : LifePalette.of(context).accent;

    return Dismissible(
      key: ValueKey(habit.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: LifePalette.of(context).danger.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        ),
        child: Icon(
          Icons.delete_outline,
          color: LifePalette.of(context).danger,
        ),
      ),
      onDismissed: (_) => onDelete(),
      child: GestureDetector(
        onTap: onToggle,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: LifePalette.of(context).bgInset,
            borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
            border: Border.all(color: LifePalette.of(context).line),
          ),
          child: Row(
            children: [
              // Onay kutusu
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDone
                      ? habitColor.withValues(alpha: 0.2)
                      : LifePalette.of(context).bgPrimary,
                  border: Border.all(
                    color: isDone ? habitColor : LifePalette.of(context).line,
                    width: 1.5,
                  ),
                ),
                child: isDone
                    ? Icon(Icons.check, color: habitColor, size: 18)
                    : null,
              ),
              const SizedBox(width: 12),

              // Emoji
              if (habit.icon != null) ...[
                Text(habit.icon!, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 10),
              ],

              // İsim + bilgi
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      style: LifeType.body(context).copyWith(
                        color: isDone
                            ? LifePalette.of(context).inkTertiary
                            : LifePalette.of(context).inkPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        decoration: isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    if (isFlexible)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          AppLocalizations.of(context)!.lifeWeeklyProgress(
                            stats?.weekCompletions ?? 0,
                            habit.weeklyTarget,
                          ),
                          style: LifeType.caption(context).copyWith(
                            fontSize: 11,
                            color:
                                (stats?.weekCompletions ?? 0) >=
                                    habit.weeklyTarget
                                ? LifePalette.of(context).success
                                : LifePalette.of(context).inkTertiary,
                          ),
                        ),
                      ),
                    if (habit.stackedAfter != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Row(
                          children: [
                            Icon(
                              Icons.link,
                              size: 11,
                              color: LifePalette.of(context).inkTertiary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              AppLocalizations.of(context)!.lifeHabitChained,
                              style: LifeType.caption(
                                context,
                              ).copyWith(fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),

              // Streak
              if (streak > 0) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: LifePalette.of(
                      context,
                    ).accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('\u{1F525}', style: TextStyle(fontSize: 12)),
                      const SizedBox(width: 3),
                      Text(
                        '$streak',
                        style: LifeType.numCaption(context).copyWith(
                          color: LifePalette.of(context).accent,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
              ],

              // Tamamlanma halkası
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  value: completionRate,
                  strokeWidth: 2.5,
                  backgroundColor: LifePalette.of(context).bgPrimary,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    habitColor.withValues(alpha: 0.7),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Alışkanlık Ekleme Sayfası ─────────────────────────────────

class _AddHabitSheet extends StatefulWidget {
  final Future<void> Function(Habit habit) onAdd;

  const _AddHabitSheet({required this.onAdd});

  @override
  State<_AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<_AddHabitSheet> {
  final _nameController = TextEditingController();
  String _selectedEmoji = '\u{2705}';
  HabitFrequency _frequency = HabitFrequency.daily;
  int _weeklyTarget = 4;

  static const _emojiOptions = [
    '\u{2705}',
    '\u{1F4AA}',
    '\u{1F4D6}',
    '\u{1F3C3}',
    '\u{1F9D8}',
    '\u{1F4A7}',
    '\u{1F34E}',
    '\u{1F4BB}',
    '\u{1F3B5}',
    '\u{270D}\u{FE0F}',
    '\u{1F6CC}',
    '\u{1F9F9}',
    '\u{1F48A}',
    '\u{1F332}',
    '\u{1F4B0}',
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
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomPadding),
      decoration: BoxDecoration(
        color: LifePalette.of(context).bgPrimary,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        border: Border(top: BorderSide(color: LifePalette.of(context).line)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: LifePalette.of(
                  context,
                ).inkTertiary.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            AppLocalizations.of(context)!.lifeNewHabit,
            style: LifeType.h2(context).copyWith(fontSize: 18),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _nameController,
            autofocus: true,
            style: LifeType.body(context),
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context)!.lifeHabitNameHint,
              hintStyle: LifeType.body(
                context,
              ).copyWith(color: LifePalette.of(context).inkTertiary),
              filled: true,
              fillColor: LifePalette.of(context).bgInset,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: LifePalette.of(context).line),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: LifePalette.of(context).line),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: LifePalette.of(context).accent,
                  width: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            AppLocalizations.of(context)!.lifeChooseIcon,
            style: LifeType.sectionLabel(context),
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
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? LifePalette.of(context).accent.withValues(alpha: 0.12)
                        : LifePalette.of(context).bgInset,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected
                          ? LifePalette.of(context).accent
                          : LifePalette.of(context).line,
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
          Text(
            AppLocalizations.of(context)!.lifeFrequency,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: 8),
          // v2: beşinci seçenek (Esnek) eklenince Row dar ekranda 54px
          // taşıyordu — testin yakaladığı gerçek layout hatası. Wrap ile
          // küçük ekranda alt satıra iner.
          Wrap(
            children: HabitFrequency.values.map((freq) {
              final isSelected = _frequency == freq;
              final label = switch (freq) {
                HabitFrequency.daily => AppLocalizations.of(
                  context,
                )!.lifeFreqDaily,
                HabitFrequency.weekdays => AppLocalizations.of(
                  context,
                )!.lifeFreqWeekdays,
                HabitFrequency.weekends => AppLocalizations.of(
                  context,
                )!.lifeFreqWeekends,
                HabitFrequency.custom => AppLocalizations.of(
                  context,
                )!.lifeFreqCustom,
                HabitFrequency.flexible => AppLocalizations.of(
                  context,
                )!.lifeFreqFlexible,
              };
              return Padding(
                padding: const EdgeInsets.only(right: 8, bottom: 8),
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
                          ? LifePalette.of(
                              context,
                            ).accent.withValues(alpha: 0.12)
                          : LifePalette.of(context).bgInset,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected
                            ? LifePalette.of(context).accent
                            : LifePalette.of(context).line,
                      ),
                    ),
                    child: Text(
                      label,
                      style: LifeType.body(context).copyWith(
                        color: isSelected
                            ? LifePalette.of(context).accent
                            : LifePalette.of(context).inkSecondary,
                        fontSize: 13,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          // v2 esnek hedef (araştırma turu 2026-07-29): "haftada X gün".
          // Kullanıcı araştırmasının EN SIK bırakma nedeni katı günlük
          // streak'ti (gün kaçınca sıfırlanıyor → utanç → takibi bırakma);
          // bu seçenek hedefi güne değil HAFTAYA bağlar.
          if (_frequency == HabitFrequency.flexible) ...[
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)!.lifeWeeklyTargetLabel,
              style: LifeType.sectionLabel(context),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (var d = 1; d <= 7; d++)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: GestureDetector(
                      onTap: () => setState(() => _weeklyTarget = d),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _weeklyTarget == d
                              ? LifePalette.of(
                                  context,
                                ).accent.withValues(alpha: 0.12)
                              : LifePalette.of(context).bgInset,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: _weeklyTarget == d
                                ? LifePalette.of(context).accent
                                : LifePalette.of(context).line,
                          ),
                        ),
                        child: Text(
                          '$d',
                          style: LifeType.body(context).copyWith(
                            fontSize: 13,
                            fontWeight: _weeklyTarget == d
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              AppLocalizations.of(context)!.lifeWeeklyTargetHint,
              style: LifeType.caption(context).copyWith(fontSize: 11.5),
            ),
          ],
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: LifePalette.of(context).accent,
                foregroundColor: LifePalette.of(context).bgPrimary,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () async {
                final name = _nameController.text.trim();
                if (name.isEmpty) return;
                await widget.onAdd(
                  Habit(
                    name: name,
                    icon: _selectedEmoji,
                    frequency: _frequency,
                    weeklyTarget: _weeklyTarget,
                  ),
                );
              },
              child: Text(
                AppLocalizations.of(context)!.lifeAddHabitButton,
                style: LifeType.body(context).copyWith(
                  color: LifePalette.of(context).bgPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
