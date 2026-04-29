// ignore_for_file: unused_field
import 'dart:math';
import 'package:uuid/uuid.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:lifeos/features/finance/domain/entities/financial_health.dart';
import 'package:lifeos/features/finance/domain/entities/fire_projection.dart';
import 'package:lifeos/features/finance/models/finance_models.dart'; // For MarketNews

class FinanceMockDataSource {
  final _uuid = const Uuid();
  final _random = Random();

  Future<List<Asset>> getAssets() async {
    await Future.delayed(
        const Duration(milliseconds: 800)); // Simulate network delay
    return [
      Asset(
        id: _uuid.v4(),
        type: AssetType.stock,
        name: 'Apple Inc.',
        ticker: 'AAPL',
        quantity: 145,
        currentPrice: 185.92,
        averagePrice: 142.50,
        allocationPercent: 25,
      ),
      Asset(
        id: _uuid.v4(),
        type: AssetType.etf,
        name: 'Vanguard S&P 500',
        ticker: 'VOO',
        quantity: 85,
        currentPrice: 425.30,
        averagePrice: 380.15,
        allocationPercent: 35,
      ),
      Asset(
        id: _uuid.v4(),
        type: AssetType.crypto,
        name: 'Bitcoin',
        ticker: 'BTC',
        quantity: 0.45,
        currentPrice: 52000.00,
        averagePrice: 28000.00,
        allocationPercent: 15,
      ),
      Asset(
        id: _uuid.v4(),
        type: AssetType.cash,
        name: 'High Yield Savings',
        quantity: 1,
        currentPrice: 25000.00,
        averagePrice: 25000.00,
        allocationPercent: 15,
      ),
      Asset(
        id: _uuid.v4(),
        type: AssetType.stock,
        name: 'Tesla, Inc.',
        ticker: 'TSLA',
        quantity: 40,
        currentPrice: 245.50,
        averagePrice: 290.00, // Loss example
        allocationPercent: 10,
      ),
    ];
  }

