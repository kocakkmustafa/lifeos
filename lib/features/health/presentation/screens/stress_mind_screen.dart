import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/providers/health_viewmodels_provider.dart';
import 'package:lifeos/features/health/presentation/widgets/shared/glass_health_card.dart';

/// Localized PSS-10 interpretation band, mirroring the thresholds in
/// [PSS10Result.interpret] (<=13 low, <=26 moderate, else high).
String _pss10Interpretation(AppLocalizations l10n, int total) {
  if (total <= 13) return l10n.healthStressPss10InterpretLow;
  if (total <= 26) return l10n.healthStressPss10InterpretModerate;
  return l10n.healthStressPss10InterpretHigh;
}

/// Stress & Mind Center detail screen.
/// Shows PSS-10 questionnaire, daily stress log, breathwork tracking,
/// and correlation insights.
class StressMindScreen extends ConsumerWidget {
  const StressMindScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final vm = ref.watch(stressAnalyticsVMProvider);
    final moodAsync = ref.watch(moodRecordsProvider);

    return Scaffold(
      backgroundColor: LifeTokens.bgPrimary,
      appBar: AppBar(
        title: Text(l10n.healthStressScreenTitle,
            style: const TextStyle(
                color: LifeTokens.inkPrimary, fontWeight: FontWeight.w600)),
        backgroundColor: LifeTokens.bgPrimary, scrolledUnderElevation: 0,
        elevation: 0,
        iconTheme: const IconThemeData(color: LifeTokens.inkPrimary, size: 18),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline,
                color: LifeTokens.accent),
            onPressed: () => context.push('/today/health/stress'),
            tooltip: l10n.healthStressLogTooltip,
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
                  GlassCardHeader(
                    title: l10n.healthStressPss10Title,
                    icon: Icons.psychology,
                    accentColor: LifeTokens.accent,
                  ),
                  const SizedBox(height: 12),
                  if (vm.pss10 != null) ...[
                    Text(
                      l10n.healthStressPss10LatestScore(vm.pss10!.totalScore),
                      style: const TextStyle(
                          color: LifeTokens.inkPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _pss10Interpretation(l10n, vm.pss10!.totalScore),
                      style: TextStyle(
                        color: vm.pss10!.totalScore <= 13
                            ? LifeTokens.success
                            : vm.pss10!.totalScore <= 26
                                ? LifeTokens.warning
                                : LifeTokens.danger,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.healthStressPss10Completed(
                          '${vm.pss10!.date.day}/${vm.pss10!.date.month}/${vm.pss10!.date.year}'),
                      style: const TextStyle(
                          color: LifeTokens.inkTertiary, fontSize: 10),
                    ),
                  ] else
                    Text(
                      l10n.healthStressPss10NotTaken,
                      style: const TextStyle(
                          color: LifeTokens.inkSecondary, fontSize: 12),
                    ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _navigateToPSS10(context),
                      icon: const Icon(Icons.edit_note, size: 18),
                      label: Text(vm.pss10 != null
                          ? l10n.healthStressPss10Retake
                          : l10n.healthStressPss10Take),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: LifeTokens.accentSoft,
                        foregroundColor: LifeTokens.accent,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.healthStressPss10Citation,
                    style: const TextStyle(
                        color: LifeTokens.inkTertiary,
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
                  GlassCardHeader(
                    title: l10n.healthStressDailyLogTitle,
                    icon: Icons.speed,
                    accentColor: LifeTokens.accent,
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
                      l10n.healthStressDailySummary(
                          vm.dailyStressHistory.length, vm.averageStressText),
                      style: const TextStyle(
                          color: LifeTokens.inkSecondary, fontSize: 11),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    l10n.healthStressDailyHint,
                    style: const TextStyle(
                        color: LifeTokens.inkTertiary,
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
                  GlassCardHeader(
                    title: l10n.healthStressBreathworkTitle,
                    icon: Icons.air,
                    accentColor: LifeTokens.success,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.healthStressBreathworkSessions(
                            vm.breathworkSessions),
                        style: const TextStyle(
                            color: LifeTokens.inkPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w600),
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline,
                                color: LifeTokens.inkTertiary, size: 20),
                            onPressed: vm.breathworkSessions > 0
                                ? () => ref
                                    .read(
                                        breathworkSessionsWeekProvider.notifier)
                                    .state = vm.breathworkSessions - 1
                                : null,
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline,
                                color: LifeTokens.success, size: 20),
                            onPressed: () => ref
                                .read(breathworkSessionsWeekProvider.notifier)
                                .state = vm.breathworkSessions + 1,
                          ),
                        ],
                      ),
                    ],
                  ),
                  Text(
                    l10n.healthStressBreathworkNote,
                    style: const TextStyle(
                        color: LifeTokens.inkTertiary,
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
                        GlassCardHeader(
                          title: l10n.healthStressMoodTitle,
                          icon: Icons.emoji_emotions,
                          accentColor: LifeTokens.warning,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.healthStressMoodEmpty,
                          style: const TextStyle(
                              color: LifeTokens.inkSecondary, fontSize: 12),
                        ),
                      ],
                    ),
                  );
                }
                return _MoodSummaryCard(moods: moods);
              },
              loading: () => const SizedBox(),
              error: (_, _) => const SizedBox(),
            ),
            const SizedBox(height: 12),

            // Correlation Insight
            GlassHealthCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GlassCardHeader(
                    title: l10n.healthStressCorrelationTitle,
                    icon: Icons.insights,
                    accentColor: LifeTokens.accent,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.healthStressCorrelationEmpty,
                    style: const TextStyle(
                        color: LifeTokens.inkSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.healthStressCorrelationNote,
                    style: const TextStyle(
                        color: LifeTokens.inkTertiary,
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
    context.push('/health/pss10');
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
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        Row(
          children: [
            const Text('0',
                style: TextStyle(
                    color: LifeTokens.inkTertiary, fontSize: 11)),
            Expanded(
              child: Slider(
                value: _value,
                min: 0,
                max: 10,
                divisions: 10,
                activeColor: LifeTokens.accent,
                inactiveColor: LifeTokens.line,
                label: _value.round().toString(),
                onChanged: (v) => setState(() => _value = v),
              ),
            ),
            const Text('10',
                style: TextStyle(
                    color: LifeTokens.inkTertiary, fontSize: 11)),
          ],
        ),
        ElevatedButton(
          onPressed: () => widget.onAdd(_value),
          style: ElevatedButton.styleFrom(
            backgroundColor: LifeTokens.accentSoft,
            foregroundColor: LifeTokens.accent,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: Text(l10n.healthStressLogToday),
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
    final l10n = AppLocalizations.of(context)!;
    return GlassHealthCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlassCardHeader(
            title: l10n.healthStressMoodSummaryTitle,
            icon: Icons.emoji_emotions,
            accentColor: LifeTokens.warning,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.healthStressMoodCount(moods.length),
            style: const TextStyle(
                color: LifeTokens.inkPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
