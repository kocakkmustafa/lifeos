class Finance {
  final double dailyIncome;
  final double dailyExpense;
  final double totalPortfolio;
  final String riskProfile;

  Finance(
      {required this.dailyIncome,
      required this.dailyExpense,
      required this.totalPortfolio,
      required this.riskProfile});

  factory Finance.fromJson(Map<String, dynamic> json) => Finance(
      dailyIncome: json['dailyIncome'],
      dailyExpense: json['dailyExpense'],
      totalPortfolio: json['totalPortfolio'],
      riskProfile: json['riskProfile']);

  Map<String, dynamic> toJson() => {
        'dailyIncome': dailyIncome,
        'dailyExpense': dailyExpense,
        'totalPortfolio': totalPortfolio,
        'riskProfile': riskProfile
      };

  Finance copyWith(
          {double? dailyIncome,
          double? dailyExpense,
          double? totalPortfolio,
          String? riskProfile}) =>
      Finance(
          dailyIncome: dailyIncome ?? this.dailyIncome,
          dailyExpense: dailyExpense ?? this.dailyExpense,
          totalPortfolio: totalPortfolio ?? this.totalPortfolio,
          riskProfile: riskProfile ?? this.riskProfile);
}
