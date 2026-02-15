import 'package:flutter/material.dart';
import '../../domain/entities/asset.dart';

class RebalanceSuggestionWidget extends StatelessWidget {
  final Map<AssetType, double> currentAllocation;
  final Map<AssetType, double> targetAllocation;

  const RebalanceSuggestionWidget({
    super.key,
    required this.currentAllocation,
    required this.targetAllocation,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Portfolio Rebalance',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 16),
          ...targetAllocation.entries.map((target) {
            final current = currentAllocation[target.key] ?? 0.0;
            final deviation = current - target.value;
            final isBalanced = deviation.abs() < 2.0; // Tolerance

            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _getSafeAssetName(target.key),
                      style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Stacked bar: Target (grey) vs Current (Color)
                        SizedBox(
                          height: 6,
                          child: Stack(
                            children: [
                              // Background/Target marker
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade200,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                              // Target Line marker
                              Align(
                                alignment: Alignment(
                                    (target.value / 100 * 2) - 1, 0), // Map 0..100 to -1..1
                                child: Container(
                                  width: 2,
                                  height: 8,
                                  color: Colors.black,
                                ),
                              ),
                              // Current Value Bar
                              FractionallySizedBox(
                                widthFactor: (current / 100).clamp(0.0, 1.0),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: _getColorForAsset(target.key),
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 60,
                    child: Text(
                      '${deviation > 0 ? '+' : ''}${deviation.toStringAsFixed(1)}%',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isBalanced
                            ? Colors.grey
                            : (deviation > 0 ? Colors.red : Colors.green),
                      ),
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

  String _getSafeAssetName(AssetType type) {
    return type.toString().split('.').last.toUpperCase();
  }

  Color _getColorForAsset(AssetType type) {
     switch (type) {
      case AssetType.stock: return Colors.blue;
      case AssetType.crypto: return Colors.orange;
      case AssetType.etf: return Colors.purple;
      case AssetType.cash: return Colors.green;
      case AssetType.realEstate: return Colors.brown;
      default: return Colors.grey;
    }
  }
}
