import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/services/recovery_analytics_service.dart';
import '../../domain/services/system_strain_service.dart';
import '../../domain/services/autonomic_balance_service.dart';
import '../../providers/health_providers_v2.dart';
import 'shared/glass_health_card.dart';

/// Recovery Center dashboard widget with sleep stages, HRV, readiness,
/// System Strain indicator, and Autonomic Balance gauge.
class RecoveryCenterWidget extends ConsumerWidget {
  const RecoveryCenterWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recoveryAsync = ref.watch(recoveryResultProvider);
    final sleepDebt = ref.watch(sleepDebtProvider);
    final strainAsync = ref.watch(systemStrainProvider);
    final autonomicAsync = ref.watch(autonomicBalanceProvider);
    return GlassHealthCard(
      onTap: () => context.push('/today/health/sleep'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const GlassCardHeader(
            title: 'Recovery Center',
            icon: Icons.nightlight_round,
            accentColor: Colors.indigoAccent,
            trailing: Icon(Icons.chevron_right, color: Colors.white24, size: 20),
          ),
          const SizedBox(height: 12),

          recoveryAsync.when(
            data: (result) =>
                _RecoveryContent(result: result, sleepDebt: sleepDebt),
            loading: () =>
                const LinearProgressIndicator(color: Colors.indigoAccent),
            error: (_, __) =>
                const Text('Error', style: TextStyle(color: Colors.redAccent)),
          ),
          const SizedBox(height: 12),

          // System Strain card
          strainAsync.when(
            data: (strain) => _SystemStrainBadge(strain: strain),
            loading: () => const SizedBox(),
            error: (_, __) => const SizedBox(),
          ),
          const SizedBox(height: 8),

          // Autonomic Balance gauge
          autonomicAsync.when(
            data: (balance) => _AutonomicBalanceGauge(balance: balance),
            loading: () => const SizedBox(),
            error: (_, __) => const SizedBox(),
          ),
        ],
      ),
    );
  }
}

class _RecoveryContent extends StatelessWidget {
  final RecoveryResult result;
  final double sleepDebt;

  const _RecoveryContent({required this.result, required this.sleepDebt});

  @override
  Widget build(BuildContext context) {
    final readinessColor = result.readinessScore >= 70
        ? Colors.greenAccent
        : result.readinessScore >= 50
            ? Colors.amberAccent
            : Colors.redAccent;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                readinessColor.withValues(alpha: 0.12),
                Colors.transparent,
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: readinessColor.withValues(alpha: 0.15)),
          ),
          child: Row(
            children: [
              Text(
                result.readinessScore.toStringAsFixed(0),
                style: TextStyle(
                    color: readinessColor,
                    fontSize: 28,
                    fontWeight: FontWeight.w800),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(result.readinessLevel,
                        style: TextStyle(
                            color: readinessColor,
                            fontSize: 14,
                            fontWeight: FontWeight.w600)),
                    Text(
                      result.recommendations.first,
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
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _RecoveryMetric(
                label: 'Sleep Quality',
                value:
                    '${result.sleepQualityScore.toStringAsFixed(0)}%',
                color: result.sleepQualityScore >= 70
                    ? Colors.greenAccent
                    : Colors.amberAccent,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _RecoveryMetric(
                label: 'Sleep Debt',
                value: '${sleepDebt.toStringAsFixed(1)}h',
                color: sleepDebt > 5
                    ? Colors.redAccent
                    : sleepDebt > 2
                        ? Colors.amberAccent
                        : Colors.greenAccent,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _RecoveryMetric(
                label: 'Fatigue',
                value:
                    '${result.fatigueScore.toStringAsFixed(0)}%',
                color: result.fatigueScore > 60
                    ? Colors.redAccent
                    : Colors.cyanAccent,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SystemStrainBadge extends StatelessWidget {
  final SystemStrainScore strain;
  const _SystemStrainBadge({required this.strain});

  @override
  Widget build(BuildContext context) {
    final color = _strainColor(strain.category);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.speed, color: color, size: 16),
              const SizedBox(width: 6),
              Text('System Strain',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 11,
                      fontWeight: FontWeight.w600)),
              const Spacer(),
              Text(
                '${strain.finalScore.toStringAsFixed(0)}/100',
                style: TextStyle(
                    color: color,
                    fontSize: 14,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  strain.category.name.toUpperCase(),
                  style: TextStyle(
                      color: color,
                      fontSize: 8,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          if (strain.contributingFactors.isNotEmpty) ...[
            const SizedBox(height: 6),
            ...strain.contributingFactors.take(2).map((f) => Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(f,
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.4),
                          fontSize: 9)),
                )),
          ],
          const SizedBox(height: 4),
          Text(
            'Allostatic trend approximation. Not a clinical measurement.',
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.2),
                fontSize: 7,
                fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  Color _strainColor(StrainCategory cat) {
    switch (cat) {
      case StrainCategory.low:
        return Colors.greenAccent;
      case StrainCategory.moderate:
        return Colors.cyanAccent;
      case StrainCategory.elevated:
        return Colors.amberAccent;
      case StrainCategory.high:
        return Colors.redAccent;
    }
  }
}

class _AutonomicBalanceGauge extends StatelessWidget {
  final AutonomicBalanceState balance;
  const _AutonomicBalanceGauge({required this.balance});

  @override
  Widget build(BuildContext context) {
    final color = _stateColor(balance.state);
    // Gauge position: 0.0 = sympathetic, 0.5 = balanced, 1.0 = recovery
    final position = balance.state == AutonomicState.sympatheticElevated
        ? 0.15
        : balance.state == AutonomicState.recoveryDominant
            ? 0.85
            : 0.5;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.balance, color: color, size: 16),
              const SizedBox(width: 6),
              Text('Nervous System Balance',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 11,
                      fontWeight: FontWeight.w600)),
              const Spacer(),
              Text(balance.stateLabel,
                  style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 8),
          // Visual gauge bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Stack(
              children: [
                Container(
                  height: 8,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.redAccent.withValues(alpha: 0.3),
                        Colors.cyanAccent.withValues(alpha: 0.3),
                        Colors.greenAccent.withValues(alpha: 0.3),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                Positioned(
                  left: (MediaQuery.of(context).size.width - 100) *
                      position,
                  child: Container(
                    width: 12,
                    height: 8,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Sympathetic',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.25),
                      fontSize: 7)),
              Text('Balanced',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.25),
                      fontSize: 7)),
              Text('Recovery',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.25),
                      fontSize: 7)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            balance.disclaimer,
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.2),
                fontSize: 7,
                fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  Color _stateColor(AutonomicState state) {
    switch (state) {
      case AutonomicState.sympatheticElevated:
        return Colors.redAccent;
      case AutonomicState.balanced:
        return Colors.cyanAccent;
      case AutonomicState.recoveryDominant:
        return Colors.greenAccent;
    }
  }
}

class _RecoveryMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _RecoveryMetric(
      {required this.label, required this.value, required this.color});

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
                  color: color,
                  fontSize: 16,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(label,
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4),
                  fontSize: 9)),
        ],
      ),
    );
  }
}