  Future<List<Liability>> getLiabilities() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return [
      Liability(
        id: _uuid.v4(),
        name: 'Mortgage',
        totalAmount: 180000.00,
        monthlyPayment: 1200.00,
        interestRate: 3.5,
      ),
      Liability(
        id: _uuid.v4(),
        name: 'Car Loan',
        totalAmount: 15000.00,
        monthlyPayment: 450.00,
        interestRate: 5.2,
      ),
    ];
  }

  Future<FinancialHealthScore> getFinancialHealthScore() async {
    await Future.delayed(const Duration(milliseconds: 600));

    // Fetch assets and liabilities to build a portfolio for calculations
    final assets = await getAssets();
    final liabilities = await getLiabilities();
    final portfolio = Portfolio(assets: assets, liabilities: liabilities);

    // 5. Risk Score Calculation (Scientific Model)
    // Factors: Crypto Exposure, Concentration, Volatility (Mocked), Beta (Mocked)

    double cryptoExposure = 0;
    double maxAssetConcentration = 0;

    if (portfolio.totalAssets > 0) {
      final cryptoValue = portfolio.assets
          .where((a) => a.type == AssetType.crypto)
          .fold(0.0, (sum, a) => sum + a.totalValue);
      cryptoExposure = (cryptoValue / portfolio.totalAssets) * 100;

      final maxAssetValue = portfolio.assets
          .fold(0.0, (max, a) => a.totalValue > max ? a.totalValue : max);
      maxAssetConcentration = (maxAssetValue / portfolio.totalAssets) * 100;
    }

    // Weighted Risk Calculation
    // Crypto (High Risk): Weight 0.4
    // Concentration (Idiosyncratic Risk): Weight 0.3
    // Volatility/Beta (Market Risk): Weight 0.3 (Mocked as moderate 50/100)

    final riskScore =
        (cryptoExposure * 0.4) + (maxAssetConcentration * 0.3) + (50 * 0.3);

    // Placeholder values for other scores for now
    const totalScore = 78.5;
    const savingsRateScore = 32.0;
    const emergencyFundScore = 5.5;
    const debtScore = 0.28; // Assuming this is debtToAssetRatio
    const diversificationScore = 85.0;

    return FinancialHealthScore(
      totalScore: totalScore,
      savingsRate: savingsRateScore,
      emergencyFundCoverage: emergencyFundScore,
      debtToAssetRatio: debtScore,
      diversificationScore: diversificationScore,
      riskScore: riskScore.clamp(0.0, 100.0),
      fireReadinessScore: 42.0,
      suggestions: const [
        'Increase emergency fund to 6 months expenses.',
        'Diversify crypto holdings to reduce volatility risk.',
        'Consider increasing monthly contributions to tax-advantaged accounts.',
      ],
    );
  }

  Future<FireProjection> getFireProjection() async {
    await Future.delayed(const Duration(milliseconds: 500));

    // Generate a simple projection curve
    final List<FireProjectionPoint> curve = [];
    double currentVal = 150000; // Starting proxy value
    for (int i = 0; i <= 15; i++) {
      curve.add(FireProjectionPoint(
          year: DateTime.now().year + i, projectedValue: currentVal));
      currentVal = currentVal * 1.08 + 30000; // 8% growth + 30k contribution
    }

    return FireProjection(
      currentAnnualExpenses: 48000,
      requiredPortfolio: 1200000, // 25x 48k
      yearsToFreedom: 11,
      requiredMonthlyInvestment: 2800,
      currentPortfolioValue: 350000, // Net worth proxy
      projectionCurve: curve,
    );
  }

  Future<List<MarketNews>> getMarketNews() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return [
      MarketNews(
        id: _uuid.v4(),
        headline:
            'Fed signals potential rate cuts later this year as inflation cools.',
        source: 'Bloomberg',
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        relatedAssetTicker: 'MACRO',
        sentiment: NewsSentiment.positive,
      ),
      MarketNews(
        id: _uuid.v4(),
        headline: 'Bitcoin rallies past \$50k resistance level on ETF inflows.',
        source: 'CoinDesk',
        timestamp: DateTime.now().subtract(const Duration(hours: 4)),
        relatedAssetTicker: 'BTC',
        sentiment: NewsSentiment.positive,
      ),
      MarketNews(
        id: _uuid.v4(),
        headline: 'Tech stocks face volatility ahead of earnings season.',
        source: 'CNBC',
        timestamp: DateTime.now().subtract(const Duration(hours: 8)),
        relatedAssetTicker: 'QQQ',
        sentiment: NewsSentiment.neutral,
      ),
      MarketNews(
        id: _uuid.v4(),
        headline: 'Housing market shows signs of slowing down.',
        source: 'Reuters',
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
        relatedAssetTicker: 'REAL',
        sentiment: NewsSentiment.negative,
      ),
    ];
  }

  Future<Map<AssetType, double>> getTargetAllocation() async {
    return {
      AssetType.stock: 40.0,
      AssetType.etf: 30.0,
      AssetType.crypto: 10.0,
      AssetType.realEstate: 10.0,
      AssetType.cash: 10.0,
    };
  }

  Future<List<BudgetCategory>> getBudgets() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return [
      BudgetCategory(
          id: _uuid.v4(),
          name: 'Food & Dining',
          plannedAmount: 600,
          actualAmount: 450),
      BudgetCategory(
          id: _uuid.v4(),
          name: 'Housing',
          plannedAmount: 1500,
          actualAmount: 1500),
      BudgetCategory(
          id: _uuid.v4(),
          name: 'Entertainment',
          plannedAmount: 200,
          actualAmount: 250), // Over budget
    ];
  }

  Future<List<FinancialGoal>> getGoals() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return [
      FinancialGoal(
          id: _uuid.v4(),
          name: 'Financial Freedom',
          targetAmount: 1000000,
          currentAmount: 350000,
          monthlyContribution: 2500,
          targetDate: DateTime.now().add(const Duration(days: 365 * 10))),
      FinancialGoal(
          id: _uuid.v4(),
          name: 'Dream Home',
          targetAmount: 200000,
          currentAmount: 45000,
          monthlyContribution: 1000,
          targetDate: DateTime.now().add(const Duration(days: 365 * 3))),
    ];
  }

  Future<List<Transaction>> getTransactions() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return [
      Transaction(
          id: _uuid.v4(),
          type: TransactionType.expense,
          amount: 120,
          category: 'Groceries',
          date: DateTime.now().subtract(const Duration(days: 1)),
          description: 'Weekly Shop'),
      Transaction(
          id: _uuid.v4(),
          type: TransactionType.income,
          amount: 5000,
          category: 'Salary',
          date: DateTime.now().subtract(const Duration(days: 5)),
          description: 'Monthly Pay'),
      Transaction(
          id: _uuid.v4(),
          type: TransactionType.investment,
          amount: 1000,
          category: 'Brokerage',
          date: DateTime.now().subtract(const Duration(days: 6)),
          description: 'Auto-Invest'),
    ];
  }

  Future<List<FlSpot>> getPortfolioHistory() async {
    await Future.delayed(const Duration(milliseconds: 200));
    // Generate a jagged upward trend
    return [
      const FlSpot(0, 100000),
      const FlSpot(1, 105000),
      const FlSpot(2, 102000),
      const FlSpot(3, 108000),
      const FlSpot(4, 115000),
      const FlSpot(5, 112000),
      const FlSpot(6, 120000),
      const FlSpot(7, 125000),
      const FlSpot(8, 122000),
      const FlSpot(9, 130000),
      const FlSpot(10, 135000),
      const FlSpot(11, 142000), // Current
    ];
  }
}
