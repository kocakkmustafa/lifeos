import 'package:fl_chart/fl_chart.dart';
import 'package:equatable/equatable.dart';

enum AssetType { stock, crypto, realEstate, cash, etf, gold, other }

class Asset extends Equatable {
  final String id;
  final AssetType type;
  final String name;
  final String ticker;
  final double quantity;
  final double currentPrice;
  final double averagePrice;
  final double allocationPercent;

  const Asset({
    required this.id,
    required this.type,
    required this.name,
    this.ticker = '',
    required this.quantity,
    required this.currentPrice,
    required this.averagePrice,
    this.allocationPercent = 0.0,
  });

  double get totalValue => quantity * currentPrice;
  double get unrealizedProfit => (currentPrice - averagePrice) * quantity;
  double get profitPercent => averagePrice == 0
      ? 0
      : ((currentPrice - averagePrice) / averagePrice) * 100;

  @override
  List<Object?> get props => [
        id,
        type,
        name,
        ticker,
        quantity,
        currentPrice,
        averagePrice,
        allocationPercent
      ];
}

class Liability extends Equatable {
  final String id;
  final String name;
  final double totalAmount;
  final double monthlyPayment;
  final double interestRate;

  const Liability({
    required this.id,
    required this.name,
    required this.totalAmount,
    this.monthlyPayment = 0.0,
    this.interestRate = 0.0,
  });

  @override
  List<Object?> get props =>
      [id, name, totalAmount, monthlyPayment, interestRate];
}

class Portfolio extends Equatable {
  final List<Asset> assets;
  final List<Liability> liabilities;
  final double dailyGrowthPercent;
  final double monthlyGrowthPercent;
  final double ytdGrowthPercent;
  final List<FlSpot> history;

  const Portfolio({
    this.assets = const [],
    this.liabilities = const [],
    this.dailyGrowthPercent = 0.0,
    this.monthlyGrowthPercent = 0.0,
    this.ytdGrowthPercent = 0.0,
    this.history = const [],
  });

  double get totalAssets =>
      assets.fold(0, (sum, asset) => sum + asset.totalValue);
  double get totalLiabilities =>
      liabilities.fold(0, (sum, liability) => sum + liability.totalAmount);
  double get netWorth => totalAssets - totalLiabilities;

  Map<AssetType, double> get allocation {
    if (totalAssets == 0) return {};
    final allocation = <AssetType, double>{};
    for (var asset in assets) {
      allocation[asset.type] = (allocation[asset.type] ?? 0) + asset.totalValue;
    }
    // Convert to percentage
    allocation.updateAll((key, value) => (value / totalAssets) * 100);
    return allocation;
  }

  @override
  List<Object?> get props => [
        assets,
        liabilities,
        dailyGrowthPercent,
        monthlyGrowthPercent,
        ytdGrowthPercent,
        history
      ];
}
