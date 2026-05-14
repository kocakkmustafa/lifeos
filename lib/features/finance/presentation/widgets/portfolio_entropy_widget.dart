import 'package:flutter/material.dart';
import 'package:lifeos/features/finance/domain/entities/asset.dart';
import 'package:lifeos/features/finance/domain/services/finance_projection_service.dart';

/// Portfolio Entropy — academic diversification measure.
class PortfolioEntropyWidget extends StatelessWidget {
  final Map<AssetType, double> allocation;

  const PortfolioEntropyWidget({super.key, required this.allocation});

  @override
  Widget build(BuildContext context) {
    final entropy = FinanceProjectionService.portfolioEntropy(allocation);
    final maxEnt = FinanceProjectionService.maxEntropy(allocation.length);
    final efficiency = maxEnt > 0 ? (entropy / maxEnt * 100) : 0.0;

    final Color color;
    final String label;
    if (efficiency >= 80) {
      color = const Color(0xFF6B8E5A);
      label = 'Well Diversified';
    } else if (efficiency >= 50) {
      color = const Color(0xFFC86B3C);
      label = 'Moderate';
    } else {
      color = const Color(0xFFA84A3A);
      label = 'Concentrated';
    }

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'PORTFOLIO ENTROPY',
                style: TextStyle(
                  color: Color(0xFF8A887F),
                  fontSize: 10,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: color.withValues(alpha: 0.2)),
                ),
                child: Text(label,
                    style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                        fontSize: 10)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        entropy.toStringAsFixed(2),
                        style: TextStyle(
                          color: color,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '/ ${maxEnt.toStringAsFixed(2)}',
                        style: const TextStyle(
                            color: Colors.white24, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text('H = −Σ(wi·ln(wi))',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.16),
                          fontSize: 8)),
                ],
              ),
              const Spacer(),
              // Efficiency circle
              SizedBox(
                width: 56,
                height: 56,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: (efficiency / 100).clamp(0, 1),
                      strokeWidth: 4,
                      backgroundColor: Colors.white.withValues(alpha: 0.06),
                      valueColor: AlwaysStoppedAnimation(color),
                    ),
                    Text(
                      '${efficiency.toStringAsFixed(0)}%',
                      style: TextStyle(
                          color: color,
                          fontSize: 11,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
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
            child: Text(
              efficiency >= 80
                  ? 'Allocation is near-optimally diversified (Shannon entropy).'
                  : efficiency >= 50
                      ? 'Moderate diversification — some concentration bias exists.'
                      : 'High concentration detected — consider spreading risk.',
              style: const TextStyle(color: Color(0xFF8A887F), fontSize: 10),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
