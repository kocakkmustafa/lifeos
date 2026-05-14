import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/finance/domain/services/finance_projection_service.dart';
import 'package:lifeos/features/finance/providers/finance_advanced_providers.dart';

/// Crisis Elasticity — time to recover from drops.
class CrisisElasticityWidget extends ConsumerWidget {
  const CrisisElasticityWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final elasticityAsync = ref.watch(crisisElasticityProvider);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF14161A),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: elasticityAsync.when(
        data: (result) => _buildContent(result),
        loading: () => const SizedBox(
          height: 80,
          child: Center(
            child: CircularProgressIndicator(
                color: Color(0xFFE2DFD7), strokeWidth: 2),
          ),
        ),
        error: (e, _) => Text('Error: $e',
            style: const TextStyle(color: Color(0xFFA84A3A), fontSize: 10)),
      ),
    );
  }

  Widget _buildContent(CrisisElasticityResult result) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'CRISIS ELASTICITY',
          style: TextStyle(
            color: Color(0xFF8A887F),
            fontSize: 10,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _RecoveryCard(
                dropPercent: 20,
                years: result.recoveryYears20,
                color: const Color(0xFFC86B3C),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _RecoveryCard(
                dropPercent: 40,
                years: result.recoveryYears40,
                color: const Color(0xFFA84A3A),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              const Icon(Icons.speed, color: Color(0xFF6B8E5A), size: 14),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _elasticityInterpretation(result),
                  style: const TextStyle(color: Color(0xFF8A887F), fontSize: 10),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _elasticityInterpretation(CrisisElasticityResult r) {
    if (r.recoveryYears20 < 2) {
      return 'High resilience — portfolio can recover quickly from moderate crises.';
    } else if (r.recoveryYears20 < 4) {
      return 'Moderate resilience — expect 2-4 year recovery from corrections.';
    }
    return 'Low resilience — consider increasing growth assets for faster recovery.';
  }
}

class _RecoveryCard extends StatelessWidget {
  final int dropPercent;
  final double years;
  final Color color;

  const _RecoveryCard({
    required this.dropPercent,
    required this.years,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('−$dropPercent% Drop',
              style: TextStyle(color: color, fontSize: 10)),
          const SizedBox(height: 6),
          Text(
            '${years.toStringAsFixed(1)} yrs',
            style: TextStyle(
                color: color, fontWeight: FontWeight.bold, fontSize: 22),
          ),
          const SizedBox(height: 2),
          const Text('estimated recovery',
              style: TextStyle(color: Colors.white30, fontSize: 9)),
        ],
      ),
    );
  }
}
