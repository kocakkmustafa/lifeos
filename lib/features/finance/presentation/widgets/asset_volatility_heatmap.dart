import 'package:flutter/material.dart';
import 'package:lifeos/features/finance/domain/entities/asset.dart';

/// Global Asset Volatility Heatmap — expandable, color-coded tiles with detail modal.
class AssetVolatilityHeatmap extends StatefulWidget {
  final List<Asset> assets;

  const AssetVolatilityHeatmap({super.key, required this.assets});

  @override
  State<AssetVolatilityHeatmap> createState() => _AssetVolatilityHeatmapState();
}

class _AssetVolatilityHeatmapState extends State<AssetVolatilityHeatmap> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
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
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Row(
              children: [
                const Text(
                  'ASSET VOLATILITY HEATMAP',
                  style: TextStyle(
                    color: Color(0xFF8A887F),
                    fontSize: 10,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Icon(
                  _expanded ? Icons.expand_less : Icons.expand_more,
                  color: const Color(0xFF8A887F),
                  size: 18,
                ),
              ],
            ),
          ),
          if (_expanded) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.assets.map((asset) {
                final vol = _estimateVolatility(asset.type);
                final dailyChange = asset.profitPercent;
                final riskScore = _riskScore(vol, dailyChange.abs());

                return GestureDetector(
                  onTap: () => _showDetail(context, asset, vol, riskScore),
                  child: Container(
                    width: (MediaQuery.of(context).size.width - 72) / 3,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _heatColor(vol).withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: _heatColor(vol).withValues(alpha: 0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          asset.ticker.isNotEmpty ? asset.ticker : asset.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${dailyChange >= 0 ? "+" : ""}${dailyChange.toStringAsFixed(1)}%',
                              style: TextStyle(
                                color: dailyChange >= 0
                                    ? const Color(0xFF6B8E5A)
                                    : const Color(0xFFA84A3A),
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 1),
                              decoration: BoxDecoration(
                                color: _heatColor(vol).withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'Vol ${(vol * 100).toStringAsFixed(0)}%',
                                style: const TextStyle(
                                    color: Color(0xFF5C5A53), fontSize: 8),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        // Mini risk bar
                        ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: LinearProgressIndicator(
                            value: (riskScore / 100).clamp(0.0, 1.0),
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.05),
                            valueColor:
                                AlwaysStoppedAnimation<Color>(_heatColor(vol)),
                            minHeight: 3,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            // Legend
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _LegendDot(color: Color(0xFF6B8E5A), label: 'Low'),
                SizedBox(width: 12),
                _LegendDot(color: Color(0xFFB88A3E), label: 'Med'),
                SizedBox(width: 12),
                _LegendDot(color: Color(0xFFA84A3A), label: 'High'),
              ],
            ),
          ],
        ],
      ),
    );
  }

  double _estimateVolatility(AssetType type) {
    switch (type) {
      case AssetType.crypto:
        return 0.60;
      case AssetType.stock:
        return 0.18;
      case AssetType.etf:
        return 0.14;
      case AssetType.gold:
        return 0.12;
      case AssetType.realEstate:
        return 0.10;
      case AssetType.cash:
        return 0.01;
      default:
        return 0.15;
    }
  }

  double _riskScore(double vol, double absChange) {
    return ((vol * 100) * 0.7 + absChange * 0.3).clamp(0.0, 100.0);
  }

  Color _heatColor(double vol) {
    if (vol < 0.10) return const Color(0xFF6B8E5A);
    if (vol < 0.20) return const Color(0xFFB88A3E);
    return const Color(0xFFA84A3A);
  }

  void _showDetail(
      BuildContext context, Asset asset, double vol, double riskScore) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                asset.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (asset.ticker.isNotEmpty)
                Text(asset.ticker,
                    style:
                        const TextStyle(color: Color(0xFF8A887F), fontSize: 12)),
              const SizedBox(height: 16),
              _DetailRow('Current Price',
                  '\$${asset.currentPrice.toStringAsFixed(2)}'),
              _DetailRow('Quantity', asset.quantity.toStringAsFixed(2)),
              _DetailRow(
                  'Total Value', '\$${asset.totalValue.toStringAsFixed(0)}'),
              _DetailRow(
                  'Avg Price', '\$${asset.averagePrice.toStringAsFixed(2)}'),
              _DetailRow('Profit',
                  '${asset.profitPercent >= 0 ? "+" : ""}${asset.profitPercent.toStringAsFixed(1)}%'),
              _DetailRow('Volatility', '${(vol * 100).toStringAsFixed(0)}%'),
              _DetailRow('Risk Score', riskScore.toStringAsFixed(0)),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(color: Color(0xFF8A887F), fontSize: 13)),
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(color: Colors.white30, fontSize: 9)),
      ],
    );
  }
}
