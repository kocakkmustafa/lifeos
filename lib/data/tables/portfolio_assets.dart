import 'package:drift/drift.dart';

@DataClassName('PortfolioAsset')
@TableIndex(name: 'idx_portfolio_asset_type', columns: {#assetType})
@TableIndex(name: 'idx_portfolio_ticker', columns: {#ticker})
class PortfolioAssets extends Table {
  TextColumn get id => text()();
  TextColumn get assetType =>
      text()(); // stock, etf, crypto, commodity, cash, fund, real_estate
  TextColumn get ticker => text().nullable()();
  TextColumn get name => text()();
  TextColumn get currencyCode => text().withDefault(const Constant('USD'))();
  RealColumn get quantity => real()();
  RealColumn get avgBuyPrice => real()();
  RealColumn get currentPrice => real()();
  RealColumn get volatility => real()();
  RealColumn get beta => real()();
  IntColumn get createdAt => integer()(); // unix ms
  IntColumn get lastUpdated => integer().nullable()(); // unix ms

  @override
  Set<Column> get primaryKey => {id};
}
