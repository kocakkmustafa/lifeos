import 'package:flutter/material.dart';
import 'package:lifeos/features/finance/domain/entities/asset.dart';
import 'package:lifeos/features/finance/domain/services/finance_projection_service.dart';

/// Beta & Correlation Matrix Widget.
class BetaCorrelationWidget extends StatelessWidget {
  final Map<AssetType, double> allocation;

  const BetaCorrelationWidget({super.key, required this.allocation});

  @override
  Widget build(BuildContext context) {
    final beta = FinanceProjectionService.portfolioBeta(allocation);
    final types = allocation.keys.toList()
      ..sort((a, b) => (allocation[b] ?? 0).compareTo(allocation[a] ?? 0));
    final corrMap = FinanceProjectionService.correlationMatrix(types);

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
                'BETA & CORRELATION',
                style: TextStyle(
                  color: Color(0xFF8A887F),
                  fontSize: 10,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              _BetaBadge(beta: beta),
            ],
          ),
          const SizedBox(height: 14),

          // Portfolio Beta
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Portfolio Beta vs Global Equity',
                        style: TextStyle(color: Color(0xFF8A887F), fontSize: 10)),
                    const SizedBox(height: 4),
                    Text(
                      'β = ${beta.toStringAsFixed(2)}',
                      style: TextStyle(
                        color: _betaColor(beta),
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  _betaLabel(beta),
                  style: TextStyle(color: _betaColor(beta), fontSize: 10),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Correlation Heatmap
          const Text(
            'CORRELATION MATRIX',
            style: TextStyle(
              color: Colors.white24,
              fontSize: 9,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          if (types.length >= 2) _buildGrid(types, corrMap),
          if (types.length < 2)
            const Text('Need 2+ asset types',
                style: TextStyle(color: Colors.white24, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildGrid(List<AssetType> types, Map<String, double> corrMap) {
    final labels = types.map(_short).toList();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            children: [
              const SizedBox(width: 32),
              ...labels.map((l) => SizedBox(
                    width: 42,
                    child: Center(
                      child: Text(l,
                          style: const TextStyle(
                              color: Colors.white30, fontSize: 8)),
                    ),
                  )),
            ],
          ),
          const SizedBox(height: 4),
          // Data rows
          ...List.generate(types.length, (i) {
            return Row(
              children: [
                SizedBox(
                  width: 32,
                  child: Text(labels[i],
                      style:
                          const TextStyle(color: Colors.white30, fontSize: 8)),
                ),
                ...List.generate(types.length, (j) {
                  if (j < i) {
                    final key = '${types[j].name}-${types[i].name}';
                    final key2 = '${types[i].name}-${types[j].name}';
                    final corr = corrMap[key] ?? corrMap[key2] ?? 0;
                    return _CorrCell(value: corr);
                  } else if (j == i) {
                    return const _CorrCell(value: 1.0);
                  } else {
                    final key = '${types[i].name}-${types[j].name}';
                    final key2 = '${types[j].name}-${types[i].name}';
                    final corr = corrMap[key] ?? corrMap[key2] ?? 0;
                    return _CorrCell(value: corr);
                  }
                }),
              ],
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

  Color _betaColor(double b) {
    if (b > 1.2) return const Color(0xFFA84A3A);
    if (b > 0.8) return const Color(0xFFC86B3C);
    if (b > 0.4) return const Color(0xFF6B8E5A);
    return const Color(0xFF6B8E5A);
  }

  String _betaLabel(double b) {
    if (b > 1.2) return 'High Market Risk';
    if (b > 0.8) return 'Market-Aligned';
    if (b > 0.4) return 'Moderate';
    return 'Defensive';
  }
}

class _BetaBadge extends StatelessWidget {
  final double beta;
  const _BetaBadge({required this.beta});

  @override
  Widget build(BuildContext context) {
    final color = beta > 1.2
        ? const Color(0xFFA84A3A)
        : beta > 0.8
            ? const Color(0xFFC86B3C)
            : const Color(0xFF6B8E5A);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Text('β ${beta.toStringAsFixed(2)}',
          style: TextStyle(
              color: color, fontWeight: FontWeight.bold, fontSize: 10)),
    );
  }
}

class _CorrCell extends StatelessWidget {
  final double value;
  const _CorrCell({required this.value});

  @override
  Widget build(BuildContext context) {
    Color cellColor;
    if (value >= 0.7) {
      cellColor = const Color(0xFFA84A3A);
    } else if (value >= 0.3) {
      cellColor = const Color(0xFFC86B3C);
    } else if (value >= -0.1) {
      cellColor = const Color(0xFF6B8E5A);
    } else {
      cellColor = const Color(0xFF6B8E5A);
    }

    return Container(
      width: 42,
      height: 28,
      margin: const EdgeInsets.all(1),
      decoration: BoxDecoration(
        color: cellColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Center(
        child: Text(
          value.toStringAsFixed(2),
          style: TextStyle(
              color: cellColor, fontSize: 8, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
