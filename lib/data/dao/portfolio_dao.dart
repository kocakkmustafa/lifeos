import 'package:drift/drift.dart';
import 'package:lifeos/data/db/app_database.dart';
import 'package:lifeos/data/tables/portfolio_assets.dart';
import 'package:lifeos/data/tables/portfolio_transactions.dart';

part 'portfolio_dao.g.dart';

@DriftAccessor(tables: [PortfolioAssets, PortfolioTransactions])
class PortfolioDao extends DatabaseAccessor<AppDatabase>
    with _$PortfolioDaoMixin {
  PortfolioDao(super.db);

  Future<int> upsertAsset(PortfolioAssetsCompanion asset) =>
      into(portfolioAssets).insertOnConflictUpdate(asset);

  Future<int> addTransaction(PortfolioTransactionsCompanion txn) =>
      into(portfolioTransactions).insert(txn);

  Future<List<PortfolioAsset>> getAssets() => select(portfolioAssets).get();

  Future<List<PortfolioTransaction>> getTransactionsForRange(
      int startMs, int endMs) {
    return (select(portfolioTransactions)
          ..where((t) => t.date.isBetweenValues(startMs, endMs))
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .get();
  }

  // Derive current quantity dynamically from transactions
  Future<double> getCurrentQuantity(String assetId) async {
    final txns = await (select(portfolioTransactions)
          ..where((t) => t.assetId.equals(assetId)))
        .get();
    double quantity = 0.0;
    for (final txn in txns) {
      if (txn.transactionType == 'buy') {
        quantity += txn.quantity;
      } else if (txn.transactionType == 'sell') {
        quantity -= txn.quantity;
      }
    }
    return quantity;
  }

  // Derive total portfolio value securely derived from transactions and currentPrice snap
  Future<double> getPortfolioTotalValue() async {
    final assets = await select(portfolioAssets).get();
    double total = 0.0;

    for (final asset in assets) {
      final currentQuantity = await getCurrentQuantity(asset.id);
      total += (currentQuantity * asset.currentPrice);
    }
    return total;
  }

  // Derive accurate allocation weights dynamically bypassing potentially stale quantity columns
  Future<Map<String, double>> getAllocationWeights() async {
    final assets = await select(portfolioAssets).get();
    double totalValue = 0.0;
    final Map<String, double> values = {};

    for (final asset in assets) {
      final currentQuantity = await getCurrentQuantity(asset.id);
      final val = (currentQuantity * asset.currentPrice);
      if (val > 0) {
        totalValue += val;
        values[asset.id] = val;
      }
    }

    if (totalValue == 0) return {};

    final Map<String, double> weights = {};
    values.forEach((key, val) {
      weights[key] = val / totalValue;
    });
    return weights;
  }

  // Future history return implementation, placeholder for Stage 3 structural dependency
  Future<double> calculatePortfolioReturn(DateTime start, DateTime end) async {
    return 0.0;
  }

  // Derive total portfolio value up to a specific date for summary snapshots
  Future<double> getPortfolioValueAt(DateTime date) async {
    final assets = await select(portfolioAssets).get();
    double total = 0.0;
    final endMs = date.millisecondsSinceEpoch;

    for (final asset in assets) {
      final txns = await (select(portfolioTransactions)
            ..where((t) =>
                t.assetId.equals(asset.id) &
                t.date.isSmallerOrEqualValue(endMs)))
          .get();
      double quantity = 0.0;
      for (final txn in txns) {
        if (txn.transactionType == 'buy') {
          quantity += txn.quantity;
        } else if (txn.transactionType == 'sell') {
          quantity -= txn.quantity;
        }
      }
      total +=
          (quantity * asset.currentPrice); // Assumes constant price for now
    }
    return total;
  }
}
