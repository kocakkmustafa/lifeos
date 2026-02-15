import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/daily_entry.dart';
import '../../domain/providers/health_entry_providers.dart';
import '../../domain/providers/plan_providers.dart';
import '../widgets/glass_screen_scaffold.dart';

class StretchProgramScreen extends ConsumerWidget {
  const StretchProgramScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(todayDateProvider);
    final plan = ref.watch(stretchPlanProvider);
    final entries = ref.watch(healthEntriesProvider(date));

    final loggedMinutes = entries
        .where((e) => e.trackerType == TrackerTypes.stretchMinutes)
        .fold(0.0, (sum, e) => sum + e.value);
    final targetMinutes = plan.totalTargetMinutes;
    final progress =
        targetMinutes > 0 ? (loggedMinutes / targetMinutes).clamp(0.0, 1.0) : 0.0;

    // Per-move completion
    final moveLogs = <String, double>{};
    for (final e in entries) {
      if (e.trackerType == TrackerTypes.stretchMinutes) {
        final mid = e.meta?['moveId'] as String? ?? 'unknown';
        moveLogs[mid] = (moveLogs[mid] ?? 0) + e.value;
      }
    }

    return GlassScreenScaffold(
      title: 'Stretch & Mobility',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header
          GlassSection(
            child: Row(
              children: [
                const Icon(Icons.self_improvement,
                    color: Colors.tealAccent, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(plan.programName,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(
                        '${loggedMinutes.toInt()} / $targetMinutes min',
                        style: const TextStyle(
                            color: Colors.tealAccent, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                _ring(progress),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Moves checklist
          ...plan.moves.map((move) {
            final done = moveLogs[move.id] ?? 0;
            final moveDone = done >= move.targetMinutes;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GlassSection(
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: moveDone
                          ? null
                          : () => _logMove(ref, date, move.id, move.name,
                              move.targetMinutes.toDouble()),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: moveDone
                              ? Colors.tealAccent.withValues(alpha: 0.15)
                              : Colors.white.withValues(alpha: 0.05),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: moveDone
                                ? Colors.tealAccent
                                : Colors.white24,
                            width: 1.5,
                          ),
                        ),
                        child: Icon(
                          moveDone ? Icons.check : Icons.play_arrow,
                          color: moveDone
                              ? Colors.tealAccent
                              : Colors.white54,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(move.name,
                              style: TextStyle(
                                color:
                                    moveDone ? Colors.white54 : Colors.white,
                                fontWeight: FontWeight.w600,
                                decoration: moveDone
                                    ? TextDecoration.lineThrough
                                    : null,
                              )),
                          Row(
                            children: [
                              Text('${move.targetMinutes} min',
                                  style: const TextStyle(
                                      color: Colors.white38, fontSize: 11)),
                              if (move.bodyArea != null) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.tealAccent
                                        .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(move.bodyArea!,
                                      style: const TextStyle(
                                          color: Colors.tealAccent,
                                          fontSize: 9)),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${done.toInt()} min',
                      style: const TextStyle(
                          color: Colors.white38, fontSize: 12),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Future<void> _logMove(WidgetRef ref, DateTime date, String moveId,
      String moveName, double minutes) async {
    await ref.read(healthEntriesProvider(date).notifier).addEntry(
          DailyEntry(
            date: date,
            trackerType: TrackerTypes.stretchMinutes,
            value: minutes,
            unit: 'min',
            source: EntrySources.manual,
            meta: {'moveId': moveId, 'moveName': moveName},
          ),
        );
  }

  Widget _ring(double progress) {
    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: progress,
            backgroundColor: Colors.white10,
            color: Colors.tealAccent,
            strokeWidth: 4,
          ),
          Text('${(progress * 100).toInt()}%',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
