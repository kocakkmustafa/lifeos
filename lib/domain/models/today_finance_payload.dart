class TodayFinancePayload {
  final String type;
  // Expected types: "income", "expense", "buy_asset", "sell_asset", 
  // "debt_payment", "add_debt", "savings"

  final Map<String, dynamic> data;
  final DateTime date;

  const TodayFinancePayload({
    required this.type,
    required this.data,
    required this.date,
  });
}
