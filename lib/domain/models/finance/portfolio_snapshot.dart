class PortfolioSnapshot {
  final String id;
  final String date;
  final double totalValue;
  final double dailyChange;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const PortfolioSnapshot({
    required this.id,
    required this.date,
    required this.totalValue,
    required this.dailyChange,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
}

// Equivalent to FinanceDailyLog in repository interfaces
typedef FinanceDailyLog = PortfolioSnapshot;
