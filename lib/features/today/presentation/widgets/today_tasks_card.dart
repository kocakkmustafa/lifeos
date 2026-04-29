import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/today_providers.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/today/entities/today_view_model.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

/// Today's task checklist aggregated from all modules.
///
/// Renders tasks from [TodayViewModel.cards] and [TodayViewModel.routineCards]
/// with module-colored dots, check/uncheck, and completion progress.
class TodayTasksCard extends ConsumerWidget {
  const TodayTasksCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vmAsync = ref.watch(todayViewModelProvider);

    return vmAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (vm) => _TodayTasksCardContent(vm: vm),
    );
  }
}

class _TodayTasksCardContent extends ConsumerStatefulWidget {
  final TodayViewModel vm;

  const _TodayTasksCardContent({required this.vm});

  @override
  ConsumerState<_TodayTasksCardContent> createState() =>
      _TodayTasksCardContentState();
}

class _TodayTasksCardContentState
    extends ConsumerState<_TodayTasksCardContent> {
  /// Local toggle overrides — keyed by configId. Persisted to Hive under a
  /// per-day key so a restart preserves checkmarks until midnight.
  Map<String, bool> _localToggles = {};

  static String _toggleKey() {
    final now = DateTime.now();
    final d = '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
    return 'today_toggles_$d';
  }

  @override
  void initState() {
    super.initState();
    final raw = HiveService.readBox(_toggleKey());
    if (raw is Map) {
      _localToggles = raw.map(
        (k, v) => MapEntry(k.toString(), v == true),
      );
    }
  }

  void _persistToggles() {
    HiveService.writeBox(_toggleKey(), Map<String, bool>.from(_localToggles));
  }

  List<TodayCardViewModel> get _allTasks {
    return [...widget.vm.cards, ...widget.vm.routineCards];
  }

  bool _isDone(TodayCardViewModel card) {
    if (_localToggles.containsKey(card.configId)) {
      return _localToggles[card.configId]!;
    }
    return card.isDone;
  }

  @override
  Widget build(BuildContext context) {
    final tasks = _allTasks;
    if (tasks.isEmpty) return const SizedBox.shrink();

    final done = tasks.where((t) => _isDone(t)).length;
    final total = tasks.length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: GlassTheme.cardDecoration(radius: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.task_alt_rounded,
                      color: GlassTheme.primary, size: 18),
                  const SizedBox(width: 8),
                  Text("Today's Tasks",
                      style:
                          GlassTheme.headingSmall.copyWith(fontSize: 15)),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: GlassTheme.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$done/$total',
                  style:
                      GlassTheme.label.copyWith(color: GlassTheme.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: total > 0 ? done / total : 0,
              backgroundColor: GlassTheme.cardGlass,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(GlassTheme.primary),
              minHeight: 3,
            ),
          ),
          const SizedBox(height: 12),
          // Task list
          ...List.generate(tasks.length, (i) {
            final task = tasks[i];
            return _buildTaskItem(task);
          }),
        ],
      ),
    );
  }

  Widget _buildTaskItem(TodayCardViewModel task) {
    final done = _isDone(task);
    final color = GlassTheme.moduleColor(task.module);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        onTap: () {
          setState(() {
            _localToggles[task.configId] = !done;
          });
          _persistToggles();
          // NOTE: Routine completion is tracked separately in routineLogs;
          // toggling here updates the dashboard view only. The routine detail
          // screen still owns the canonical "completed today" record.
        },
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done
                    ? color.withValues(alpha: 0.15)
                    : Colors.transparent,
                border: Border.all(
                  color: done ? color : GlassTheme.textTertiary,
                  width: 1.5,
                ),
              ),
              child: done
                  ? Icon(Icons.check_rounded, size: 14, color: color)
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: GlassTheme.bodyMedium.copyWith(
                      color: done
                          ? GlassTheme.textTertiary
                          : GlassTheme.textPrimary,
                      decoration:
                          done ? TextDecoration.lineThrough : null,
                      decorationColor: GlassTheme.textTertiary,
                    ),
                  ),
                  if (task.subtitle != null)
                    Text(
                      task.subtitle!,
                      style: GlassTheme.bodySmall.copyWith(
                        color: GlassTheme.textTertiary,
                        fontSize: 11,
                      ),
                    ),
                ],
              ),
            ),
            if (task.streak > 0)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Text(
                  '${task.streak}d',
                  style: GlassTheme.label.copyWith(
                    color: GlassTheme.warning,
                    fontSize: 10,
                  ),
                ),
              ),
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
