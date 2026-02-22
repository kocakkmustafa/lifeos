import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/services/sleep_score_service.dart';
import '../../providers/health_providers_v2.dart';
import '../widgets/shared/glass_health_card.dart';

/// Recovery Center detail screen.
/// Shows sleep duration, sleep stages, sleep debt, HRV/Resting HR baseline,
/// and readiness score with AASM-referenced scoring.
class RecoveryDetailScreen extends ConsumerWidget {
  const RecoveryDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recoveryAsync = ref.watch(recoveryResultProvider);
    final sleepDurationsAsync = ref.watch(sleepDurationsProvider);
    final hrvAsync = ref.watch(hrvValuesProvider);
    final rhrAsync = ref.watch(restingHRValuesProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0E),
      appBar: AppBar(
        title: const Text('Recovery Center',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: Colors.indigoAccent),
            onPressed: () => Navigator.of(context).pushNamed('/today/health/sleep'),
            tooltip: 'Log Sleep Data',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // AASM Disclaimer
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.indigoAccent.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: Colors.indigoAccent.withValues(alpha: 0.15)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline,
                      color: Colors.indigoAccent, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Sleep scoring based on AASM recommendations. '
                      'HRV and Resting HR use personal baseline trends, not universal thresholds.',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: 10),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Sleep Duration Chart
            sleepDurationsAsync.when(
              data: (durations) =>
                  _SleepDurationCard(durations: durations),
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (_, __) => const Text('Error loading sleep data',
                  style: TextStyle(color: Colors.redAccent)),
            ),
            const SizedBox(height: 12),

            // Sleep Debt
            sleepDurationsAsync.when(
              data: (durations) {
                final debt = SleepScoreService.computeSleepDebt(
                    durations.length > 7
                        ? durations.sublist(durations.length - 7)
                        : durations);
                return _SleepDebtCard(debtHours: debt);
              },
              loading: () => const SizedBox(),
              error: (_, __) => const SizedBox(),
            ),
            const SizedBox(height: 12),

            // HRV Baseline Trend
            hrvAsync.when(
              data: (values) => _BaselineTrendCard(
                title: 'HRV (RMSSD) Baseline',
                values: values,
                unit: 'ms',
                color: Colors.cyanAccent,
                note: 'Personal 21-day baseline. No universal thresholds applied.',
              ),
              loading: () => const SizedBox(),
              error: (_, __) => const SizedBox(),
            ),
            const SizedBox(height: 12),

            // Resting HR Baseline Trend
            rhrAsync.when(
              data: (values) => _BaselineTrendCard(
                title: 'Resting Heart Rate Baseline',
                values: values,
                unit: 'bpm',
                color: Colors.pinkAccent,
                note: 'Elevated RHR above personal baseline may indicate incomplete recovery.',
              ),
              loading: () => const SizedBox(),
              error: (_, __) => const SizedBox(),
            ),
            const SizedBox(height: 12),

            // Readiness
            recoveryAsync.when(
              data: (result) => GlassHealthCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const GlassCardHeader(
                      title: 'Readiness Score',
                      icon: Icons.flash_on,
                      accentColor: Colors.amberAccent,
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: Text(
                        result.readinessScore.toStringAsFixed(0),
                        style: TextStyle(
                          color: result.readinessScore >= 70
                              ? Colors.greenAccent
                              : Colors.amberAccent,
                          fontSize: 48,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Center(
                      child: Text(
                        result.readinessLevel,
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.6),
                            fontSize: 14),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...result.recommendations.map((r) => Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Row(
                            children: [
                              Icon(Icons.arrow_right,
                                  color: Colors.white.withValues(alpha: 0.3),
                                  size: 16),
                              Expanded(
                                child: Text(r,
                                    style: TextStyle(
                                        color:
                                            Colors.white.withValues(alpha: 0.6),
                                        fontSize: 11)),
                              ),
                            ],
                          ),
                        )),
                  ],
                ),
              ),
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (_, __) => const SizedBox(),
            ),
          ],
        ),
      ),
    );
  }
}

class _SleepDurationCard extends StatelessWidget {
  final List<double> durations;
  const _SleepDurationCard({required this.durations});

  @override
  Widget build(BuildContext context) {
    final recent = durations.length > 7
        ? durations.sublist(durations.length - 7)
        : durations;
    final avg = recent.isEmpty
        ? 0.0
        : recent.fold(0.0, (a, b) => a + b) / recent.length;

    return GlassHealthCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const GlassCardHeader(
            title: 'Sleep Duration',
            icon: Icons.bedtime,
            accentColor: Colors.indigoAccent,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('7-day avg: ${avg.toStringAsFixed(1)}h',
                  style: const TextStyle(
                      color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              Text(
                avg >= 7 ? 'Meets AASM' : 'Below AASM (7h+)',
                style: TextStyle(
                  color: avg >= 7 ? Colors.greenAccent : Colors.amberAccent,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 60,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: recent.map((h) {
                final ratio = (h / 10).clamp(0.0, 1.0);
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(h.toStringAsFixed(1),
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.5),
                                fontSize: 8)),
                        const SizedBox(height: 2),
                        Container(
                          height: 40 * ratio,
                          decoration: BoxDecoration(
                            color: h >= 7
                                ? Colors.indigoAccent
                                : Colors.amberAccent.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _SleepDebtCard extends StatelessWidget {
  final double debtHours;
  const _SleepDebtCard({required this.debtHours});

  @override
  Widget build(BuildContext context) {
    final color = debtHours > 5
        ? Colors.redAccent
        : debtHours > 2
            ? Colors.amberAccent
            : Colors.greenAccent;

    return GlassHealthCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.timelapse, color: color, size: 24),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Sleep Debt (7-day)',
                  style: TextStyle(
                      color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
              Text('${debtHours.toStringAsFixed(1)} hours below AASM target',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5), fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}

class _BaselineTrendCard extends StatelessWidget {
  final String title;
  final List<double> values;
  final String unit;
  final Color color;
  final String note;

  const _BaselineTrendCard({
    required this.title,
    required this.values,
    required this.unit,
    required this.color,
    required this.note,
  });

  @override
  Widget build(BuildContext context) {
    final recent = values.length > 14
        ? values.sublist(values.length - 14)
        : values;
    final current = recent.isNotEmpty ? recent.last : 0.0;
    final sorted = [...recent]..sort();
    final median = sorted.isEmpty
        ? 0.0
        : sorted.length.isOdd
            ? sorted[sorted.length ~/ 2]
            : (sorted[sorted.length ~/ 2 - 1] + sorted[sorted.length ~/ 2]) / 2;

    return GlassHealthCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlassCardHeader(title: title, icon: Icons.timeline, accentColor: color),
          const SizedBox(height: 10),
          Row(
            children: [
              Text('Current: ${current.toStringAsFixed(1)} $unit',
                  style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.bold)),
              const SizedBox(width: 12),
              Text('Baseline: ${median.toStringAsFixed(1)} $unit',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5), fontSize: 12)),
            ],
          ),
          const SizedBox(height: 8),
          Text(note,
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.3),
                  fontSize: 9,
                  fontStyle: FontStyle.italic)),
        ],
      ),
    );
  }
}
