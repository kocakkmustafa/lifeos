import 'package:flutter/material.dart';
import 'package:lifeos/features/finance/domain/entities/asset.dart';
import 'package:lifeos/features/finance/domain/services/finance_projection_service.dart';

/// After-Tax Projection — asset-level tax impact.
class AfterTaxProjectionWidget extends StatelessWidget {
  final Map<AssetType, double> allocation;

  const AfterTaxProjectionWidget({super.key, required this.allocation});

  @override
  Widget build(BuildContext context) {
    final grossReturn =
        FinanceProjectionService.weightedExpectedReturn(allocation);
    final netReturn =
        FinanceProjectionService.weightedAfterTaxReturn(allocation);
    final taxDrag = grossReturn - netReturn;

    // Per-asset breakdown
    final entries = allocation.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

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
            'AFTER-TAX PROJECTION',
            style: TextStyle(
              color: Color(0xFF8A887F),
              fontSize: 10,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          // Summary
          Row(
            children: [
              Expanded(
                child: _SummaryTile(
                    'Gross Return',
                    '${(grossReturn * 100).toStringAsFixed(1)}%',
                    const Color(0xFF5A6B8E)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SummaryTile(
                    'Net Return',
                    '${(netReturn * 100).toStringAsFixed(1)}%',
                    const Color(0xFF6B8E5A)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SummaryTile(
                    'Tax Drag',
                    '-${(taxDrag * 100).toStringAsFixed(1)}%',
                    const Color(0xFFA84A3A)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(color: Colors.white.withValues(alpha: 0.06)),
          const SizedBox(height: 8),
          const Text(
            'ASSET TAX RATES',
            style: TextStyle(
              color: Colors.white24,
              fontSize: 9,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          ...entries.take(6).map((e) {
            final tax = FinanceProjectionService.defaultTaxRates[e.key] ?? 0.15;
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  SizedBox(
                    width: 40,
                    child: Text(_short(e.key),
                        style: const TextStyle(
                            color: Color(0xFF8A887F),
                            fontSize: 10,
                            fontWeight: FontWeight.w600)),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: tax,
                        backgroundColor: Colors.white.withValues(alpha: 0.06),
                        valueColor: AlwaysStoppedAnimation(
                            const Color(0xFFA84A3A).withValues(alpha: 0.6)),
                        minHeight: 5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 36,
                    child: Text(
                      '${(tax * 100).toStringAsFixed(0)}%',
                      style:
                          const TextStyle(color: Color(0xFF8A887F), fontSize: 9),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  String _short(AssetType t) {
    switch (t) {
      case AssetType.stock:
        return 'STK';
      case AssetType.crypto:
        return 'BTC';
      case AssetType.etf:
        return 'ETF';
      case AssetType.cash:
        return 'CSH';
      case AssetType.realEstate:
        return 'RE';
      case AssetType.gold:
        return 'GLD';
      default:
        return 'OTH';
    }
  }
}

class _SummaryTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _SummaryTile(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(label,
              style: const TextStyle(color: Colors.white30, fontSize: 9),
              maxLines: 1),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(
                  color: color, fontWeight: FontWeight.bold, fontSize: 14)),
        ],
      ),
    );
  }
}
