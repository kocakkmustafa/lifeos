// ignore_for_file: unused_element
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/finance/models/finance_models.dart';
import 'package:lifeos/features/finance/providers/finance_viewmodels_provider.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

class AssetAllocationChart extends ConsumerWidget {
  final List<Asset> assets;

  const AssetAllocationChart({super.key, required this.assets});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vm = ref.watch(allocationVMProvider(assets));

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: GlassTheme.cardDecoration(radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("ALLOCATION",
              style: TextStyle(
                  color: GlassTheme.textTertiary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2)),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: Stack(
              children: [
                PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 40,
                    sections: vm.items.map((item) {
                      return PieChartSectionData(
                        color: _getColor(item.type),
                        value: item.value,
                        title: '${item.percentage.toStringAsFixed(0)}%',
                        radius: 50,
                        titleStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: GlassTheme.textPrimary),
                      );
                    }).toList(),
                  ),
                ),
                Center(
                  child: Text(
                    "${vm.typeCount}\nTypes",
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: GlassTheme.textSecondary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Legend
          ...vm.items.take(4).map((item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                            color: _getColor(item.type),
                            shape: BoxShape.circle)),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(item.label,
                            style: const TextStyle(
                                fontWeight: FontWeight.w500,
                                color: GlassTheme.textPrimary))),
                    Text(item.amountStr,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: GlassTheme.textPrimary)),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Color _getColor(AssetType type) {
    switch (type) {
      case AssetType.stock:
        return GlassTheme.info;
      case AssetType.crypto:
        return GlassTheme.warning;
      case AssetType.realEstate:
        return GlassTheme.success;
      case AssetType.cash:
        return GlassTheme.financeColor;
      case AssetType.etf:
        return GlassTheme.educationColor;
      case AssetType.gold:
        return const Color(0xFFFFD43B);
      case AssetType.other:
        return GlassTheme.lifeColor;
    }
  }

  String _getLabel(AssetType type) {
    switch (type) {
      case AssetType.stock:
        return "Stocks";
      case AssetType.crypto:
        return "Crypto";
      case AssetType.realEstate:
        return "Real Estate";
      case AssetType.cash:
        return "Cash";
      case AssetType.etf:
        return "ETFs";
      case AssetType.gold:
        return "Gold";
      case AssetType.other:
        return "Other";
    }
  }
}
