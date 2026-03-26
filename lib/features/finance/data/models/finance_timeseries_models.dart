/// Historical asset price record.
class AssetPriceRecord {
  final String assetId;
  final DateTime date;
  final double openPrice;
  final double closePrice;
  final double highPrice;
  final double lowPrice;
  final double volume;

  const AssetPriceRecord({
    required this.assetId,
    required this.date,
    required this.openPrice,
    required this.closePrice,
    required this.highPrice,
    required this.lowPrice,
    this.volume = 0,
  });

  double get dailyReturn =>
      openPrice > 0 ? (closePrice - openPrice) / openPrice : 0;

  Map<String, dynamic> toJson() => {
        'assetId': assetId,
        'date': date.toIso8601String(),
        'openPrice': openPrice,
        'closePrice': closePrice,
        'highPrice': highPrice,
        'lowPrice': lowPrice,
        'volume': volume,
      };

  factory AssetPriceRecord.fromJson(Map<String, dynamic> json) =>
      AssetPriceRecord(
        assetId: json['assetId'] as String,
        date: DateTime.parse(json['date'] as String),
        openPrice: (json['openPrice'] as num).toDouble(),
        closePrice: (json['closePrice'] as num).toDouble(),
        highPrice: (json['highPrice'] as num).toDouble(),
        lowPrice: (json['lowPrice'] as num).toDouble(),
        volume: (json['volume'] as num?)?.toDouble() ?? 0,
      );
}

/// Daily portfolio valuation snapshot.
class PortfolioValuation {
  final DateTime date;
  final double totalValue;
  final double netWorth;
  final double dailyReturn;
  final Map<String, double> assetValues; // assetId -> value

  const PortfolioValuation({
    required this.date,
    required this.totalValue,
    required this.netWorth,
    required this.dailyReturn,
    this.assetValues = const {},
  });

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'totalValue': totalValue,
        'netWorth': netWorth,
        'dailyReturn': dailyReturn,
        'assetValues': assetValues,
      };

  factory PortfolioValuation.fromJson(Map<String, dynamic> json) =>
      PortfolioValuation(
        date: DateTime.parse(json['date'] as String),
        totalValue: (json['totalValue'] as num).toDouble(),
        netWorth: (json['netWorth'] as num).toDouble(),
        dailyReturn: (json['dailyReturn'] as num).toDouble(),
        assetValues: (json['assetValues'] as Map<String, dynamic>?)
                ?.map((k, v) => MapEntry(k, (v as num).toDouble())) ??
            {},
      );
}

/// Cashflow transaction log entry.
class CashflowTransaction {
  final String id;
  final DateTime date;
  final CashflowType type;
  final String category;
  final double amount;
  final String description;

  const CashflowTransaction({
    required this.id,
    required this.date,
    required this.type,
    required this.category,
    required this.amount,
    this.description = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'type': type.name,
        'category': category,
        'amount': amount,
        'description': description,
      };

  factory CashflowTransaction.fromJson(Map<String, dynamic> json) =>
      CashflowTransaction(
        id: json['id'] as String,
        date: DateTime.parse(json['date'] as String),
        type: CashflowType.values.firstWhere((t) => t.name == json['type']),
        category: json['category'] as String,
        amount: (json['amount'] as num).toDouble(),
        description: json['description'] as String? ?? '',
      );
}

enum CashflowType { income, expense, debtPayment, investment, transfer }

/// Goal allocation tracking record.
class GoalAllocationRecord {
  final String goalId;
  final DateTime date;
  final double allocatedAmount;
  final double targetAmount;
  final double successProbability;

  const GoalAllocationRecord({
    required this.goalId,
    required this.date,
    required this.allocatedAmount,
    required this.targetAmount,
    required this.successProbability,
  });

  Map<String, dynamic> toJson() => {
        'goalId': goalId,
        'date': date.toIso8601String(),
        'allocatedAmount': allocatedAmount,
        'targetAmount': targetAmount,
        'successProbability': successProbability,
      };

  factory GoalAllocationRecord.fromJson(Map<String, dynamic> json) =>
      GoalAllocationRecord(
        goalId: json['goalId'] as String,
        date: DateTime.parse(json['date'] as String),
        allocatedAmount: (json['allocatedAmount'] as num).toDouble(),
        targetAmount: (json['targetAmount'] as num).toDouble(),
        successProbability: (json['successProbability'] as num).toDouble(),
      );
}

/// Simulation result cache.
class SimulationCache {
  final String simulationType;
  final DateTime computedAt;
  final Map<String, dynamic> parameters;
  final Map<String, dynamic> results;

  const SimulationCache({
    required this.simulationType,
    required this.computedAt,
    required this.parameters,
    required this.results,
  });

  Map<String, dynamic> toJson() => {
        'simulationType': simulationType,
        'computedAt': computedAt.toIso8601String(),
        'parameters': parameters,
        'results': results,
      };

  factory SimulationCache.fromJson(Map<String, dynamic> json) =>
      SimulationCache(
        simulationType: json['simulationType'] as String,
        computedAt: DateTime.parse(json['computedAt'] as String),
        parameters: json['parameters'] as Map<String, dynamic>,
        results: json['results'] as Map<String, dynamic>,
      );
}

/// Rolling metric record (volatility, Sharpe, etc.).
class RollingMetricRecord {
  final DateTime date;
  final String metricName;
  final double value;
  final int windowDays;

  const RollingMetricRecord({
    required this.date,
    required this.metricName,
    required this.value,
    required this.windowDays,
  });

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'metricName': metricName,
        'value': value,
        'windowDays': windowDays,
      };

  factory RollingMetricRecord.fromJson(Map<String, dynamic> json) =>
      RollingMetricRecord(
        date: DateTime.parse(json['date'] as String),
        metricName: json['metricName'] as String,
        value: (json['value'] as num).toDouble(),
        windowDays: json['windowDays'] as int,
      );
}
