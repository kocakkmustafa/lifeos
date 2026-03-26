import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/exports/health_models.dart';
import 'package:lifeos/features/health/domain/entities/questionnaire.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/presentation/widgets/shared/glass_health_card.dart';

/// Stress & Cognitive Center dashboard widget.
/// Shows PSS-10 summary, daily stress, breathwork, and mood data.
/// Tapping navigates to the full Stress & Mind detail screen.
class StressCognitiveWidget extends ConsumerWidget {
  const StressCognitiveWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final moodAsync = ref.watch(moodRecordsProvider);
    final pss10 = ref.watch(latestPSS10Provider);
    final dailyStress = ref.watch(dailyStressValuesProvider);
    final breathwork = ref.watch(breathworkSessionsWeekProvider);
    return GlassHealthCard(
      onTap: () => context.push('/today/health/stress'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const GlassCardHeader(
            title: 'Stress & Mind',
            icon: Icons.psychology_rounded,
            accentColor: Colors.deepPurpleAccent,
            trailing:
                Icon(Icons.chevron_right, color: Colors.white24, size: 18),
          ),
          const SizedBox(height: 12),

          // PSS-10 summary or prompt
          if (pss10 != null)
            _PSS10SummaryRow(result: pss10)
          else
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.purpleAccent.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.edit_note,
                      color: Colors.purpleAccent, size: 16),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Complete PSS-10 for accurate stress scoring',
                      style: TextStyle(
                          color: Colors.purpleAccent.withValues(alpha: 0.8),
                          fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 10),

          // Quick metrics row
          Row(
            children: [
              Expanded(
                child: _QuickMetric(
                  label: 'Daily Stress',
                  value: dailyStress.isNotEmpty
                      ? '${(dailyStress.last).toStringAsFixed(0)}/10'
                      : '--',
                  color: Colors.orangeAccent,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _QuickMetric(
                  label: 'Breathwork',
                  value: '$breathwork/wk',
                  color: Colors.tealAccent,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: moodAsync.when(
                  data: (records) {
                    if (records.isEmpty) {
                      return const _QuickMetric(
                        label: 'Mood',
                        value: '--',
                        color: Colors.grey,
                      );
                    }
                    return _QuickMetric(
                      label: 'Mood',
                      value: _moodEmoji(records.last.mood),
                      color: _moodColor(records.last.mood),
                    );
                  },
                  loading: () => const _QuickMetric(
                    label: 'Mood',
                    value: '...',
                    color: Colors.grey,
                  ),
                  error: (_, __) => const _QuickMetric(
                    label: 'Mood',
                    value: '--',
                    color: Colors.grey,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Scoring reference
          Text(
            'Stress score: ${pss10 != null ? "PSS-10 validated scale" : "daily quick input (fallback)"}',
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.25),
                fontSize: 9,
                fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  String _moodEmoji(MoodLevel mood) {
    switch (mood) {
      case MoodLevel.terrible:
        return '😩';
      case MoodLevel.bad:
        return '😞';
      case MoodLevel.neutral:
        return '😐';
      case MoodLevel.good:
        return '😊';
      case MoodLevel.great:
        return '😄';
    }
  }

  Color _moodColor(MoodLevel mood) {
    switch (mood) {
      case MoodLevel.terrible:
        return Colors.redAccent;
      case MoodLevel.bad:
        return Colors.orangeAccent;
      case MoodLevel.neutral:
        return Colors.grey;
      case MoodLevel.good:
        return Colors.greenAccent;
      case MoodLevel.great:
        return Colors.cyanAccent;
    }
  }
}

class _PSS10SummaryRow extends StatelessWidget {
  final PSS10Result result;
  const _PSS10SummaryRow({required this.result});

  @override
  Widget build(BuildContext context) {
    final color = result.totalScore <= 13
        ? Colors.greenAccent
        : result.totalScore <= 26
            ? Colors.amberAccent
            : Colors.redAccent;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: [
          Text(
            '${result.totalScore}',
            style: TextStyle(
                color: color, fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(width: 4),
          Text('/40',
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.3), fontSize: 12)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  PSS10Result.interpret(result.totalScore),
                  style: TextStyle(
                      color: color, fontSize: 11, fontWeight: FontWeight.w600),
                ),
                Text(
                  'PSS-10 (Cohen et al., 1983)',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.3),
                      fontSize: 8,
                      fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _QuickMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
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
