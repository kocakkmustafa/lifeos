import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/finance/domain/services/finance_compute_service.dart';
import 'package:lifeos/features/finance/domain/services/finance_projection_service.dart';
import 'package:lifeos/features/finance/models/finance_models.dart';
import 'package:lifeos/features/finance/providers/finance_advanced_providers.dart';

final goalAnalysisVMProvider = Provider<GoalAnalysisVM>((ref) {
  final analysis = ref.watch(goalAnalysisProvider).value ?? [];

  String format(double v) {
    if (v.abs() >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v.abs() >= 1000) return '${(v / 1000).toStringAsFixed(0)}k';
    return v.toStringAsFixed(0);
  }

  final items = analysis.map((g) {
    String color = 'red';
    if (g.successProbability >= 70) {
      color = 'green';
    } else if (g.successProbability >= 40) {
      color = 'orange';
    }

    return GoalItemVM(
      name: g.goalName,
      probability: g.successProbability,
      probabilityStr: "${g.successProbability.toStringAsFixed(0)}%",
      targetStr: format(g.targetAmount),
      projectedStr: format(g.projectedAmount),
      years: g.yearsRemaining,
      shortfall: g.shortfall,
      shortfallStr: format(g.shortfall),
      requiredMonthlyStr: g.requiredMonthly.toStringAsFixed(0),
      categoryIconKey: g.category.name,
      statusColor: color,
    );
  }).toList();

  return GoalAnalysisVM(goals: items);
});

class NetWorthVM {
  final String valueStr;
  final String assetsStr;
  final String liabilitiesStr;
  final String monthlyGrowthStr;
  final bool isMonthlyGrowthPositive;
  final double monthlyGrowth;
  final String ytdGrowthStr;

  NetWorthVM({
    required this.valueStr,
    required this.assetsStr,
    required this.liabilitiesStr,
    required this.monthlyGrowthStr,
    required this.isMonthlyGrowthPositive,
    required this.monthlyGrowth,
    required this.ytdGrowthStr,
  });
}

final netWorthVMProvider = Provider.family<NetWorthVM, NetWorth>((ref, model) {
  return NetWorthVM(
    valueStr: FinanceComputeService.formatCurrencyMillions(model.value),
    assetsStr: FinanceComputeService.formatCurrencyMillions(model.totalAssets),
    liabilitiesStr: FinanceComputeService.formatCurrencyThousands(model.totalLiabilities),
    monthlyGrowthStr: "${model.monthlyGrowth.toStringAsFixed(1)}% MoM",
    isMonthlyGrowthPositive: model.monthlyGrowth >= 0,
    monthlyGrowth: model.monthlyGrowth,
    ytdGrowthStr: FinanceComputeService.formatPercentage(model.ytdGrowth),
  );
});

class AllocationItemVM {
  final AssetType type;
  final String label;
  final double value;
  final double percentage;
  final String amountStr;

  AllocationItemVM({
    required this.type,
    required this.label,
    required this.value,
    required this.percentage,
    required this.amountStr,
  });
}

class AssetAllocationVM {
  final int typeCount;
  final List<AllocationItemVM> items;

  AssetAllocationVM({
    required this.typeCount,
    required this.items,
  });
}

final allocationVMProvider = Provider.family<AssetAllocationVM, List<Asset>>((ref, assets) {
  final allocationMap = FinanceComputeService.calculateAllocation(assets);
  final totalValue = allocationMap.values.fold(0.0, (sum, val) => sum + val);

  final items = allocationMap.entries.map((entry) {
    final percentage = totalValue > 0 ? (entry.value / totalValue * 100) : 0.0;
    
    // Mapping label logic (can be moved to a cleaner utility if needed)
    String getLabel(AssetType type) {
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

    return AllocationItemVM(
      type: entry.key,
      label: getLabel(entry.key),
      value: entry.value,
      percentage: percentage,
      amountStr: FinanceComputeService.formatCurrencyThousands(entry.value),
    );
  }).toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  return AssetAllocationVM(
    typeCount: allocationMap.length,
    items: items,
  );
});

class InflationImpactVM {
  final String nominalValueStr;
  final String realValueStr;
  final double lossPercent;
  final String lossPercentStr;
  final double progress;
  final bool isHighLoss;

  InflationImpactVM({
    required this.nominalValueStr,
    required this.realValueStr,
    required this.lossPercent,
    required this.lossPercentStr,
    required this.progress,
    required this.isHighLoss,
  });
}

final inflationImpactVMProvider = Provider<InflationImpactVM>((ref) {
  final years = ref.watch(inflationYearsSliderProvider);
  final inflationRate = ref.watch(fireInflationRateProvider);
  const nominalValue = 100000.0;

  final realValue = FinanceProjectionService.inflationErodedValue(
      nominalValue, inflationRate, years);
  final lossPercent = (1 - realValue / nominalValue) * 100;
  
  String format(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) {
      return v.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
    }
    return v.toStringAsFixed(0);
  }

  return InflationImpactVM(
    nominalValueStr: format(nominalValue),
    realValueStr: format(realValue),
    lossPercent: lossPercent,
    lossPercentStr: lossPercent.toStringAsFixed(1),
    progress: (realValue / nominalValue).clamp(0.0, 1.0),
    isHighLoss: lossPercent > 30,
  );
});

class GoalAnalysisVM {
  final List<GoalItemVM> goals;
  GoalAnalysisVM({required this.goals});
}

class GoalItemVM {
  final String name;
  final double probability;
  final String probabilityStr;
  final String targetStr;
  final String projectedStr;
  final int years;
  final double shortfall;
  final String shortfallStr;
  final String requiredMonthlyStr;
  final String categoryIconKey;
  final String statusColor; // e.g. 'green', 'orange', 'red'

  GoalItemVM({
    required this.name,
    required this.probability,
    required this.probabilityStr,
    required this.targetStr,
    required this.projectedStr,
    required this.years,
    required this.shortfall,
    required this.shortfallStr,
    required this.requiredMonthlyStr,
    required this.categoryIconKey,
    required this.statusColor,
  });
}
