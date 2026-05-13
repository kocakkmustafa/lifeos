import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/health/domain/services/training_analytics_service.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/presentation/widgets/shared/glass_health_card.dart';

/// Training & Performance Center dashboard widget.
class TrainingCenterWidget extends ConsumerWidget {
  const TrainingCenterWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final volumeAsync = ref.watch(weeklyVolumeProvider);
    final prsAsync = ref.watch(personalRecordsProvider);
    final overtrainAsync = ref.watch(overtrainingRiskProvider);
    return GlassHealthCard(
      onTap: () => context.push('/health/training'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const GlassCardHeader(
            title: 'Training & Performance',
            icon: Icons.fitness_center_rounded,
            accentColor: Colors.redAccent,
            trailing:
                Icon(Icons.chevron_right, color: Colors.white24, size: 20),
          ),
          const SizedBox(height: 12),

          // Weekly Volume
          volumeAsync.when(
            data: (vol) => _VolumeSection(volume: vol),
            loading: () =>
                const LinearProgressIndicator(color: Colors.redAccent),
            error: (_, __) => const Text('Error loading volume',
                style: TextStyle(color: Colors.redAccent)),
          ),
          const SizedBox(height: 12),

          // Overtraining Risk
          overtrainAsync.when(
            data: (risk) => _OvertrainingBanner(risk: risk),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          const SizedBox(height: 10),

          // Recent PRs
          prsAsync.when(
            data: (prs) {
              final recentPRs = prs.take(4).toList();
              if (recentPRs.isEmpty) return const SizedBox.shrink();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Personal Records',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: 11,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  ...recentPRs.map((pr) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: [
                            const Icon(Icons.emoji_events,
                                color: Colors.amberAccent, size: 14),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                pr.exerciseName,
                                style: const TextStyle(
                                    color: Color(0xFF5C5A53), fontSize: 12),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              '${pr.weight.toStringAsFixed(1)} kg x ${pr.reps}',
                              style: const TextStyle(
                                  color: Colors.amberAccent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'e1RM: ${pr.estimatedOneRM.toStringAsFixed(1)}',
                              style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.4),
                                  fontSize: 10),
                            ),
                          ],
                        ),
                      )),
                ],
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _VolumeSection extends StatelessWidget {
  final WeeklyVolumeSummary volume;
  const _VolumeSection({required this.volume});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
            child: _VolTile(
                'Volume',
                '${(volume.totalVolume / 1000).toStringAsFixed(1)}k kg',
                Colors.redAccent)),
        const SizedBox(width: 8),
        Expanded(
            child:
                _VolTile('Sets', '${volume.totalSets}', Colors.orangeAccent)),
        const SizedBox(width: 8),
        Expanded(
            child: _VolTile(
                'Sessions', '${volume.sessionCount}', Colors.blueAccent)),
        const SizedBox(width: 8),
        Expanded(
            child: _VolTile('Cardio', '${volume.totalCardioMinutes} min',
                Colors.greenAccent)),
      ],
    );
  }
}

class _VolTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _VolTile(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  color: color, fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(label,
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4), fontSize: 9)),
        ],
      ),
    );
  }
}

class _OvertrainingBanner extends StatelessWidget {
  final OvertrainingRisk risk;
  const _OvertrainingBanner({required this.risk});

  @override
  Widget build(BuildContext context) {
    final color = risk.level == 'High'
        ? Colors.redAccent
        : risk.level == 'Moderate'
            ? Colors.amberAccent
            : Colors.greenAccent;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(
            risk.level == 'Low' ? Icons.check_circle : Icons.warning_rounded,
            color: color,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Overtraining: ${risk.level} (${risk.riskScore.toStringAsFixed(0)}%)',
                  style: TextStyle(
                      color: color, fontSize: 12, fontWeight: FontWeight.w600),
                ),
                if (risk.signals.isNotEmpty)
                  Text(
                    risk.signals.first,
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 10),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
