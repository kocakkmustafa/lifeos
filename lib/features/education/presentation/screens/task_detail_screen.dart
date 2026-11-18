import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/domain/models/education/daily_task_progress.dart';
import 'package:lifeos/features/education/domain/providers/education_today_providers.dart';
import 'package:lifeos/shared/design/life_format.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_egitim_a.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Eğitim görev ayrıntısı (tuval Egitim1, sağ pano) — SALT OKUR. İlerleme,
/// dakika ve tamamlama girişi ekrandan kalktı. Görevler Hive'da durur ve
/// sohbet görev/ilerleme yazamaz; bu yüzden bağlantı "Sohbette sor"dur.
class TaskDetailScreen extends ConsumerWidget {
  final String taskId;

  const TaskDetailScreen({super.key, required this.taskId});

  static int _pct(double v) => v.isFinite ? v.clamp(0, 100).round() : 0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final p = LifePalette.of(context);
    final date = ref.watch(educationTodayDateProvider);
    final tasks = ref.watch(educationTasksProvider(date));
    final progressEntries = ref.watch(educationDailyProgressProvider(date));
    // Özet değişince yeniden çizilsin.
    ref.watch(educationSummaryProvider(date));

    final task = tasks.where((t) => t.id == taskId).firstOrNull;
    if (task == null) {
      return LifeScreenScaffold(
        title: s.eduTaskTitleFallback,
        showBack: true,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            LifeCard(
              child: SizedBox(
                width: double.infinity,
                child: Text(
                  s.eduTaskNotFound,
                  style: LifeType.caption(context),
                ),
              ),
            ),
            const SizedBox(height: LifeTokens.space4),
            LifeChatLink(label: s.chatAsk),
          ],
        ),
      );
    }

    final entries = progressEntries.where((e) => e.taskId == taskId).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    double maxProgress = 0;
    var totalMinutes = 0;
    var isCompleted = false;
    for (final e in entries) {
      if (e.progressPercent.isFinite && e.progressPercent > maxProgress) {
        maxProgress = e.progressPercent;
      }
      if (e.minutesWorked > 0) totalMinutes += e.minutesWorked;
      if (e.completed || e.progressPercent >= 100) isCompleted = true;
    }
    final progress = _pct(maxProgress);
    final estimate = task.estimatedDurationMin;
    final description = task.description;

    return LifeScreenScaffold(
      title: task.title,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          LifeHeroCard(
            label: isCompleted ? s.eduTaskStatusDone : s.eduTaskStatusOpen,
            value: lifePercent(isCompleted ? 100 : progress),
            progress: (isCompleted ? 100 : progress) / 100,
            stats: [
              LifeHeroStat(s.eduTaskWorkedToday, s.eduDuration(totalMinutes)),
              LifeHeroStat(
                s.eduTaskEstimate,
                estimate != null && estimate > 0
                    ? s.eduDuration(estimate)
                    : s.eduTaskNoEstimate,
              ),
            ],
          ),
          if (description != null && description.isNotEmpty) ...[
            const SizedBox(height: LifeTokens.space4),
            LifeCard(
              title: s.eduTaskNote,
              child: SizedBox(
                width: double.infinity,
                child: Text(description, style: LifeType.body(context)),
              ),
            ),
          ],
          if (entries.isNotEmpty) ...[
            const SizedBox(height: LifeTokens.space4),
            LifeCard(
              title: s.eduTaskActivity,
              child: Column(
                children: [
                  for (var i = 0; i < entries.length; i++)
                    _historyRow(s, p, entries[i], i < entries.length - 1),
                ],
              ),
            ),
          ],
          const SizedBox(height: LifeTokens.space4),
          LifeChatLink(label: s.chatAsk),
        ],
      ),
    );
  }

  Widget _historyRow(
    LifeStrings s,
    LifePalette p,
    DailyTaskProgress entry,
    bool divider,
  ) {
    final t = entry.updatedAt;
    final time =
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    return LifeRow(
      title: entry.completed
          ? s.eduTaskStatusDone
          : s.eduTaskActivityLine(
              _pct(entry.progressPercent),
              entry.minutesWorked,
            ),
      subtitle: time,
      divider: divider,
    );
  }
}
