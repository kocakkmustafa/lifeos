import 'package:drift/drift.dart';
import 'package:lifeos/data/tables/portfolio_assets.dart';

@DataClassName('PortfolioTransaction')
@TableIndex(name: 'idx_transaction_asset_id', columns: {#assetId})
@TableIndex(name: 'idx_transaction_date', columns: {#date})
class PortfolioTransactions extends Table {
  TextColumn get id => text()();
  TextColumn get assetId =>
      text().references(PortfolioAssets, #id, onDelete: KeyAction.cascade)();
  TextColumn get transactionType => text()(); // buy/sell
  RealColumn get quantity => real()();
  RealColumn get price => real()();
  RealColumn get fee => real()();
  IntColumn get date => integer()(); // unix ms
  IntColumn get createdAt => integer()(); // unix ms

  @override
  Set<Column> get primaryKey => {id};
}
