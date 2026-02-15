import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:lifeos/features/finance/models/finance_models.dart';

class AssetAllocationChart extends StatelessWidget {
  final List<FinanceAsset> assets;

  const AssetAllocationChart({super.key, required this.assets});

  @override
  Widget build(BuildContext context) {
    // Group by type for the chart
    final Map<AssetType, double> allocation = {};
    for (var asset in assets) {
      allocation[asset.type] = (allocation[asset.type] ?? 0) + asset.totalValue;
    }

    final total = allocation.values.fold(0.0, (sum, val) => sum + val);
    
    // Sort by value desc
    final sortedKeys = allocation.keys.toList()..sort((a, b) => allocation[b]!.compareTo(allocation[a]!));

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("ALLOCATION", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: Stack(
              children: [
                PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 40,
                    sections: sortedKeys.map((type) {
                      final value = allocation[type]!;
                      final percentage = (value / total * 100);
                      return PieChartSectionData(
                        color: _getColor(type),
                        value: value,
                        title: '${percentage.toStringAsFixed(0)}%',
                        radius: 50, // Slightly reduced radius
                        titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                      );
                    }).toList(),
                  ),
                ),
                Center(
                  child: Text(
                    "${sortedKeys.length}\nTypes",
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Legend
          ...sortedKeys.take(4).map((type) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Container(width: 12, height: 12, decoration: BoxDecoration(color: _getColor(type), shape: BoxShape.circle)),
                const SizedBox(width: 8),
                Expanded(child: Text(_getLabel(type), style: const TextStyle(fontWeight: FontWeight.w500))),
                Text("₺${(allocation[type]! / 1000).toStringAsFixed(1)}K", style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Color _getColor(AssetType type) {
    switch (type) {
      case AssetType.stock: return Colors.blueAccent;
      case AssetType.crypto: return Colors.orangeAccent;
      case AssetType.realEstate: return Colors.green;
      case AssetType.cash: return Colors.teal;
      case AssetType.etf: return Colors.indigo;
      case AssetType.gold: return Colors.amber;
      case AssetType.other: return Colors.purple;
    }
  }

  String _getLabel(AssetType type) {
    switch (type) {
      case AssetType.stock: return "Stocks";
      case AssetType.crypto: return "Crypto";
      case AssetType.realEstate: return "Real Estate";
      case AssetType.cash: return "Cash";
      case AssetType.etf: return "ETFs";
      case AssetType.gold: return "Gold";
      case AssetType.other: return "Other";
    }
  }
}
