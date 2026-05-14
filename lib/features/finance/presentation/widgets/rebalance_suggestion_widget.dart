import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lifeos/features/finance/domain/entities/asset.dart';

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
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D24).withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 0, sigmaY: 0),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Portfolio Rebalance',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.white),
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
                            style: const TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 13,
                                color: Colors.white),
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
                                        color: const Color(0xFFE2DFD7),
                                        borderRadius: BorderRadius.circular(3),
                                      ),
                                    ),
                                    // Target Line marker
                                    Align(
                                      alignment: Alignment(
                                          (target.value / 100 * 2) - 1,
                                          0), // Map 0..100 to -1..1
                                      child: Container(
                                        width: 2,
                                        height: 8,
                                        color: Colors.white,
                                      ),
                                    ),
                                    // Current Value Bar
                                    FractionallySizedBox(
                                      widthFactor:
                                          (current / 100).clamp(0.0, 1.0),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: _getColorForAsset(target.key),
                                          borderRadius:
                                              BorderRadius.circular(3),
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
                                  ? const Color(0xFF8A887F)
                                  : (deviation > 0
                                      ? const Color(0xFFA84A3A)
                                      : const Color(0xFF6B8E5A)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getSafeAssetName(AssetType type) {
    return type.toString().split('.').last.toUpperCase();
  }

  Color _getColorForAsset(AssetType type) {
    switch (type) {
      case AssetType.stock:
        return const Color(0xFF5A6B8E);
      case AssetType.crypto:
        return const Color(0xFFC86B3C);
      case AssetType.etf:
        return const Color(0xFF8E6BA0);
      case AssetType.cash:
        return const Color(0xFF6B8E5A);
      case AssetType.realEstate:
        return const Color(0xFF5C5A53);
      default:
        return const Color(0xFF8A887F);
    }
  }
}
