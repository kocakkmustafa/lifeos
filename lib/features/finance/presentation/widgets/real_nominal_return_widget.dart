import 'package:flutter/material.dart';
import 'package:lifeos/features/finance/domain/entities/asset.dart';
import 'package:lifeos/features/finance/domain/services/finance_projection_service.dart';

/// Real vs Nominal Return Panel.
class RealNominalReturnWidget extends StatelessWidget {
  final Map<AssetType, double> allocation;
  final double inflationRate;

  const RealNominalReturnWidget({
    super.key,
    required this.allocation,
    required this.inflationRate,
  });

  @override
  Widget build(BuildContext context) {
    final nominalReturn =
        FinanceProjectionService.weightedExpectedReturn(allocation);
    final realRet =
        FinanceProjectionService.realReturn(nominalReturn, inflationRate);
    final nominalCAGR = nominalReturn * 100;
    final realCAGR = realRet * 100;
    final erosion = nominalCAGR - realCAGR;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF14161A),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'REAL vs NOMINAL RETURN',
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
                child: _ReturnCard(
                  label: 'Nominal CAGR',
                  value: '${nominalCAGR.toStringAsFixed(1)}%',
                  color: const Color(0xFF5A6B8E),
                  icon: Icons.trending_up,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ReturnCard(
                  label: 'Real CAGR',
                  value: '${realCAGR.toStringAsFixed(1)}%',
                  color: realCAGR >= 0 ? const Color(0xFF6B8E5A) : const Color(0xFFA84A3A),
                  icon: Icons.show_chart,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Inflation erosion bar
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFC86B3C).withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.local_fire_department,
                    color: Color(0xFFC86B3C), size: 14),
                const SizedBox(width: 8),
                Text(
                  'Inflation erodes ${erosion.toStringAsFixed(1)}% annually',
                  style:
                      const TextStyle(color: Color(0xFFC86B3C), fontSize: 10),
                ),
                const Spacer(),
                Text(
                  '${(inflationRate * 100).toStringAsFixed(0)}% CPI',
                  style: const TextStyle(color: Colors.white30, fontSize: 9),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReturnCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _ReturnCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(height: 6),
          Text(label,
              style: const TextStyle(color: Color(0xFF8A887F), fontSize: 9)),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(
                  color: color, fontWeight: FontWeight.bold, fontSize: 18)),
        ],
      ),
    );
  }
}
