import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/health/providers/health_engine_provider.dart';

class SmartRemindersWidget extends ConsumerWidget {
  const SmartRemindersWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Normalize to a date-only key so the non-autoDispose .family doesn't
    // accumulate a new entry (leak/churn) on every rebuild.
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final scoreAsync = ref.watch(healthScoreEngineProvider(today));

    return scoreAsync.when(
      data: (score) {
        final suggestions = <_Suggestion>[];

        // 1. Recovery Check
        if (score.recoveryScore < 40) {
          suggestions.add(_Suggestion(
            icon: Icons.bed_outlined,
            title: 'Take a Rest Day',
            subtitle: 'Your recovery is low today.',
            color: const Color(0xFFC86B3C),
          ));
        }

        // 2. Sleep Check
        if (score.sleepScore < 60) {
          suggestions.add(_Suggestion(
            icon: Icons.nightlight_round,
            title: 'Prioritize Sleep',
            subtitle: 'Aim for 8 hours tonight.',
            color: const Color(0xFF5A6B8E),
          ));
        }

        // 3. Stress Check
        if (score.stressScore < 60) {
          // Remember stress score 0-100 where higher is better (lower stress)
          suggestions.add(_Suggestion(
            icon: Icons.self_improvement,
            title: 'Mindfulness Break',
            subtitle: 'High stress detected. Try breathing.',
            color: const Color(0xFF8E6BA0),
          ));
        }

        // 4. Default Hydration (Mock data check usually, but we can recommend generic)
        // Ideally checking water intake from inputs once available
        suggestions.add(_Suggestion(
          icon: Icons.local_drink,
          title: 'Hydrate',
          subtitle: 'Drink a glass of water now.',
          color: const Color(0xFF5A6B8E),
        ));

        if (suggestions.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
              child: Text(
                'Smart Reminders',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
            SizedBox(
              height: 140,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: suggestions.length,
                itemBuilder: (context, index) {
                  return _buildCard(suggestions[index]);
                },
              ),
            ),
          ],
        );
      },
      loading: () => const SizedBox.shrink(), // Don't show while loading
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _buildCard(_Suggestion item) {
    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: item.color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: item.color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: item.color.withValues(alpha: 0.2),
            child: Icon(item.icon, color: item.color, size: 20),
          ),
          const Spacer(),
          Text(
            item.title,
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: item.color.withValues(alpha: 0.9)),
          ),
          const SizedBox(height: 4),
          Text(
            item.subtitle,
            style: const TextStyle(fontSize: 10, color: Color(0xFF5C5A53)),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _Suggestion {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  _Suggestion(
      {required this.icon,
      required this.title,
      required this.subtitle,
      required this.color});
}
