import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/health/domain/entities/questionnaire.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/providers/health_viewmodels_provider.dart';
import 'package:lifeos/features/health/presentation/widgets/shared/glass_health_card.dart';

/// Stress & Mind Center detail screen.
/// Shows PSS-10 questionnaire, daily stress log, breathwork tracking,
/// and correlation insights.
class StressMindScreen extends ConsumerWidget {
  const StressMindScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vm = ref.watch(stressAnalyticsVMProvider);
    final moodAsync = ref.watch(moodRecordsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0E),
      appBar: AppBar(
        title: const Text('Stress & Mind',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline,
                color: Colors.purpleAccent),
            onPressed: () =>
                Navigator.of(context).pushNamed('/today/health/stress'),
            tooltip: 'Log Stress Data',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // PSS-10 Section
            GlassHealthCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const GlassCardHeader(
                    title: 'PSS-10 Stress Assessment',
                    icon: Icons.psychology,
                    accentColor: Colors.purpleAccent,
                  ),
                  const SizedBox(height: 12),
                  if (vm.pss10 != null) ...[
                    Text(
                      'Latest Score: ${vm.pss10!.totalScore}/40',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      PSS10Result.interpret(vm.pss10!.totalScore),
                      style: TextStyle(
                        color: vm.pss10!.totalScore <= 13
                            ? Colors.greenAccent
                            : vm.pss10!.totalScore <= 26
                                ? Colors.amberAccent
                                : Colors.redAccent,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Completed: ${vm.pss10!.date.day}/${vm.pss10!.date.month}/${vm.pss10!.date.year}',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.4),
                          fontSize: 10),
                    ),
                  ] else
                    Text(
                      'No PSS-10 assessment completed yet. Complete it for accurate stress scoring.',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: 12),
                    ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _navigateToPSS10(context),
                      icon: const Icon(Icons.edit_note, size: 18),
                      label:
                          Text(vm.pss10 != null ? 'Retake PSS-10' : 'Take PSS-10'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            Colors.purpleAccent.withValues(alpha: 0.2),
                        foregroundColor: Colors.purpleAccent,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'PSS-10: Validated 10-item perceived stress scale (Cohen et al., 1983)',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.3),
                        fontSize: 9,
                        fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Daily Quick Stress
            GlassHealthCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const GlassCardHeader(
                    title: 'Daily Stress Log',
                    icon: Icons.speed,
                    accentColor: Colors.orangeAccent,
                  ),
                  const SizedBox(height: 12),
                  _DailyStressSlider(
                    currentValues: vm.dailyStressHistory,
                    onAdd: (v) {
                      ref.read(dailyStressValuesProvider.notifier).state = [
                        ...vm.dailyStressHistory,
                        v,
                      ];
                    },
                  ),
                  if (vm.dailyStressHistory.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      'This week: ${vm.dailyStressHistory.length} entries, ${vm.averageStressText}',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: 11),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    'Quick daily input (0-10). Used when PSS-10 is unavailable.',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.3),
                        fontSize: 9,
                        fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Breathwork & Meditation
            GlassHealthCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const GlassCardHeader(
                    title: 'Breathwork & Meditation',
                    icon: Icons.air,
                    accentColor: Colors.tealAccent,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${vm.breathworkSessions} sessions this week',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600),
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline,
                                color: Colors.white38, size: 20),
                            tooltip: 'Bir seans azalt',
                            onPressed: vm.breathworkSessions > 0
                                ? () => ref
                                    .read(
                                        breathworkSessionsWeekProvider.notifier)
                                    .state = vm.breathworkSessions - 1
                                : null,
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline,
                                color: Colors.tealAccent, size: 20),
                            tooltip: 'Bir seans ekle',
                            onPressed: () => ref
                                .read(breathworkSessionsWeekProvider.notifier)
                                .state = vm.breathworkSessions + 1,
                          ),
                        ],
                      ),
                    ],
                  ),
                  Text(
                    'Behavioral modifier: adds up to +5 to stress score (cap)',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.3),
                        fontSize: 9,
                        fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Mood Summary
            moodAsync.when(
              data: (moods) {
                if (moods.isEmpty) {
                  return GlassHealthCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const GlassCardHeader(
                          title: 'Mood & Cognitive',
                          icon: Icons.emoji_emotions,
                          accentColor: Colors.amberAccent,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No mood entries this period. Log your mood from the Today screen.',
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.5),
                              fontSize: 12),
                        ),
                      ],
                    ),
                  );
                }
                return _MoodSummaryCard(moods: moods);
              },
              loading: () => const SizedBox(),
              error: (_, __) => const SizedBox(),
            ),
            const SizedBox(height: 12),

            // Correlation Insight
            GlassHealthCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const GlassCardHeader(
                    title: 'Correlation Insights',
                    icon: Icons.insights,
                    accentColor: Colors.blueAccent,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Stress vs Sleep vs HRV correlations will appear here when sufficient data is available.',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Correlation does not imply causation. These are observational patterns only.',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.3),
                        fontSize: 9,
                        fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToPSS10(BuildContext context) {
    Navigator.of(context).pushNamed('/health/stress/pss10');
  }
}

class _DailyStressSlider extends StatefulWidget {
  final List<double> currentValues;
  final ValueChanged<double> onAdd;

  const _DailyStressSlider({
    required this.currentValues,
    required this.onAdd,
  });

  @override
  State<_DailyStressSlider> createState() => _DailyStressSliderState();
}

class _DailyStressSliderState extends State<_DailyStressSlider> {
  double _value = 5;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Text('0',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.4), fontSize: 11)),
            Expanded(
              child: Slider(
                value: _value,
                min: 0,
                max: 10,
                divisions: 10,
                activeColor: Colors.orangeAccent,
                inactiveColor: Colors.white12,
                label: _value.round().toString(),
                onChanged: (v) => setState(() => _value = v),
              ),
            ),
            Text('10',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.4), fontSize: 11)),
          ],
        ),
        ElevatedButton(
          onPressed: () => widget.onAdd(_value),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orangeAccent.withValues(alpha: 0.2),
            foregroundColor: Colors.orangeAccent,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: const Text('Log Today\'s Stress'),
        ),
      ],
    );
  }
}

class _MoodSummaryCard extends StatelessWidget {
  final List<dynamic> moods;
  const _MoodSummaryCard({required this.moods});

  @override
  Widget build(BuildContext context) {
    return GlassHealthCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const GlassCardHeader(
            title: 'Mood Summary',
            icon: Icons.emoji_emotions,
            accentColor: Colors.amberAccent,
          ),
          const SizedBox(height: 12),
          Text(
            '${moods.length} mood entries this period',
            style: const TextStyle(
                color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
