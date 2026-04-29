import 'package:lifeos/features/finance/domain/entities/asset.dart';
export '../domain/entities/asset.dart';

enum TransactionType { income, expense, investment }

enum NewsSentiment { positive, neutral, negative }

enum GoalPriority { low, medium, high }

class NetWorth {
  final double totalAssets;
  final double totalLiabilities;
  final double monthlyGrowth; // Percentage
  final double ytdGrowth; // Percentage
  final double savingsRate; // Percentage

  NetWorth({
    this.totalAssets = 0.0,
    this.totalLiabilities = 0.0,
    this.monthlyGrowth = 0.0,
    this.ytdGrowth = 0.0,
    this.savingsRate = 0.0,
  });

  double get value => totalAssets - totalLiabilities;
}

class FinanceAsset {
  final String id;
  final AssetType type;
  final String name;
  final String ticker; // e.g., AAPL
  final double quantity;
  final double averagePrice;
  final double currentPrice;
  final double allocationPercent; // 0-100

  FinanceAsset({
    required this.id,
    required this.type,
    required this.name,
    this.ticker = '',
    this.quantity = 0.0,
    this.averagePrice = 0.0,
    this.currentPrice = 0.0,
    this.allocationPercent = 0.0,
  });

  double get totalValue => quantity * currentPrice;
  double get unrealizedProfit => (currentPrice - averagePrice) * quantity;
  double get profitPercent => averagePrice == 0
      ? 0
      : ((currentPrice - averagePrice) / averagePrice) * 100;
}

class Transaction {
  final String id;
  final TransactionType type;
  final double amount;
  final String category;
  final DateTime date;
  final String description;

  Transaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.category,
    required this.date,
    this.description = '',
  });
}

class BudgetCategory {
  final String id;
  final String name;
  final double plannedAmount;
  final double actualAmount;

  BudgetCategory({
    required this.id,
    required this.name,
    this.plannedAmount = 0.0,
    this.actualAmount = 0.0,
  });

  double get deviationPercent => plannedAmount == 0
      ? 0
      : ((actualAmount - plannedAmount) / plannedAmount) * 100;
  bool get isOverBudget => actualAmount > plannedAmount;
}

class FinancialGoal {
  final String id;
  final String name;
  final double targetAmount;
  final double currentAmount;
  final double monthlyContribution;
  final DateTime targetDate;
  final GoalPriority priority;

  FinancialGoal({
    required this.id,
    required this.name,
    required this.targetAmount,
    required this.currentAmount,
    required this.monthlyContribution,
    required this.targetDate,
    this.priority = GoalPriority.medium,
  });

  double get progress => (currentAmount / targetAmount).clamp(0.0, 1.0);
  int get monthsRemaining => targetDate.difference(DateTime.now()).inDays ~/ 30;
}

class MarketNews {
  final String id;
  final String headline;
  final String source;
  final DateTime timestamp;
  final String relatedAssetTicker;
  final NewsSentiment sentiment;

  MarketNews({
    required this.id,
    required this.headline,
    required this.source,
    required this.timestamp,
    this.relatedAssetTicker = '',
    this.sentiment = NewsSentiment.neutral,
  });
}
