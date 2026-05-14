import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/app/di/exports/health_models.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/presentation/widgets/shared/glass_health_card.dart';

/// Dashboard widget showing daily/weekly routine compliance, streaks, heatmap.
class RoutineSystemWidget extends ConsumerWidget {
  const RoutineSystemWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routineAsync = ref.watch(routineProvider);
    final rangeAsync = ref.watch(routineRangeProvider);

    return GlassHealthCard(
      onTap: () => context.push('/health/routines'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const GlassCardHeader(
            title: 'Daily & Weekly Routine',
            icon: Icons.checklist_rounded,
            accentColor: Color(0xFF6B8E5A),
            trailing:
                Icon(Icons.chevron_right, color: Colors.white24, size: 20),
          ),
          const SizedBox(height: 12),

          // Compliance summary
          routineAsync.when(
            data: (routine) {
              if (routine == null) {
                return const Text('No routine data',
                    style: TextStyle(color: Color(0xFF8A887F)));
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Compliance bars
                  _ComplianceBar(
                    label: 'Daily',
                    percent: routine.dailyCompliancePercent,
                    color: const Color(0xFF6B8E5A),
                  ),
                  const SizedBox(height: 6),
                  _ComplianceBar(
                    label: 'Weekly',
                    percent: routine.weeklyCompliancePercent,
                    color: const Color(0xFF8E6BA0),
                  ),
                  const SizedBox(height: 14),

                  // Daily items grid
                  Text(
                    'Today\'s Tasks',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 11,
                        fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: routine.dailyItems
                        .map((item) => _RoutineChip(item: item))
                        .toList(),
                  ),
                  const SizedBox(height: 10),

                  // Weekly items
                  Text(
                    'This Week',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 11,
                        fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: routine.weeklyItems
                        .map((item) => _RoutineChip(item: item))
                        .toList(),
                  ),
                ],
              );
            },
            loading: () =>
                const LinearProgressIndicator(color: Color(0xFF6B8E5A)),
            error: (e, _) => Text('Error: $e',
                style: const TextStyle(color: Color(0xFFA84A3A))),
          ),

          // Heatmap (from range data)
          const SizedBox(height: 14),
          rangeAsync.when(
            data: (records) => _StreakHeatmap(records: records),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _ComplianceBar extends StatelessWidget {
  final String label;
  final double percent;
  final Color color;

  const _ComplianceBar(
      {required this.label, required this.percent, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 50,
          child: Text(label,
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6), fontSize: 11)),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percent / 100,
              backgroundColor: Colors.white.withValues(alpha: 0.06),
              valueColor: AlwaysStoppedAnimation(color),
              minHeight: 8,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${percent.toStringAsFixed(0)}%',
          style: TextStyle(
              color: color, fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

class _RoutineChip extends StatelessWidget {
  final RoutineItem item;
  const _RoutineChip({required this.item});

  @override
  Widget build(BuildContext context) {
    final done = item.isCompleted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: done
            ? const Color(0xFF6B8E5A).withValues(alpha: 0.12)
            : Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: done
              ? const Color(0xFF6B8E5A).withValues(alpha: 0.3)
              : Colors.white.withValues(alpha: 0.08),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(item.icon, style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 4),
          Text(
            item.name,
            style: TextStyle(
              color: done ? const Color(0xFF6B8E5A) : const Color(0xFF8A887F),
              fontSize: 10,
              fontWeight: FontWeight.w500,
              decoration: done ? TextDecoration.lineThrough : null,
            ),
          ),
          if (item.currentStreak > 0) ...[
            const SizedBox(width: 4),
            Text(
              '${item.currentStreak}d',
              style: const TextStyle(
                  color: Color(0xFFB88A3E),
                  fontSize: 9,
                  fontWeight: FontWeight.bold),
            ),
          ],
        ],
      ),
    );
  }
}

class _StreakHeatmap extends StatelessWidget {
  final List<RoutineCompletionRecord> records;
  const _StreakHeatmap({required this.records});

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Compliance Heatmap',
          style: TextStyle(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: 11,
              fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 28,
          child: Row(
            children: records.map((r) {
              final pct = r.dailyCompliancePercent;
              return Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 1),
                  decoration: BoxDecoration(
                    color: _heatColor(pct),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Color _heatColor(double pct) {
    if (pct >= 80) return const Color(0xFF6B8E5A).withValues(alpha: 0.6);
    if (pct >= 50) return const Color(0xFF6B8E5A).withValues(alpha: 0.4);
    if (pct >= 20) return const Color(0xFFC86B3C).withValues(alpha: 0.3);
    return Colors.white.withValues(alpha: 0.04);
  }
}
