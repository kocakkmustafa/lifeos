import 'package:flutter/material.dart';
import 'package:lifeos/features/finance/models/finance_models.dart';

class NetWorthCard extends StatelessWidget {
  final NetWorth netWorth;

  const NetWorthCard({super.key, required this.netWorth});

  @override
  Widget build(BuildContext context) {
    // Format currency mock
    final valueStr = "₺${(netWorth.value / 1000000).toStringAsFixed(2)}M";
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.black, // Professional Dark Theme for Main Card
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "NET WORTH",
            style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                valueStr,
                style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: netWorth.monthlyGrowth >= 0 ? Colors.green.withValues(alpha: 0.2) : Colors.red.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      netWorth.monthlyGrowth >= 0 ? Icons.arrow_upward : Icons.arrow_downward,
                      color: netWorth.monthlyGrowth >= 0 ? Colors.greenAccent : Colors.redAccent,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      "${netWorth.monthlyGrowth.toStringAsFixed(1)}% MoM",
                      style: TextStyle(
                        color: netWorth.monthlyGrowth >= 0 ? Colors.greenAccent : Colors.redAccent,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _StatItem("Assets", "₺${(netWorth.totalAssets / 1000000).toStringAsFixed(1)}M", Colors.blue.shade200),
              _StatItem("Liabilities", "₺${(netWorth.totalLiabilities / 1000).toStringAsFixed(0)}K", Colors.red.shade200),
              _StatItem("YTD Growth", "+${netWorth.ytdGrowth}%", Colors.green.shade200),
            ],
          )
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _StatItem(this.label, this.value, this.valueColor);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(color: valueColor, fontSize: 16, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
