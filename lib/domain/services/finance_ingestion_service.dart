import 'package:logging/logging.dart';
import 'package:uuid/uuid.dart';
import 'package:drift/drift.dart';

import '../models/today_finance_payload.dart';
import '../../data/dao/budget_dao.dart';
import '../../data/dao/portfolio_dao.dart';
import '../../data/dao/debt_dao.dart';
import 'summary_service.dart';
import '../../data/db/app_database.dart';

class FinanceIngestionService {
  final PortfolioDao portfolioDao;
  final BudgetDao budgetDao;
  final DebtDao debtDao;
  final SummaryService summaryService;
  final _log = Logger('FinanceIngestionService');

  FinanceIngestionService({
    required this.portfolioDao,
    required this.budgetDao,
    required this.debtDao,
    required this.summaryService,
  });

  /// The sole entry point for Today financial screen parsing securely into DB DAOs.
  Future<void> ingest(TodayFinancePayload payload) async {
    try {
      switch (payload.type) {
        case "income":
          await budgetDao.addBudgetEntry(BudgetEntriesCompanion.insert(
            id: const Uuid().v4(),
            type: "income",
            category: payload.data["category"] as String,
            amount: (payload.data["amount"] as num).toDouble(),
            recurring: 0,
            date: payload.date.millisecondsSinceEpoch,
            createdAt: DateTime.now().millisecondsSinceEpoch,
          ));
          break;

        case "expense":
          await budgetDao.addBudgetEntry(BudgetEntriesCompanion.insert(
            id: const Uuid().v4(),
            type: "expense",
            category: payload.data["category"] as String,
            amount: (payload.data["amount"] as num).toDouble(),
            recurring: 0,
            date: payload.date.millisecondsSinceEpoch,
            createdAt: DateTime.now().millisecondsSinceEpoch,
          ));
          break;

        case "buy_asset":
          await portfolioDao.addTransaction(PortfolioTransactionsCompanion.insert(
            id: const Uuid().v4(),
            assetId: payload.data["assetId"] as String, 
            transactionType: "buy",
            quantity: (payload.data["quantity"] as num).toDouble(),
            price: (payload.data["price"] as num).toDouble(),
            fee: ((payload.data["fee"] ?? 0.0) as num).toDouble(),
            date: payload.date.millisecondsSinceEpoch,
            createdAt: DateTime.now().millisecondsSinceEpoch,
          ));
          break;

        case "sell_asset":
          final assetId = payload.data["assetId"] as String;
          final sellQuantity = (payload.data["quantity"] as num).toDouble();
          
          final currentQuantity = await portfolioDao.getCurrentQuantity(assetId);
          if (sellQuantity > currentQuantity) {
            throw Exception('Insufficient quantity. Trying to sell $sellQuantity of $assetId but only own $currentQuantity.');
          }

          await portfolioDao.addTransaction(PortfolioTransactionsCompanion.insert(
            id: const Uuid().v4(),
            assetId: assetId,
            transactionType: "sell",
            quantity: sellQuantity,
            price: (payload.data["price"] as num).toDouble(),
            fee: ((payload.data["fee"] ?? 0.0) as num).toDouble(),
            date: payload.date.millisecondsSinceEpoch,
            createdAt: DateTime.now().millisecondsSinceEpoch,
          ));
          break;

        case "add_debt":
          await debtDao.upsertDebt(DebtsCompanion.insert(
            id: payload.data["id"] as String? ?? const Uuid().v4(),
            debtType: payload.data["debtType"] as String,
            principal: (payload.data["principal"] as num).toDouble(),
            interestRate: (payload.data["interestRate"] as num).toDouble(),
            remainingBalance: (payload.data["remainingBalance"] as num).toDouble(),
            minimumPayment: (payload.data["minimumPayment"] as num).toDouble(),
            createdAt: DateTime.now().millisecondsSinceEpoch,
          ));
          break;

        case "debt_payment":
          await debtDao.updateRemainingBalance(
            payload.data["debtId"] as String,
            (payload.data["amount"] as num).toDouble(),
          );
          break;

        case "savings":
          // Optionally store as an explicit transfer logic
          _log.info('Savings payload implicitly handled mathematically by balances.');
          break;
          
        default:
          _log.warning('Unknown finance ingestion type: ${payload.type}');
      }

      // Automatically strip stale summaries for regeneration
      await summaryService.invalidatePeriod(payload.date);
      
    } catch (e, stackTrace) {
      _log.severe('Failed atomic Finance DB ingestion', e, stackTrace);
      rethrow;
    }
  }
}
