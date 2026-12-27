import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/streak_preferences.dart';
import 'package:lifeos/core/storage/saved_value_change.dart';
import 'package:lifeos/features/life/domain/models/habit_models.dart';
import 'package:lifeos/features/life/providers/habit_provider.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_format.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_yasam_ana.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/saved_record_actions.dart';

/// `/life/habits` — Gümüş Erik Alışkanlıklar. Ekran yalnız gösterir:
/// bugünün ilerlemesi ve alışkanlık satırları. Kurma sohbettedir; a row
/// opens to correct the name or delete the habit, today's mark to take it
/// back (L2-080).
class HabitsScreen extends ConsumerWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(habitProvider);
    final s = LifeStrings.of(context);
    final p = LifePalette.of(context);
    // D5 (LIFE-130): seri sayısı yalnız tercih açıkken görünür.
    final showStreak =
        ref.watch(streakPreferencesProvider).value?.enabled ?? false;

    return LifeScreenScaffold(
      title: AppLocalizations.of(context)!.lifeHabitsTitle,
      showBack: true,
      child: state.isLoading
          ? Center(child: CircularProgressIndicator(color: p.accent))
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                if (state.habits.isEmpty)
                  LifeCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.lifeHabitsEmptyTitle,
                          style: LifeType.body(context),
                        ),
                        const SizedBox(height: 4),
                        Text(s.habitsEmpty, style: LifeType.caption(context)),
                      ],
                    ),
                  )
                else ...[
                  _TodayProgress(state: state),
                  const SizedBox(height: LifeTokens.space4),
                  Text(s.habitsTitle, style: LifeType.label(context)),
                  const SizedBox(height: LifeTokens.space2),
                  LifeCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        for (var i = 0; i < state.habits.length; i++)
                          _habitRow(
                            context,
                            state.habits[i],
                            state.todayStatus[state.habits[i].id] ?? false,
                            state.stats[state.habits[i].id],
                            last: i == state.habits.length - 1,
                            showStreak: showStreak,
                          ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: LifeTokens.space5),
                LifeChatLink(label: s.chatAsk),
              ],
            ),
    );
  }

  Widget _habitRow(
    BuildContext context,
    Habit habit,
    bool done,
    HabitStats? stats, {
    required bool last,
    required bool showStreak,
  }) {
    final p = LifePalette.of(context);
    final s = LifeStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isFlexible = habit.frequency == HabitFrequency.flexible;
    // Esnek hedefte gösterilen sayı GÜN serisi değil, hedefi tutturulan HAFTA
    // serisidir — tek gün kaçırmak sıfırlamaz.
    final streak = isFlexible
        ? (stats?.weeklyStreak ?? 0)
        : (stats?.currentStreak ?? 0);
    final detail = <String>[
      if (isFlexible)
        l10n.lifeWeeklyProgress(
          stats?.weekCompletions ?? 0,
          habit.weeklyTarget,
        ),
      if (habit.stackedAfter != null) l10n.lifeHabitChained,
      lifePercent(((stats?.completionRate ?? 0) * 100).round()),
    ];
    return LifeRow(
      title: habit.name,
      subtitle: detail.join(' · '),
      divider: !last,
      onTap: () => openSavedRecord(context, habitRecord(context, habit)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showStreak && streak > 0) ...[
            Text(
              s.streakDays(streak),
              style: LifeType.numCaption(context).copyWith(color: p.accentText),
            ),
            const SizedBox(width: 12),
          ],
          if (done)
            IconButton(
              key: ValueKey('habit-day-${habit.id}'),
              tooltip: s.habitDoneToday,
              icon: const Icon(Icons.check_circle_rounded, size: 24),
              color: p.success,
              onPressed: () => openSavedRecord(context, _today(context, habit)),
            )
          else
            Semantics(
              label: s.habitNotYet,
              child: Icon(
                Icons.circle_outlined,
                size: 24,
                color: p.inkSecondary,
              ),
            ),
        ],
      ),
    );
  }
}

VoidCallback _reload(BuildContext context) {
  final container = ProviderScope.containerOf(context, listen: false);
  return () => container.invalidate(habitProvider);
}

/// The habit with its days: its name corrected, or all of it deleted.
SavedRecordActions habitRecord(BuildContext context, Habit habit) {
  final slot = SavedValueSlot.habit(habit.id);
  final changed = _reload(context);
  return SavedRecordActions(
    title: habit.name,
    text: habit.name,
    correctText: (name) => slot.renameHabit(name, changed: changed),
    delete: () => slot.delete(changed: changed),
  );
}

/// The mark of today alone.
SavedRecordActions _today(BuildContext context, Habit habit) {
  final slot = SavedValueSlot.habitDay(
    HabitLog(habitId: habit.id, date: DateTime.now()).storageKey,
  );
  final changed = _reload(context);
  return SavedRecordActions(
    title: '${habit.name} · ${LifeStrings.of(context).habitDoneToday}',
    delete: () => slot.delete(changed: changed),
  );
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
    final l10n = AppLocalizations.of(context)!;

    return LifeHeroCard(
      label: l10n.lifeTodayHabits,
      value: lifePercent((progress * 100).round()),
      caption:
          '${l10n.lifeHabitsTodayCompleted(completed, total)} · '
          '${progress >= 1.0 ? l10n.lifeHabitsAllDone : l10n.lifeHabitsKeepGoing}',
      progress: progress,
    );
  }
}
