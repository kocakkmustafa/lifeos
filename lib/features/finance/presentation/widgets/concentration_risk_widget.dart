import 'package:flutter/material.dart';
import 'package:lifeos/features/finance/domain/entities/asset.dart';
import 'package:lifeos/features/finance/domain/services/finance_projection_service.dart';

/// Concentration Risk Scanner — HHI index, warnings, color-coded.
class ConcentrationRiskWidget extends StatelessWidget {
  final Map<AssetType, double> allocation;

  const ConcentrationRiskWidget({super.key, required this.allocation});

  @override
  Widget build(BuildContext context) {
    final hhi = FinanceProjectionService.herfindahlIndex(allocation);
    final maxConc = FinanceProjectionService.maxConcentration(allocation);
    final hasWarning = maxConc > 35;

    String level;
    Color levelColor;
    if (hhi < 0.15) {
      level = 'Low Concentration';
      levelColor = const Color(0xFF6B8E5A);
    } else if (hhi < 0.25) {
      level = 'Moderate';
      levelColor = const Color(0xFFC86B3C);
    } else {
      level = 'High Concentration';
      levelColor = const Color(0xFFA84A3A);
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
            children: [
              const Text(
                'CONCENTRATION RISK',
                style: TextStyle(
                  color: Color(0xFF8A887F),
                  fontSize: 10,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: levelColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: levelColor.withValues(alpha: 0.2)),
                ),
                child: Text(level,
                    style: TextStyle(
                        color: levelColor,
                        fontSize: 9,
                        fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // HHI display
          Row(
            children: [
              Expanded(
                child: _IndexTile(
                  label: 'Herfindahl Index',
                  value: hhi.toStringAsFixed(3),
                  detail: 'Sum(weight²)',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _IndexTile(
                  label: 'Max Asset Weight',
                  value: '${maxConc.toStringAsFixed(1)}%',
                  detail: 'Single-asset exposure',
                ),
              ),
            ],
          ),

          // Warning
          if (hasWarning) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFA84A3A).withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(10),
                border:
                    Border.all(color: const Color(0xFFA84A3A).withValues(alpha: 0.12)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded,
                      color: Color(0xFFA84A3A), size: 14),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Single asset exceeds 35% — consider diversifying to reduce idiosyncratic risk.',
                      style: TextStyle(
                        color: const Color(0xFFA84A3A).withValues(alpha: 0.8),
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _IndexTile extends StatelessWidget {
  final String label;
  final String value;
  final String detail;
  const _IndexTile({
    required this.label,
    required this.value,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(color: Color(0xFF8A887F), fontSize: 9)),
          const SizedBox(height: 3),
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold)),
          Text(detail,
              style: const TextStyle(color: Colors.white24, fontSize: 8)),
        ],
      ),
    );
  }
}
