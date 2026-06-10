// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'portfolio_dao.dart';

// ignore_for_file: type=lint
mixin _$PortfolioDaoMixin on DatabaseAccessor<AppDatabase> {
  $PortfolioAssetsTable get portfolioAssets => attachedDatabase.portfolioAssets;
  $PortfolioTransactionsTable get portfolioTransactions =>
      attachedDatabase.portfolioTransactions;
  PortfolioDaoManager get managers => PortfolioDaoManager(this);
}

class PortfolioDaoManager {
  final _$PortfolioDaoMixin _db;
  PortfolioDaoManager(this._db);
  $$PortfolioAssetsTableTableManager get portfolioAssets =>
      $$PortfolioAssetsTableTableManager(
        _db.attachedDatabase,
        _db.portfolioAssets,
      );
  $$PortfolioTransactionsTableTableManager get portfolioTransactions =>
      $$PortfolioTransactionsTableTableManager(
        _db.attachedDatabase,
        _db.portfolioTransactions,
      );
}
