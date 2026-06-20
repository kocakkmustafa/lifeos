import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/providers/health_viewmodels_provider.dart';
import 'package:lifeos/features/health/presentation/widgets/shared/glass_health_card.dart';

/// Recovery Center detail screen.
/// Shows sleep duration, sleep stages, sleep debt, HRV/Resting HR baseline,
/// and readiness score with AASM-referenced scoring.
class RecoveryDetailScreen extends ConsumerWidget {
  const RecoveryDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recoveryAsync = ref.watch(recoveryResultProvider);
    final sleepVmAsync = ref.watch(sleepDurationVMProvider);
    final hrvVmAsync = ref.watch(hrvTrendVMProvider);
    final rhrVmAsync = ref.watch(rhrTrendVMProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F6),
      appBar: AppBar(
        title: const Text('Toparlanma Merkezi',
            style: TextStyle(color: Color(0xFF1F1E1B), fontWeight: FontWeight.w600)),
        backgroundColor: const Color(0xFFFAF9F6), scrolledUnderElevation: 0,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1F1E1B), size: 18),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline,
                color: Color(0xFF5A6B8E)),
            onPressed: () => context.push('/today/health/sleep'),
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
                color: const Color(0xFF5A6B8E).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: const Color(0xFF5A6B8E).withValues(alpha: 0.15)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline,
                      color: Color(0xFF5A6B8E), size: 18),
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
            sleepVmAsync.when(
              data: (vm) => _SleepDurationCard(vm: vm),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => const Text('Error loading sleep data',
                  style: TextStyle(color: Color(0xFFA84A3A))),
            ),
            const SizedBox(height: 12),

            // Sleep Debt
            sleepVmAsync.when(
              data: (vm) => _SleepDebtCard(debtHours: vm.sleepDebtHours),
              loading: () => const SizedBox(),
              error: (_, _) => const SizedBox(),
            ),
            const SizedBox(height: 12),

            // HRV Baseline Trend
            hrvVmAsync.when(
              data: (vm) => _BaselineTrendCard(
                title: 'HRV (RMSSD) Baseline',
                vm: vm,
                unit: 'ms',
                color: const Color(0xFF6B8E5A),
                note:
                    'Personal 21-day baseline. No universal thresholds applied.',
              ),
              loading: () => const SizedBox(),
              error: (_, _) => const SizedBox(),
            ),
            const SizedBox(height: 12),

            // Resting HR Baseline Trend
            rhrVmAsync.when(
              data: (vm) => _BaselineTrendCard(
                title: 'Resting Heart Rate Baseline',
                vm: vm,
                unit: 'bpm',
                color: const Color(0xFFC86B3C),
                note:
                    'Elevated RHR above personal baseline may indicate incomplete recovery.',
              ),
              loading: () => const SizedBox(),
              error: (_, _) => const SizedBox(),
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
                      accentColor: Color(0xFFB88A3E),
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: Text(
                        result.readinessScore.toStringAsFixed(0),
                        style: TextStyle(
                          color: result.readinessScore >= 70
                              ? const Color(0xFF6B8E5A)
                              : const Color(0xFFB88A3E),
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
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => const SizedBox(),
            ),
          ],
        ),
      ),
    );
  }
}

class _SleepDurationCard extends StatelessWidget {
  final SleepDurationVM vm;
  const _SleepDurationCard({required this.vm});

  @override
  Widget build(BuildContext context) {
    return GlassHealthCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const GlassCardHeader(
            title: 'Sleep Duration',
            icon: Icons.bedtime,
            accentColor: Color(0xFF5A6B8E),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('7-day avg: ${vm.averageHours.toStringAsFixed(1)}h',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
              Text(
                vm.meetsAASM ? 'Meets AASM' : 'Below AASM (7h+)',
                style: TextStyle(
                  color: vm.meetsAASM ? const Color(0xFF6B8E5A) : const Color(0xFFB88A3E),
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
              children: vm.recentDurations.map((h) {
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
                                ? const Color(0xFF5A6B8E)
                                : const Color(0xFFB88A3E).withValues(alpha: 0.6),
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
        ? const Color(0xFFA84A3A)
        : debtHours > 2
            ? const Color(0xFFB88A3E)
            : const Color(0xFF6B8E5A);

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
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600)),
              Text('${debtHours.toStringAsFixed(1)} hours below AASM target',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}

class _BaselineTrendCard extends StatelessWidget {
  final String title;
  final BaselineTrendVM vm;
  final String unit;
  final Color color;
  final String note;

  const _BaselineTrendCard({
    required this.title,
    required this.vm,
    required this.unit,
    required this.color,
    required this.note,
  });

  @override
  Widget build(BuildContext context) {
    return GlassHealthCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlassCardHeader(
              title: title, icon: Icons.timeline, accentColor: color),
          const SizedBox(height: 10),
          Row(
            children: [
              Text('Current: ${vm.currentValue.toStringAsFixed(1)} $unit',
                  style: TextStyle(
                      color: color, fontSize: 14, fontWeight: FontWeight.bold)),
              const SizedBox(width: 12),
              Text('Baseline: ${vm.medianBaseline.toStringAsFixed(1)} $unit',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 12)),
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
