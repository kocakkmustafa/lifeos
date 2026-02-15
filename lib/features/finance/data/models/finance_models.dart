import 'package:uuid/uuid.dart';

const _uuid = Uuid();

// ─── Asset Types ─────────────────────────────────────────────────

class AssetType {
  static const String stock = 'stock';
  static const String crypto = 'crypto';
  static const String gold = 'gold';
  static const String cash = 'cash';
  static const String other = 'other';
}

// ─── Finance Entry Types ─────────────────────────────────────────

class FinanceEntryType {
  static const String income = 'income';
  static const String expense = 'expense';
  static const String savings = 'savings';
  static const String investmentAllocation = 'investment_allocation';
}

// ─── PortfolioAsset ──────────────────────────────────────────────

class PortfolioAsset {
  final String id;
  final String name;
  final String type;
  final double currentValue;
  final DateTime lastUpdated;

  PortfolioAsset({
    String? id,
    required this.name,
    required this.type,
    this.currentValue = 0,
    DateTime? lastUpdated,
  })  : id = id ?? _uuid.v4(),
        lastUpdated = lastUpdated ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type,
        'currentValue': currentValue,
        'lastUpdated': lastUpdated.toIso8601String(),
      };

  factory PortfolioAsset.fromJson(Map<String, dynamic> json) {
    return PortfolioAsset(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      type: json['type'] as String? ?? AssetType.other,
      currentValue: (json['currentValue'] as num?)?.toDouble() ?? 0,
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.parse(json['lastUpdated'] as String)
          : DateTime.now(),
    );
  }

  PortfolioAsset copyWith({double? currentValue, DateTime? lastUpdated}) {
    return PortfolioAsset(
      id: id,
      name: name,
      type: type,
      currentValue: currentValue ?? this.currentValue,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}

// ─── DailyFinanceEntry ───────────────────────────────────────────

class DailyFinanceEntry {
  final String id;
  final DateTime date;
  final String type; // income, expense, savings, investment_allocation
  final double amount;
  final String? category;
  final String? targetAssetId;
  final String? note;
  final DateTime createdAt;

  DailyFinanceEntry({
    String? id,
    required this.date,
    required this.type,
    required this.amount,
    this.category,
    this.targetAssetId,
    this.note,
    DateTime? createdAt,
  })  : id = id ?? _uuid.v4(),
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': DateTime(date.year, date.month, date.day).toIso8601String(),
        'type': type,
        'amount': amount,
        'category': category,
        'targetAssetId': targetAssetId,
        'note': note,
        'createdAt': createdAt.toIso8601String(),
      };

  factory DailyFinanceEntry.fromJson(Map<String, dynamic> json) {
    return DailyFinanceEntry(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      type: json['type'] as String? ?? FinanceEntryType.expense,
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      category: json['category'] as String?,
      targetAssetId: json['targetAssetId'] as String?,
      note: json['note'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
    );
  }
}

// ─── PortfolioSnapshot ───────────────────────────────────────────

class PortfolioSnapshot {
  final DateTime date;
  final double totalValue;

  PortfolioSnapshot({required this.date, required this.totalValue});

  Map<String, dynamic> toJson() => {
        'date': DateTime(date.year, date.month, date.day).toIso8601String(),
        'totalValue': totalValue,
      };

  factory PortfolioSnapshot.fromJson(Map<String, dynamic> json) {
    return PortfolioSnapshot(
      date: DateTime.parse(json['date'] as String),
      totalValue: (json['totalValue'] as num?)?.toDouble() ?? 0,
    );
  }
}

// ─── Finance Categories ──────────────────────────────────────────

class FinanceCategories {
  static const incomeCategories = [
    'Salary',
    'Freelance',
    'Investment',
    'Gift',
    'Refund',
    'Other',
  ];

  static const expenseCategories = [
    'Food',
    'Transport',
    'Housing',
    'Entertainment',
    'Shopping',
    'Health',
    'Education',
    'Bills',
    'Other',
  ];
}
