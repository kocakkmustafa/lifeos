import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/exports/today_models.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/providers/today_viewmodels_provider.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_screen_scaffold.dart';

class StretchProgramScreen extends ConsumerWidget {
  const StretchProgramScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(todayDateProvider);
    final vm = ref.watch(stretchProgramVMProvider(date));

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
                    color: Color(0xFF6B8E5A), size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(vm.programName,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(
                        '${vm.loggedMinutes} / ${vm.targetMinutes} min',
                        style: const TextStyle(
                            color: Color(0xFF6B8E5A), fontSize: 13),
                      ),
                    ],
                  ),
                ),
                _ring(vm.progress),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Moves checklist
          ...vm.sessions.map((move) {
            final moveDone = move.isDone;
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
                              ? Color(0xFF6B8E5A).withValues(alpha: 0.15)
                              : Colors.white.withValues(alpha: 0.05),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color:
                                moveDone ? Color(0xFF6B8E5A) : Colors.white24,
                            width: 1.5,
                          ),
                        ),
                        child: Icon(
                          moveDone ? Icons.check : Icons.play_arrow,
                          color: moveDone ? Color(0xFF6B8E5A) : Color(0xFF8A887F),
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
                                color: moveDone ? Color(0xFF8A887F) : Colors.white,
                                fontWeight: FontWeight.w600,
                                decoration: moveDone
                                    ? TextDecoration.lineThrough
                                    : null,
                              )),
                          Row(
                            children: [
                              Text('${move.targetMinutes} min',
                                  style: const TextStyle(
                                      color: Color(0xFF8A887F), fontSize: 11)),
                              if (move.bodyArea != null) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Color(0xFF6B8E5A)
                                        .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(move.bodyArea!,
                                      style: const TextStyle(
                                          color: Color(0xFF6B8E5A),
                                          fontSize: 9)),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${move.loggedMinutes} min',
                      style:
                          const TextStyle(color: Color(0xFF8A887F), fontSize: 12),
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
            color: Color(0xFF6B8E5A),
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
